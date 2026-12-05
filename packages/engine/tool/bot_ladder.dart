// Measures the bot levels: dart run tool/bot_ladder.dart
import 'dart:math';

import 'package:belote_engine/belote_engine.dart';

void main() {
  const matches = 1000;
  for (final (strong, weak) in [
    (BotLevel.medium, BotLevel.easy),
    (BotLevel.hard, BotLevel.easy),
    (BotLevel.hard, BotLevel.medium),
    (BotLevel.easy, BotLevel.easy),
  ]) {
    final random = Random(2026);
    var wins = 0;
    for (var i = 0; i < matches; i++) {
      final m = playMatch(
        random: random,
        levels: {
          Seat.south: strong,
          Seat.north: strong,
          Seat.west: weak,
          Seat.east: weak,
        },
      );
      if (m.winner == Team.ns) wins++;
    }
    print(
      '${strong.name} vs ${weak.name}: '
      '${(100 * wins / matches).toStringAsFixed(1)} % wins',
    );
  }
}
