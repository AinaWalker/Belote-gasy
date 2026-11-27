import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

import 'connection.dart';

/// The few Nearby Connections calls we use (Bluetooth / Wi-Fi Direct, no
/// router needed). Behind an interface so the transport can be tested
/// without phones.
abstract interface class NearbyApi {
  Future<bool> startAdvertising(String name,
      {required void Function(String id, String name) onInitiated,
      required void Function(String id, bool connected) onResult,
      required void Function(String id) onDisconnected});

  Future<void> stopAdvertising();

  Future<bool> startDiscovery(String name,
      {required void Function(String id, String name) onFound,
      required void Function(String id) onLost});

  Future<void> stopDiscovery();

  Future<bool> requestConnection(String name, String endpointId,
      {required void Function(String id, String name) onInitiated,
      required void Function(String id, bool connected) onResult,
      required void Function(String id) onDisconnected});

  Future<bool> accept(String endpointId,
      {required void Function(String id, Uint8List bytes) onBytes});

  Future<void> send(String endpointId, Uint8List bytes);

  Future<void> disconnect(String endpointId);

  Future<void> stopAll();
}

/// A host found nearby.
class NearbyEndpoint {
  const NearbyEndpoint(this.endpointId, this.name);

  final String endpointId;

  /// The creator's nickname.
  final String name;
}

/// A room reachable over Bluetooth / Wi-Fi Direct: the host phone advertises,
/// accepts every guest, and relays their messages to the [Room].
class NearbyHost {
  NearbyHost._(this.room, this._api);

  static Future<NearbyHost> start(
      {required Room room,
      required String name,
      NearbyApi api = const PluginNearbyApi()}) async {
    final host = NearbyHost._(room, api);
    await api.startAdvertising(
      name,
      onInitiated: (id, _) => api.accept(id, onBytes: host._onBytes),
      onResult: (id, connected) {
        if (!connected) return;
        final link = _NearbyLink(api, id);
        host._links[id] = link;
        room.connect(link);
      },
      onDisconnected: (id) {
        final link = host._links.remove(id);
        if (link != null) room.disconnect(link);
      },
    );
    return host;
  }

  final Room room;
  final NearbyApi _api;
  final Map<String, _NearbyLink> _links = {};

  void _onBytes(String id, Uint8List bytes) {
    final link = _links[id];
    if (link == null) return;
    room.receive(link, utf8.decode(bytes, allowMalformed: true));
  }

  /// Stops advertising and drops every guest.
  Future<void> stop() async {
    await _api.stopAdvertising();
    await _api.stopAll();
    _links.clear();
  }
}

class _NearbyLink implements Link {
  _NearbyLink(this._api, this._id);

  final NearbyApi _api;
  final String _id;

  @override
  void send(String text) =>
      _api.send(_id, Uint8List.fromList(utf8.encode(text)));

  @override
  void close() => _api.disconnect(_id);
}

/// Hosts advertising nearby, while the stream is listened to.
Stream<NearbyEndpoint> discoverNearby(NearbyApi api, String name) {
  late StreamController<NearbyEndpoint> controller;
  controller = StreamController<NearbyEndpoint>(
    onListen: () async {
      try {
        await api.startDiscovery(name, onFound: (id, host) {
          if (!controller.isClosed) {
            controller.add(NearbyEndpoint(id, host));
          }
        }, onLost: (_) {});
      } on Object catch (e) {
        if (!controller.isClosed) controller.addError(e);
      }
    },
    onCancel: api.stopDiscovery,
  );
  return controller.stream;
}

/// Connects to the host advertising as [endpointId].
Future<HostConnection> connectNearby(
    NearbyApi api, String name, String endpointId,
    {Duration timeout = const Duration(seconds: 15)}) async {
  final connection = _NearbyConnection(api, endpointId);
  final ready = Completer<void>();
  try {
    await api.stopDiscovery();
    await api.requestConnection(
      name,
      endpointId,
      onInitiated: (id, _) => api.accept(id, onBytes: connection._onBytes),
      onResult: (id, connected) {
        if (ready.isCompleted) return;
        connected
            ? ready.complete()
            : ready.completeError(HostUnreachable(endpointId));
      },
      onDisconnected: (_) => connection._closed(),
    );
    await ready.future.timeout(timeout);
  } on Object catch (e) {
    throw e is HostUnreachable ? e : HostUnreachable('$endpointId ($e)');
  }
  return connection;
}

class _NearbyConnection implements HostConnection {
  _NearbyConnection(this._api, this._endpointId);

  final NearbyApi _api;
  final String _endpointId;
  final _messages = StreamController<HostMessage>.broadcast();

  @override
  Stream<HostMessage> get messages => _messages.stream;

  void _onBytes(String id, Uint8List bytes) {
    if (_messages.isClosed) return;
    try {
      _messages.add(decodeHost(utf8.decode(bytes, allowMalformed: true)));
    } on FormatException {
      // A message we do not understand (newer host): ignore it.
    }
  }

  void _closed() {
    if (!_messages.isClosed) _messages.close();
  }

  @override
  void send(ClientMessage message) => _api.send(
      _endpointId, Uint8List.fromList(utf8.encode(encodeMessage(message))));

  @override
  Future<void> close() async {
    await _api.disconnect(_endpointId);
    _closed();
  }
}

/// The real radio: Google Nearby Connections, Android only.
class PluginNearbyApi implements NearbyApi {
  const PluginNearbyApi();

  static const _service = 'mg.belotegasy.game';
  static const _strategy = Strategy.P2P_STAR;

  Nearby get _nearby => Nearby();

  @override
  Future<bool> startAdvertising(String name,
          {required void Function(String id, String name) onInitiated,
          required void Function(String id, bool connected) onResult,
          required void Function(String id) onDisconnected}) =>
      _nearby.startAdvertising(
        name,
        _strategy,
        serviceId: _service,
        onConnectionInitiated: (id, info) => onInitiated(id, info.endpointName),
        onConnectionResult: (id, status) =>
            onResult(id, status == Status.CONNECTED),
        onDisconnected: onDisconnected,
      );

  @override
  Future<void> stopAdvertising() => _nearby.stopAdvertising();

  @override
  Future<bool> startDiscovery(String name,
          {required void Function(String id, String name) onFound,
          required void Function(String id) onLost}) =>
      _nearby.startDiscovery(
        name,
        _strategy,
        serviceId: _service,
        onEndpointFound: (id, host, _) => onFound(id, host),
        onEndpointLost: (id) {
          if (id != null) onLost(id);
        },
      );

  @override
  Future<void> stopDiscovery() => _nearby.stopDiscovery();

  @override
  Future<bool> requestConnection(String name, String endpointId,
          {required void Function(String id, String name) onInitiated,
          required void Function(String id, bool connected) onResult,
          required void Function(String id) onDisconnected}) =>
      _nearby.requestConnection(
        name,
        endpointId,
        onConnectionInitiated: (id, info) => onInitiated(id, info.endpointName),
        onConnectionResult: (id, status) =>
            onResult(id, status == Status.CONNECTED),
        onDisconnected: onDisconnected,
      );

  @override
  Future<bool> accept(String endpointId,
          {required void Function(String id, Uint8List bytes) onBytes}) =>
      _nearby.acceptConnection(endpointId, onPayLoadRecieved: (id, payload) {
        final bytes = payload.bytes;
        if (payload.type == PayloadType.BYTES && bytes != null) {
          onBytes(id, bytes);
        }
      });

  @override
  Future<void> send(String endpointId, Uint8List bytes) =>
      _nearby.sendBytesPayload(endpointId, bytes);

  @override
  Future<void> disconnect(String endpointId) =>
      _nearby.disconnectFromEndpoint(endpointId);

  @override
  Future<void> stopAll() => _nearby.stopAllEndpoints();
}

/// Asks Android for what Nearby needs: Bluetooth (12+), nearby Wi-Fi devices
/// (13+), location (11 and older). Returns false if refused; Wi-Fi play still
/// works then.
Future<bool> requestNearbyPermissions() async {
  if (!Platform.isAndroid) return false;
  try {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.nearbyWifiDevices,
      Permission.locationWhenInUse,
    ].request();
    bool ok(Permission p) => statuses[p]?.isGranted ?? false;
    // Android 12+ needs the Bluetooth trio; older versions report them as
    // granted and need location instead (13+ uses nearby Wi-Fi devices).
    return ok(Permission.bluetoothScan) &&
        ok(Permission.bluetoothAdvertise) &&
        ok(Permission.bluetoothConnect) &&
        (ok(Permission.locationWhenInUse) || ok(Permission.nearbyWifiDevices));
  } on Object {
    return false;
  }
}
