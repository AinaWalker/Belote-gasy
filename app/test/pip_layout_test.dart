import 'package:belote_gasy/ui/cards/pip_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

void main() {
  group('pip layout (number cards)', () {
    const expected = {
      Rank.seven: 7,
      Rank.eight: 8,
      Rank.nine: 9,
      Rank.ten: 10,
      Rank.ace: 1,
    };

    expected.forEach((rank, count) {
      test('$rank: $count pips', () {
        expect(pipLayout(rank), hasLength(count));
      });
    });

    test('court cards (J, Q, K) have no pips: they have a drawing', () {
      expect(pipLayout(Rank.jack), isEmpty);
      expect(pipLayout(Rank.queen), isEmpty);
      expect(pipLayout(Rank.king), isEmpty);
    });

    test('all pips stay inside the card', () {
      for (final rank in Rank.values) {
        for (final pip in pipLayout(rank)) {
          expect(pip.x, inInclusiveRange(0, 1), reason: '$rank');
          expect(pip.y, inInclusiveRange(0, 1), reason: '$rank');
        }
      }
    });

    test('the layout is symmetric top / bottom, like a real card', () {
      for (final rank in [Rank.eight, Rank.ten]) {
        final pips = pipLayout(rank);
        for (final pip in pips) {
          final mirrored = pips.any(
            (p) =>
                (p.x - pip.x).abs() < 1e-9 && (p.y - (1 - pip.y)).abs() < 1e-9,
          );
          expect(mirrored, isTrue, reason: '$rank $pip');
        }
      }
    });

    test('the bottom pips are upside down', () {
      final pips = pipLayout(Rank.ten);
      expect(pips.where((p) => p.y > 0.5).every((p) => p.flipped), isTrue);
      expect(pips.where((p) => p.y < 0.5).every((p) => !p.flipped), isTrue);
    });
  });
}
