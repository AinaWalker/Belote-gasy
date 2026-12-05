import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

/// Scores a deal where NS is the announcer, unless stated otherwise.
DealScore score(
  GameMode mode,
  int ns,
  int ew, {
  Multiplier multiplier = Multiplier.normal,
  Team announcer = Team.ns,
  Team? sweep,
}) => scoreDeal(
  mode: mode,
  multiplier: multiplier,
  announcer: announcer,
  nsCardPoints: ns,
  ewCardPoints: ew,
  sweepingTeam: sweep,
);

void expectPoints(DealScore result, int ns, int ew) {
  expect([result.points(Team.ns), result.points(Team.ew)], [ns, ew]);
  expect(result.instantWin, isFalse);
}

void main() {
  group('R-SCORE-02 — base points', () {
    test('Clubs 32, other Colours 16, No Trumps 52, All Trumps 26', () {
      expect(baseMatchPoints(GameMode.clubs), 32);
      expect(baseMatchPoints(GameMode.diamonds), 16);
      expect(baseMatchPoints(GameMode.hearts), 16);
      expect(baseMatchPoints(GameMode.spades), 16);
      expect(baseMatchPoints(GameMode.noTrumps), 52);
      expect(baseMatchPoints(GameMode.allTrumps), 26);
    });
  });

  group('R-SCORE-05 — Colour', () {
    test(
      'EX-SCORE-01',
      () => expectPoints(score(GameMode.hearts, 90, 72), 16, 0),
    );
    test(
      'EX-SCORE-02',
      () => expectPoints(score(GameMode.hearts, 80, 82), 0, 16),
    );
    test(
      '82 is enough',
      () => expectPoints(score(GameMode.hearts, 82, 80), 16, 0),
    );
    test(
      'EX-SCORE-03 — 81-81',
      () => expectPoints(score(GameMode.hearts, 81, 81), 0, 0),
    );
    test(
      'EX-SCORE-04 — doubled',
      () => expectPoints(
        score(GameMode.hearts, 100, 62, multiplier: Multiplier.doubled),
        32,
        0,
      ),
    );
    test(
      'EX-SCORE-05 — redoubled',
      () => expectPoints(
        score(GameMode.spades, 70, 92, multiplier: Multiplier.redoubled),
        0,
        64,
      ),
    );
    test(
      'EX-SCORE-06 — Clubs',
      () => expectPoints(score(GameMode.clubs, 100, 62), 32, 0),
    );
    test(
      'EX-SCORE-07 — Clubs doubled',
      () => expectPoints(
        score(GameMode.clubs, 70, 92, multiplier: Multiplier.doubled),
        0,
        64,
      ),
    );
    test(
      'announcer EW',
      () => expectPoints(
        score(GameMode.hearts, 72, 90, announcer: Team.ew),
        0,
        16,
      ),
    );
  });

  group('R-SCORE-06 — No Trumps', () {
    test(
      'EX-SCORE-08',
      () => expectPoints(
        score(GameMode.noTrumps, 50, 80, announcer: Team.ew),
        0,
        52,
      ),
    );
    test(
      'EX-SCORE-09 — 65-65',
      () => expectPoints(score(GameMode.noTrumps, 65, 65), 0, 0),
    );
    test(
      '66 wins',
      () => expectPoints(score(GameMode.noTrumps, 66, 64), 52, 0),
    );
    test(
      'EX-SCORE-10 — doubled',
      () => expectPoints(
        score(GameMode.noTrumps, 64, 66, multiplier: Multiplier.doubled),
        0,
        104,
      ),
    );
  });

  group('R-SCORE-08 / R-SCORE-09 — All Trumps ×1', () {
    const table = [
      // NS (announcer), EW, NS points, EW points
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
    for (final (ns, ew, nsPts, ewPts) in table) {
      test(
        '$ns / $ew → $nsPts-$ewPts',
        () => expectPoints(score(GameMode.allTrumps, ns, ew), nsPts, ewPts),
      );
    }
  });

  group('R-SCORE-07 — All Trumps doubled', () {
    test(
      'EX-SCORE-11',
      () => expectPoints(
        score(GameMode.allTrumps, 150, 108, multiplier: Multiplier.doubled),
        52,
        0,
      ),
    );
    test(
      'EX-SCORE-12',
      () => expectPoints(
        score(GameMode.allTrumps, 120, 138, multiplier: Multiplier.redoubled),
        0,
        104,
      ),
    );
    test(
      '129-129 doubled → 0-0',
      () => expectPoints(
        score(GameMode.allTrumps, 129, 129, multiplier: Multiplier.doubled),
        0,
        0,
      ),
    );
  });

  group('R-CAPOT — capot', () {
    test('EX-CAPOT-01 — All Trumps, the announcer', () {
      expectPoints(score(GameMode.allTrumps, 258, 0, sweep: Team.ns), 35, 0);
    });

    test('EX-CAPOT-02 — All Trumps, the defence', () {
      expectPoints(score(GameMode.allTrumps, 0, 258, sweep: Team.ew), 0, 45);
    });

    test('No Trumps', () {
      expectPoints(score(GameMode.noTrumps, 0, 130, sweep: Team.ew), 0, 90);
    });

    test('EX-CAPOT-03 — No Trumps doubled', () {
      expectPoints(
        score(
          GameMode.noTrumps,
          130,
          0,
          multiplier: Multiplier.doubled,
          sweep: Team.ns,
        ),
        180,
        0,
      );
    });

    test('EX-CAPOT-04 — Colour: immediate win, even for the defence', () {
      final result = score(GameMode.hearts, 0, 162, sweep: Team.ew);
      expect(result.instantWin, isTrue);
      expect(result.sweepingTeam, Team.ew);
    });
  });

  group('R-GAME — end of match', () {
    Match after(List<(int, int)> deals) {
      var match = Match.start();
      for (final (ns, ew) in deals) {
        match = match.add(DealScore.points(ns: ns, ew: ew));
      }
      return match;
    }

    test('R-GAME-01 — target 150', () {
      expect(Match.start().target, 150);
      expect(Match.start().isComplete, isFalse);
    });

    test('EX-GAME-01 — only one team reaches 150', () {
      final match = after([(140, 100), (16, 0)]);
      expect(match.isComplete, isTrue);
      expect(match.winner, Team.ns);
      expect(match.score(Team.ns), 156);
    });

    test('exactly 150 is enough', () {
      expect(after([(150, 20)]).winner, Team.ns);
    });

    test('EX-GAME-02 — both teams pass 150: target 250', () {
      final match = after([(140, 145), (15, 11)]);
      expect(match.isComplete, isFalse);
      expect(match.target, 250);
    });

    test('EX-GAME-03 — 150-150: target 250', () {
      final match = after([(150, 150)]);
      expect(match.isComplete, isFalse);
      expect(match.target, 250);
      expect(after([(150, 150), (100, 0)]).winner, Team.ns);
    });

    test('R-GAME-04 — Colour capot: immediate win', () {
      final match = Match.start()
          .add(DealScore.points(ns: 100, ew: 0))
          .add(score(GameMode.spades, 0, 162, sweep: Team.ew));
      expect(match.isComplete, isTrue);
      expect(match.winner, Team.ew);
    });

    test('no more deals after the end', () {
      expect(
        () => after([(150, 0)]).add(DealScore.points(ns: 16, ew: 0)),
        throwsStateError,
      );
    });
  });
}
