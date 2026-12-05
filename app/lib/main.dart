import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'game/table_controller.dart';
import 'game/table_game.dart';
import 'settings/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsController(
    SettingsStore(await SharedPreferences.getInstance()),
  );
  final speed = settings.settings.speed;
  runApp(
    BeloteGasyApp(
      settings: settings,
      controller: TableController(
        game: TableGame(
          random: Random(),
          botLevel: settings.settings.difficulty.botLevel,
        ),
        botDelay: speed.botDelay,
        trickPause: speed.trickPause,
      ),
    ),
  );
}
