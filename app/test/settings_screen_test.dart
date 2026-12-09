import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/settings/settings.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(TableController, SettingsController)> pumpApp(
  WidgetTester tester,
) async {
  SharedPreferences.setMockInitialValues({});
  final settings = SettingsController(
    SettingsStore(await SharedPreferences.getInstance()),
  );
  final controller = TableController(
    game: TableGame(random: Random(1)),
    botDelay: const Duration(days: 1),
  );
  await tester.pumpWidget(
    BeloteGasyApp(showHome: false, controller: controller, settings: settings),
  );
  return (controller, settings);
}

Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('menu-button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the menu button opens the settings', (tester) async {
    final (controller, _) = await pumpApp(tester);
    await openMenu(tester);

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Couleur du tapis'), findsOneWidget);
    expect(find.text('Difficulté'), findsOneWidget);
    expect(find.text('Vitesse de jeu'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('choosing a felt colour changes and saves it', (tester) async {
    final (controller, settings) = await pumpApp(tester);
    await openMenu(tester);

    await tester.tap(find.byKey(const Key('table-color-blue')));
    await tester.pumpAndSettle();

    expect(settings.settings.tableColor, TableColor.blue);
    final prefs = await SharedPreferences.getInstance();
    expect(SettingsStore(prefs).load().tableColor, TableColor.blue);
    controller.dispose();
  });

  testWidgets('the chosen speed applies to the bots', (tester) async {
    final (controller, settings) = await pumpApp(tester);
    await openMenu(tester);

    await tester.ensureVisible(find.text('Rapide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rapide'));
    await tester.pumpAndSettle();

    expect(settings.settings.speed, GameSpeed.fast);
    expect(controller.botDelay, GameSpeed.fast.botDelay);
    expect(controller.trickPause, GameSpeed.fast.trickPause);
    controller.dispose();
  });

  testWidgets('choosing Malagasy translates the interface', (tester) async {
    final (controller, settings) = await pumpApp(tester);
    await openMenu(tester);

    await tester.scrollUntilVisible(find.text('Malagasy'), 200);
    await tester.tap(find.text('Malagasy'));
    await tester.pumpAndSettle();
    expect(find.text('Fandrindrana'), findsOneWidget);
    expect(settings.settings.languageCode, 'mg');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Namana'), findsOneWidget);
    controller.dispose();
  });
}
