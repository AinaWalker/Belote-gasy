import 'package:giretra_engine/giretra_engine.dart';

/// Couleurs dans un ordre qui alterne noir et rouge.
const _cycle = [Suit.spades, Suit.hearts, Suit.clubs, Suit.diamonds];

bool _red(Suit suit) => suit == Suit.hearts || suit == Suit.diamonds;

/// Trie une main pour la lecture : cartes groupées par couleur, de la plus
/// forte à la plus faible selon [mode] (ordre normal si le mode n'est pas
/// encore connu). En Couleur, l'atout vient en premier. Les couleurs
/// alternent noir / rouge quand c'est possible.
List<Card> sortHand(List<Card> hand, GameMode? mode) {
  final present = _cycle.where((s) => hand.any((c) => c.suit == s)).toList();
  final trump = mode?.trumpSuit;
  final order = <Suit>[];
  if (trump != null && present.remove(trump)) order.add(trump);
  while (present.isNotEmpty) {
    final last = order.isEmpty ? null : order.last;
    final next = present.firstWhere(
        (s) => last == null || _red(s) != _red(last),
        orElse: () => present.first);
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
