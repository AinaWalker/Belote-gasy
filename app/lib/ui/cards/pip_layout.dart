import 'package:giretra_engine/giretra_engine.dart';

/// Position d'un symbole sur une carte à points, en coordonnées relatives
/// (0 à 1) dans la zone centrale de la carte.
class Pip {
  const Pip(this.x, this.y, {this.flipped = false});

  final double x;
  final double y;

  /// Les symboles de la moitié basse sont retournés, comme sur une vraie carte.
  final bool flipped;

  @override
  String toString() => 'Pip($x, $y${flipped ? ', flipped' : ''})';
}

const _left = 0.0;
const _center = 0.5;
const _right = 1.0;

Pip _pip(double x, double y) => Pip(x, y, flipped: y > 0.5);

List<Pip> _columns(List<double> ys) => [
      for (final y in ys) ...[_pip(_left, y), _pip(_right, y)],
    ];

/// Disposition classique des symboles. Les figures n'en ont pas : elles sont
/// dessinées.
List<Pip> pipLayout(Rank rank) => switch (rank) {
      Rank.ace => [_pip(_center, 0.5)],
      Rank.seven => [
          ..._columns([0, 0.5, 1]),
          _pip(_center, 0.25)
        ],
      Rank.eight => [
          ..._columns([0, 0.5, 1]),
          _pip(_center, 0.25),
          _pip(_center, 0.75),
        ],
      Rank.nine => [
          ..._columns([0, 1 / 3, 2 / 3, 1]),
          _pip(_center, 0.5),
        ],
      Rank.ten => [
          ..._columns([0, 1 / 3, 2 / 3, 1]),
          _pip(_center, 1 / 6),
          _pip(_center, 5 / 6),
        ],
      Rank.jack || Rank.queen || Rank.king => const [],
    };
