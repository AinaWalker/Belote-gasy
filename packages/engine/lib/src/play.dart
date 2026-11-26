import 'card.dart';
import 'card_values.dart';
import 'dealing.dart';
import 'game_mode.dart';
import 'seat.dart';

/// Une carte posée par un joueur.
class Play {
  const Play(this.seat, this.card);

  final Seat seat;
  final Card card;
}

/// Compare deux cartes d'un même pli (R-PLAY-11) : un atout bat un non-atout,
/// l'enseigne demandée bat une autre enseigne, sinon la plus forte gagne.
/// Retourne > 0 si [a] bat [b].
int compareCards(Card a, Card b, Suit leadSuit, GameMode mode) {
  final trump = mode.trumpSuit;
  final aTrump = a.suit == trump;
  final bTrump = b.suit == trump;
  if (aTrump != bTrump) return aTrump ? 1 : -1;
  if (!aTrump) {
    final aLead = a.suit == leadSuit;
    final bLead = b.suit == leadSuit;
    if (aLead != bLead) return aLead ? 1 : -1;
  }
  if (a.suit == b.suit) return a.strength(mode).compareTo(b.strength(mode));
  return 0;
}

/// Un pli en cours ou terminé.
class Trick {
  Trick._(this.leader, List<Play> plays) : plays = List.unmodifiable(plays);

  /// Un pli vide, entamé par [leader].
  factory Trick.start(Seat leader) => Trick._(leader, const []);

  final Seat leader;
  final List<Play> plays;

  bool get isEmpty => plays.isEmpty;
  bool get isComplete => plays.length == Seat.values.length;

  /// Le joueur qui doit poser une carte.
  Seat get nextSeat {
    var seat = leader;
    for (var i = 0; i < plays.length; i++) {
      seat = seat.next;
    }
    return seat;
  }

  Suit? get leadSuit => plays.isEmpty ? null : plays.first.card.suit;

  /// Ajoute la carte du joueur suivant.
  Trick add(Card card) {
    if (isComplete) throw StateError('Le pli est complet.');
    return Trick._(leader, [...plays, Play(nextSeat, card)]);
  }

  /// La carte actuellement maîtresse, ou `null` si le pli est vide.
  Play? currentWinner(GameMode mode) {
    if (plays.isEmpty) return null;
    var best = plays.first;
    for (final play in plays.skip(1)) {
      if (compareCards(play.card, best.card, leadSuit!, mode) > 0) best = play;
    }
    return best;
  }

  /// Le gagnant d'un pli complet (R-PLAY-11).
  Seat winner(GameMode mode) {
    if (!isComplete) throw StateError("Le pli n'est pas terminé.");
    return currentWinner(mode)!.seat;
  }
}

/// Les cartes de [hand] que le joueur suivant de [trick] peut jouer
/// (R-PLAY-04 à R-PLAY-10).
List<Card> validPlays(List<Card> hand, Trick trick, GameMode mode) =>
    _legalCards(hand, trick, mode);

List<Card> _legalCards(List<Card> hand, Trick trick, GameMode mode) {
  if (trick.isEmpty) return List.unmodifiable(hand); // R-PLAY-02
  final leadSuit = trick.leadSuit!;
  final trump = mode.trumpSuit;
  final winning = trick.currentWinner(mode)!;

  final followers = hand.where((card) => card.suit == leadSuit).toList();
  if (followers.isNotEmpty) {
    // R-PLAY-04 : fournir. R-PLAY-05 : monter en Tout Atout et à l'atout.
    final mustBeat =
        mode == GameMode.allTrumps || (mode.isColour && leadSuit == trump);
    if (mustBeat && winning.card.suit == leadSuit) {
      final higher = followers
          .where((card) => compareCards(card, winning.card, leadSuit, mode) > 0)
          .toList();
      if (higher.isNotEmpty) return higher;
    }
    return followers;
  }

  if (!mode.isColour) return List.unmodifiable(hand); // R-PLAY-10

  final trumps = hand.where((card) => card.suit == trump).toList();
  if (trumps.isEmpty) return List.unmodifiable(hand); // R-PLAY-10

  final trumpPlayed = trick.plays.any((play) => play.card.suit == trump);
  final partnerMaster = winning.seat.team == trick.nextSeat.team;
  if (partnerMaster && !trumpPlayed) {
    return List.unmodifiable(hand); // R-PLAY-07
  }
  if (trumpPlayed) {
    // R-PLAY-08 : surcouper, sinon R-PLAY-09 : sous-couper.
    final higher = trumps
        .where((card) => compareCards(card, winning.card, leadSuit, mode) > 0)
        .toList();
    if (higher.isNotEmpty) return higher;
  }
  return trumps; // R-PLAY-06
}

/// Coup refusé par les règles du jeu des plis.
class IllegalPlayException implements Exception {
  IllegalPlayException(this.message);

  final String message;

  @override
  String toString() => 'IllegalPlayException: $message';
}

/// Le jeu des 8 plis d'une donne (R-PLAY-01 à R-PLAY-03).
class PlayPhase {
  PlayPhase._({
    required this.firstLeader,
    required this.mode,
    required Map<Seat, List<Card>> hands,
    required List<CompletedTrick> completedTricks,
    required this.currentTrick,
  })  : hands = Map.unmodifiable(hands.map(
            (seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards)))),
        completedTricks = List.unmodifiable(completedTricks);

  /// Début du jeu : le joueur à droite du donneur entame (R-PLAY-02).
  factory PlayPhase.start({
    required Seat dealer,
    required GameMode mode,
    required Map<Seat, List<Card>> hands,
  }) {
    for (final seat in Seat.values) {
      if (hands[seat]?.length != 8) {
        throw ArgumentError.value(
            hands, 'hands', 'Chaque joueur doit avoir 8 cartes.');
      }
    }
    return PlayPhase._(
      firstLeader: dealer.next,
      mode: mode,
      hands: hands,
      completedTricks: const [],
      currentTrick: Trick.start(dealer.next),
    );
  }

  /// Le joueur qui a entamé le premier pli (à droite du donneur).
  final Seat firstLeader;
  final GameMode mode;
  final Map<Seat, List<Card>> hands;
  final List<CompletedTrick> completedTricks;
  final Trick currentTrick;

  bool get isComplete => completedTricks.length == 8;

  Seat get currentSeat => currentTrick.nextSeat;

  /// Les cartes que le joueur qui doit jouer a le droit de poser.
  List<Card> validPlays() => isComplete
      ? const []
      : List.unmodifiable(_legalCards(hands[currentSeat]!, currentTrick, mode));

  /// Pose [card] pour [seat]. Lance [IllegalPlayException] si le coup est refusé.
  PlayPhase play(Seat seat, Card card) {
    if (isComplete) throw IllegalPlayException('La donne est terminée.');
    if (seat != currentSeat) {
      throw IllegalPlayException("C'est à ${currentSeat.name} de jouer.");
    }
    final hand = hands[seat]!;
    if (!hand.contains(card)) {
      throw IllegalPlayException("$card n'est pas dans la main.");
    }
    if (!validPlays().contains(card)) {
      throw IllegalPlayException('$card ne respecte pas les règles du pli.');
    }

    final newHands = {...hands, seat: hand.where((c) => c != card).toList()};
    var trick = currentTrick.add(card);
    var tricks = completedTricks;
    if (trick.isComplete) {
      final winner = trick.winner(mode);
      tricks = [
        ...completedTricks,
        CompletedTrick(
            cards: [for (final p in trick.plays) p.card], winner: winner),
      ];
      trick = Trick.start(winner); // R-PLAY-03
    }
    return PlayPhase._(
      firstLeader: firstLeader,
      mode: mode,
      hands: newHands,
      completedTricks: tricks,
      currentTrick: trick,
    );
  }

  /// Nombre de plis gagnés par [team].
  int tricksWon(Team team) =>
      completedTricks.where((t) => t.winner.team == team).length;

  /// Points de carte de [team], dix de der compris (R-SCORE-01, R-CARD-05).
  int cardPoints(Team team) {
    var total = 0;
    for (final trick in completedTricks) {
      if (trick.winner.team != team) continue;
      for (final card in trick.cards) {
        total += card.points(mode);
      }
    }
    if (isComplete && completedTricks.last.winner.team == team) {
      total += lastTrickBonus;
    }
    return total;
  }

  /// L'équipe qui a gagné les 8 plis (capot), sinon `null` (R-CAPOT-01).
  Team? get sweepingTeam {
    if (!isComplete) return null;
    for (final team in Team.values) {
      if (tricksWon(team) == 8) return team;
    }
    return null;
  }
}
