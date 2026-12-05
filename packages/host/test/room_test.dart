import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:belote_host/belote_host.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:test/test.dart';

/// A phone connected to the room, recording what the host sends it.
class Phone implements Link {
  Phone(this.room, this.nick, {String? device}) : device = device ?? 'd-$nick';

  final Room room;
  final String nick;
  final String device;
  final List<HostMessage> received = [];
  bool closed = false;
  String? token;
  int seq = 0;

  @override
  void send(String text) => received.add(decodeHost(text));

  @override
  void close() => closed = true;

  void connect() => room.connect(this);

  void say(ClientMessage message) => room.receive(this, encodeMessage(message));

  void hello({String? token, int version = protocolVersion}) {
    connect();
    say(Hello(version: version, device: device, nick: nick, token: token));
    final welcome = received.whereType<Welcome>().lastOrNull;
    this.token = welcome?.token ?? this.token;
  }

  List<ErrorMessage> get errors => received.whereType<ErrorMessage>().toList();
  EventMessage? get lastEvent => received.whereType<EventMessage>().lastOrNull;
  PlayerView? get view => lastEvent?.view;
  RoomInfo? get roomInfo {
    for (final m in received.reversed) {
      if (m is RoomMessage) return m.room;
      if (m is Welcome) return m.room;
    }
    return null;
  }

  /// Plays a random legal move if it is this phone's turn.
  bool playRandom(Random random) {
    final view = this.view;
    if (view == null || view.currentSeat != view.seat) return false;
    if (view.legalBids.isNotEmpty) {
      final bid = view.legalBids[random.nextInt(view.legalBids.length)];
      say(BidMessage(++seq, bidToJson(bid)));
      return true;
    }
    if (view.legalCards.isNotEmpty) {
      say(
        PlayMessage(
          ++seq,
          view.legalCards[random.nextInt(view.legalCards.length)],
        ),
      );
      return true;
    }
    return false;
  }
}

/// Moves time forward like real phones would: every phone still open pings
/// every few seconds, so the room does not drop it for silence.
void tick(FakeScheduler clock, List<Phone> phones, Duration duration) {
  var left = duration;
  const slice = Duration(seconds: 5);
  while (left > Duration.zero) {
    final step = left < slice ? left : slice;
    for (final p in phones.where((p) => !p.closed)) {
      p.say(const Ping());
    }
    clock.advance(step);
    left -= step;
  }
}

Room newRoom(FakeScheduler clock, {int seed = 1}) =>
    Room(seed: seed, scheduler: clock);

/// A room with [nicks] joined (the first is the creator), everyone ready.
(Room, List<Phone>) lobby(
  FakeScheduler clock,
  List<String> nicks, {
  int seed = 1,
}) {
  final room = newRoom(clock, seed: seed);
  final phones = [for (final nick in nicks) Phone(room, nick)];
  for (final phone in phones) {
    phone.hello();
  }
  for (final phone in phones.skip(1)) {
    phone.say(const Ready(true));
  }
  return (room, phones);
}

void main() {
  late FakeScheduler clock;
  setUp(() => clock = FakeScheduler());

  group('R-MP-ROOM — lobby', () {
    test('the first player is the creator and gets a welcome', () {
      final room = newRoom(clock);
      final aina = Phone(room, 'Aina')..hello();
      expect(aina.received.first, isA<Welcome>());
      expect(aina.token, isNotNull);
      expect(aina.roomInfo!.creator, 'Aina');
    });

    test('EX-MP-ROOM-01 — a nickname already used is rejected', () {
      final room = newRoom(clock);
      Phone(room, 'Aina').hello();
      Phone(room, 'Bema').hello();
      final copy = Phone(room, ' bema ', device: 'd-x')..hello();
      expect(copy.errors.single.code, 'nick');
      expect(copy.closed, isTrue);
    });

    test('a nickname must have 1 to 16 characters', () {
      final room = newRoom(clock);
      expect((Phone(room, '   ')..hello()).errors.single.code, 'nick');
      expect((Phone(room, 'x' * 17)..hello()).errors.single.code, 'nick');
    });

    test('EX-MP-ROOM-02 — a fifth player is rejected', () {
      final (room, _) = lobby(clock, ['A', 'B', 'C', 'D']);
      final fifth = Phone(room, 'E')..hello();
      expect(fifth.errors.single.code, 'full');
    });

    test('P-FRAME-05 — an unsupported protocol version is rejected', () {
      final room = newRoom(clock);
      final phone = Phone(room, 'Aina')..hello(version: 99);
      expect(phone.errors.single.code, 'version');
      expect(phone.closed, isTrue);
    });

    test(
      'EX-MP-ROOM-03 — the creator starts only when every guest is ready',
      () {
        final room = newRoom(clock);
        final aina = Phone(room, 'Aina')..hello();
        final bema = Phone(room, 'Bema')..hello();
        aina.say(const Start());
        expect(aina.errors.single.code, 'notReady');
        bema.say(const Start());
        expect(bema.errors.single.code, 'notCreator');
        bema.say(const Ready(true));
        aina.say(const Start());
        expect(room.game, isNotNull);
        expect(aina.received.whereType<DiceMessage>(), hasLength(1));
        expect(bema.received.whereType<DiceMessage>(), hasLength(1));
        expect(aina.view, isNotNull);
      },
    );

    test('R-MP-ROOM-03 — nobody joins after the start without a token', () {
      final (room, phones) = lobby(clock, ['A', 'B']);
      phones.first.say(const Start());
      final late = Phone(room, 'C')..hello();
      expect(late.errors.single.code, 'started');
    });

    test('R-MP-ROOM-05 — empty seats are bots', () {
      final (room, phones) = lobby(clock, ['A', 'B']);
      phones.first.say(const Start());
      final dice = phones.first.received.whereType<DiceMessage>().single;
      expect(dice.seating, hasLength(4));
      expect(
        dice.seating.keys.where((name) => name.startsWith('bot')),
        hasLength(2),
      );
    });
  });

  group('R-MP-VIEW — each phone sees only its own cards', () {
    test('every event carries the receiver\'s view only', () {
      final (_, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 4);
      phones.first.say(const Start());
      final random = Random(1);
      for (var i = 0; i < 200; i++) {
        for (final p in phones) {
          p.playRandom(random);
        }
        tick(clock, phones, const Duration(seconds: 2));
      }
      for (final phone in phones) {
        for (final event in phone.received.whereType<EventMessage>()) {
          final view = event.view;
          expect(view.handSizes[view.seat], view.hand.length);
        }
        final seats = phones.map((p) => p.view!.seat).toSet();
        expect(seats, hasLength(4));
      }
    });
  });

  group('R-MP-TIMER — 60 s turn timer', () {
    test('an idle player gets the automatic action after 60 s, not before', () {
      final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 2);
      phones.first.say(const Start());
      final turn = room.game!.currentSeat!;
      final before = room.game!.log.length;
      tick(clock, phones, const Duration(seconds: 59));
      expect(room.game!.log.length, before);
      tick(clock, phones, const Duration(seconds: 1));
      expect(room.game!.log.length, before + 1);
      final event = phones.first.lastEvent!.event;
      expect(event['auto'], isTrue);
      expect(event['seat'], seatCode(turn));
    });

    test('the deadline is sent with the event', () {
      final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 2);
      phones.first.say(const Start());
      final event = phones.first.lastEvent!;
      expect(event.deadline, event.hostNow + 60000);
      expect(room.game, isNotNull);
    });

    test('R-MP-TIMER-06 — bots play on their own, without the timer', () {
      final (room, phones) = lobby(clock, ['A'], seed: 3);
      phones.first.say(const Start());
      // Leave A idle: bots keep playing, A plays automatically after 60 s.
      for (var i = 0; i < 400 && room.game!.phase != GamePhase.matchOver; i++) {
        tick(clock, phones, const Duration(seconds: 30));
      }
      expect(room.game!.log.length, greaterThan(40));
    });
  });

  group('R-MP-SEC — only legal actions', () {
    test('out of turn or illegal: rejected, nothing changes', () {
      final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 5);
      phones.first.say(const Start());
      final game = room.game!;
      final turn = game.currentSeat!;
      final idle = phones.firstWhere((p) => p.view!.seat != turn);
      final before = game.log.length;
      idle.say(BidMessage(1, bidToJson(Accept(idle.view!.seat))));
      expect(idle.errors.last.code, 'turn');
      final mover = phones.firstWhere((p) => p.view!.seat == turn);
      mover.say(PlayMessage(1, mover.view!.hand.first));
      expect(mover.errors.last.code, 'illegal');
      expect(game.log.length, before);
    });

    test('EX-MP-LINK-02 — the same action sent twice is applied once', () {
      final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 5);
      phones.first.say(const Start());
      final game = room.game!;
      final mover = phones.firstWhere((p) => p.view!.seat == game.currentSeat);
      final bid = mover.view!.legalBids.first;
      final before = game.log.length;
      mover.say(BidMessage(1, bidToJson(bid)));
      mover.say(BidMessage(1, bidToJson(bid)));
      expect(game.log.length, before + 1);
    });

    test('R-MP-SEC-03 — too many messages: the phone is disconnected', () {
      final room = newRoom(clock);
      final phone = Phone(room, 'Aina')..hello();
      for (var i = 0; i < 12; i++) {
        phone.say(const Ping());
      }
      expect(phone.errors.last.code, 'rate');
      expect(phone.closed, isTrue);
    });

    test('a message that is not understood gets a "bad" error', () {
      final room = newRoom(clock);
      final phone = Phone(room, 'Aina')..hello();
      room.receive(phone, '{"t":"dance"}');
      expect(phone.errors.last.code, 'bad');
    });
  });

  group('R-MP-PACE — deals and matches', () {
    test('simulated players finish whole matches without any error', () {
      for (var seed = 1; seed <= 20; seed++) {
        clock = FakeScheduler();
        final (room, phones) = lobby(clock, ['A', 'B', 'C'], seed: seed);
        phones.first.say(const Start());
        final random = Random(seed);
        for (
          var i = 0;
          i < 5000 && room.game!.phase != GamePhase.matchOver;
          i++
        ) {
          for (final p in phones) {
            if (p.playRandom(random)) continue;
            if (p.view?.phase == GamePhase.dealOver) p.say(const Next());
          }
          tick(clock, phones, const Duration(milliseconds: 800));
        }
        expect(room.game!.phase, GamePhase.matchOver, reason: 'seed $seed');
        for (final p in phones) {
          expect(p.errors, isEmpty, reason: 'seed $seed ${p.nick}');
        }
      }
    });

    test('R-MP-PACE-02 — the next deal starts after 20 s anyway', () {
      final (room, phones) = lobby(clock, ['A'], seed: 6);
      phones.first.say(const Start());
      while (room.game!.phase != GamePhase.dealOver) {
        tick(clock, phones, const Duration(seconds: 5));
      }
      final deals = room.game!.log.whereType<NextDealCommand>().length;
      tick(clock, phones, const Duration(seconds: 20));
      expect(room.game!.log.whereType<NextDealCommand>().length, deals + 1);
    });

    test('R-MP-PACE-03 — the creator starts a new match', () {
      final (room, phones) = lobby(clock, ['A'], seed: 7);
      phones.first.say(const Start());
      while (room.game!.phase != GamePhase.matchOver) {
        tick(clock, phones, const Duration(seconds: 30));
      }
      phones.first.say(const NewMatch());
      expect(room.game!.phase, GamePhase.bidding);
      expect(room.game!.match.score(Team.ns), 0);
    });
  });

  group('R-MP-LINK — connection', () {
    test('EX-MP-LINK-01 — a bot takes over after 2 automatic actions, '
        'and the player gets the seat back', () {
      final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 8);
      phones.first.say(const Start());
      final bema = phones[1];
      final seat = bema.view!.seat;
      room.disconnect(bema);
      // Let the game run: the others play, Bema's timer runs out.
      final random = Random(2);
      for (var i = 0; i < 2000 && !room.isBotControlled(seat); i++) {
        for (final p in phones.where((p) => p != bema)) {
          p.playRandom(random);
          if (p.view?.phase == GamePhase.dealOver) p.say(const Next());
        }
        tick(
          clock,
          phones.where((p) => p != bema).toList(),
          const Duration(seconds: 1),
        );
      }
      expect(room.isBotControlled(seat), isTrue);
      final back = Phone(room, 'Bema')..hello(token: bema.token);
      expect(back.received.whereType<Welcome>().single.seat, seat);
      expect(back.view!.seat, seat, reason: 'full view on reconnection');
      expect(room.isBotControlled(seat), isFalse);
    });

    test('R-MP-LINK-02 — 15 s of silence disconnects a guest', () {
      final (room, phones) = lobby(clock, ['A', 'B']);
      clock.advance(const Duration(seconds: 10));
      phones.first.say(const Ping());
      clock.advance(const Duration(seconds: 6));
      expect(phones[1].closed, isTrue);
      expect(phones.first.closed, isFalse);
      expect(room.isConnected('B'), isFalse);
    });

    test('R-MP-LINK-07 — when the creator leaves, the game ends for all', () {
      final (room, phones) = lobby(clock, ['A', 'B']);
      phones.first.say(const Start());
      phones.first.say(const Leave());
      expect(phones[1].received.whereType<Closed>().single.reason, 'hostLeft');
      expect(phones[1].closed, isTrue);
      expect(room.isClosed, isTrue);
    });

    test('R-MP-LINK-06 — a guest that leaves is replaced by a bot', () {
      final (room, phones) = lobby(clock, ['A', 'B']);
      phones.first.say(const Start());
      final seat = phones[1].view!.seat;
      phones[1].say(const Leave());
      expect(room.isBotControlled(seat), isTrue);
    });

    group('connection drops', () {
      /// Plays random moves until a trick is half played.
      (Room, List<Phone>) midTrick() {
        final (room, phones) = lobby(clock, ['A', 'B', 'C', 'D'], seed: 5);
        phones.first.say(const Start());
        final random = Random(2);
        final game = room.game!;
        for (var i = 0; i < 200 && game.trickOnTable.length != 2; i++) {
          for (final p in phones) {
            p.playRandom(random);
          }
          tick(clock, phones, const Duration(milliseconds: 600));
        }
        expect(game.trickOnTable, hasLength(2));
        return (room, phones);
      }

      test('a drop in the middle of a trick: the phone gets it all back', () {
        final (room, phones) = midTrick();
        final bema = phones[1];
        room.disconnect(bema);
        final back = Phone(room, 'Bema')..hello(token: bema.token);
        final view = back.view!;
        expect(view.seat, bema.view!.seat);
        expect(
          view.trick.map((p) => p.card),
          room.game!.trickOnTable.map((p) => p.card),
        );
        expect(view.hand, room.game!.viewFor(view.seat).hand);
        expect(back.lastEvent!.event['k'], 'sync');
      });

      test('a phone coming back while its old link still looks open', () {
        final (room, phones) = midTrick();
        final bema = phones[1];
        final back = Phone(room, 'Bema')..hello(token: bema.token);
        expect(bema.closed, isTrue, reason: 'the old link is dropped');
        expect(back.closed, isFalse);
        expect(room.isConnected('B'), isTrue);
        final count = bema.received.length;
        tick(clock, [
          phones[0],
          back,
          phones[2],
          phones[3],
        ], const Duration(seconds: 2));
        expect(bema.received.length, count, reason: 'nothing to the old link');
      });

      test('an action sent again after reconnecting is applied once', () {
        final (room, phones) = midTrick();
        final game = room.game!;
        final mover = phones.firstWhere(
          (p) => p.view!.seat == game.currentSeat,
        );
        final card = mover.view!.legalCards.first;
        mover.say(PlayMessage(++mover.seq, card));
        final before = game.log.length;
        room.disconnect(mover);
        final back = Phone(room, mover.nick)
          ..hello(token: mover.token)
          ..seq = mover.seq;
        back.say(PlayMessage(back.seq, card));
        expect(game.log.length, before);
        expect(back.errors, isEmpty);
      });

      test('a token from a player who left does not get back in', () {
        final (room, phones) = midTrick();
        final bema = phones[1];
        bema.say(const Leave());
        final back = Phone(room, 'Bema')..hello(token: bema.token);
        expect(back.errors.single.code, 'started');
        expect(back.closed, isTrue);
      });
    });
  });

  group('R-MP-DICE-06…08 — choosing a partner', () {
    test('EX-MP-DICE-04 — the creator chooses a partner: no dice', () {
      final (room, phones) = lobby(clock, ['Aina', 'Bema', 'Cela']);
      phones.first.say(const Teams('Cela'));
      expect(phones[1].roomInfo!.partner, 'Cela');
      phones.first.say(const Start());
      final dice = phones[1].received.whereType<DiceMessage>().single;
      expect(dice.rounds, isEmpty);
      expect(dice.seating, {
        'Aina': Seat.south,
        'Cela': Seat.north,
        'Bema': Seat.east,
        'bot 1': Seat.west,
      });
      expect(phones[2].view!.seat, Seat.north);
    });

    test('only the creator chooses, and only a player in the room', () {
      final (_, phones) = lobby(clock, ['Aina', 'Bema']);
      phones[1].say(const Teams('Aina'));
      expect(phones[1].errors.last.code, 'notCreator');
      phones.first.say(const Teams('Zoe'));
      expect(phones.first.errors.last.code, 'bad');
      phones.first.say(const Teams('Aina'));
      expect(phones.first.errors.last.code, 'bad', reason: 'not oneself');
      expect(phones.first.roomInfo!.partner, isNull);
    });

    test('back to dice when asked, or when the partner leaves', () {
      final (_, phones) = lobby(clock, ['Aina', 'Bema', 'Cela']);
      phones.first.say(const Teams('Bema'));
      phones.first.say(const Teams(null));
      expect(phones.first.roomInfo!.partner, isNull);
      phones.first.say(const Teams('Bema'));
      phones[1].say(const Leave());
      expect(phones.first.roomInfo!.partner, isNull);
      phones.first.say(const Start());
      final dice = phones.first.received.whereType<DiceMessage>().single;
      expect(dice.rounds, isNotEmpty);
    });

    test('the teams cannot change once the game has started', () {
      final (_, phones) = lobby(clock, ['Aina', 'Bema']);
      phones.first.say(const Start());
      phones.first.say(const Teams('Bema'));
      expect(phones.first.errors.last.code, 'started');
    });

    test('a new match with a chosen partner keeps the same teams', () {
      final (room, phones) = lobby(clock, ['Aina', 'Bema']);
      phones.first.say(const Teams('Bema'));
      phones.first.say(const Start());
      final game = room.game!;
      // Finish the match quickly: bots and timers play everything.
      for (var i = 0; i < 2000 && game.phase != GamePhase.matchOver; i++) {
        tick(clock, phones, const Duration(seconds: 30));
      }
      expect(game.phase, GamePhase.matchOver);
      phones.first.say(const NewMatch(reroll: true));
      final dice = phones.first.received.whereType<DiceMessage>().last;
      expect(dice.rounds, isEmpty);
      expect(dice.seating['Bema'], Seat.north);
    });
  });
}
