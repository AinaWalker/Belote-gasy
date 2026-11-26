import 'dart:math';

import 'package:belote_engine/belote_engine.dart';

/// The outcome of the team dice roll (R-MP-DICE).
class DiceResult {
  const DiceResult(this.rounds, this.seating);

  /// Every round of rolls: the first has every name, each next one only the
  /// names that were tied.
  final List<Map<String, int>> rounds;

  /// The seat of every name: 1st South, 2nd North (partners), 3rd East,
  /// 4th West (R-MP-DICE-03).
  final Map<String, Seat> seating;
}

/// A fair six-sided die from a seeded random generator.
int Function() dieFrom(int seed) {
  final random = Random(seed);
  return () => random.nextInt(6) + 1;
}

/// Rolls a die for each of the 4 [names] and seats them (R-MP-DICE-01…03).
/// Tied names roll again among themselves until the order is decided.
DiceResult rollTeams(List<String> names, int Function() die) {
  if (names.length != 4) {
    throw ArgumentError.value(names, 'names', 'needs 4 names');
  }
  final rounds = <Map<String, int>>[];

  List<String> order(List<String> group) {
    if (group.length == 1) return group;
    final rolls = {for (final name in group) name: die()};
    rounds.add(rolls);
    final byRoll = <int, List<String>>{};
    for (final name in group) {
      byRoll.putIfAbsent(rolls[name]!, () => []).add(name);
    }
    final values = byRoll.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final value in values) ...order(byRoll[value]!)];
  }

  // Tie-breaks are rolled group by group, highest group first, so the rounds
  // read in the same order as the ranking.
  final ranking = order(List.of(names));
  const seats = [Seat.south, Seat.north, Seat.east, Seat.west];
  return DiceResult(rounds, {for (var i = 0; i < 4; i++) ranking[i]: seats[i]});
}
