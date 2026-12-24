import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/settings/settings.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

void main() {
  test('the table plays with the requested bot level', () {
    expect(
      TableGame(random: Random(1)).botLevel,
      BotLevel.medium,
      reason: 'default level: Medium',
    );
    expect(
      TableGame(random: Random(1), botLevel: BotLevel.hard).botLevel,
      BotLevel.hard,
    );
  });

  test('the level can change during a match', () {
    final game = TableGame(random: Random(1));
    game.botLevel = BotLevel.easy;
    expect(game.botLevel, BotLevel.easy);
    // The bots keep playing normally.
    while (!game.isHumanTurn && game.advanceBot()) {}
    expect(game.phase, isNot(TablePhase.matchOver));
  });

  test('each difficulty setting maps to a bot level', () {
    expect(Difficulty.easy.botLevel, BotLevel.easy);
    expect(Difficulty.medium.botLevel, BotLevel.medium);
    expect(Difficulty.hard.botLevel, BotLevel.hard);
  });

  testWidgets('choosing "Difficile" (Hard) in the settings changes the bots', (
    tester,
  ) async {
    final controller = TableController(
      game: TableGame(random: Random(1)),
      botDelay: const Duration(days: 1),
    );
    final settings = SettingsController.inMemory();
    await tester.pumpWidget(
      BeloteGasyApp(
        showHome: false,
        controller: controller,
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('menu-button')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Difficile'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Difficile'));
    await tester.pumpAndSettle();

    expect(controller.game.botLevel, BotLevel.hard);
    controller.dispose();
  });
}
