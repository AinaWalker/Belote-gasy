import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'game/game_store.dart';
import 'game/table_controller.dart';
import 'game/table_game.dart';
import 'settings/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(SettingsStore(prefs));
  final games = GameStore(prefs);
  final speed = settings.settings.speed;
  final botLevel = settings.settings.difficulty.botLevel;
  final random = Random();
  runApp(
    BeloteGasyApp(
      settings: settings,
      controller: TableController(
        // The game left open last time, if any (decisions.md: saved game).
        game:
            games.load(random: random, botLevel: botLevel) ??
            TableGame(random: random, botLevel: botLevel),
        botDelay: speed.botDelay,
        trickPause: speed.trickPause,
        onChanged: games.save,
      ),
    ),
  );
}
