import 'card.dart';
import 'card_values.dart';
import 'dealing.dart';
import 'game_mode.dart';
import 'seat.dart';

/// A card played by a player.
class Play {
  const Play(this.seat, this.card);

  final Seat seat;
  final Card card;
}

/// Compares two cards of the same trick (R-PLAY-11): a trump beats a
/// non-trump, the suit led beats another suit, otherwise the stronger wins.
/// Returns > 0 if [a] beats [b].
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

/// A trick in progress or finished.
class Trick {
  Trick._(this.leader, List<Play> plays) : plays = List.unmodifiable(plays);

  /// An empty trick, led by [leader].
  factory Trick.start(Seat leader) => Trick._(leader, const []);

  final Seat leader;
  final List<Play> plays;

  bool get isEmpty => plays.isEmpty;
  bool get isComplete => plays.length == Seat.values.length;

  /// The player who must play a card.
  Seat get nextSeat {
    var seat = leader;
    for (var i = 0; i < plays.length; i++) {
      seat = seat.next;
    }
    return seat;
  }

  Suit? get leadSuit => plays.isEmpty ? null : plays.first.card.suit;

  /// Adds the next player's card.
  Trick add(Card card) {
    if (isComplete) throw StateError('The trick is complete.');
    return Trick._(leader, [...plays, Play(nextSeat, card)]);
  }

  /// The card currently winning, or `null` if the trick is empty.
  Play? currentWinner(GameMode mode) {
    if (plays.isEmpty) return null;
    var best = plays.first;
    for (final play in plays.skip(1)) {
      if (compareCards(play.card, best.card, leadSuit!, mode) > 0) best = play;
    }
    return best;
  }

  /// The winner of a complete trick (R-PLAY-11).
  Seat winner(GameMode mode) {
    if (!isComplete) throw StateError('The trick is not finished.');
    return currentWinner(mode)!.seat;
  }
}

/// The cards of [hand] that the next player of [trick] may play
/// (R-PLAY-04 to R-PLAY-10).
List<Card> validPlays(List<Card> hand, Trick trick, GameMode mode) =>
    _legalCards(hand, trick, mode);

List<Card> _legalCards(List<Card> hand, Trick trick, GameMode mode) {
  if (trick.isEmpty) return List.unmodifiable(hand); // R-PLAY-02
  final leadSuit = trick.leadSuit!;
  final trump = mode.trumpSuit;
  final winning = trick.currentWinner(mode)!;

  final followers = hand.where((card) => card.suit == leadSuit).toList();
  if (followers.isNotEmpty) {
    // R-PLAY-04: follow suit. R-PLAY-05: go higher in All Trumps and in trump.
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
    // R-PLAY-08: overtrump, otherwise R-PLAY-09: undertrump.
    final higher = trumps
        .where((card) => compareCards(card, winning.card, leadSuit, mode) > 0)
        .toList();
    if (higher.isNotEmpty) return higher;
  }
  return trumps; // R-PLAY-06
}

/// A move rejected by the trick-play rules.
class IllegalPlayException implements Exception {
  IllegalPlayException(this.message);

  final String message;

  @override
  String toString() => 'IllegalPlayException: $message';
}

/// The 8 tricks of a deal (R-PLAY-01 to R-PLAY-03).
class PlayPhase {
  PlayPhase._({
    required this.firstLeader,
    required this.mode,
    required Map<Seat, List<Card>> hands,
    required List<CompletedTrick> completedTricks,
    required this.currentTrick,
  }) : hands = Map.unmodifiable(
         hands.map(
           (seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards)),
         ),
       ),
       completedTricks = List.unmodifiable(completedTricks);

  /// Start of play: the player to the right of the dealer leads (R-PLAY-02).
  factory PlayPhase.start({
    required Seat dealer,
    required GameMode mode,
    required Map<Seat, List<Card>> hands,
  }) {
    for (final seat in Seat.values) {
      if (hands[seat]?.length != 8) {
        throw ArgumentError.value(
          hands,
          'hands',
          'Each player must hold 8 cards.',
        );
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

  /// The player who led the first trick (to the right of the dealer).
  final Seat firstLeader;
  final GameMode mode;
  final Map<Seat, List<Card>> hands;
  final List<CompletedTrick> completedTricks;
  final Trick currentTrick;

  bool get isComplete => completedTricks.length == 8;

  Seat get currentSeat => currentTrick.nextSeat;

  /// The cards the player to move is allowed to play.
  List<Card> validPlays() => isComplete
      ? const []
      : List.unmodifiable(_legalCards(hands[currentSeat]!, currentTrick, mode));

  /// Plays [card] for [seat]. Throws [IllegalPlayException] if the move is rejected.
  PlayPhase play(Seat seat, Card card) {
    if (isComplete) throw IllegalPlayException('The deal is over.');
    if (seat != currentSeat) {
      throw IllegalPlayException("It is ${currentSeat.name}'s turn to play.");
    }
    final hand = hands[seat]!;
    if (!hand.contains(card)) {
      throw IllegalPlayException("$card n'est pas dans la main.");
    }
    if (!validPlays().contains(card)) {
      throw IllegalPlayException('$card breaks the trick rules.');
    }

    final newHands = {...hands, seat: hand.where((c) => c != card).toList()};
    var trick = currentTrick.add(card);
    var tricks = completedTricks;
    if (trick.isComplete) {
      final winner = trick.winner(mode);
      tricks = [
        ...completedTricks,
        CompletedTrick(
          cards: [for (final p in trick.plays) p.card],
          winner: winner,
        ),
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

  /// Number of tricks won by [team].
  int tricksWon(Team team) =>
      completedTricks.where((t) => t.winner.team == team).length;

  /// Card points of [team], last trick bonus included (R-SCORE-01, R-CARD-05).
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

  /// The team that won all 8 tricks (capot), otherwise `null` (R-CAPOT-01).
  Team? get sweepingTeam {
    if (!isComplete) return null;
    for (final team in Team.values) {
      if (tricksWon(team) == 8) return team;
    }
    return null;
  }
}
