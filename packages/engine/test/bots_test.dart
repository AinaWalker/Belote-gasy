import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const s = Seat.south, w = Seat.east, n = Seat.north, e = Seat.west;

/// A deal being played, with chosen hands.
/// West deals: South leads the first trick.
PlayPhase phaseWith(GameMode mode, Map<Seat, String> hands) => PlayPhase.start(
      dealer: e,
      mode: mode,
      hands: {for (final e in hands.entries) e.key: cards(e.value)},
    );

PlayPhase playAll(PlayPhase phase, String played) {
  for (final card in cards(played)) {
    phase = phase.play(phase.currentSeat, card);
  }
  return phase;
}

/// Full 8-card hands for the play tests.
const hands = {
  s: '♠A ♠7 ♥A ♥7 ♦A ♦7 ♣A ♣7',
  w: '♠10 ♠8 ♥10 ♥8 ♦10 ♦8 ♣10 ♣8',
  n: '♠K ♠9 ♥K ♥9 ♦K ♦9 ♣K ♣9',
  e: '♠Q ♠J ♥Q ♥J ♦Q ♦J ♣Q ♣J',
};

void main() {
  group('every level only plays legal moves', () {
    for (final level in BotLevel.values) {
      test('$level: 30 full matches without an illegal move', () {
        final random = Random(level.index);
        for (var i = 0; i < 30; i++) {
          final result = playMatch(
            random: random,
            levels: {for (final seat in Seat.values) seat: level},
          );
          expect(result.winner, isNotNull);
        }
      });
    }
  });

  group('card play (Medium and Hard)', () {
    for (final level in [BotLevel.medium, BotLevel.hard]) {
      final bot = Bot.forLevel(level, Random(1));

      test('$level: partner winning and playing last, give them points', () {
        // No Trumps. South ♠7, East ♠10 (winning), North ♠9. West, East's
        // partner and last to play, follows with ♠Q (3 pts) rather than ♠J (2).
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♠7 ♠10 ♠9');
        expect(phase.currentSeat, e);
        expect(bot.chooseCard(phase), c('♠Q'));
      });

      test('$level: last to play, wins the trick as cheaply as possible', () {
        // No Trumps. South ♣7, East ♣8, North ♣9 (winning). West, last, can
        // win with ♣Q or ♣J: takes with ♣J, the cheaper one.
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♣7 ♣8 ♣9');
        expect(bot.chooseCard(phase), c('♣J'));
      });

      test('$level: with no hope of winning, keeps its points', () {
        // No Trumps. South ♦A (unbeatable), East must follow with ♦10 or ♦8:
        // cannot win -> ♦8 (0 pts) rather than ♦10.
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♦A');
        expect(phase.currentSeat, w);
        expect(bot.chooseCard(phase), c('♦8'));
      });

      test('$level: when leading, plays a master Ace', () {
        // No Trumps, South leads holding 4 Aces: leads an Ace.
        final phase = phaseWith(GameMode.noTrumps, hands);
        expect(bot.chooseCard(phase).rank, Rank.ace);
      });
    }
  });

  group('bidding (Medium and Hard)', () {
    for (final level in [BotLevel.medium, BotLevel.hard]) {
      final bot = Bot.forLevel(level, Random(1));

      test('$level: the first to speak always announces', () {
        final negotiation = Negotiation.start(dealer: e);
        final action = bot.chooseBid(negotiation, cards('♣7 ♦8 ♥7 ♠8 ♣8'));
        expect(action, isA<Announce>());
      });

      test('$level: with J, 9, A of Hearts, announces Hearts or higher', () {
        final negotiation =
            Negotiation.start(dealer: e).apply(Announce(s, GameMode.clubs));
        final action = bot.chooseBid(negotiation, cards('♥J ♥9 ♥A ♠7 ♦8'));
        expect(action, isA<Announce>());
        expect(
            (action as Announce).mode.isHigherThan(GameMode.diamonds), isTrue);
      });

      test('$level: with a weak hand, says Bonne', () {
        final negotiation =
            Negotiation.start(dealer: e).apply(Announce(s, GameMode.spades));
        final action = bot.chooseBid(negotiation, cards('♣7 ♦8 ♥7 ♠8 ♣8'));
        expect(action, isA<Accept>());
      });
    }
  });

  group('difficulty tiers', () {
    double winRate(BotLevel strong, BotLevel weak, int matches, int seed) {
      final random = Random(seed);
      var wins = 0;
      for (var i = 0; i < matches; i++) {
        final result = playMatch(random: random, levels: {
          s: strong,
          n: strong,
          w: weak,
          e: weak,
        });
        if (result.winner == Team.ns) wins++;
      }
      return wins / matches;
    }

    test('Medium clearly beats Easy', () {
      expect(
          winRate(BotLevel.medium, BotLevel.easy, 150, 7), greaterThan(0.65));
    });

    test('Hard clearly beats Easy', () {
      expect(winRate(BotLevel.hard, BotLevel.easy, 150, 8), greaterThan(0.7));
    });

    test('Hard at least matches Medium', () {
      expect(winRate(BotLevel.hard, BotLevel.medium, 200, 9), greaterThan(0.5));
    });
  });
}
