import 'dart:async';
import 'dart:math';

import 'package:belote_host/belote_host.dart';

import '../game/remote_session.dart';
import '../net/discovery.dart';
import '../net/wifi.dart';

/// A room hosted by this phone, and how guests reach it.
class HostedGame {
  HostedGame(
      {required this.room, this.wifi, this.beacon, this.addresses = const []});

  final Room room;
  final WifiHost? wifi;
  final BeaconBroadcaster? beacon;

  /// This phone's addresses on the local network, for guests who type one.
  final List<String> addresses;

  Future<void> stop() async {
    await beacon?.stop();
    await wifi?.stop();
    room.close();
  }
}

/// Everything "Play with friends" needs from the network, so screens can be
/// tested without sockets.
abstract interface class MultiplayerServices {
  /// Creates a room on this phone and joins it as its creator.
  Future<(RemoteTableSession, HostedGame)> host(String nick);

  /// Hosts heard on the local network.
  Stream<HostBeacon> discover();

  /// Joins the host at [address]:[port].
  Future<RemoteTableSession> join(String address, int port, String nick);
}

/// A random id for this app run, sent as the device id (R-MP-SEC-04).
final String deviceId = List.generate(8,
        (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'))
    .join();

/// The real services: a WebSocket host and a UDP beacon on the local Wi-Fi.
class WifiServices implements MultiplayerServices {
  const WifiServices();

  @override
  Future<(RemoteTableSession, HostedGame)> host(String nick) async {
    final room = Room(seed: Random.secure().nextInt(1 << 31));
    final wifi = await WifiHost.start(room: room);
    final session =
        RemoteTableSession(wifi.connectSelf(), nick: nick, device: deviceId);
    final beacon = await BeaconBroadcaster.start(() => HostBeacon(
        name: nick,
        port: wifi.port,
        players: session.room?.players.length ?? 1));
    final addresses = await WifiHost.localAddresses();
    return (
      session,
      HostedGame(room: room, wifi: wifi, beacon: beacon, addresses: addresses),
    );
  }

  @override
  Stream<HostBeacon> discover() => discoverHosts();

  @override
  Future<RemoteTableSession> join(String address, int port, String nick) async {
    final connection = await connectWifi(address, port);
    return RemoteTableSession(connection, nick: nick, device: deviceId);
  }
}
