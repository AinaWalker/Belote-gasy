import 'dart:async';

import 'package:belote_gasy/net/connection.dart';
import 'package:belote_gasy/net/discovery.dart';
import 'package:belote_gasy/net/loopback.dart';
import 'package:belote_gasy/net/wifi.dart';
import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// Waits until [connection] has received a message matching [test].
Future<T> next<T extends HostMessage>(HostConnection connection,
        [bool Function(T)? test]) =>
    connection.messages
        .where((m) => m is T && (test == null || test(m)))
        .cast<T>()
        .first
        .timeout(const Duration(seconds: 5));

void main() {
  group('loopback — the creator\'s own phone talks to its room in-process', () {
    test('hello, start and game events', () async {
      final room = Room(seed: 1);
      final aina = connectLoopback(room);
      final welcome = next<Welcome>(aina);
      aina.send(const Hello(device: 'd-a', nick: 'Aina'));
      expect((await welcome).room.creator, 'Aina');
      final event = next<EventMessage>(aina);
      aina.send(const Start());
      expect((await event).view.hand, hasLength(5));
      await aina.close();
    });
  });

  group('local Wi-Fi — WebSocket host on the local network', () {
    test('guests join over WebSocket and receive their own views', () async {
      final room = Room(seed: 2);
      final host = await WifiHost.start(room: room, port: 0);
      addTearDown(host.stop);

      final aina = host.connectSelf();
      final ainaWelcome = next<Welcome>(aina);
      aina.send(const Hello(device: 'd-a', nick: 'Aina'));
      await ainaWelcome;

      final bema = await connectWifi('127.0.0.1', host.port);
      final bemaWelcome = next<Welcome>(bema);
      bema.send(const Hello(device: 'd-b', nick: 'Bema'));
      expect((await bemaWelcome).token, isNotEmpty);
      final ready = next<RoomMessage>(
          aina, (m) => m.room.players.any((p) => p.nick == 'Bema' && p.ready));
      bema.send(const Ready(true));
      await ready;

      final bemaEvent = next<EventMessage>(bema);
      final ainaEvent = next<EventMessage>(aina);
      aina.send(const Start());
      final views = [(await ainaEvent).view, (await bemaEvent).view];
      expect(views[0].seat, isNot(views[1].seat));
      expect(views[1].hand, hasLength(5));
      await bema.close();
    });

    test('the guest sees the connection end when the host stops', () async {
      final room = Room(seed: 3);
      final host = await WifiHost.start(room: room, port: 0);
      final guest = await connectWifi('127.0.0.1', host.port);
      final done = guest.messages.drain<void>();
      await host.stop();
      await done.timeout(const Duration(seconds: 5));
    });

    test('connecting to nobody fails cleanly', () async {
      final room = Room(seed: 4);
      final host = await WifiHost.start(room: room, port: 0);
      final port = host.port;
      await host.stop();
      await expectLater(connectWifi('127.0.0.1', port),
          throwsA(isA<HostUnreachable>()));
    });
  });

  group('discovery — a UDP beacon so guests find the host', () {
    test('a beacon is heard by a listener', () async {
      const port = 47911;
      final heard = discoverHosts(port: port).first;
      final broadcaster = await BeaconBroadcaster.start(
        () => const HostBeacon(name: 'Aina', port: 47800, players: 2),
        target: '127.0.0.1',
        port: port,
        every: const Duration(milliseconds: 50),
      );
      addTearDown(broadcaster.stop);
      final beacon = await heard.timeout(const Duration(seconds: 5));
      expect(beacon.name, 'Aina');
      expect(beacon.port, 47800);
      expect(beacon.players, 2);
      expect(beacon.address, '127.0.0.1');
    });

    test('foreign packets are ignored', () {
      expect(HostBeacon.tryParse('hello', '10.0.0.2'), isNull);
      expect(HostBeacon.tryParse('{"app":"other"}', '10.0.0.2'), isNull);
      final beacon = HostBeacon.tryParse(
          const HostBeacon(name: 'Bema', port: 1234, players: 1).encode(),
          '10.0.0.2');
      expect(beacon!.address, '10.0.0.2');
    });
  });
}
