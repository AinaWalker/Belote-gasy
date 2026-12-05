import 'dart:async';
import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/remote_session.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/multiplayer/services.dart';
import 'package:belote_gasy/net/connection.dart';
import 'package:belote_gasy/net/discovery.dart';
import 'package:belote_gasy/net/loopback.dart';
import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// "Play with friends" without sockets: rooms live in memory.
class FakeServices implements MultiplayerServices {
  final clock = FakeScheduler();
  final beacons = StreamController<HostBeacon>.broadcast();
  Room? room;
  final joined = <String>[];

  /// The guest's links, which a test can cut.
  final links = <CuttableLink>[];

  @override
  Future<(RemoteTableSession, HostedGame)> host(String nick) async {
    final room = this.room = Room(
      seed: 1,
      scheduler: clock,
      silenceTimeout: const Duration(days: 1),
    );
    final session = RemoteTableSession(
      connectLoopback(room),
      nick: nick,
      device: 'd-$nick',
    );
    return (session, HostedGame(room: room, addresses: const ['192.168.1.20']));
  }

  @override
  Stream<HostBeacon> discover() => beacons.stream;

  @override
  Future<RemoteTableSession> join(
    String address,
    int port,
    String nick, {
    bool nearby = false,
  }) async {
    joined.add(nearby ? 'nearby:$address' : '$address:$port');
    Future<HostConnection> connect() async =>
        (links..add(CuttableLink(connectLoopback(room!)))).last;
    return RemoteTableSession(
      await connect(),
      nick: nick,
      device: 'd-$nick',
      reconnect: connect,
      retryDelays: const [Duration(seconds: 1)],
    );
  }
}

/// A guest's link that drops on demand, like leaving Wi-Fi range.
class CuttableLink implements HostConnection {
  CuttableLink(this._inner) {
    _inner.messages.listen(_messages.add, onDone: _messages.close);
  }

  final HostConnection _inner;
  final _messages = StreamController<HostMessage>.broadcast();

  void cut() {
    _inner.close();
    _messages.close();
  }

  @override
  Stream<HostMessage> get messages => _messages.stream;

  @override
  void send(ClientMessage message) {
    if (!_messages.isClosed) _inner.send(message);
  }

  @override
  Future<void> close() async => _inner.close();
}

late TableController solo;

Widget app(FakeServices services) => BeloteGasyApp(
  controller: solo = TableController(
    game: TableGame(random: Random(1)),
    botDelay: const Duration(days: 1),
  ),
  services: services,
);

/// Ends a test cleanly: no solo bot timer left behind.
Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  solo.dispose();
}

Future<void> openFriends(WidgetTester tester, FakeServices services) async {
  await tester.pumpWidget(app(services));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('home-friends')));
  // The "searching" spinner never stops, so no pumpAndSettle here.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('"Play with friends" opens from the home screen', (tester) async {
    final services = FakeServices();
    await openFriends(tester, services);
    expect(find.byKey(const Key('friends')), findsOneWidget);
    expect(find.text('Jouer entre amis'), findsWidgets);
    await finish(tester);
  });

  testWidgets('a nickname is needed to host or join', (tester) async {
    final services = FakeServices();
    await openFriends(tester, services);
    FilledButton host() =>
        tester.widget<FilledButton>(find.byKey(const Key('host-game')));
    expect(host().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    expect(host().onPressed, isNotNull);
    await finish(tester);
  });

  testWidgets('games found on the Wi-Fi are listed and can be joined', (
    tester,
  ) async {
    final services = FakeServices();
    await openFriends(tester, services);
    // Someone hosts on the network.
    final (bema, _) = await services.host('Bema');
    services.beacons.add(
      const HostBeacon(
        name: 'Bema',
        port: 47800,
        players: 1,
        address: '192.168.1.30',
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('game-192.168.1.30')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('game-192.168.1.30')),
        matching: find.text('Rejoindre'),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(services.joined, ['192.168.1.30:47800']);
    expect(find.byKey(const Key('lobby')), findsOneWidget);
    expect(find.byKey(const Key('player-Bema')), findsOneWidget);
    expect(find.byKey(const Key('player-Aina')), findsOneWidget);
    expect(find.byKey(const Key('ready-switch')), findsOneWidget);
    await finish(tester);
    bema.dispose();
  });

  testWidgets('games found over Bluetooth are joined over Bluetooth', (
    tester,
  ) async {
    final services = FakeServices();
    await openFriends(tester, services);
    final (bema, _) = await services.host('Bema');
    services.beacons.add(
      const HostBeacon(
        name: 'Bema',
        port: 0,
        address: 'host-phone',
        nearby: true,
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('game-host-phone')), findsOneWidget);
    expect(find.text('Bluetooth'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('game-host-phone')),
        matching: find.text('Rejoindre'),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(services.joined, ['nearby:host-phone']);
    expect(find.byKey(const Key('player-Aina')), findsOneWidget);
    await finish(tester);
    bema.dispose();
  });

  testWidgets('the creator starts once everyone is ready: dice, then table', (
    tester,
  ) async {
    final services = FakeServices();
    await openFriends(tester, services);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    await tester.tap(find.byKey(const Key('host-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lobby')), findsOneWidget);
    expect(find.textContaining('192.168.1.20'), findsOneWidget);

    // A guest joins from another phone (in memory here).
    final bema = RemoteTableSession(
      connectLoopback(services.room!),
      nick: 'Bema',
      device: 'd-b',
    );
    await tester.pumpAndSettle();
    FilledButton start() =>
        tester.widget<FilledButton>(find.byKey(const Key('start-game')));
    expect(start().onPressed, isNull, reason: 'Bema is not ready yet');

    bema.setReady(true);
    await tester.pumpAndSettle();
    expect(start().onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('start-game')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('dice')), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hand')), findsOneWidget);
    expect(find.text('Bema'), findsWidgets, reason: 'nicknames on the table');
    await finish(tester);
    bema.dispose();
  });

  testWidgets('when the host leaves, the guest is told and goes back', (
    tester,
  ) async {
    final services = FakeServices();
    final (creator, _) = await services.host('Bema');
    await openFriends(tester, services);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.enterText(find.byKey(const Key('address')), '192.168.1.30');
    await tester.pump();
    await tester.tap(find.byKey(const Key('join-address')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lobby')), findsOneWidget);

    creator.leave();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('closed')), findsOneWidget);
    expect(find.text("L'hôte a quitté la partie."), findsOneWidget);
    await tester.tap(find.text("Retour à l'accueil"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('friends')), findsOneWidget);
    await finish(tester);
    creator.dispose();
  });

  testWidgets('a dropped guest sees "reconnecting", then gets back in', (
    tester,
  ) async {
    final services = FakeServices();
    final (creator, _) = await services.host('Bema');
    await openFriends(tester, services);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.enterText(find.byKey(const Key('address')), '192.168.1.30');
    await tester.pump();
    await tester.tap(find.byKey(const Key('join-address')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('player-Aina')), findsOneWidget);

    services.links.single.cut();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('reconnecting')), findsOneWidget);
    expect(find.text('Connexion perdue, reconnexion…'), findsOneWidget);
    expect(find.byKey(const Key('closed')), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(services.links, hasLength(2));
    expect(find.byKey(const Key('reconnecting')), findsNothing);
    expect(find.byKey(const Key('player-Aina')), findsOneWidget);
    await finish(tester);
    creator.dispose();
  });

  testWidgets('the creator can choose a partner instead of the dice', (
    tester,
  ) async {
    final services = FakeServices();
    await openFriends(tester, services);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    await tester.tap(find.byKey(const Key('host-game')));
    await tester.pumpAndSettle();
    final bema = RemoteTableSession(
      connectLoopback(services.room!),
      nick: 'Bema',
      device: 'd-b',
    );
    final cela = RemoteTableSession(
      connectLoopback(services.room!),
      nick: 'Cela',
      device: 'd-c',
    );
    await tester.pumpAndSettle();

    ChoiceChip chip(String key) =>
        tester.widget<ChoiceChip>(find.byKey(Key(key)));
    expect(chip('partner-dice').selected, isTrue, reason: 'dice by default');
    await tester.ensureVisible(find.byKey(const Key('partner-Cela')));
    await tester.tap(find.byKey(const Key('partner-Cela')));
    await tester.pumpAndSettle();
    expect(chip('partner-Cela').selected, isTrue);
    expect(cela.room!.partner, 'Cela', reason: 'guests are told');

    bema.setReady(true);
    cela.setReady(true);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('start-game')));
    await tester.tap(find.byKey(const Key('start-game')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('dice')), findsOneWidget);
    expect(find.text('Équipes choisies'), findsOneWidget);
    expect(find.text('Nous : Aina & Cela'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hand')), findsOneWidget);
    await finish(tester);
    bema.dispose();
    cela.dispose();
  });
}
