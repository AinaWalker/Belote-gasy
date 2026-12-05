import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('R-MP-TIMER-05 — lowest legal card', () {
    test('EX-MP-TIMER-01 — fewest points among the legal cards', () {
      // Hearts trump. South leads ♠A; East holds ♠K ♠7 ♥J → ♠7.
      final legal = cards('♠K ♠7');
      expect(lowestOf(legal, GameMode.hearts), c('♠7'));
    });

    test('EX-MP-TIMER-02 — same points and strength: ♣ before ♥', () {
      expect(lowestOf(cards('♦K ♣7 ♥7'), GameMode.noTrumps), c('♣7'));
    });

    test('EX-MP-TIMER-03 — All Trumps: ♣9 (14) rather than ♣J (20)', () {
      expect(lowestOf(cards('♣J ♣9'), GameMode.allTrumps), c('♣9'));
    });

    test('equal points: the weakest in the mode order', () {
      // No Trumps: 9, 8 and 7 are worth 0; the 7 is the weakest.
      expect(lowestOf(cards('♦9 ♦8 ♦7'), GameMode.noTrumps), c('♦7'));
      // Trump: 8 and 7 are worth 0; the 7 is the weakest.
      expect(lowestOf(cards('♥8 ♥7'), GameMode.hearts), c('♥7'));
    });

    test('lowestLegalCard picks among the valid plays of the phase', () {
      // West deals, South leads: every card of South's hand is legal.
      final phase = PlayPhase.start(
        dealer: Seat.west,
        mode: GameMode.hearts,
        hands: {
          Seat.south: cards('♠A ♠10 ♥J ♥9 ♦K ♦8 ♣Q ♣A'),
          Seat.east: cards('♠K ♠Q ♠J ♠9 ♠8 ♠7 ♥A ♥10'),
          Seat.north: cards('♥K ♥Q ♥8 ♥7 ♦A ♦10 ♦Q ♦J'),
          Seat.west: cards('♦9 ♦7 ♣K ♣J ♣10 ♣9 ♣8 ♣7'),
        },
      );
      expect(lowestLegalCard(phase), c('♦8'));
    });
  });

  group('R-MP-TIMER-04 — automatic bid', () {
    test('EX-MP-TIMER-04 — the first player announces the lowest mode', () {
      final negotiation = Negotiation.start(dealer: Seat.west);
      final bid = automaticBid(negotiation);
      expect(bid, isA<Announce>());
      expect((bid as Announce).mode, GameMode.clubs);
      expect(bid.seat, Seat.south);
    });

    test('EX-MP-TIMER-04 — Bonne when it is allowed', () {
      final negotiation = Negotiation.start(dealer: Seat.west)
          .apply(Announce(Seat.south, GameMode.hearts));
      final bid = automaticBid(negotiation);
      expect(bid, isA<Accept>());
      expect(bid.seat, Seat.east);
    });

    test('the automatic bid is always valid', () {
      var negotiation = Negotiation.start(dealer: Seat.west);
      while (!negotiation.isComplete) {
        final bid = automaticBid(negotiation);
        expect(negotiation.validate(bid), isNull);
        negotiation = negotiation.apply(bid);
      }
      expect(negotiation.result.mode, GameMode.clubs);
    });
  });
}
