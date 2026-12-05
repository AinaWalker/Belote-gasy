import 'dart:math';

import 'card.dart';

/// The side the cut cards are counted from (R-DEAL-03).
enum CutFrom { top, bottom }

/// A full 32-card deck. The first element is the top card.
class Deck {
  Deck._(List<Card> cards) : cards = List.unmodifiable(cards);

  /// Builds a deck from 32 unique cards (R-SETUP-02).
  factory Deck.fromCards(List<Card> cards) {
    if (cards.length != size || cards.toSet().length != size) {
      throw ArgumentError.value(
        cards.length,
        'cards',
        'A deck must contain $size unique cards.',
      );
    }
    return Deck._(cards);
  }

  /// The sorted deck: suit by suit, rank by rank.
  factory Deck.ordered() => Deck._([
    for (final suit in Suit.values)
      for (final rank in Rank.values) Card(suit, rank),
  ]);

  /// The single shuffle when the table starts (R-DEAL-01).
  factory Deck.shuffled(Random random) =>
      Deck._(Deck.ordered().cards.toList()..shuffle(random));

  static const size = 32;
  static const minCut = 6;
  static const maxCut = 26;

  final List<Card> cards;

  /// Cuts [count] cards from the top or the bottom, then the bottom part goes
  /// on top (R-DEAL-03, R-DEAL-04).
  Deck cut(int count, {CutFrom from = CutFrom.top}) {
    if (count < minCut || count > maxCut) {
      throw ArgumentError.value(
        count,
        'count',
        'The cut must take $minCut to $maxCut cards.',
      );
    }
    final split = from == CutFrom.top ? count : size - count;
    return Deck._([...cards.sublist(split), ...cards.sublist(0, split)]);
  }
}
