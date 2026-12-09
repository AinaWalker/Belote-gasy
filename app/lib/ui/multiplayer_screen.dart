import 'package:belote_engine/belote_engine.dart' show BotLevel;
import 'package:material_ui/material_ui.dart';

import '../game/remote_session.dart';
import '../l10n/gen/app_localizations.dart';
import '../multiplayer/services.dart';
import '../settings/settings.dart';
import 'dice_reveal.dart';
import 'settings_screen.dart';
import 'table_screen.dart';

/// A multiplayer game from the lobby to the end: waiting room, dice for the
/// teams, then the usual table, all driven by the host's messages.
class MultiplayerScreen extends StatefulWidget {
  const MultiplayerScreen({super.key, required this.session, this.hosted});

  final RemoteTableSession session;

  /// The room this phone hosts, if it is the creator's phone.
  final HostedGame? hosted;

  @override
  State<MultiplayerScreen> createState() => _MultiplayerScreenState();
}

class _MultiplayerScreenState extends State<MultiplayerScreen> {
  bool _diceShown = false;
  bool _leaving = false;

  RemoteTableSession get _session => widget.session;

  @override
  void dispose() {
    _session.dispose();
    widget.hosted?.stop();
    super.dispose();
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    _session.leave();
    Navigator.of(context).pop();
  }

  void _toggleLanguage() {
    final settings = SettingsScope.of(context);
    final current = Localizations.localeOf(context).languageCode;
    settings.update(
      settings.settings.copyWith(languageCode: current == 'mg' ? 'fr' : 'mg'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, _) => Stack(
          children: [
            Positioned.fill(child: _stageView(context)),
            if (_session.reconnecting) const _ReconnectingBanner(),
          ],
        ),
      ),
    );
  }

  Widget _stageView(BuildContext context) {
    final dice = _session.dice;
    switch (_session.stage) {
      case SessionStage.closed:
        return _ClosedView(session: _session, onBack: _leave);
      case SessionStage.playing when dice != null && !_diceShown:
        return DiceReveal(
          dice: dice,
          me: _session.nick,
          onDone: () => setState(() => _diceShown = true),
        );
      case SessionStage.playing:
        return TableScreen(
          controller: _session,
          onToggleLanguage: _toggleLanguage,
          onOpenMenu: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        );
      case SessionStage.connecting || SessionStage.lobby:
        return _LobbyView(
          session: _session,
          hosted: widget.hosted,
          onLeave: _leave,
        );
    }
  }
}

/// Shown while a guest's phone gets back into the game after a drop.
class _ReconnectingBanner extends StatelessWidget {
  const _ReconnectingBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      key: const Key('reconnecting'),
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Material(
          color: Colors.orange.shade800,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).reconnecting,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LobbyView extends StatelessWidget {
  const _LobbyView({
    required this.session,
    required this.hosted,
    required this.onLeave,
  });

  final RemoteTableSession session;
  final HostedGame? hosted;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final room = session.room;
    final players = room?.players ?? const [];
    final me = players.where((p) => p.nick == session.nick).firstOrNull;
    final allReady = players.every((p) => p.ready);
    final addresses = hosted?.addresses ?? const <String>[];
    return Scaffold(
      key: const Key('lobby'),
      appBar: AppBar(
        title: Text(l10n.lobbyTitle),
        leading: IconButton(
          key: const Key('leave'),
          tooltip: l10n.leaveGame,
          icon: const Icon(Icons.close),
          onPressed: onLeave,
        ),
      ),
      body: room == null
          ? const Center(child: CircularProgressIndicator())
          // Keeps the buttons at the end above the navigation bar.
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (addresses.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          l10n.hostAddress(addresses.join('  /  ')),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                  for (final player in players)
                    ListTile(
                      key: Key('player-${player.nick}'),
                      leading: const Icon(Icons.person),
                      title: Text(
                        player.nick == room.creator
                            ? '${player.nick} · ${l10n.creatorBadge}'
                            : player.nick,
                      ),
                      trailing: Chip(
                        label: Text(
                          player.ready ? l10n.readyLabel : l10n.notReadyLabel,
                        ),
                        backgroundColor: player.ready
                            ? Colors.green.shade100
                            : null,
                      ),
                    ),
                  for (var i = players.length; i < 4; i++)
                    ListTile(
                      leading: const Icon(Icons.smart_toy_outlined),
                      title: Text(l10n.emptySeatBot),
                    ),
                  const Divider(height: 32),
                  if (session.isCreator) ...[
                    Text(
                      l10n.difficultyLabel,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (level, name) in [
                          (BotLevel.easy, l10n.difficultyEasy),
                          (BotLevel.medium, l10n.difficultyMedium),
                          (BotLevel.hard, l10n.difficultyHard),
                        ])
                          ChoiceChip(
                            label: Text(name),
                            selected: room.difficulty == level,
                            onSelected: (_) => session.setDifficulty(level),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.teamsAre, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ChoiceChip(
                          key: const Key('partner-dice'),
                          avatar: const Icon(Icons.casino, size: 18),
                          label: Text(l10n.teamsByDice),
                          selected: room.partner == null,
                          onSelected: (_) => session.setPartner(null),
                        ),
                        for (final player in players)
                          if (player.nick != room.creator)
                            ChoiceChip(
                              key: Key('partner-${player.nick}'),
                              avatar: const Icon(Icons.handshake, size: 18),
                              label: Text(l10n.partnerWith(player.nick)),
                              selected: room.partner == player.nick,
                              onSelected: (_) =>
                                  session.setPartner(player.nick),
                            ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('start-game'),
                      onPressed: allReady ? session.start : null,
                      icon: const Icon(Icons.casino),
                      label: Text(l10n.startGame),
                    ),
                    if (!allReady)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.waitingForReady,
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ] else ...[
                    Text(
                      room.partner == null
                          ? '${l10n.teamsAre} : ${l10n.teamsByDice}'
                          : '${l10n.teamsAre} : '
                                '${l10n.partnersAre(room.creator, room.partner!)}',
                      key: const Key('teams-info'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const Key('ready-switch'),
                      title: Text(l10n.iAmReady),
                      value: me?.ready ?? false,
                      onChanged: session.setReady,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _ClosedView extends StatelessWidget {
  const _ClosedView({required this.session, required this.onBack});

  final RemoteTableSession session;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = switch (session.errorCode ?? session.closedReason) {
      'nick' => l10n.nicknameTaken,
      'full' => l10n.gameFull,
      'started' => l10n.gameStarted,
      'hostLeft' => l10n.hostLeftMessage,
      _ => l10n.connectionLostMessage,
    };
    return Scaffold(
      key: const Key('closed'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(onPressed: onBack, child: Text(l10n.backHome)),
            ],
          ),
        ),
      ),
    );
  }
}
