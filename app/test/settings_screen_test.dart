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
    await tester.scrollUntilVisible(find.text('Difficulté'), 200);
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

    await tester.scrollUntilVisible(find.text('Rapide'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rapide'));
    await tester.pumpAndSettle();

    expect(settings.settings.speed, GameSpeed.fast);
    expect(controller.botDelay, GameSpeed.fast.botDelay);
    expect(controller.trickPause, GameSpeed.fast.trickPause);
    controller.dispose();
  });

  testWidgets('choosing K Q J changes the court card letters', (tester) async {
    final (controller, settings) = await pumpApp(tester);
    await openMenu(tester);

    await tester.ensureVisible(find.text('K Q J'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('K Q J'));
    await tester.pumpAndSettle();

    expect(settings.settings.cardNotation, CardNotation.english);
    final prefs = await SharedPreferences.getInstance();
    expect(SettingsStore(prefs).load().cardNotation, CardNotation.english);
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

  testWidgets('the end of the settings stays above the navigation bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    // A phone whose navigation bar covers the bottom 48 pixels.
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    final (controller, _) = await pumpApp(tester);
    await openMenu(tester);

    // The list, and so its last item once scrolled, ends above the bar.
    expect(
      tester.getRect(find.byType(ListView)).bottom,
      lessThanOrEqualTo(800 - 48),
    );
    controller.dispose();
  });
}
