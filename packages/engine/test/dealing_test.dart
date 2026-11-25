import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

void main() {
  // p1 … p32 : le paquet après la coupe, p1 au-dessus. p(n) = index n-1.
  final p = Deck.ordered().cards;
  List<Card> range(int from, int to) => p.sublist(from - 1, to);

  group('R-DEAL-02 — qui coupe', () {
    test('le joueur à gauche du donneur coupe', () {
      expect(cutterFor(Seat.east), Seat.south);
      expect(cutterFor(Seat.south), Seat.west);
    });
  });

  group('R-DEAL-05 / R-DEAL-07 — première distribution (EX-DEAL-04)', () {
    final deal = dealInitial(Deck.ordered(), dealer: Seat.east);

    test('3 puis 2 cartes, en partant de la gauche du donneur', () {
      expect(deal.hands[Seat.south], [...range(1, 3), ...range(13, 14)]);
      expect(deal.hands[Seat.west], [...range(4, 6), ...range(15, 16)]);
      expect(deal.hands[Seat.north], [...range(7, 9), ...range(17, 18)]);
      expect(deal.hands[Seat.east], [...range(10, 12), ...range(19, 20)]);
    });

    test('il reste 12 cartes', () {
      expect(deal.remaining, range(21, 32));
    });
  });

  group('R-DEAL-06 — seconde distribution (EX-DEAL-04)', () {
    final first = dealInitial(Deck.ordered(), dealer: Seat.east);
    final hands = dealFinal(first, dealer: Seat.east);

    test('3 cartes de plus à chacun, dans le même ordre', () {
      expect(hands[Seat.south],
          [...range(1, 3), ...range(13, 14), ...range(21, 23)]);
      expect(hands[Seat.west],
          [...range(4, 6), ...range(15, 16), ...range(24, 26)]);
      expect(hands[Seat.north],
          [...range(7, 9), ...range(17, 18), ...range(27, 29)]);
      expect(hands[Seat.east],
          [...range(10, 12), ...range(19, 20), ...range(30, 32)]);
    });

    test('chaque joueur a 8 cartes et toutes les cartes sont distribuées', () {
      for (final hand in hands.values) {
        expect(hand, hasLength(8));
      }
      expect(hands.values.expand((h) => h).toSet(), p.toSet());
    });
  });

  group('R-DEAL-08 — donneur', () {
    test('le premier donneur est tiré au hasard parmi les 4 places', () {
      final drawn = {for (var i = 0; i < 50; i++) randomDealer(Random(i))};
      expect(drawn, Seat.values.toSet());
    });

    test('le donneur tourne en sens horaire', () {
      expect(nextDealer(Seat.east), Seat.south);
    });
  });

  group('R-DEAL-09 — ramassage (EX-DEAL-05)', () {
    // 8 plis de 4 cartes : le pli n contient les cartes 4n-3 … 4n.
    List<Card> trickCards(int n) => range(4 * n - 3, 4 * n);
    // Donneur Est (EO). EO gagne les plis 2, 3, 5, 6, 7 ; NS les plis 1, 4, 8.
    const winners = {
      1: Seat.north,
      2: Seat.east,
      3: Seat.west,
      4: Seat.south,
      5: Seat.east,
      6: Seat.west,
      7: Seat.east,
      8: Seat.south,
    };
    final tricks = [
      for (var n = 1; n <= 8; n++)
        CompletedTrick(cards: trickCards(n), winner: winners[n]!),
    ];

    test("les plis de l'équipe du donneur passent au-dessus", () {
      final deck = collectDeck(tricks, dealer: Seat.east);
      expect(deck.cards, [
        for (final n in [2, 3, 5, 6, 7, 1, 4, 8]) ...trickCards(n),
      ]);
    });

    test("si le donneur est NS, ce sont les plis NS qui passent au-dessus", () {
      final deck = collectDeck(tricks, dealer: Seat.south);
      expect(deck.cards, [
        for (final n in [1, 4, 8, 2, 3, 5, 6, 7]) ...trickCards(n),
      ]);
    });

    test('capot : le paquet est le tas de la seule équipe qui a des plis', () {
      final sweep = [
        for (var n = 1; n <= 8; n++)
          CompletedTrick(cards: trickCards(n), winner: Seat.west),
      ];
      expect(collectDeck(sweep, dealer: Seat.south).cards, p);
    });

    test('il faut exactement 8 plis de 4 cartes', () {
      expect(() => collectDeck(tricks.sublist(0, 7), dealer: Seat.east),
          throwsArgumentError);
      expect(
          () => CompletedTrick(cards: range(1, 3), winner: Seat.east),
          throwsArgumentError);
    });
  });
}
