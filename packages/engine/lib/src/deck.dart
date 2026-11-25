import 'dart:math';

import 'card.dart';

/// Côté depuis lequel on compte les cartes coupées (R-DEAL-03).
enum CutFrom { top, bottom }

/// Un paquet complet de 32 cartes. Le premier élément est la carte du dessus.
class Deck {
  Deck._(List<Card> cards) : cards = List.unmodifiable(cards);

  /// Crée un paquet à partir de 32 cartes uniques (R-SETUP-02).
  factory Deck.fromCards(List<Card> cards) {
    if (cards.length != size || cards.toSet().length != size) {
      throw ArgumentError.value(cards.length, 'cards',
          'Un paquet doit contenir $size cartes uniques.');
    }
    return Deck._(cards);
  }

  /// Le paquet trié : enseigne par enseigne, rang par rang.
  factory Deck.ordered() => Deck._([
        for (final suit in Suit.values)
          for (final rank in Rank.values) Card(suit, rank),
      ]);

  /// Le mélange unique du début de table (R-DEAL-01).
  factory Deck.shuffled(Random random) =>
      Deck._(Deck.ordered().cards.toList()..shuffle(random));

  static const size = 32;
  static const minCut = 6;
  static const maxCut = 26;

  final List<Card> cards;

  /// Coupe [count] cartes depuis le dessus ou le dessous, puis la partie du bas
  /// passe au-dessus (R-DEAL-03, R-DEAL-04).
  Deck cut(int count, {CutFrom from = CutFrom.top}) {
    if (count < minCut || count > maxCut) {
      throw ArgumentError.value(
          count, 'count', 'La coupe doit prendre de $minCut à $maxCut cartes.');
    }
    final split = from == CutFrom.top ? count : size - count;
    return Deck._([...cards.sublist(split), ...cards.sublist(0, split)]);
  }
}
