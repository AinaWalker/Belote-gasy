import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

void main() {
  group('R-MODE-01 — 6 modes', () {
    test('4 Colour modes, No Trumps and All Trumps', () {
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

  group('R-MODE-02 — ranking', () {
    test('Clubs < Diamonds < Hearts < Spades < No Trumps < All Trumps', () {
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
          expect(
            order[j].isHigherThan(order[i]),
            j > i,
            reason: '${order[j]} > ${order[i]} ?',
          );
        }
      }
    });
  });

  group('R-MODE-03 — trump', () {
    test('in Colour, exactly one suit is trump', () {
      expect(GameMode.clubs.trumpSuit, Suit.clubs);
      expect(GameMode.diamonds.trumpSuit, Suit.diamonds);
      expect(GameMode.hearts.trumpSuit, Suit.hearts);
      expect(GameMode.spades.trumpSuit, Suit.spades);
    });

    test('in No Trumps and All Trumps, no suit trumps', () {
      expect(GameMode.noTrumps.trumpSuit, isNull);
      expect(GameMode.allTrumps.trumpSuit, isNull);
    });

    test('the Colour mode matching a suit', () {
      expect(GameMode.fromSuit(Suit.hearts), GameMode.hearts);
    });
  });
}
