import 'game_mode.dart';
import 'negotiation.dart';
import 'seat.dart';

/// Points de base d'un mode (R-SCORE-02).
int baseMatchPoints(GameMode mode) => switch (mode) {
      GameMode.clubs => 32,
      GameMode.diamonds || GameMode.hearts || GameMode.spades => 16,
      GameMode.noTrumps => 52,
      GameMode.allTrumps => 26,
    };

/// Le résultat d'une donne en points de partie.
class DealScore {
  const DealScore._(this._ns, this._eo,
      {this.sweepingTeam, this.instantWin = false});

  /// Un résultat donné directement en points (utile pour les tests et l'UI).
  const DealScore.points({required int ns, required int eo}) : this._(ns, eo);

  final int _ns;
  final int _eo;

  /// L'équipe qui a fait capot, ou `null`.
  final Team? sweepingTeam;

  /// Vrai pour un capot Couleur : la partie est gagnée tout de suite (R-CAPOT-04).
  final bool instantWin;

  int points(Team team) => team == Team.ns ? _ns : _eo;
}

/// Arrondi au plus proche, 5 vers le haut (R-SCORE-09).
int _roundTens(int cardPoints) => (cardPoints + 5) ~/ 10;

/// Calcule les points de partie d'une donne (R-SCORE, R-CAPOT).
DealScore scoreDeal({
  required GameMode mode,
  required Multiplier multiplier,
  required Team announcer,
  required int nsCardPoints,
  required int eoCardPoints,
  Team? sweepingTeam,
}) {
  final factor = multiplier.factor;
  final announcerPoints = announcer == Team.ns ? nsCardPoints : eoCardPoints;
  final defenderPoints = announcer == Team.ns ? eoCardPoints : nsCardPoints;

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
    var forDefender = d; // d ≥ 6 ici
    if (forAnnouncer + forDefender > 26) forDefender = 26 - forAnnouncer;
    return result(forAnnouncer, forDefender);
  }

  // R-SCORE-05 / R-SCORE-06
  final threshold = mode == GameMode.noTrumps ? 65 : 82;
  final base = baseMatchPoints(mode);
  return announcerPoints >= threshold ? result(base, 0) : result(0, base);
}

/// Une partie : scores cumulés jusqu'à l'objectif (R-GAME).
class Match {
  const Match._(this._ns, this._eo, this.target, this.winner);

  /// Nouvelle partie, objectif 150 (R-GAME-01).
  factory Match.start({int target = 150}) => Match._(0, 0, target, null);

  final int _ns;
  final int _eo;
  final int target;
  final Team? winner;

  bool get isComplete => winner != null;

  int score(Team team) => team == Team.ns ? _ns : _eo;

  /// Ajoute le résultat d'une donne (R-SCORE-10, R-GAME-02 à 04).
  Match add(DealScore deal) {
    if (isComplete) throw StateError('La partie est terminée.');
    final ns = _ns + deal.points(Team.ns);
    final eo = _eo + deal.points(Team.eo);
    if (deal.instantWin) return Match._(ns, eo, target, deal.sweepingTeam);

    final nsReached = ns >= target;
    final eoReached = eo >= target;
    if (nsReached && eoReached) return Match._(ns, eo, target + 100, null);
    if (nsReached && ns > eo) return Match._(ns, eo, target, Team.ns);
    if (eoReached && eo > ns) return Match._(ns, eo, target, Team.eo);
    return Match._(ns, eo, target, null);
  }
}
