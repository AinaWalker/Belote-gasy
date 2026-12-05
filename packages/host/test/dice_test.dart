import 'package:belote_engine/belote_engine.dart';
import 'package:belote_host/belote_host.dart';
import 'package:test/test.dart';

/// A die that returns [rolls] in order.
int Function() scripted(List<int> rolls) {
  final it = rolls.iterator;
  return () {
    if (!it.moveNext()) throw StateError('No more rolls');
    return it.current;
  };
}

void main() {
  group('R-MP-DICE — teams by dice roll', () {
    test('EX-MP-DICE-01 — the two highest are partners', () {
      final result = rollTeams([
        'Aina',
        'Bema',
        'bot A',
        'bot B',
      ], scripted([5, 2, 6, 3]));
      expect(result.rounds, [
        {'Aina': 5, 'Bema': 2, 'bot A': 6, 'bot B': 3},
      ]);
      expect(result.seating, {
        'bot A': Seat.south,
        'Aina': Seat.north,
        'bot B': Seat.east,
        'Bema': Seat.west,
      });
    });

    test('EX-MP-DICE-02 — tied seats roll again', () {
      final result = rollTeams([
        'Aina',
        'Bema',
        'bot A',
        'bot B',
      ], scripted([6, 6, 2, 1, 3, 5]));
      expect(result.rounds, [
        {'Aina': 6, 'Bema': 6, 'bot A': 2, 'bot B': 1},
        {'Aina': 3, 'Bema': 5},
      ]);
      expect(result.seating['Bema'], Seat.south);
      expect(result.seating['Aina'], Seat.north);
      expect(result.seating['bot A'], Seat.east);
      expect(result.seating['bot B'], Seat.west);
    });

    test('EX-MP-DICE-03 — ties are broken again and again', () {
      final result = rollTeams([
        'Aina',
        'Bema',
        'bot A',
        'bot B',
      ], scripted([4, 4, 4, 1, 2, 6, 2, 5, 1]));
      expect(result.rounds, [
        {'Aina': 4, 'Bema': 4, 'bot A': 4, 'bot B': 1},
        {'Aina': 2, 'Bema': 6, 'bot A': 2},
        {'Aina': 5, 'bot A': 1},
      ]);
      expect(result.seating, {
        'Bema': Seat.south,
        'Aina': Seat.north,
        'bot A': Seat.east,
        'bot B': Seat.west,
      });
    });

    test('every seat gets a different place', () {
      for (var i = 0; i < 50; i++) {
        final result = rollTeams([
          'a',
          'b',
          'c',
          'd',
        ], dieFrom(DateTime(2026).hashCode + i));
        expect(result.seating.values.toSet(), Seat.values.toSet());
      }
    });
  });
}
