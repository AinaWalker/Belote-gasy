import 'package:belote_engine/belote_engine.dart';
import 'package:belote_gasy/game/remote_session.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/net/loopback.dart';
import 'package:belote_host/belote_host.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets the in-process messages travel (they hop through microtasks).
Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// A room with [nicks] joined through loopback sessions, everyone ready,
/// and the game started by the first one.
Future<(Room, List<RemoteTableSession>)> startedRoom(
    FakeScheduler clock, List<String> nicks,
    {int seed = 1}) async {
  // Pings run on the real clock here, the room on the fake one: no silence
  // timeout in these tests.
  final room = Room(
      seed: seed, scheduler: clock, silenceTimeout: const Duration(days: 1));
  final sessions = <RemoteTableSession>[];
  for (final nick in nicks) {
    final session = RemoteTableSession(connectLoopback(room),
        nick: nick, device: 'd-$nick');
    sessions.add(session);
    await settle();
  }
  for (final s in sessions.skip(1)) {
    s.setReady(true);
  }
  await settle();
  sessions.first.start();
  await settle();
  return (room, sessions);
}

void main() {
  late FakeScheduler clock;
  setUp(() => clock = FakeScheduler());

  test('joining: the session reaches the lobby with the room info', () async {
    final room = Room(seed: 1, scheduler: clock);
    final aina =
        RemoteTableSession(connectLoopback(room), nick: 'Aina', device: 'd-a');
    await settle();
    expect(aina.stage, SessionStage.lobby);
    expect(aina.room!.creator, 'Aina');
    expect(aina.isCreator, isTrue);
    final bema =
        RemoteTableSession(connectLoopback(room), nick: 'Bema', device: 'd-b');
    await settle();
    expect(bema.isCreator, isFalse);
    expect(aina.room!.players.map((p) => p.nick), ['Aina', 'Bema']);
  });

  test('a rejected nickname ends the session with the reason', () async {
    final room = Room(seed: 1, scheduler: clock);
    RemoteTableSession(connectLoopback(room), nick: 'Aina', device: 'd-a');
    await settle();
    final copy =
        RemoteTableSession(connectLoopback(room), nick: 'aina', device: 'd-x');
    await settle();
    expect(copy.stage, SessionStage.closed);
    expect(copy.errorCode, 'nick');
  });

  test('after the start: dice, then every player sees themself at the bottom',
      () async {
    final (room, sessions) = await startedRoom(clock, ['Aina', 'Bema', 'Cela']);
    for (final s in sessions) {
      expect(s.dice, isNotNull);
      expect(s.stage, SessionStage.playing);
      final table = s.game;
      expect(table.human, Seat.south);
      expect(table.phase, TablePhase.bidding);
      expect(table.humanHand, hasLength(5));
      expect(table.nameOf(Seat.south), s.nick);
      // The hand shown is this player's own hand in the host's game.
      final mine = s.mySeat!;
      expect(table.humanHand, room.game!.hand(mine));
    }
  });

  test('seats are rotated consistently: partner on top, turn order kept',
      () async {
    final (room, sessions) = await startedRoom(clock, ['A', 'B', 'C', 'D']);
    final game = room.game!;
    for (final s in sessions) {
      final me = s.mySeat!;
      final table = s.game;
      expect(table.nameOf(Seat.north),
          sessions.firstWhere((o) => o.mySeat == me.partner).nick);
      expect(table.nameOf(Seat.east),
          sessions.firstWhere((o) => o.mySeat == me.next).nick);
      final turn = game.currentSeat!;
      final shown = table.currentSeat!;
      expect(sessions.firstWhere((o) => o.mySeat == turn).nick,
          table.nameOf(shown));
    }
  });

  test('playing through the sessions: bids and cards reach the host', () async {
    final (room, sessions) =
        await startedRoom(clock, ['A', 'B', 'C', 'D'], seed: 3);
    final game = room.game!;
    for (var i = 0; i < 300 && game.phase != GamePhase.dealOver; i++) {
      final s = sessions.firstWhere((s) => s.mySeat == game.currentSeat);
      final table = s.game;
      expect(table.isHumanTurn, isTrue);
      if (table.phase == TablePhase.bidding) {
        s.bid(table.humanBids().first);
      } else {
        s.playCard(table.humanPlays().first);
      }
      clock.advance(const Duration(milliseconds: 500));
      await settle();
    }
    expect(sessions.map((s) => s.errorCode).whereType<String>(), isEmpty);
    expect(game.phase, GamePhase.dealOver);
    for (final s in sessions) {
      final table = s.game;
      expect(table.phase, TablePhase.dealOver);
      expect(table.lastDeal, isNotNull);
      final myTeam = s.mySeat!.team;
      expect(table.score(Team.ns), game.match.score(myTeam),
          reason: '"us" is always the player\'s own team');
      expect(table.score(Team.ew), game.match.score(myTeam.opponent));
    }
  });

  test('the turn deadline is shown in local time', () async {
    final (room, sessions) = await startedRoom(clock, ['A', 'B']);
    final turn = room.game!.currentSeat!;
    final mover = sessions.where((s) => s.mySeat == turn).firstOrNull;
    if (mover != null) {
      final deadline = mover.game.deadline!;
      final left = deadline - DateTime.now().millisecondsSinceEpoch;
      expect(left, inInclusiveRange(55000, 61000));
    }
  });

  test('when the host leaves, the guests are told', () async {
    final (_, sessions) = await startedRoom(clock, ['A', 'B']);
    sessions.first.leave();
    await settle();
    expect(sessions[1].stage, SessionStage.closed);
    expect(sessions[1].closedReason, 'hostLeft');
  });
}
