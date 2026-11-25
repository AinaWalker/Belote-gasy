import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

/// c1 … c32 : les cartes du paquet ordonné, c1 au-dessus.
List<Card> numbered() => Deck.ordered().cards;

void main() {
  group('R-DEAL-01 — mélange unique', () {
    test('un paquet mélangé contient les 32 cartes', () {
      final deck = Deck.shuffled(Random(42));
      expect(deck.cards.toSet(), Deck.ordered().cards.toSet());
    });

    test('le mélange dépend de la graine (reproductible)', () {
      expect(Deck.shuffled(Random(7)).cards, Deck.shuffled(Random(7)).cards);
    });

    test('un paquet doit contenir 32 cartes uniques', () {
      final c = numbered();
      expect(() => Deck.fromCards(c.sublist(0, 31)), throwsArgumentError);
      expect(() => Deck.fromCards([...c.sublist(0, 31), c.first]),
          throwsArgumentError);
    });
  });

  group('R-DEAL-03 / R-DEAL-04 — coupe', () {
    test('EX-DEAL-01 — 10 cartes depuis le dessus', () {
      final c = numbered();
      final cut = Deck.ordered().cut(10);
      expect(cut.cards, [...c.sublist(10), ...c.sublist(0, 10)]);
    });

    test('EX-DEAL-02 — 10 cartes depuis le dessous', () {
      final c = numbered();
      final cut = Deck.ordered().cut(10, from: CutFrom.bottom);
      expect(cut.cards, [...c.sublist(22), ...c.sublist(0, 22)]);
    });

    test('EX-DEAL-03 — 5 ou 27 cartes sont refusées', () {
      final deck = Deck.ordered();
      expect(() => deck.cut(5), throwsArgumentError);
      expect(() => deck.cut(27), throwsArgumentError);
      expect(() => deck.cut(5, from: CutFrom.bottom), throwsArgumentError);
    });

    test('6 et 26 cartes sont les limites acceptées', () {
      final deck = Deck.ordered();
      expect(deck.cut(6).cards, hasLength(32));
      expect(deck.cut(26).cards, hasLength(32));
    });
  });
}
