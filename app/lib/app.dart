import 'package:flutter/material.dart';

import 'game/table_controller.dart';
import 'l10n/gen/app_localizations.dart';
import 'l10n/malagasy_fallback.dart';
import 'settings/settings.dart';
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
  });

  /// Ouvre l'écran d'accueil (sinon directement la table).
  final bool showHome;

  final TableController controller;

  /// Réglages enregistrés. Par défaut : réglages en mémoire (tests, aperçus).
  final SettingsController? settings;

  /// Langue imposée au démarrage, si aucun réglage de langue n'existe.
  final Locale? initialLocale;

  @override
  State<BeloteGasyApp> createState() => _BeloteGasyAppState();
}

class _BeloteGasyAppState extends State<BeloteGasyApp> {
  late final SettingsController _settings = widget.settings ??
      SettingsController.inMemory(AppSettings.defaults
          .copyWith(languageCode: widget.initialLocale?.languageCode));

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

  /// Les réglages « vitesse de jeu » et « difficulté » s'appliquent aux robots.
  void _applyPace() {
    widget.controller.game.botLevel = _settings.settings.difficulty.botLevel;
    final speed = _settings.settings.speed;
    if (widget.controller.botDelay == speed.botDelay &&
        widget.controller.trickPause == speed.trickPause) {
      return;
    }
    // Les tests figent les robots avec un très long délai : on le respecte
    // tant que la vitesse n'a pas été changée dans les paramètres.
    if (widget.settings == null && speed == AppSettings.defaults.speed) return;
    widget.controller
        .setPace(botDelay: speed.botDelay, trickPause: speed.trickPause);
  }

  void _toggleLanguage(Locale current) {
    _settings.update(_settings.settings
        .copyWith(languageCode: current.languageCode == 'mg' ? 'fr' : 'mg'));
  }

  void _push(BuildContext context, WidgetBuilder builder) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));

  Widget _table() => Builder(
        builder: (context) => TableScreen(
          controller: widget.controller,
          onToggleLanguage: () =>
              _toggleLanguage(Localizations.localeOf(context)),
          onOpenMenu: () => _push(context, (_) => const SettingsScreen()),
        ),
      );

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
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
              useMaterial3: true,
            ),
            home: Builder(
              builder: (context) => widget.showHome
                  ? HomeScreen(
                      onPlay: () => _push(context, (_) => _table()),
                      onLearn: () =>
                          _push(context, (_) => const TutorialScreen()),
                      onSettings: () =>
                          _push(context, (_) => const SettingsScreen()),
                      onToggleLanguage: () =>
                          _toggleLanguage(Localizations.localeOf(context)),
                    )
                  : _table(),
            ),
          );
        },
      ),
    );
  }
}
