import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// UDP port of the "Play with friends" beacon.
const beaconPort = 47801;

/// What a host announces on the local network so guests can find it.
class HostBeacon {
  const HostBeacon({
    required this.name,
    required this.port,
    this.players = 1,
    this.address = '',
    this.nearby = false,
  });

  /// The creator's nickname.
  final String name;

  /// The host's WebSocket port.
  final int port;

  /// Players already in the room.
  final int players;

  /// The host's address, taken from the packet's sender; for a host found
  /// over Bluetooth / Wi-Fi Direct, its Nearby endpoint id.
  final String address;

  /// Found over Bluetooth / Wi-Fi Direct rather than on the Wi-Fi.
  final bool nearby;

  String encode() => jsonEncode({
    'app': 'belote-gasy',
    'v': 1,
    'name': name,
    'port': port,
    'players': players,
  });

  /// Reads a beacon, or returns null for anything else on the network.
  static HostBeacon? tryParse(String text, String address) {
    try {
      final json = jsonDecode(text);
      if (json is! Map || json['app'] != 'belote-gasy') return null;
      final name = json['name'], port = json['port'], players = json['players'];
      if (name is! String || port is! int) return null;
      return HostBeacon(
        name: name.length > 16 ? name.substring(0, 16) : name,
        port: port,
        players: players is int ? players : 1,
        address: address,
      );
    } on FormatException {
      return null;
    }
  }
}

/// Sends the host's beacon every [every] while the room is open.
class BeaconBroadcaster {
  BeaconBroadcaster._(this._socket, this._timer);

  static Future<BeaconBroadcaster> start(
    HostBeacon Function() beacon, {
    String target = '255.255.255.255',
    int port = beaconPort,
    Duration every = const Duration(seconds: 1),
  }) async {
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0)
      ..broadcastEnabled = true;
    final address = InternetAddress(target);
    void send() {
      try {
        socket.send(utf8.encode(beacon().encode()), address, port);
      } on SocketException {
        // No network right now: try again on the next tick.
      }
    }

    send();
    return BeaconBroadcaster._(socket, Timer.periodic(every, (_) => send()));
  }

  final RawDatagramSocket _socket;
  final Timer _timer;

  Future<void> stop() async {
    _timer.cancel();
    _socket.close();
  }
}

/// Hosts heard on the local network, as long as the stream is listened to.
Stream<HostBeacon> discoverHosts({int port = beaconPort}) {
  late StreamController<HostBeacon> controller;
  RawDatagramSocket? socket;
  controller = StreamController<HostBeacon>(
    onListen: () async {
      await WifiLock.acquire();
      try {
        socket = await RawDatagramSocket.bind(
          InternetAddress.anyIPv4,
          port,
          reuseAddress: true,
        );
      } on SocketException catch (e) {
        controller.addError(e);
        return;
      }
      socket!.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = socket!.receive();
        if (datagram == null) return;
        final beacon = HostBeacon.tryParse(
          utf8.decode(datagram.data, allowMalformed: true),
          datagram.address.address,
        );
        if (beacon != null && !controller.isClosed) controller.add(beacon);
      });
    },
    onCancel: () async {
      socket?.close();
      await WifiLock.release();
    },
  );
  return controller.stream;
}

/// Android drops broadcast packets on many Wi-Fi chips unless the app holds a
/// multicast lock (see MainActivity.kt). Elsewhere this does nothing.
abstract final class WifiLock {
  static const _channel = MethodChannel('belote_gasy/wifi');

  static Future<void> acquire() => _call('acquireMulticastLock');

  static Future<void> release() => _call('releaseMulticastLock');

  static Future<void> _call(String method) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>(method);
    } on Object {
      // Not available (tests, older engine): discovery may just be slower.
    }
  }
}
