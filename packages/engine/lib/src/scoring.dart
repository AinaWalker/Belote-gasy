import 'game_mode.dart';
import 'negotiation.dart';
import 'seat.dart';

/// Base points of a mode (R-SCORE-02).
int baseMatchPoints(GameMode mode) => switch (mode) {
      GameMode.clubs => 32,
      GameMode.diamonds || GameMode.hearts || GameMode.spades => 16,
      GameMode.noTrumps => 52,
      GameMode.allTrumps => 26,
    };

/// The result of a deal, in match points.
class DealScore {
  const DealScore._(this._ns, this._ew,
      {this.sweepingTeam, this.instantWin = false});

  /// A result given directly in points (useful for tests and the UI).
  const DealScore.points(
      {required int ns,
      required int ew,
      Team? sweepingTeam,
      bool instantWin = false})
      : this._(ns, ew, sweepingTeam: sweepingTeam, instantWin: instantWin);

  final int _ns;
  final int _ew;

  /// The team that made capot, or `null`.
  final Team? sweepingTeam;

  /// True for a Colour capot: the match is won at once (R-CAPOT-04).
  final bool instantWin;

  int points(Team team) => team == Team.ns ? _ns : _ew;
}

/// Rounds to the nearest, 5 rounding up (R-SCORE-09).
int _roundTens(int cardPoints) => (cardPoints + 5) ~/ 10;

/// Computes the match points of a deal (R-SCORE, R-CAPOT).
DealScore scoreDeal({
  required GameMode mode,
  required Multiplier multiplier,
  required Team announcer,
  required int nsCardPoints,
  required int ewCardPoints,
  Team? sweepingTeam,
}) {
  final factor = multiplier.factor;
  final announcerPoints = announcer == Team.ns ? nsCardPoints : ewCardPoints;
  final defenderPoints = announcer == Team.ns ? ewCardPoints : nsCardPoints;

  DealScore result(int forAnnouncer, int forDefender) {
    final a = forAnnouncer * factor;
    final d = forDefender * factor;
    return announcer == Team.ns
        ? DealScore._(a, d, sweepingTeam: sweepingTeam)
        : DealScore._(d, a, sweepingTeam: sweepingTeam);
  }

  // R-CAPOT
  if (sweepingTeam != null) {
    if (mode.isColour) {
      return DealScore._(0, 0, sweepingTeam: sweepingTeam, instantWin: true);
    }
    final bonus =
        mode == GameMode.allTrumps ? (sweepingTeam == announcer ? 35 : 45) : 90;
    return sweepingTeam == announcer ? result(bonus, 0) : result(0, bonus);
  }

  // R-SCORE-04
  if (announcerPoints == defenderPoints) return result(0, 0);

  if (mode == GameMode.allTrumps) {
    if (announcerPoints < 129) return result(0, 26); // R-SCORE-07 / 08
    if (multiplier != Multiplier.normal) return result(26, 0); // R-SCORE-07

    // R-SCORE-09
    final a = _roundTens(announcerPoints);
    final d = _roundTens(defenderPoints);
    if (a == d) return result(0, 0);
    if (d < 6) return result(26, 0);
    final forAnnouncer = a > 20 ? 20 : a;
    var forDefender = d; // d ≥ 6 here
    if (forAnnouncer + forDefender > 26) forDefender = 26 - forAnnouncer;
    return result(forAnnouncer, forDefender);
  }

  // R-SCORE-05 / R-SCORE-06
  final threshold = mode == GameMode.noTrumps ? 65 : 82;
  final base = baseMatchPoints(mode);
  return announcerPoints >= threshold ? result(base, 0) : result(0, base);
}

/// A match: running scores up to the target (R-GAME).
class Match {
  const Match._(this._ns, this._ew, this.target, this.winner);

  /// New match, target 150 (R-GAME-01).
  factory Match.start({int target = 150}) => Match._(0, 0, target, null);

  final int _ns;
  final int _ew;
  final int target;
  final Team? winner;

  bool get isComplete => winner != null;

  int score(Team team) => team == Team.ns ? _ns : _ew;

  /// Adds the result of a deal (R-SCORE-10, R-GAME-02 to 04).
  Match add(DealScore deal) {
    if (isComplete) throw StateError('The match is over.');
    final ns = _ns + deal.points(Team.ns);
    final ew = _ew + deal.points(Team.ew);
    if (deal.instantWin) return Match._(ns, ew, target, deal.sweepingTeam);

    final nsReached = ns >= target;
    final ewReached = ew >= target;
    if (nsReached && ewReached) return Match._(ns, ew, target + 100, null);
    if (nsReached && ns > ew) return Match._(ns, ew, target, Team.ns);
    if (ewReached && ew > ns) return Match._(ns, ew, target, Team.ew);
    return Match._(ns, ew, target, null);
  }
}
