import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('P-ENC — encodings', () {
    test('every card round-trips through its two-letter code', () {
      for (final card in Deck.ordered().cards) {
        expect(cardFromCode(cardCode(card)), card);
      }
      expect(cardCode(c('♥J')), 'HJ');
      expect(cardCode(c('♠10')), 'ST');
      expect(cardCode(c('♣7')), 'C7');
    });

    test('seats use S, E, N, W', () {
      expect(Seat.values.map(seatCode), ['S', 'E', 'N', 'W']);
      for (final seat in Seat.values) {
        expect(seatFromCode(seatCode(seat)), seat);
      }
    });

    test('bid actions round-trip through JSON', () {
      final actions = [
        Announce(Seat.south, GameMode.noTrumps),
        Accept(Seat.east),
        Double(Seat.north, GameMode.hearts),
        Redouble(Seat.west, GameMode.clubs),
      ];
      for (final action in actions) {
        final json = bidToJson(action);
        expect(bidFromJson(action.seat, json).toString(), action.toString());
      }
      expect(bidToJson(Announce(Seat.south, GameMode.hearts)), {
        'k': 'announce',
        'mode': 'hearts',
      });
      expect(bidToJson(Accept(Seat.south)), {'k': 'accept'});
    });

    test('a bad code is rejected', () {
      expect(() => cardFromCode('X9'), throwsFormatException);
      expect(() => seatFromCode('Q'), throwsFormatException);
      expect(
        () => bidFromJson(Seat.south, {'k': 'pass'}),
        throwsFormatException,
      );
    });
  });
}
