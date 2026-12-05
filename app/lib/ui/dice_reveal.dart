import 'dart:async';

import 'package:belote_engine/belote_engine.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'motion.dart';

const _faces = ['⚀', '⚁', '⚂', '⚃', '⚄', '⚅'];

/// The team dice roll (R-MP-DICE): every round of rolls, then the teams.
/// Closes by itself after a moment, or on a tap.
class DiceReveal extends StatefulWidget {
  const DiceReveal({
    super.key,
    required this.dice,
    required this.me,
    required this.onDone,
  });

  final DiceMessage dice;

  /// The local player's nickname.
  final String me;
  final VoidCallback onDone;

  @override
  State<DiceReveal> createState() => _DiceRevealState();
}

class _DiceRevealState extends State<DiceReveal> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= Timer(
      motion(
            context,
            Duration(milliseconds: 2500 + 1200 * widget.dice.rounds.length),
          ) +
          const Duration(milliseconds: 1),
      _done,
    );
  }

  void _done() {
    _timer?.cancel();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seating = widget.dice.seating;
    final mySeat = seating[widget.me];
    final myTeam = mySeat?.team ?? Team.ns;
    List<String> team(Team t) => [
      for (final e in seating.entries)
        if (e.value.team == t) e.key,
    ];
    String label(String name) => name.startsWith('bot ') ? l10n.robot : name;

    return GestureDetector(
      key: const Key('dice'),
      behavior: HitTestBehavior.opaque,
      onTap: _done,
      child: Scaffold(
        backgroundColor: const Color(0xFF0E3B16),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.dice.rounds.isEmpty
                        ? l10n.teamsChosenTitle
                        : l10n.diceTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (var i = 0; i < widget.dice.rounds.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          l10n.diceReroll,
                          style: const TextStyle(color: Colors.amberAccent),
                        ),
                      ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final e in widget.dice.rounds[i].entries)
                          _Roll(
                            name: label(e.key),
                            roll: e.value,
                            delay: Duration(milliseconds: 300 + 1200 * i),
                            mine: e.key == widget.me,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 28),
                  Text(
                    l10n.teamsAre,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.us} : ${team(myTeam).map(label).join(' & ')}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${l10n.them} : ${team(myTeam.opponent).map(label).join(' & ')}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.tapToContinue,
                    style: const TextStyle(color: Colors.white38),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One player's die, tumbling in after [delay].
class _Roll extends StatelessWidget {
  const _Roll({
    required this.name,
    required this.roll,
    required this.delay,
    required this.mine,
  });

  final String name;
  final int roll;
  final Duration delay;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final total = motion(context, delay + const Duration(milliseconds: 600));
    final start = total == Duration.zero
        ? 0.0
        : delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final k = ((t - start) / (1 - start)).clamp(0.0, 1.0);
        return Opacity(
          opacity: k,
          child: Transform.rotate(angle: (1 - k) * 6.0, child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _faces[(roll - 1).clamp(0, 5)],
            style: TextStyle(
              fontSize: 44,
              color: mine ? Colors.amber : Colors.white,
            ),
          ),
          Text(
            name,
            style: TextStyle(
              color: mine ? Colors.amber : Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
