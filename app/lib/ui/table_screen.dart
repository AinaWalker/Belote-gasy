import 'package:flutter/material.dart' hide Card;
import 'package:flutter/material.dart' as material show Card;
import 'package:giretra_engine/giretra_engine.dart';

import '../game/table_controller.dart';
import '../game/table_game.dart';
import 'playing_card.dart';
import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';
import 'labels.dart';

/// La table de jeu : l'humain est en bas, son partenaire en haut.
class TableScreen extends StatelessWidget {
  const TableScreen(
      {super.key,
      required this.controller,
      required this.onToggleLanguage,
      required this.onOpenMenu});

  final TableController controller;

  /// Bascule entre le français et le malgache.
  final VoidCallback onToggleLanguage;

  /// Ouvre le menu des paramètres.
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context).settings;
    final felt = settings.tableColor.color;
    return Scaffold(
      backgroundColor: Color.lerp(felt, Colors.black, 0.45),
      body: DecoratedBox(
        // Tapis : plus clair au centre, comme sous une lampe.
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
                      onOpenMenu: onOpenMenu),
                  Expanded(
                    child: Stack(
                      children: [
                        _Table(game: game),
                        if (game.phase == TablePhase.dealOver)
                          _DealSummaryPanel(
                              game: game, onNext: controller.nextDeal),
                        if (game.phase == TablePhase.matchOver)
                          _MatchOverPanel(
                              game: game, onNewMatch: controller.newMatch),
                      ],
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
  const _ScoreBar(
      {required this.game,
      required this.onToggleLanguage,
      required this.onOpenMenu});

  final TableGame game;
  final VoidCallback onToggleLanguage;
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contract = game.contract;
    const label = TextStyle(color: Colors.white70, fontSize: 12);
    const value = TextStyle(
        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold);
    return Container(
      color: Colors.black26,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Column(children: [
            Text(l10n.us, style: label),
            Text('${game.match.score(Team.ns)}', style: value),
          ]),
          const SizedBox(width: 10),
          Column(children: [
            Text(l10n.them, style: label),
            Text('${game.match.score(Team.eo)}', style: value),
          ]),
          const SizedBox(width: 8),
          // Le contrat prend la place restante et se coupe si elle manque.
          Expanded(
            child: contract == null
                ? const SizedBox()
                : Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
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
          Text('/ ${game.match.target}', style: label),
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

class _Table extends StatelessWidget {
  const _Table({required this.game});

  final TableGame game;

  @override
  Widget build(BuildContext context) {
    final trick = {for (final p in game.trickOnTable) p.seat: p.card};
    Widget slot(Seat seat) => SizedBox(
          width: 56,
          height: 82,
          child: trick[seat] == null ? null : PlayingCardView(trick[seat]!),
        );
    return Stack(
      children: [
        Align(
            alignment: Alignment.topCenter,
            child: _Opponent(game: game, seat: Seat.north)),
        // Les adversaires de côté sont placés au-dessus du pli pour ne pas
        // le chevaucher sur un téléphone étroit.
        Align(
            alignment: const Alignment(-1, -0.55),
            child: _Opponent(game: game, seat: Seat.west)),
        Align(
            alignment: const Alignment(1, -0.55),
            child: _Opponent(game: game, seat: Seat.east)),
        Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: 180,
            height: 230,
            child: Stack(
              children: [
                Align(alignment: Alignment.topCenter, child: slot(Seat.north)),
                Align(alignment: Alignment.centerLeft, child: slot(Seat.west)),
                Align(alignment: Alignment.centerRight, child: slot(Seat.east)),
                Align(
                    alignment: Alignment.bottomCenter, child: slot(Seat.south)),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _SeatLabel(game: game, seat: Seat.south),
        ),
      ],
    );
  }
}

class _SeatLabel extends StatelessWidget {
  const _SeatLabel({required this.game, required this.seat});

  final TableGame game;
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
            child: Text(
              game.dealer == seat
                  ? '${seatName(l10n, seat)} · ${l10n.dealer}'
                  : seatName(l10n, seat),
              style: TextStyle(
                  color: active ? Colors.black : Colors.white, fontSize: 12),
            ),
          ),
          if (bid != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(bidLabel(l10n, bid),
                  style: const TextStyle(
                      color: Colors.amberAccent, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

class _Opponent extends StatelessWidget {
  const _Opponent({required this.game, required this.seat});

  final TableGame game;
  final Seat seat;

  @override
  Widget build(BuildContext context) {
    final count = game.handSize(seat);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 38,
            width: 26 + 6.0 * (count == 0 ? 0 : count - 1),
            child: Stack(
              children: [
                for (var i = 0; i < count; i++)
                  Positioned(
                      left: 6.0 * i,
                      child: CardBack(
                          width: 28,
                          color: SettingsScope.of(context)
                              .settings
                              .cardBack
                              .color)),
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

  final TableGame game;
  final void Function(Card) onPlay;

  @override
  Widget build(BuildContext context) {
    final hand = game.humanHand;
    final playable = game.humanPlays().toSet();
    final playing = game.phase == TablePhase.playing && game.isHumanTurn;
    return Container(
      key: const Key('hand'),
      height: 112,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.bottomCenter,
      child: LayoutBuilder(builder: (context, constraints) {
        // Les cartes se chevauchent pour tenir sur la largeur d'un téléphone.
        const width = 56.0;
        final step = hand.length <= 1
            ? width
            : ((constraints.maxWidth - width) / (hand.length - 1))
                .clamp(18.0, width + 4);
        return SizedBox(
          width: width + step * (hand.length - 1),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomLeft,
            children: [
              for (var i = 0; i < hand.length; i++)
                Positioned(
                  left: step * i,
                  bottom: 0,
                  child: GestureDetector(
                    key: Key('hand-${hand[i].suit.name}-${hand[i].rank.name}'),
                    onTap: playable.contains(hand[i])
                        ? () => onPlay(hand[i])
                        : null,
                    child: PlayingCardView(
                      hand[i],
                      dimmed: playing && !playable.contains(hand[i]),
                      raised: playing && playable.contains(hand[i]),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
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
          Text(l10n.yourBid,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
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
                          backgroundColor: Colors.amber[700])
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
        child: material.Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      );
}

class _DealSummaryPanel extends StatelessWidget {
  const _DealSummaryPanel({required this.game, required this.onNext});

  final TableGame game;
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
          Text('${l10n.sweep} ${teamName(l10n, deal.score.sweepingTeam!)}',
              style: theme.titleMedium),
        const SizedBox(height: 12),
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          children: [
            TableRow(children: [
              const SizedBox(),
              Padding(padding: const EdgeInsets.all(6), child: Text(l10n.us)),
              Padding(padding: const EdgeInsets.all(6), child: Text(l10n.them)),
            ]),
            TableRow(children: [
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l10n.cardPoints)),
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('${deal.nsCardPoints}')),
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('${deal.eoCardPoints}')),
            ]),
            TableRow(children: [
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l10n.matchPoints)),
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('+${deal.score.points(Team.ns)}',
                      style: theme.titleMedium)),
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('+${deal.score.points(Team.eo)}',
                      style: theme.titleMedium)),
            ]),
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

  final TableGame game;
  final VoidCallback onNewMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final won = game.match.winner == Team.ns;
    return _Panel(
      key: const Key('match-over'),
      children: [
        Text(won ? l10n.youWin : l10n.youLose, style: theme.headlineMedium),
        const SizedBox(height: 8),
        Text('${l10n.us} ${game.match.score(Team.ns)}'
            ' — ${game.match.score(Team.eo)} ${l10n.them}'),
        const SizedBox(height: 16),
        FilledButton(onPressed: onNewMatch, child: Text(l10n.newMatch)),
      ],
    );
  }
}
