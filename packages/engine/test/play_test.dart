import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const s = Seat.south, w = Seat.west, n = Seat.north, e = Seat.east;

/// Un pli en cours entamé par Sud, avec les cartes déjà posées.
Trick trick(String played) {
  var t = Trick.start(s);
  for (final card in cards(played)) {
    t = t.add(card);
  }
  return t;
}

/// Les cartes que le joueur suivant du pli a le droit de jouer.
Set<Card> allowed(GameMode mode, String played, String hand) {
  final t = trick(played);
  return validPlays(cards(hand), t, mode).toSet();
}

void main() {
  group('R-PLAY-02 — entame libre', () {
    test('le premier joueur du pli peut jouer n\'importe quelle carte', () {
      expect(
          allowed(GameMode.hearts, '', '♠A ♥7 ♦R'), cards('♠A ♥7 ♦R').toSet());
    });
  });

  group('R-PLAY-04 — fournir', () {
    test('on doit jouer l\'enseigne demandée si on en a', () {
      expect(allowed(GameMode.hearts, '♠10', '♠7 ♥V ♦A'), {c('♠7')});
    });
  });

  group('R-PLAY-05 — monter', () {
    test('EX-PLAY-07 — Couleur, atout demandé : il faut monter', () {
      expect(allowed(GameMode.hearts, '♥10', '♥A ♥7'), {c('♥A')});
    });

    test('EX-PLAY-08 — Couleur, non-atout demandé : pas d\'obligation', () {
      expect(allowed(GameMode.hearts, '♠10', '♠A ♠7'), cards('♠A ♠7').toSet());
    });

    test('EX-PLAY-09 — Tout Atout : il faut monter', () {
      expect(allowed(GameMode.allTrumps, '♣A', '♣V ♣7 ♦A'), {c('♣V')});
    });

    test('EX-PLAY-10 — Tout Atout : si on ne peut pas monter, on fournit', () {
      expect(
          allowed(GameMode.allTrumps, '♣V', '♣9 ♣7'), cards('♣9 ♣7').toSet());
    });

    test('Tout Atout : on monte aussi sur son partenaire', () {
      // Sud entame ♣7, Ouest ♣8, Nord (partenaire de Sud) doit battre ♣8.
      expect(allowed(GameMode.allTrumps, '♣7 ♣8', '♣9 ♣D'), {c('♣9'), c('♣D')});
      expect(allowed(GameMode.allTrumps, '♣7 ♣A', '♣9 ♣D'), {c('♣9')});
    });

    test('EX-PLAY-11 — Sans Atout : pas d\'obligation de monter', () {
      expect(
          allowed(GameMode.noTrumps, '♠10', '♠7 ♠A'), cards('♠7 ♠A').toSet());
    });
  });

  group('R-PLAY-06 / R-PLAY-07 — couper', () {
    test('EX-PLAY-01 — sans la couleur demandée, il faut couper', () {
      expect(allowed(GameMode.hearts, '♠A', '♥7 ♦R'), {c('♥7')});
    });

    test('EX-PLAY-02 — partenaire maître en non-atout : on peut défausser', () {
      expect(
          allowed(GameMode.hearts, '♠A ♠7', '♥V ♦7'), cards('♥V ♦7').toSet());
    });

    test('adversaire maître en non-atout : il faut couper', () {
      // Sud ♠7, Ouest ♠A (maître), Nord n'a pas de ♠.
      expect(allowed(GameMode.hearts, '♠7 ♠A', '♥V ♦7'), {c('♥V')});
    });
  });

  group('R-PLAY-08 / R-PLAY-09 — surcouper, sous-couper', () {
    test('EX-PLAY-03 — il faut surcouper', () {
      expect(allowed(GameMode.hearts, '♠7 ♥9', '♥V ♥8'), {c('♥V')});
    });

    test('EX-PLAY-04 — surcouper le plus fort atout du pli', () {
      expect(allowed(GameMode.hearts, '♠7 ♠A ♥10', '♥9 ♣A'), {c('♥9')});
    });

    test('EX-PLAY-05 — sans pouvoir surcouper, il faut sous-couper', () {
      expect(allowed(GameMode.hearts, '♠7 ♥V', '♥8 ♦A'), {c('♥8')});
    });

    test('EX-PLAY-06 — on surcoupe même son partenaire', () {
      expect(allowed(GameMode.hearts, '♠A ♥8 ♦7', '♥V ♣7'), {c('♥V')});
    });
  });

  group('R-PLAY-10 — défausser', () {
    test('sans la couleur demandée ni atout : n\'importe quelle carte', () {
      expect(allowed(GameMode.hearts, '♠A', '♦7 ♣R'), cards('♦7 ♣R').toSet());
    });

    test(
        'Sans Atout / Tout Atout : sans la couleur demandée, n\'importe quelle carte',
        () {
      expect(allowed(GameMode.noTrumps, '♠A', '♦7 ♣R'), cards('♦7 ♣R').toSet());
      expect(
          allowed(GameMode.allTrumps, '♠A', '♦7 ♣R'), cards('♦7 ♣R').toSet());
    });
  });

  group('R-PLAY-11 — gain du pli', () {
    test('EX-PLAY-12 — le seul atout gagne', () {
      expect(trick('♦10 ♦A ♠7 ♦R').winner(GameMode.spades), n);
    });

    test('EX-PLAY-13 — Sans Atout : la plus forte de l\'enseigne demandée', () {
      expect(trick('♦9 ♠A ♦V ♦7').winner(GameMode.noTrumps), n);
    });

    test('EX-PLAY-14 — Tout Atout : une autre enseigne ne gagne jamais', () {
      expect(trick('♥A ♥9 ♣V ♥R').winner(GameMode.allTrumps), w);
    });

    test('le plus fort de deux atouts gagne', () {
      expect(trick('♠7 ♥9 ♥V ♠A').winner(GameMode.hearts), n);
    });

    test('un pli incomplet n\'a pas de gagnant', () {
      expect(() => trick('♠7 ♥9').winner(GameMode.hearts), throwsStateError);
    });
  });

  group('R-PLAY-01 / R-PLAY-03 — déroulement de la donne', () {
    // Donneur Est. Mains choisies pour que chaque joueur ait une seule couleur.
    PlayPhase start(GameMode mode) => PlayPhase.start(
          dealer: e,
          mode: mode,
          hands: {
            s: cards('♠A ♠10 ♠R ♠D ♠V ♠9 ♠8 ♠7'),
            w: cards('♥A ♥10 ♥R ♥D ♥V ♥9 ♥8 ♥7'),
            n: cards('♦A ♦10 ♦R ♦D ♦V ♦9 ♦8 ♦7'),
            e: cards('♣A ♣10 ♣R ♣D ♣V ♣9 ♣8 ♣7'),
          },
        );

    test('R-PLAY-02 — le joueur à gauche du donneur entame', () {
      expect(start(GameMode.noTrumps).currentSeat, s);
    });

    test('chacun joue à son tour, en sens horaire', () {
      final phase = start(GameMode.noTrumps).play(s, c('♠A'));
      expect(phase.currentSeat, w);
      expect(
          () => phase.play(n, c('♦A')), throwsA(isA<IllegalPlayException>()));
    });

    test('une carte interdite ou absente de la main est refusée', () {
      final phase = start(GameMode.hearts);
      expect(
          () => phase.play(s, c('♥A')), throwsA(isA<IllegalPlayException>()));
    });

    test('R-PLAY-03 — le gagnant du pli entame le suivant', () {
      // Cœur atout : Ouest coupe le ♠A de Sud et gagne le pli.
      var phase = start(GameMode.hearts)
          .play(s, c('♠A'))
          .play(w, c('♥7'))
          .play(n, c('♦7'))
          .play(e, c('♣7'));
      expect(phase.completedTricks.single.winner, w);
      expect(phase.currentSeat, w);
      phase = phase.play(w, c('♥8'));
      expect(phase.currentSeat, n);
    });

    test('R-PLAY-01 / R-SCORE-01 — 8 plis, points de carte et dix de der', () {
      // Cœur atout : Ouest gagne tous les plis.
      var phase = start(GameMode.hearts);
      var leader = s;
      for (var i = 0; i < 8; i++) {
        var seat = leader;
        for (var j = 0; j < 4; j++) {
          phase = phase.play(seat, phase.validPlays().first);
          seat = seat.next;
        }
        leader = phase.completedTricks.last.winner;
      }
      expect(phase.isComplete, isTrue);
      expect(phase.completedTricks, hasLength(8));
      expect(phase.cardPoints(Team.eo) + phase.cardPoints(Team.ns), 162);
      expect(phase.cardPoints(Team.eo), 162);
      expect(phase.sweepingTeam, Team.eo);
      expect(phase.validPlays(), isEmpty);
    });
  });
}
