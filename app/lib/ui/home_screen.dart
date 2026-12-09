import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../settings/settings.dart';

/// Home screen: play, learn, settings.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onPlay,
    required this.onFriends,
    required this.onLearn,
    required this.onSettings,
    required this.onToggleLanguage,
    this.resume,
    this.onNewGame,
  });

  /// The scores of the game against the bots that can be continued, or
  /// `null` if there is none: "Play" then starts a game.
  final ({int us, int them})? resume;

  /// Starts a new game instead of the one under way.
  final VoidCallback? onNewGame;

  final VoidCallback onPlay;
  final VoidCallback onFriends;
  final VoidCallback onLearn;
  final VoidCallback onSettings;
  final VoidCallback onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final felt = SettingsScope.of(context).settings.tableColor.color;
    const button = Size(260, 52);
    return Scaffold(
      key: const Key('home'),
      backgroundColor: Color.lerp(felt, Colors.black, 0.45),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: 1.0,
            colors: [
              Color.lerp(felt, Colors.white, 0.18)!,
              felt,
              Color.lerp(felt, Colors.black, 0.5)!,
            ],
            stops: const [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  key: const Key('language-toggle'),
                  onPressed: onToggleLanguage,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text(l10n.languageCode),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Image.asset(
                          'assets/icon/icon.png',
                          width: 150,
                          height: 150,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.appTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.homeSubtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (resume case final score?) ...[
                        FilledButton(
                          key: const Key('home-continue'),
                          onPressed: onPlay,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(260, 64),
                            backgroundColor: const Color(0xFFFFC107),
                            foregroundColor: Colors.black,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.play_arrow_rounded, size: 28),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.continueGame,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    l10n.resumeScore(score.us, score.them),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          key: const Key('home-new-game'),
                          onPressed: onNewGame,
                          style: FilledButton.styleFrom(
                            minimumSize: button,
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            textStyle: const TextStyle(fontSize: 17),
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(l10n.newMatch),
                        ),
                      ] else
                        FilledButton.icon(
                          key: const Key('home-play'),
                          onPressed: onPlay,
                          style: FilledButton.styleFrom(
                            minimumSize: button,
                            backgroundColor: const Color(0xFFFFC107),
                            foregroundColor: Colors.black,
                            textStyle: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 28),
                          label: Text(l10n.play),
                        ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        key: const Key('home-friends'),
                        onPressed: onFriends,
                        style: FilledButton.styleFrom(
                          minimumSize: button,
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          textStyle: const TextStyle(fontSize: 17),
                        ),
                        icon: const Icon(Icons.groups),
                        label: Text(l10n.playWithFriends),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        key: const Key('home-tutorial'),
                        onPressed: onLearn,
                        style: OutlinedButton.styleFrom(
                          minimumSize: button,
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          textStyle: const TextStyle(fontSize: 17),
                        ),
                        icon: const Icon(Icons.school_outlined),
                        label: Text(l10n.learn),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        key: const Key('home-settings'),
                        onPressed: onSettings,
                        style: TextButton.styleFrom(
                          minimumSize: button,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(l10n.settingsTitle),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
