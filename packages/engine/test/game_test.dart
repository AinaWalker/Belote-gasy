import 'dart:convert';
import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

/// Plays [game] with the bots until [until] holds, recording commands.
void playBots(Game game, bool Function(Game) until, {int seed = 1}) {
  final bot = Bot.forLevel(BotLevel.medium, Random(seed));
  var guard = 0;
  while (!until(game) && guard++ < 10000) {
    switch (game.phase) {
      case GamePhase.bidding:
        game.apply(
          BidCommand(
            bot.chooseBid(game.negotiation!, game.hand(game.currentSeat!)),
          ),
        );
      case GamePhase.playing:
        game.apply(PlayCommand(game.currentSeat!, bot.chooseCard(game.play!)));
      case GamePhase.dealOver:
        game.apply(const NextDealCommand());
      case GamePhase.matchOver:
        return;
    }
  }
}

void main() {
  group('Game — a whole match driven by commands', () {
    test('the same seed gives the same first deal', () {
      final a = Game(seed: 42), b = Game(seed: 42), c = Game(seed: 43);
      expect(a.dealer, b.dealer);
      for (final seat in Seat.values) {
        expect(a.hand(seat), b.hand(seat));
      }
      expect(
        Seat.values.map(a.hand).toList(),
        isNot(Seat.values.map(c.hand).toList()),
      );
    });

    test('starts with bidding, 5 cards each', () {
      final game = Game(seed: 1);
      expect(game.phase, GamePhase.bidding);
      for (final seat in Seat.values) {
        expect(game.hand(seat), hasLength(5));
        expect(game.handSize(seat), 5);
      }
      expect(game.currentSeat, game.dealer.next);
      expect(game.legalBids(), isNotEmpty);
      expect(game.legalCards(), isEmpty);
    });

    test('a command from the wrong seat or an illegal one is rejected', () {
      final game = Game(seed: 1);
      final wrong = game.currentSeat!.next;
      expect(
        () => game.apply(BidCommand(Accept(wrong))),
        throwsA(isA<IllegalCommandException>()),
      );
      expect(
        () => game.apply(BidCommand(Accept(game.currentSeat!))),
        throwsA(isA<IllegalCommandException>()),
        reason: 'the first player must announce (R-BID-02)',
      );
      expect(
        () => game.apply(const NextDealCommand()),
        throwsA(isA<IllegalCommandException>()),
      );
      expect(game.log, isEmpty, reason: 'rejected commands are not logged');
    });

    test('after bidding, 8 cards each and the contract is known', () {
      final game = Game(seed: 3);
      playBots(game, (g) => g.phase != GamePhase.bidding);
      expect(game.phase, GamePhase.playing);
      expect(game.contract, isNotNull);
      for (final seat in Seat.values) {
        expect(game.handSize(seat), 8);
      }
    });

    test('a full match ends with a winner', () {
      final game = Game(seed: 5);
      playBots(game, (g) => g.phase == GamePhase.matchOver);
      expect(game.phase, GamePhase.matchOver);
      expect(game.match.winner, isNotNull);
      expect(game.lastDeal, isNotNull);
    });
  });

  group('event log and replay', () {
    test('replaying the log gives exactly the same state', () {
      for (final seed in [1, 7, 21]) {
        final game = Game(seed: seed);
        playBots(game, (g) => g.log.length > 60, seed: seed);
        final copy = Game.replay(seed: game.seed, log: game.log);
        for (final seat in Seat.values) {
          expect(
            jsonEncode(copy.viewFor(seat).toJson()),
            jsonEncode(game.viewFor(seat).toJson()),
          );
        }
      }
    });

    test('a game round-trips through JSON (seed + commands)', () {
      final game = Game(seed: 11);
      playBots(game, (g) => g.phase == GamePhase.matchOver, seed: 11);
      final json =
          jsonDecode(jsonEncode(game.toJson())) as Map<String, Object?>;
      final copy = Game.fromJson(json);
      expect(copy.seed, game.seed);
      expect(copy.log.length, game.log.length);
      expect(copy.match.score(Team.ns), game.match.score(Team.ns));
      expect(copy.match.score(Team.ew), game.match.score(Team.ew));
      expect(copy.phase, game.phase);
    });
  });

  group('R-MP-VIEW — what each phone sees', () {
    test('R-MP-VIEW-01 — own hand only; others as sizes', () {
      final game = Game(seed: 9);
      playBots(game, (g) => g.phase == GamePhase.playing);
      for (final seat in Seat.values) {
        final view = game.viewFor(seat);
        expect(view.hand, game.hand(seat));
        final text = jsonEncode(view.toJson());
        for (final other in Seat.values.where((s) => s != seat)) {
          for (final card in game.hand(other)) {
            expect(
              text.contains('"${cardCode(card)}"'),
              isFalse,
              reason: '${seatCode(seat)} must not see ${cardCode(card)}',
            );
          }
        }
        expect(view.handSizes[other(seat)], game.handSize(other(seat)));
      }
    });

    test('R-MP-VIEW-04 — legal moves only for the player whose turn it is', () {
      final game = Game(seed: 9);
      final turn = game.currentSeat!;
      expect(game.viewFor(turn).legalBids, game.legalBids());
      expect(game.viewFor(turn.next).legalBids, isEmpty);
    });

    test('a view round-trips through JSON', () {
      final game = Game(seed: 13);
      playBots(game, (g) => g.log.length > 20);
      final view = game.viewFor(Seat.north);
      final copy = PlayerView.fromJson(
        jsonDecode(jsonEncode(view.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(copy.toJson()), jsonEncode(view.toJson()));
    });
  });
}

Seat other(Seat seat) => seat.next;
