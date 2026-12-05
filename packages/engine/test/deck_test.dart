import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

/// c1 … c32: the cards of the ordered deck, c1 on top.
List<Card> numbered() => Deck.ordered().cards;

void main() {
  group('R-DEAL-01 — single shuffle', () {
    test('a shuffled deck holds all 32 cards', () {
      final deck = Deck.shuffled(Random(42));
      expect(deck.cards.toSet(), Deck.ordered().cards.toSet());
    });

    test('the shuffle depends on the seed (reproducible)', () {
      expect(Deck.shuffled(Random(7)).cards, Deck.shuffled(Random(7)).cards);
    });

    test('a deck must hold 32 unique cards', () {
      final c = numbered();
      expect(() => Deck.fromCards(c.sublist(0, 31)), throwsArgumentError);
      expect(
        () => Deck.fromCards([...c.sublist(0, 31), c.first]),
        throwsArgumentError,
      );
    });
  });

  group('R-DEAL-03 / R-DEAL-04 — cut', () {
    test('EX-DEAL-01 — 10 cards from the top', () {
      final c = numbered();
      final cut = Deck.ordered().cut(10);
      expect(cut.cards, [...c.sublist(10), ...c.sublist(0, 10)]);
    });

    test('EX-DEAL-02 — 10 cards from the bottom', () {
      final c = numbered();
      final cut = Deck.ordered().cut(10, from: CutFrom.bottom);
      expect(cut.cards, [...c.sublist(22), ...c.sublist(0, 22)]);
    });

    test('EX-DEAL-03 — 5 or 27 cards are rejected', () {
      final deck = Deck.ordered();
      expect(() => deck.cut(5), throwsArgumentError);
      expect(() => deck.cut(27), throwsArgumentError);
      expect(() => deck.cut(5, from: CutFrom.bottom), throwsArgumentError);
    });

    test('6 and 26 cards are the accepted limits', () {
      final deck = Deck.ordered();
      expect(deck.cut(6).cards, hasLength(32));
      expect(deck.cut(26).cards, hasLength(32));
    });
  });
}
