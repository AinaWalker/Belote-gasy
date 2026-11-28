import 'package:belote_engine/belote_engine.dart';

const _suits = {
  '♣': Suit.clubs,
  '♦': Suit.diamonds,
  '♥': Suit.hearts,
  '♠': Suit.spades,
};

const _ranks = {
  'A': Rank.ace,
  'K': Rank.king,
  'Q': Rank.queen,
  'J': Rank.jack,
  '10': Rank.ten,
  '9': Rank.nine,
  '8': Rank.eight,
  '7': Rank.seven,
};

/// A card in the spec's notation: `♥J`, `♠10`, `♦A`…
Card c(String notation) {
  final suit = _suits[notation.substring(0, 1)];
  final rank = _ranks[notation.substring(1)];
  if (suit == null || rank == null) {
    throw ArgumentError.value(notation, 'notation');
  }
  return Card(suit, rank);
}

/// Several cards separated by spaces: `'♥J ♥8 ♦A'`.
List<Card> cards(String notation) =>
    notation.split(' ').where((s) => s.isNotEmpty).map(c).toList();
