import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

/// Décompte d'une donne où NS est annonceur, sauf indication contraire.
DealScore score(GameMode mode, int ns, int eo,
        {Multiplier multiplier = Multiplier.normal,
        Team announcer = Team.ns,
        Team? sweep}) =>
    scoreDeal(
      mode: mode,
      multiplier: multiplier,
      announcer: announcer,
      nsCardPoints: ns,
      eoCardPoints: eo,
      sweepingTeam: sweep,
    );

void expectPoints(DealScore result, int ns, int eo) {
  expect([result.points(Team.ns), result.points(Team.eo)], [ns, eo]);
  expect(result.instantWin, isFalse);
}

void main() {
  group('R-SCORE-02 — points de base', () {
    test('Trèfle 32, autres Couleurs 16, Sans Atout 52, Tout Atout 26', () {
      expect(baseMatchPoints(GameMode.clubs), 32);
      expect(baseMatchPoints(GameMode.diamonds), 16);
      expect(baseMatchPoints(GameMode.hearts), 16);
      expect(baseMatchPoints(GameMode.spades), 16);
      expect(baseMatchPoints(GameMode.noTrumps), 52);
      expect(baseMatchPoints(GameMode.allTrumps), 26);
    });
  });

  group('R-SCORE-05 — Couleur', () {
    test('EX-SCORE-01',
        () => expectPoints(score(GameMode.hearts, 90, 72), 16, 0));
    test('EX-SCORE-02',
        () => expectPoints(score(GameMode.hearts, 80, 82), 0, 16));
    test(
        '82 suffit', () => expectPoints(score(GameMode.hearts, 82, 80), 16, 0));
    test('EX-SCORE-03 — 81-81',
        () => expectPoints(score(GameMode.hearts, 81, 81), 0, 0));
    test(
        'EX-SCORE-04 — contré',
        () => expectPoints(
            score(GameMode.hearts, 100, 62, multiplier: Multiplier.doubled),
            32,
            0));
    test(
        'EX-SCORE-05 — surcontré',
        () => expectPoints(
            score(GameMode.spades, 70, 92, multiplier: Multiplier.redoubled),
            0,
            64));
    test('EX-SCORE-06 — Trèfle',
        () => expectPoints(score(GameMode.clubs, 100, 62), 32, 0));
    test(
        'EX-SCORE-07 — Trèfle contré',
        () => expectPoints(
            score(GameMode.clubs, 70, 92, multiplier: Multiplier.doubled),
            0,
            64));
    test(
        'annonceur EO',
        () => expectPoints(
            score(GameMode.hearts, 72, 90, announcer: Team.eo), 0, 16));
  });

  group('R-SCORE-06 — Sans Atout', () {
    test(
        'EX-SCORE-08',
        () => expectPoints(
            score(GameMode.noTrumps, 50, 80, announcer: Team.eo), 0, 52));
    test('EX-SCORE-09 — 65-65',
        () => expectPoints(score(GameMode.noTrumps, 65, 65), 0, 0));
    test('66 gagne',
        () => expectPoints(score(GameMode.noTrumps, 66, 64), 52, 0));
    test(
        'EX-SCORE-10 — contré',
        () => expectPoints(
            score(GameMode.noTrumps, 64, 66, multiplier: Multiplier.doubled),
            0,
            104));
  });

  group('R-SCORE-08 / R-SCORE-09 — Tout Atout ×1', () {
    const table = [
      // NS (annonceur), EO, points NS, points EO
      (199, 59, 20, 6),
      (150, 108, 15, 11),
      (145, 113, 15, 11),
      (134, 124, 13, 12),
      (132, 126, 0, 0),
      (131, 127, 0, 0),
      (129, 129, 0, 0),
      (205, 53, 26, 0),
      (120, 138, 0, 26),
    ];
    for (final (ns, eo, nsPts, eoPts) in table) {
      test('$ns / $eo → $nsPts-$eoPts',
          () => expectPoints(score(GameMode.allTrumps, ns, eo), nsPts, eoPts));
    }
  });

  group('R-SCORE-07 — Tout Atout contré', () {
    test(
        'EX-SCORE-11',
        () => expectPoints(
            score(GameMode.allTrumps, 150, 108, multiplier: Multiplier.doubled),
            52,
            0));
    test(
        'EX-SCORE-12',
        () => expectPoints(
            score(GameMode.allTrumps, 120, 138,
                multiplier: Multiplier.redoubled),
            0,
            104));
    test(
        '129-129 contré → 0-0',
        () => expectPoints(
            score(GameMode.allTrumps, 129, 129, multiplier: Multiplier.doubled),
            0,
            0));
  });

  group('R-CAPOT — capot', () {
    test('EX-CAPOT-01 — Tout Atout, l\'annonceur', () {
      expectPoints(score(GameMode.allTrumps, 258, 0, sweep: Team.ns), 35, 0);
    });

    test('EX-CAPOT-02 — Tout Atout, la défense', () {
      expectPoints(score(GameMode.allTrumps, 0, 258, sweep: Team.eo), 0, 45);
    });

    test('Sans Atout', () {
      expectPoints(score(GameMode.noTrumps, 0, 130, sweep: Team.eo), 0, 90);
    });

    test('EX-CAPOT-03 — Sans Atout contré', () {
      expectPoints(
          score(GameMode.noTrumps, 130, 0,
              multiplier: Multiplier.doubled, sweep: Team.ns),
          180,
          0);
    });

    test('EX-CAPOT-04 — Couleur : victoire immédiate, même pour la défense',
        () {
      final result = score(GameMode.hearts, 0, 162, sweep: Team.eo);
      expect(result.instantWin, isTrue);
      expect(result.sweepingTeam, Team.eo);
    });
  });

  group('R-GAME — fin de partie', () {
    Match after(List<(int, int)> deals) {
      var match = Match.start();
      for (final (ns, eo) in deals) {
        match = match.add(DealScore.points(ns: ns, eo: eo));
      }
      return match;
    }

    test('R-GAME-01 — objectif 150', () {
      expect(Match.start().target, 150);
      expect(Match.start().isComplete, isFalse);
    });

    test('EX-GAME-01 — une seule équipe atteint 150', () {
      final match = after([(140, 100), (16, 0)]);
      expect(match.isComplete, isTrue);
      expect(match.winner, Team.ns);
      expect(match.score(Team.ns), 156);
    });

    test('150 pile suffit', () {
      expect(after([(150, 20)]).winner, Team.ns);
    });

    test('EX-GAME-02 — les deux équipes passent 150 : objectif 250', () {
      final match = after([(140, 145), (15, 11)]);
      expect(match.isComplete, isFalse);
      expect(match.target, 250);
    });

    test('EX-GAME-03 — 150-150 : objectif 250', () {
      final match = after([(150, 150)]);
      expect(match.isComplete, isFalse);
      expect(match.target, 250);
      expect(after([(150, 150), (100, 0)]).winner, Team.ns);
    });

    test('R-GAME-04 — capot Couleur : victoire immédiate', () {
      final match = Match.start()
          .add(DealScore.points(ns: 100, eo: 0))
          .add(score(GameMode.spades, 0, 162, sweep: Team.eo));
      expect(match.isComplete, isTrue);
      expect(match.winner, Team.eo);
    });

    test('plus de donne après la fin', () {
      expect(() => after([(150, 0)]).add(DealScore.points(ns: 16, eo: 0)),
          throwsStateError);
    });
  });
}
