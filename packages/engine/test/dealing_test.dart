import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

void main() {
  // p1 … p32: the deck after the cut, p1 on top. p(n) = index n-1.
  final p = Deck.ordered().cards;
  List<Card> range(int from, int to) => p.sublist(from - 1, to);

  group('R-DEAL-02 — who cuts', () {
    test('the player to the right of the dealer cuts', () {
      expect(cutterFor(Seat.west), Seat.south);
      expect(cutterFor(Seat.south), Seat.east);
    });
  });

  group('R-DEAL-05 / R-DEAL-07 — first dealing round (EX-DEAL-04)', () {
    final deal = dealInitial(Deck.ordered(), dealer: Seat.west);

    test('3 then 2 cards, starting from the right of the dealer', () {
      expect(deal.hands[Seat.south], [...range(1, 3), ...range(13, 14)]);
      expect(deal.hands[Seat.east], [...range(4, 6), ...range(15, 16)]);
      expect(deal.hands[Seat.north], [...range(7, 9), ...range(17, 18)]);
      expect(deal.hands[Seat.west], [...range(10, 12), ...range(19, 20)]);
    });

    test('12 cards remain', () {
      expect(deal.remaining, range(21, 32));
    });
  });

  group('R-DEAL-06 — second dealing round (EX-DEAL-04)', () {
    final first = dealInitial(Deck.ordered(), dealer: Seat.west);
    final hands = dealFinal(first, dealer: Seat.west);

    test('3 more cards each, in the same order', () {
      expect(hands[Seat.south], [
        ...range(1, 3),
        ...range(13, 14),
        ...range(21, 23),
      ]);
      expect(hands[Seat.east], [
        ...range(4, 6),
        ...range(15, 16),
        ...range(24, 26),
      ]);
      expect(hands[Seat.north], [
        ...range(7, 9),
        ...range(17, 18),
        ...range(27, 29),
      ]);
      expect(hands[Seat.west], [
        ...range(10, 12),
        ...range(19, 20),
        ...range(30, 32),
      ]);
    });

    test('each player has 8 cards and every card is dealt', () {
      for (final hand in hands.values) {
        expect(hand, hasLength(8));
      }
      expect(hands.values.expand((h) => h).toSet(), p.toSet());
    });
  });

  group('R-DEAL-08 — dealer', () {
    test('the first dealer is drawn at random among the 4 seats', () {
      final drawn = {for (var i = 0; i < 50; i++) randomDealer(Random(i))};
      expect(drawn, Seat.values.toSet());
    });

    test('the dealer moves counter-clockwise', () {
      expect(nextDealer(Seat.west), Seat.south);
    });
  });

  group('R-DEAL-09 — gathering (EX-DEAL-05)', () {
    // 8 tricks of 4 cards: trick n holds cards 4n-3 … 4n.
    List<Card> trickCards(int n) => range(4 * n - 3, 4 * n);
    // West deals (EW). EW wins tricks 2, 3, 5, 6, 7; NS wins tricks 1, 4, 8.
    const winners = {
      1: Seat.north,
      2: Seat.west,
      3: Seat.east,
      4: Seat.south,
      5: Seat.west,
      6: Seat.east,
      7: Seat.west,
      8: Seat.south,
    };
    final tricks = [
      for (var n = 1; n <= 8; n++)
        CompletedTrick(cards: trickCards(n), winner: winners[n]!),
    ];

    test("the dealer's team's tricks go on top", () {
      final deck = collectDeck(tricks, dealer: Seat.west);
      expect(deck.cards, [
        for (final n in [2, 3, 5, 6, 7, 1, 4, 8]) ...trickCards(n),
      ]);
    });

    test('if the dealer is NS, the NS tricks go on top', () {
      final deck = collectDeck(tricks, dealer: Seat.south);
      expect(deck.cards, [
        for (final n in [1, 4, 8, 2, 3, 5, 6, 7]) ...trickCards(n),
      ]);
    });

    test('capot: the deck is the pile of the only team with tricks', () {
      final sweep = [
        for (var n = 1; n <= 8; n++)
          CompletedTrick(cards: trickCards(n), winner: Seat.east),
      ];
      expect(collectDeck(sweep, dealer: Seat.south).cards, p);
    });

    test('exactly 8 tricks of 4 cards are required', () {
      expect(
        () => collectDeck(tricks.sublist(0, 7), dealer: Seat.west),
        throwsArgumentError,
      );
      expect(
        () => CompletedTrick(cards: range(1, 3), winner: Seat.west),
        throwsArgumentError,
      );
    });
  });
}
