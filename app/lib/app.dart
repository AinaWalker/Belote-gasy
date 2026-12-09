import 'package:material_ui/material_ui.dart';
import 'package:belote_engine/belote_engine.dart' show Team;

import 'game/table_controller.dart';
import 'game/table_game.dart';
import 'l10n/gen/app_localizations.dart';
import 'l10n/malagasy_fallback.dart';
import 'settings/settings.dart';
import 'multiplayer/services.dart';
import 'ui/friends_screen.dart';
import 'ui/home_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/table_screen.dart';
import 'ui/tutorial_screen.dart';

class BeloteGasyApp extends StatefulWidget {
  const BeloteGasyApp({
    super.key,
    required this.controller,
    this.settings,
    this.initialLocale,
    this.showHome = true,
    this.services = const WifiServices(),
  });

  /// The network behind "Play with friends" (replaced in tests).
  final MultiplayerServices services;

  /// Opens on the home screen (otherwise straight on the table).
  final bool showHome;

  final TableController controller;

  /// Saved settings. Default: in-memory settings (tests, previews).
  final SettingsController? settings;

  /// Language forced at start-up, when no language setting exists.
  final Locale? initialLocale;

  @override
  State<BeloteGasyApp> createState() => _BeloteGasyAppState();
}

class _BeloteGasyAppState extends State<BeloteGasyApp> {
  late final SettingsController _settings =
      widget.settings ??
      SettingsController.inMemory(
        AppSettings.defaults.copyWith(
          languageCode: widget.initialLocale?.languageCode,
        ),
      );

  @override
  void initState() {
    super.initState();
    _applyPace();
    _settings.addListener(_applyPace);
  }

  @override
  void dispose() {
    _settings.removeListener(_applyPace);
    super.dispose();
  }

  /// The "game speed" and "difficulty" settings apply to the bots.
  void _applyPace() {
    widget.controller.game.botLevel = _settings.settings.difficulty.botLevel;
    final speed = _settings.settings.speed;
    if (widget.controller.botDelay == speed.botDelay &&
        widget.controller.trickPause == speed.trickPause) {
      return;
    }
    // Tests freeze the bots with a very long delay: keep it as long as the
    // speed has not been changed in the settings.
    if (widget.settings == null && speed == AppSettings.defaults.speed) return;
    widget.controller.setPace(
      botDelay: speed.botDelay,
      trickPause: speed.trickPause,
    );
  }

  void _toggleLanguage(Locale current) {
    _settings.update(
      _settings.settings.copyWith(
        languageCode: current.languageCode == 'mg' ? 'fr' : 'mg',
      ),
    );
  }

  void _push(BuildContext context, WidgetBuilder builder) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));

  Widget _table() => Builder(
    builder: (context) => TableScreen(
      controller: widget.controller,
      onToggleLanguage: () => _toggleLanguage(Localizations.localeOf(context)),
      onOpenMenu: () => _push(context, (_) => const SettingsScreen()),
      onHome: widget.showHome
          ? () => Navigator.of(context).popUntil((route) => route.isFirst)
          : null,
    ),
  );

  /// The game against the bots that can be continued, if any.
  ({int us, int them})? _resume() {
    final game = widget.controller.game;
    if (!game.hasProgress || game.phase == TablePhase.matchOver) return null;
    return (us: game.score(Team.ns), them: game.score(Team.ew));
  }

  void _play(BuildContext context) {
    // A finished match: "Play" starts the next one.
    if (widget.controller.game.phase == TablePhase.matchOver) {
      widget.controller.newMatch();
    }
    _push(context, (_) => _table());
  }

  Future<void> _newGame(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newGameConfirmTitle),
        content: Text(l10n.newGameConfirmBody),
        actions: [
          TextButton(
            key: const Key('new-game-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('new-game-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.newMatch),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    widget.controller.newMatch();
    _push(context, (_) => _table());
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, _) {
          final code = _settings.settings.languageCode;
          return MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            locale: code == null ? null : Locale(code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              ...malagasyFallbackDelegates,
            ],
            localeResolutionCallback: (device, supported) {
              for (final locale in supported) {
                if (locale.languageCode == device?.languageCode) return locale;
              }
              return const Locale('fr');
            },
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1B5E20),
              ),
              useMaterial3: true,
            ),
            home: Builder(
              builder: (context) => widget.showHome
                  ? ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) => HomeScreen(
                        resume: _resume(),
                        onNewGame: () => _newGame(context),
                        onPlay: () => _play(context),
                        onFriends: () => _push(
                          context,
                          (_) => FriendsScreen(services: widget.services),
                        ),
                        onLearn: () =>
                            _push(context, (_) => const TutorialScreen()),
                        onSettings: () =>
                            _push(context, (_) => const SettingsScreen()),
                        onToggleLanguage: () =>
                            _toggleLanguage(Localizations.localeOf(context)),
                      ),
                    )
                  : _table(),
            ),
          );
        },
      ),
    );
  }
}
