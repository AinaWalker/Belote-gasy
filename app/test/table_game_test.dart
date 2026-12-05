import 'dart:math';

import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

/// Plays the first allowed action for the human, and lets the bots play,
/// until the current deal is over.
void playDeal(TableGame game) {
  var steps = 0;
  while (game.phase == TablePhase.bidding || game.phase == TablePhase.playing) {
    expect(steps++, lessThan(1000));
    if (game.isHumanTurn) {
      if (game.phase == TablePhase.bidding) {
        game.bid(game.humanBids().first);
      } else {
        game.playCard(game.humanPlays().first);
      }
    } else {
      expect(game.advanceBot(), isTrue);
    }
  }
}

void main() {
  group('start of match', () {
    test('the match starts with bidding, 5 cards in hand', () {
      final game = TableGame(random: Random(1));
      expect(game.phase, TablePhase.bidding);
      expect(game.humanHand, hasLength(5));
      expect(game.match.score(Team.ns), 0);
    });

    test('the human is South', () {
      expect(TableGame(random: Random(1)).human, Seat.south);
    });

    test('the player to the right of the dealer speaks first', () {
      final game = TableGame(random: Random(3));
      expect(game.currentSeat, game.dealer.next);
    });
  });

  group('turns', () {
    test('the bots play as long as it is not the human\'s turn', () {
      final game = TableGame(random: Random(5));
      while (!game.isHumanTurn && game.phase == TablePhase.bidding) {
        expect(game.advanceBot(), isTrue);
      }
      expect(
        game.advanceBot(),
        isFalse,
        reason: 'a bot never plays for the human',
      );
    });

    test('the human cannot play out of turn', () {
      final game = TableGame(random: Random(5));
      if (game.isHumanTurn) game.bid(game.humanBids().first);
      expect(() => game.bid(Accept(game.human)), throwsA(anything));
    });

    test('each player\'s last bid is remembered', () {
      final game = TableGame(random: Random(9));
      final speaker = game.currentSeat!;
      if (game.isHumanTurn) {
        game.bid(game.humanBids().first);
      } else {
        game.advanceBot();
      }
      expect(game.lastBids[speaker], isNotNull);
    });
  });

  group('playing a deal', () {
    test('after bidding, everyone has 8 cards and the contract is known', () {
      final game = TableGame(random: Random(7));
      while (game.phase == TablePhase.bidding) {
        if (game.isHumanTurn) {
          game.bid(game.humanBids().first);
        } else {
          game.advanceBot();
        }
      }
      expect(game.phase, TablePhase.playing);
      expect(game.contract, isNotNull);
      expect(game.humanHand, hasLength(8));
    });

    test('a full deal ends with a score summary', () {
      final game = TableGame(random: Random(11));
      playDeal(game);
      expect(game.phase, anyOf(TablePhase.dealOver, TablePhase.matchOver));
      final last = game.lastDeal!;
      expect(
        last.nsCardPoints + last.ewCardPoints,
        totalCardPoints(last.contract.mode),
      );
    });

    test('the next deal has a new dealer', () {
      final game = TableGame(random: Random(11));
      final firstDealer = game.dealer;
      playDeal(game);
      if (game.phase == TablePhase.dealOver) {
        game.nextDeal();
        expect(game.dealer, firstDealer.next);
        expect(game.phase, TablePhase.bidding);
      }
    });
  });

  group('trick on display', () {
    test('the last trick stays on display until the next one starts', () {
      final game = TableGame(random: Random(13));
      while (game.phase == TablePhase.bidding) {
        game.isHumanTurn ? game.bid(game.humanBids().first) : game.advanceBot();
      }
      for (var i = 0; i < 4; i++) {
        game.isHumanTurn
            ? game.playCard(game.humanPlays().first)
            : game.advanceBot();
      }
      expect(game.play!.currentTrick.plays, isEmpty);
      expect(game.trickOnTable, hasLength(4));
      expect(
        game.trickOnTable.map((p) => p.card),
        game.play!.completedTricks.single.cards,
      );
    });
  });

  group('end of match', () {
    test('a match plays out to a win, then a new one can start', () {
      final game = TableGame(random: Random(21));
      var deals = 0;
      while (game.phase != TablePhase.matchOver) {
        expect(deals++, lessThan(500));
        playDeal(game);
        if (game.phase == TablePhase.dealOver) game.nextDeal();
      }
      expect(game.match.winner, isNotNull);

      game.newMatch();
      expect(game.phase, TablePhase.bidding);
      expect(game.match.score(Team.ns), 0);
      expect(game.match.score(Team.ew), 0);
    });
  });
}
