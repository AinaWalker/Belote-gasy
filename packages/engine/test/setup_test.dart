import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

void main() {
  group('R-SETUP-01 — 4 joueurs, 2 équipes', () {
    test('Nord et Sud forment NS, Ouest et Est forment EO', () {
      expect(Seat.south.team, Team.ns);
      expect(Seat.north.team, Team.ns);
      expect(Seat.west.team, Team.eo);
      expect(Seat.east.team, Team.eo);
    });

    test('chaque équipe a son adversaire', () {
      expect(Team.ns.opponent, Team.eo);
      expect(Team.eo.opponent, Team.ns);
    });

    test('les coéquipiers sont face à face', () {
      expect(Seat.south.partner, Seat.north);
      expect(Seat.east.partner, Seat.west);
    });
  });

  group('R-SETUP-02 — 32 cartes uniques', () {
    test('le paquet ordonné contient 32 cartes distinctes', () {
      final cards = Deck.ordered().cards;
      expect(cards, hasLength(32));
      expect(cards.toSet(), hasLength(32));
    });

    test('4 enseignes × 8 rangs', () {
      expect(Suit.values, hasLength(4));
      expect(Rank.values, hasLength(8));
    });

    test('deux cartes de même enseigne et même rang sont égales', () {
      expect(const Card(Suit.hearts, Rank.jack),
          equals(const Card(Suit.hearts, Rank.jack)));
    });
  });

  group('R-SETUP-03 — sens anti-horaire', () {
    test('Sud → Est → Nord → Ouest → Sud', () {
      expect(Seat.south.next, Seat.east);
      expect(Seat.east.next, Seat.north);
      expect(Seat.north.next, Seat.west);
      expect(Seat.west.next, Seat.south);
    });
  });
}
