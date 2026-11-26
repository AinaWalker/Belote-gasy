import 'package:belote_engine/belote_engine.dart';

/// Position of a pip on a number card, in relative coordinates (0 to 1)
/// within the card's central area.
class Pip {
  const Pip(this.x, this.y, {this.flipped = false});

  final double x;
  final double y;

  /// Pips in the lower half are upside down, as on a real card.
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

/// Classic pip layout. Court cards have none: they are drawn.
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
