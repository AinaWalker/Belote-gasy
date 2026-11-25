import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

void main() {
  group('R-MODE-01 — 6 modes', () {
    test('4 modes Couleur, Sans Atout et Tout Atout', () {
      expect(GameMode.values, hasLength(6));
      expect(GameMode.values.where((m) => m.isColour), [
        GameMode.clubs,
        GameMode.diamonds,
        GameMode.hearts,
        GameMode.spades,
      ]);
      expect(GameMode.noTrumps.isColour, isFalse);
      expect(GameMode.allTrumps.isColour, isFalse);
    });
  });

  group('R-MODE-02 — hiérarchie', () {
    test('Trèfle < Carreau < Cœur < Pique < Sans Atout < Tout Atout', () {
      const order = [
        GameMode.clubs,
        GameMode.diamonds,
        GameMode.hearts,
        GameMode.spades,
        GameMode.noTrumps,
        GameMode.allTrumps,
      ];
      for (var i = 0; i < order.length; i++) {
        for (var j = 0; j < order.length; j++) {
          expect(order[j].isHigherThan(order[i]), j > i,
              reason: '${order[j]} > ${order[i]} ?');
        }
      }
    });
  });

  group('R-MODE-03 — atout', () {
    test('en Couleur, une seule enseigne est atout', () {
      expect(GameMode.clubs.trumpSuit, Suit.clubs);
      expect(GameMode.diamonds.trumpSuit, Suit.diamonds);
      expect(GameMode.hearts.trumpSuit, Suit.hearts);
      expect(GameMode.spades.trumpSuit, Suit.spades);
    });

    test("en Sans Atout et en Tout Atout, aucune enseigne ne coupe", () {
      expect(GameMode.noTrumps.trumpSuit, isNull);
      expect(GameMode.allTrumps.trumpSuit, isNull);
    });

    test('le mode Couleur correspondant à une enseigne', () {
      expect(GameMode.fromSuit(Suit.hearts), GameMode.hearts);
    });
  });
}
