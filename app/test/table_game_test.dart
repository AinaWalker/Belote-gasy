import 'dart:math';

import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

/// Joue pour l'humain la première action permise, et laisse les robots jouer,
/// jusqu'à ce que la donne en cours soit terminée.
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
  group('début de partie', () {
    test('la partie commence par les enchères, 5 cartes en main', () {
      final game = TableGame(random: Random(1));
      expect(game.phase, TablePhase.bidding);
      expect(game.humanHand, hasLength(5));
      expect(game.match.score(Team.ns), 0);
    });

    test("l'humain est Sud", () {
      expect(TableGame(random: Random(1)).human, Seat.south);
    });

    test('le joueur à gauche du donneur parle en premier', () {
      final game = TableGame(random: Random(3));
      expect(game.currentSeat, game.dealer.next);
    });
  });

  group('tours de jeu', () {
    test("les robots jouent tant que ce n'est pas à l'humain", () {
      final game = TableGame(random: Random(5));
      while (!game.isHumanTurn && game.phase == TablePhase.bidding) {
        expect(game.advanceBot(), isTrue);
      }
      expect(game.advanceBot(), isFalse,
          reason: "un robot ne joue jamais à la place de l'humain");
    });

    test("l'humain ne peut pas jouer hors de son tour", () {
      final game = TableGame(random: Random(5));
      if (game.isHumanTurn) game.bid(game.humanBids().first);
      expect(() => game.bid(Accept(game.human)), throwsA(anything));
    });

    test("on retient la dernière parole de chaque joueur", () {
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

  group('déroulement de la donne', () {
    test('après les enchères, chacun a 8 cartes et le contrat est connu', () {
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

    test('une donne complète se termine par un décompte', () {
      final game = TableGame(random: Random(11));
      playDeal(game);
      expect(game.phase, anyOf(TablePhase.dealOver, TablePhase.matchOver));
      final last = game.lastDeal!;
      expect(last.nsCardPoints + last.eoCardPoints,
          totalCardPoints(last.contract.mode));
    });

    test('la donne suivante change de donneur', () {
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

  group('pli affiché', () {
    test('le dernier pli reste affiché tant que le suivant n\'a pas commencé',
        () {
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
      expect(game.trickOnTable.map((p) => p.card),
          game.play!.completedTricks.single.cards);
    });
  });

  group('fin de partie', () {
    test('une partie se joue jusqu\'à la victoire, puis on peut rejouer', () {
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
      expect(game.match.score(Team.eo), 0);
    });
  });
}
