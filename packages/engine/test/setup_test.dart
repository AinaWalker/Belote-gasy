import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

void main() {
  group('R-SETUP-01 — 4 players, 2 teams', () {
    test('North and South form NS, West and East form EW', () {
      expect(Seat.south.team, Team.ns);
      expect(Seat.north.team, Team.ns);
      expect(Seat.west.team, Team.ew);
      expect(Seat.east.team, Team.ew);
    });

    test('each team has an opponent', () {
      expect(Team.ns.opponent, Team.ew);
      expect(Team.ew.opponent, Team.ns);
    });

    test('partners sit opposite each other', () {
      expect(Seat.south.partner, Seat.north);
      expect(Seat.east.partner, Seat.west);
    });
  });

  group('R-SETUP-02 — 32 unique cards', () {
    test('the ordered deck holds 32 distinct cards', () {
      final cards = Deck.ordered().cards;
      expect(cards, hasLength(32));
      expect(cards.toSet(), hasLength(32));
    });

    test('4 suits × 8 ranks', () {
      expect(Suit.values, hasLength(4));
      expect(Rank.values, hasLength(8));
    });

    test('two cards of the same suit and rank are equal', () {
      expect(
        const Card(Suit.hearts, Rank.jack),
        equals(const Card(Suit.hearts, Rank.jack)),
      );
    });
  });

  group('R-SETUP-03 — counter-clockwise', () {
    test('South → East → North → West → South', () {
      expect(Seat.south.next, Seat.east);
      expect(Seat.east.next, Seat.north);
      expect(Seat.north.next, Seat.west);
      expect(Seat.west.next, Seat.south);
    });
  });
}
