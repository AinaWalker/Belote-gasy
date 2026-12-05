import 'package:belote_engine/belote_engine.dart';

/// Suits in an order that alternates black and red.
const _cycle = [Suit.spades, Suit.hearts, Suit.clubs, Suit.diamonds];

bool _red(Suit suit) => suit == Suit.hearts || suit == Suit.diamonds;

/// Sorts a hand for reading: cards grouped by suit, from strongest to weakest
/// in [mode] (normal order while the mode is not known yet). In Colour, the
/// trump suit comes first. Suits alternate black / red when possible.
List<Card> sortHand(List<Card> hand, GameMode? mode) {
  final present = _cycle.where((s) => hand.any((c) => c.suit == s)).toList();
  final trump = mode?.trumpSuit;
  final order = <Suit>[];
  if (trump != null && present.remove(trump)) order.add(trump);
  while (present.isNotEmpty) {
    final last = order.isEmpty ? null : order.last;
    final next = present.firstWhere(
      (s) => last == null || _red(s) != _red(last),
      orElse: () => present.first,
    );
    present.remove(next);
    order.add(next);
  }
  final ranking = mode ?? GameMode.noTrumps;
  return [
    for (final suit in order)
      ...hand.where((c) => c.suit == suit).toList()
        ..sort((a, b) => b.strength(ranking).compareTo(a.strength(ranking))),
  ];
}
