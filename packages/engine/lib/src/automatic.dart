import 'card.dart';
import 'card_values.dart';
import 'game_mode.dart';
import 'negotiation.dart';
import 'play.dart';

/// The lowest card of [cards] in [mode] (R-MP-TIMER-05): fewest card points,
/// then the weakest, then the first suit in the order ♣, ♦, ♥, ♠.
Card lowestOf(List<Card> cards, GameMode mode) {
  if (cards.isEmpty) throw ArgumentError.value(cards, 'cards', 'empty');
  int compare(Card a, Card b) {
    final byPoints = a.points(mode).compareTo(b.points(mode));
    if (byPoints != 0) return byPoints;
    final byStrength = a.strength(mode).compareTo(b.strength(mode));
    if (byStrength != 0) return byStrength;
    return a.suit.index.compareTo(b.suit.index);
  }

  return cards.reduce((best, card) => compare(card, best) < 0 ? card : best);
}

/// The card played for a player whose turn timer ran out (R-MP-TIMER-03).
Card lowestLegalCard(PlayPhase play) => lowestOf(play.validPlays(), play.mode);

/// The bid made for a player whose turn timer ran out (R-MP-TIMER-04): Bonne
/// if allowed, otherwise the lowest mode that may be announced.
BidAction automaticBid(Negotiation negotiation) {
  final actions = negotiation.validActions();
  final accept = actions.whereType<Accept>().firstOrNull;
  if (accept != null) return accept;
  final announces = actions.whereType<Announce>().toList()
    ..sort((a, b) => a.mode.index.compareTo(b.mode.index));
  if (announces.isNotEmpty) return announces.first;
  return actions.first;
}
