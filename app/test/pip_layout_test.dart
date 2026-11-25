import 'package:belote_gasy/ui/cards/pip_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

void main() {
  group('disposition des symboles (cartes à points)', () {
    const expected = {
      Rank.seven: 7,
      Rank.eight: 8,
      Rank.nine: 9,
      Rank.ten: 10,
      Rank.ace: 1,
    };

    expected.forEach((rank, count) {
      test('$rank : $count symboles', () {
        expect(pipLayout(rank), hasLength(count));
      });
    });

    test('les figures (V, D, R) n\'ont pas de symboles : elles ont un dessin',
        () {
      expect(pipLayout(Rank.jack), isEmpty);
      expect(pipLayout(Rank.queen), isEmpty);
      expect(pipLayout(Rank.king), isEmpty);
    });

    test('tous les symboles restent dans la carte', () {
      for (final rank in Rank.values) {
        for (final pip in pipLayout(rank)) {
          expect(pip.x, inInclusiveRange(0, 1), reason: '$rank');
          expect(pip.y, inInclusiveRange(0, 1), reason: '$rank');
        }
      }
    });

    test('la disposition est symétrique haut / bas, comme une vraie carte', () {
      for (final rank in [Rank.eight, Rank.ten]) {
        final pips = pipLayout(rank);
        for (final pip in pips) {
          final mirrored = pips.any((p) =>
              (p.x - pip.x).abs() < 1e-9 && (p.y - (1 - pip.y)).abs() < 1e-9);
          expect(mirrored, isTrue, reason: '$rank $pip');
        }
      }
    });

    test('les symboles du bas sont retournés', () {
      final pips = pipLayout(Rank.ten);
      expect(pips.where((p) => p.y > 0.5).every((p) => p.flipped), isTrue);
      expect(pips.where((p) => p.y < 0.5).every((p) => !p.flipped), isTrue);
    });
  });
}
