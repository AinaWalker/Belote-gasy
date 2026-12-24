import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Card;
import 'package:material_ui/material_ui.dart' as material show Card;
import 'package:belote_engine/belote_engine.dart';

import '../game/table_model.dart';
import '../game/hand_sort.dart';
import '../game/table_game.dart';
import 'playing_card.dart';
import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';
import 'dealer_chip.dart';
import 'labels.dart';
import 'master_strike.dart';
import 'motion.dart';

/// The game table: the human at the bottom, their partner at the top.
class TableScreen extends StatelessWidget {
  const TableScreen({
    super.key,
    required this.controller,
    required this.onToggleLanguage,
    required this.onOpenMenu,
    this.onHome,
  });

  final TableSession controller;

  /// Goes back to the home screen; no button when `null`.
  final VoidCallback? onHome;

  /// Switches between French and Malagasy.
  final VoidCallback onToggleLanguage;

  /// Opens the settings menu.
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context).settings;
    final felt = settings.tableColor.color;
    return Scaffold(
      backgroundColor: Color.lerp(felt, Colors.black, 0.45),
      body: DecoratedBox(
        // Felt: lighter in the middle, as under a lamp.
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: 0.95,
            colors: [
              Color.lerp(felt, Colors.white, 0.18)!,
              felt,
              Color.lerp(felt, Colors.black, 0.45)!,
            ],
            stops: const [0, 0.6, 1],
          ),
        ),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final game = controller.game;
              return Column(
                children: [
                  _ScoreBar(
                    game: game,
                    onToggleLanguage: onToggleLanguage,
                    onOpenMenu: onOpenMenu,
                    onHome: onHome,
                  ),
                  Expanded(
                    // A playable card dragged from the hand is played when
                    // dropped anywhere on the table.
                    child: DragTarget<Card>(
                      onWillAcceptWithDetails: (details) =>
                          game.phase == TablePhase.playing &&
                          game.isHumanTurn &&
                          game.humanPlays().contains(details.data),
                      onAcceptWithDetails: (details) =>
                          controller.playCard(details.data),
                      builder: (context, candidates, _) => Stack(
                        children: [
                          _Table(game: game, dropHint: candidates.isNotEmpty),
                          if (game.phase == TablePhase.dealOver)
                            _DealSummaryPanel(
                              game: game,
                              onNext: controller.nextDeal,
                            ),
                          if (game.phase == TablePhase.matchOver)
                            _MatchOverPanel(
                              game: game,
                              onNewMatch: controller.newMatch,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (game.phase == TablePhase.bidding && game.isHumanTurn)
                    _BidPanel(actions: game.humanBids(), onBid: controller.bid),
                  _Hand(game: game, onPlay: controller.playCard),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.game,
    required this.onToggleLanguage,
    required this.onOpenMenu,
    this.onHome,
  });

  final TableModel game;
  final VoidCallback onToggleLanguage;
  final VoidCallback onOpenMenu;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contract = game.contract;
    const label = TextStyle(color: Colors.white70, fontSize: 12);
    const value = TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );
    return Container(
      color: Colors.black26,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          if (onHome != null)
            IconButton(
              key: const Key('home-button'),
              tooltip: l10n.backHome,
              onPressed: onHome,
              color: Colors.white,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left_rounded, size: 30),
            ),
          Column(
            children: [
              Text(l10n.us, style: label),
              _AnimatedScore(game.score(Team.ns), style: value),
            ],
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              Text(l10n.them, style: label),
              _AnimatedScore(game.score(Team.ew), style: value),
            ],
          ),
          const SizedBox(width: 8),
          // The contract takes the remaining space and is cut off if it runs out.
          Expanded(
            child: contract == null
                ? const SizedBox()
                : Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        contractLabel(l10n, contract),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          Text('/ ${game.target}', style: label),
          Tooltip(
            message: l10n.languageTooltip,
            child: TextButton(
              key: const Key('language-toggle'),
              onPressed: onToggleLanguage,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(40, 36),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(l10n.languageCode),
            ),
          ),
          IconButton(
            key: const Key('menu-button'),
            tooltip: l10n.menu,
            onPressed: onOpenMenu,
            color: Colors.white,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.menu),
          ),
        ],
      ),
    );
  }
}

const _slotHeight = 82.0;
const _trickHeight = 230.0;

class _Table extends StatelessWidget {
  const _Table({required this.game, this.dropHint = false});

  final TableModel game;

  /// A playable card is dragged over the table: outline where it will land.
  final bool dropHint;

  @override
  Widget build(BuildContext context) {
    final trick = {for (final p in game.trickOnTable) p.seat: p.card};
    // Finished trick still shown: highlight the winning card.
    final winner = game.trickWinner;
    final master = game.masterCard;
    Widget slot(Seat seat) {
      final card = trick[seat];
      Widget? child;
      if (card != null) {
        Widget face = PlayingCardView(card);
        if (seat == game.human && card == master) {
          face = MasterStrike(child: face);
        } else if (seat == winner) {
          face = WinnerGlow(key: const Key('trick-winner'), child: face);
        }
        child = CardFlyIn(
          key: ValueKey(card),
          from: seatOrigin(seat),
          child: face,
        );
      }
      if (child == null && dropHint && seat == game.human) {
        child = DecoratedBox(
          key: const Key('drop-hint'),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white70, width: 2),
          ),
        );
      }
      return SizedBox(
        key: Key('trick-${seat.name}'),
        width: 56,
        height: _slotHeight,
        child: child,
      );
    }

    return ImpactShake(
      trigger: master,
      // The shaken table is moved as is, without being repainted.
      child: RepaintBoundary(
        child: Stack(
          children: [
            // The table cracks under a master card.
            if (master != null)
              Positioned.fill(
                child: KeyedSubtree(
                  key: ValueKey(master),
                  child: TableCrack(
                    key: const Key('table-crack'),
                    // Centre of South's slot in the trick.
                    origin: const Offset(0, _trickHeight / 2 - _slotHeight / 2),
                    seed: master.hashCode,
                  ),
                ),
              ),
            Align(
              alignment: Alignment.topCenter,
              child: _Opponent(game: game, seat: Seat.north),
            ),
            // The side opponents sit above the trick so they don't overlap it on a
            // narrow phone.
            Align(
              alignment: const Alignment(-1, -0.55),
              child: _Opponent(game: game, seat: Seat.west),
            ),
            Align(
              alignment: const Alignment(1, -0.55),
              child: _Opponent(game: game, seat: Seat.east),
            ),
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: 180,
                height: _trickHeight,
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topCenter,
                      child: slot(Seat.north),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: slot(Seat.west),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: slot(Seat.east),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: slot(Seat.south),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _SeatLabel(game: game, seat: Seat.south),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatLabel extends StatelessWidget {
  const _SeatLabel({required this.game, required this.seat});

  final TableModel game;
  final Seat seat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bid = game.phase == TablePhase.bidding ? game.lastBids[seat] : null;
    final active = game.currentSeat == seat;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: active ? Colors.amber : Colors.black38,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    seat == game.human
                        ? seatName(l10n, seat)
                        : game.nameOf(seat) ?? seatName(l10n, seat),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? Colors.black : Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (active && game.deadline != null) ...[
                  const SizedBox(width: 4),
                  TurnTimer(
                    key: const Key('turn-timer'),
                    deadline: game.deadline!,
                  ),
                ],
                if (game.dealer == seat) ...[
                  const SizedBox(width: 4),
                  const DealerChip(key: Key('dealer-chip'), size: 16),
                ],
              ],
            ),
          ),
          // The player's last bid pops in with a small bounce.
          AnimatedSwitcher(
            duration: motion(context, const Duration(milliseconds: 250)),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: child,
            ),
            child: bid == null
                ? const SizedBox.shrink()
                : Padding(
                    key: ValueKey(bid),
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      bidLabel(l10n, bid),
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Opponent extends StatelessWidget {
  const _Opponent({required this.game, required this.seat});

  final TableModel game;
  final Seat seat;

  @override
  Widget build(BuildContext context) {
    final count = game.handSize(seat);
    const backWidth = 28.0, step = 6.0;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The box takes the fan's exact size: no clipped edge.
          SizedBox(
            key: Key('fan-${seat.name}'),
            height: backWidth * 1.45,
            width: count == 0 ? 0 : backWidth + step * (count - 1),
            child: Stack(
              children: [
                for (var i = 0; i < count; i++)
                  Positioned(
                    left: step * i,
                    child: CardBack(
                      width: backWidth,
                      color: SettingsScope.of(context).settings.cardBack.color,
                    ),
                  ),
              ],
            ),
          ),
          _SeatLabel(game: game, seat: seat),
        ],
      ),
    );
  }
}

class _Hand extends StatelessWidget {
  const _Hand({required this.game, required this.onPlay});

  final TableModel game;
  final void Function(Card) onPlay;

  @override
  Widget build(BuildContext context) {
    final sort = SettingsScope.of(context).settings.sortHand;
    final hand = sort
        ? sortHand(game.humanHand, game.contract?.mode)
        : game.humanHand;
    final playable = game.humanPlays().toSet();
    final playing = game.phase == TablePhase.playing && game.isHumanTurn;
    return Container(
      key: const Key('hand'),
      height: 112,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Cards overlap to fit the width of a phone.
          const width = 56.0;
          final step = hand.length <= 1
              ? width
              : ((constraints.maxWidth - width) / (hand.length - 1)).clamp(
                  18.0,
                  width + 4,
                );
          return SizedBox(
            width: width + step * (hand.length - 1),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomLeft,
              children: [
                for (var i = 0; i < hand.length; i++)
                  Positioned(
                    // Each card keeps its identity when another one is played.
                    key: ValueKey(hand[i]),
                    left: step * i,
                    bottom: 0,
                    child: GestureDetector(
                      key: Key(
                        'hand-${hand[i].suit.name}-${hand[i].rank.name}',
                      ),
                      onTap: playable.contains(hand[i])
                          ? () => onPlay(hand[i])
                          : null,
                      child: DealIn(
                        index: i,
                        child: _HandCard(
                          card: hand[i],
                          playing: playing,
                          playable: playable.contains(hand[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A card of the hand. While it is the human's turn, a playable card can
/// also be dragged onto the table.
class _HandCard extends StatelessWidget {
  const _HandCard({
    required this.card,
    required this.playing,
    required this.playable,
  });

  final Card card;
  final bool playing;
  final bool playable;

  @override
  Widget build(BuildContext context) {
    final face = PlayingCardView(
      card,
      dimmed: playing && !playable,
      raised: playing && playable,
    );
    if (!playing || !playable) return face;
    return Draggable<Card>(
      data: card,
      // The card follows the finger by its centre.
      dragAnchorStrategy: (draggable, context, position) =>
          const Offset(28, 40),
      feedback: Transform.scale(
        scale: 1.1,
        child: PlayingCardView(card, raised: true),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: face),
      child: face,
    );
  }
}

class _BidPanel extends StatelessWidget {
  const _BidPanel({required this.actions, required this.onBid});

  final List<BidAction> actions;
  final void Function(BidAction) onBid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('bid-panel'),
      width: double.infinity,
      color: Colors.black38,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.yourBid,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final action in actions)
                FilledButton(
                  onPressed: () => onBid(action),
                  style: action is Accept
                      ? FilledButton.styleFrom(
                          backgroundColor: Colors.amber[700],
                        )
                      : null,
                  child: Text(bidLabel(l10n, action)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: PopIn(
      child: material.Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

class _DealSummaryPanel extends StatelessWidget {
  const _DealSummaryPanel({required this.game, required this.onNext});

  final TableModel game;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deal = game.lastDeal!;
    final theme = Theme.of(context).textTheme;
    final contract = deal.contract;
    return _Panel(
      key: const Key('deal-summary'),
      children: [
        Text(l10n.dealOver, style: theme.titleLarge),
        const SizedBox(height: 4),
        Text(contractLabel(l10n, contract)),
        if (deal.score.sweepingTeam != null)
          Text(
            '${l10n.sweep} ${teamName(l10n, deal.score.sweepingTeam!)}',
            style: theme.titleMedium,
          ),
        const SizedBox(height: 12),
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          children: [
            TableRow(
              children: [
                const SizedBox(),
                Padding(padding: const EdgeInsets.all(6), child: Text(l10n.us)),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l10n.them),
                ),
              ],
            ),
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l10n.cardPoints),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('${deal.nsCardPoints}'),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('${deal.ewCardPoints}'),
                ),
              ],
            ),
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l10n.matchPoints),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    '+${deal.score.points(Team.ns)}',
                    style: theme.titleMedium,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    '+${deal.score.points(Team.ew)}',
                    style: theme.titleMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onNext, child: Text(l10n.nextDeal)),
      ],
    );
  }
}

class _MatchOverPanel extends StatelessWidget {
  const _MatchOverPanel({required this.game, required this.onNewMatch});

  final TableModel game;
  final VoidCallback onNewMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final won = game.winner == Team.ns;
    return _Panel(
      key: const Key('match-over'),
      children: [
        Text(won ? l10n.youWin : l10n.youLose, style: theme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          '${l10n.us} ${game.score(Team.ns)}'
          ' — ${game.score(Team.ew)} ${l10n.them}',
        ),
        const SizedBox(height: 16),
        if (game.canStartNewMatch)
          FilledButton(onPressed: onNewMatch, child: Text(l10n.newMatch)),
      ],
    );
  }
}

/// The seconds left for the player whose turn it is, as a shrinking ring
/// (R-MP-TIMER-01).
class TurnTimer extends StatefulWidget {
  const TurnTimer({super.key, required this.deadline, this.total = 60});

  /// Local time, in milliseconds since the epoch, when the turn runs out.
  final int deadline;

  /// Length of a turn, in seconds.
  final int total;

  @override
  State<TurnTimer> createState() => _TurnTimerState();
}

class _TurnTimerState extends State<TurnTimer> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left =
        ((widget.deadline - DateTime.now().millisecondsSinceEpoch) / 1000)
            .ceil()
            .clamp(0, widget.total);
    final urgent = left <= 10;
    return SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: left / widget.total,
            strokeWidth: 2.5,
            color: urgent ? Colors.red : Colors.black87,
            backgroundColor: Colors.black12,
          ),
          Text(
            '$left',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: urgent ? Colors.red : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

/// A score that changes with a slight slide.
class _AnimatedScore extends StatelessWidget {
  const _AnimatedScore(this.value, {required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motion(context, const Duration(milliseconds: 350)),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -0.5),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: Text('$value', key: ValueKey(value), style: style),
  );
}
