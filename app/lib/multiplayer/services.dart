import 'dart:async';
import 'dart:math';

import 'package:belote_host/belote_host.dart';

import '../game/remote_session.dart';
import '../net/connection.dart';
import '../net/discovery.dart';
import '../net/nearby.dart';
import '../net/wifi.dart';

/// A room hosted by this phone, and how guests reach it.
class HostedGame {
  HostedGame({
    required this.room,
    this.wifi,
    this.beacon,
    this.nearby,
    this.addresses = const [],
  });

  final Room room;
  final WifiHost? wifi;
  final BeaconBroadcaster? beacon;

  /// The same room over Bluetooth / Wi-Fi Direct, when allowed.
  final NearbyHost? nearby;

  /// This phone's addresses on the local network, for guests who type one.
  final List<String> addresses;

  Future<void> stop() async {
    await beacon?.stop();
    await nearby?.stop();
    await wifi?.stop();
    room.close();
  }
}

/// Everything "Play with friends" needs from the network, so screens can be
/// tested without sockets.
abstract interface class MultiplayerServices {
  /// Creates a room on this phone and joins it as its creator.
  Future<(RemoteTableSession, HostedGame)> host(String nick);

  /// Hosts heard on the local network or over Bluetooth / Wi-Fi Direct.
  Stream<HostBeacon> discover();

  /// Joins the host at [address]:[port], or the Nearby endpoint [address]
  /// when [nearby].
  Future<RemoteTableSession> join(
    String address,
    int port,
    String nick, {
    bool nearby = false,
  });
}

/// A random id for this app run, sent as the device id (R-MP-SEC-04).
final String deviceId = List.generate(
  8,
  (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();

/// The real services: a WebSocket host and a UDP beacon on the local Wi-Fi,
/// plus Google Nearby Connections (Bluetooth / Wi-Fi Direct) when Android
/// allows it.
class WifiServices implements MultiplayerServices {
  const WifiServices({this.nearbyApi = const PluginNearbyApi()});

  /// Null turns Bluetooth / Wi-Fi Direct off.
  final NearbyApi? nearbyApi;

  Future<bool> _nearbyAllowed() async =>
      nearbyApi != null &&
      (nearbyApi is! PluginNearbyApi || await requestNearbyPermissions());

  @override
  Future<(RemoteTableSession, HostedGame)> host(String nick) async {
    final room = Room(seed: Random.secure().nextInt(1 << 31));
    final wifi = await WifiHost.start(room: room);
    final session = RemoteTableSession(
      wifi.connectSelf(),
      nick: nick,
      device: deviceId,
    );
    final beacon = await BeaconBroadcaster.start(
      () => HostBeacon(
        name: nick,
        port: wifi.port,
        players: session.room?.players.length ?? 1,
      ),
    );
    NearbyHost? nearby;
    try {
      if (await _nearbyAllowed()) {
        nearby = await NearbyHost.start(
          room: room,
          name: nick,
          api: nearbyApi!,
        );
      }
    } on Object {
      // No Bluetooth, or refused: Wi-Fi only.
    }
    final addresses = await WifiHost.localAddresses();
    return (
      session,
      HostedGame(
        room: room,
        wifi: wifi,
        beacon: beacon,
        nearby: nearby,
        addresses: addresses,
      ),
    );
  }

  @override
  Stream<HostBeacon> discover() {
    late StreamController<HostBeacon> controller;
    final subscriptions = <StreamSubscription<Object>>[];
    controller = StreamController<HostBeacon>(
      onListen: () async {
        subscriptions.add(
          discoverHosts().listen(controller.add, onError: (Object _) {}),
        );
        if (await _nearbyAllowed() && !controller.isClosed) {
          subscriptions.add(
            discoverNearby(nearbyApi!, deviceId).listen(
              (e) => controller.add(
                HostBeacon(
                  name: e.name,
                  port: 0,
                  address: e.endpointId,
                  nearby: true,
                ),
              ),
              onError: (Object _) {},
            ),
          );
        }
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<RemoteTableSession> join(
    String address,
    int port,
    String nick, {
    bool nearby = false,
  }) async {
    Future<HostConnection> connect() => nearby
        ? connectNearby(nearbyApi!, nick, address)
        : connectWifi(address, port);
    return RemoteTableSession(
      await connect(),
      nick: nick,
      device: deviceId,
      reconnect: connect,
    );
  }
}
