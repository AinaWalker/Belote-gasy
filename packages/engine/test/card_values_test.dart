import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

/// Les rangs d'une enseigne triés du plus fort au plus faible dans [mode].
List<Rank> strongestFirst(Suit suit, GameMode mode) => (Rank.values.toList()
      ..sort((a, b) => Card(
            suit,
            b,
          ).strength(mode).compareTo(Card(suit, a).strength(mode))))
    .toList();

const trumpOrder = [
  Rank.jack,
  Rank.nine,
  Rank.ace,
  Rank.ten,
  Rank.king,
  Rank.queen,
  Rank.eight,
  Rank.seven,
];

const normalOrder = [
  Rank.ace,
  Rank.ten,
  Rank.king,
  Rank.queen,
  Rank.jack,
  Rank.nine,
  Rank.eight,
  Rank.seven,
];

const trumpValues = {
  Rank.jack: 20,
  Rank.nine: 14,
  Rank.ace: 11,
  Rank.ten: 10,
  Rank.king: 4,
  Rank.queen: 3,
  Rank.eight: 0,
  Rank.seven: 0,
};

const normalValues = {
  Rank.ace: 11,
  Rank.ten: 10,
  Rank.king: 4,
  Rank.queen: 3,
  Rank.jack: 2,
  Rank.nine: 0,
  Rank.eight: 0,
  Rank.seven: 0,
};

void main() {
  group('R-CARD-01 — ordre atout V > 9 > A > 10 > R > D > 8 > 7', () {
    test("l'atout en Couleur", () {
      expect(strongestFirst(Suit.hearts, GameMode.hearts), trumpOrder);
    });

    test('toutes les enseignes en Tout Atout', () {
      for (final suit in Suit.values) {
        expect(strongestFirst(suit, GameMode.allTrumps), trumpOrder);
      }
    });
  });

  group('R-CARD-02 — ordre normal A > 10 > R > D > V > 9 > 8 > 7', () {
    test('les enseignes non-atout en Couleur', () {
      expect(strongestFirst(Suit.spades, GameMode.hearts), normalOrder);
    });

    test('toutes les enseignes en Sans Atout', () {
      for (final suit in Suit.values) {
        expect(strongestFirst(suit, GameMode.noTrumps), normalOrder);
      }
    });
  });

  group('R-CARD-03 — valeurs atout (62 par enseigne)', () {
    test("chaque rang de l'atout", () {
      trumpValues.forEach((rank, value) {
        expect(Card(Suit.clubs, rank).points(GameMode.clubs), value,
            reason: '$rank');
        expect(Card(Suit.diamonds, rank).points(GameMode.allTrumps), value,
            reason: '$rank');
      });
    });

    test('total 62', () {
      expect(
          Rank.values
              .map((r) => Card(Suit.spades, r).points(GameMode.spades))
              .reduce((a, b) => a + b),
          62);
    });
  });

  group('R-CARD-04 — valeurs normales (30 par enseigne)', () {
    test('chaque rang hors atout', () {
      normalValues.forEach((rank, value) {
        expect(Card(Suit.clubs, rank).points(GameMode.hearts), value,
            reason: '$rank');
        expect(Card(Suit.diamonds, rank).points(GameMode.noTrumps), value,
            reason: '$rank');
      });
    });

    test('total 30', () {
      expect(
          Rank.values
              .map((r) => Card(Suit.spades, r).points(GameMode.noTrumps))
              .reduce((a, b) => a + b),
          30);
    });
  });

  group('R-CARD-05 — dix de der', () {
    test('+10 pour le dernier pli', () {
      expect(lastTrickBonus, 10);
    });
  });

  group('R-CARD-06 — total des points de carte', () {
    int sumOfDeck(GameMode mode) =>
        Deck.ordered()
            .cards
            .map((c) => c.points(mode))
            .reduce((a, b) => a + b) +
        lastTrickBonus;

    test('EX-CARD-01 — Tout Atout : 4 × 62 + 10 = 258', () {
      expect(totalCardPoints(GameMode.allTrumps), 258);
      expect(sumOfDeck(GameMode.allTrumps), 258);
    });

    test('EX-CARD-02 — Couleur : 62 + 3 × 30 + 10 = 162', () {
      for (final mode in GameMode.values.where((m) => m.isColour)) {
        expect(totalCardPoints(mode), 162, reason: '$mode');
        expect(sumOfDeck(mode), 162, reason: '$mode');
      }
    });

    test('EX-CARD-03 — Sans Atout : 4 × 30 + 10 = 130', () {
      expect(totalCardPoints(GameMode.noTrumps), 130);
      expect(sumOfDeck(GameMode.noTrumps), 130);
    });
  });
}
