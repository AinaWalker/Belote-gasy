import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/settings/settings.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

void main() {
  test('la table joue avec le niveau de robots demandé', () {
    expect(TableGame(random: Random(1)).botLevel, BotLevel.medium,
        reason: 'niveau par défaut : Moyen');
    expect(TableGame(random: Random(1), botLevel: BotLevel.hard).botLevel,
        BotLevel.hard);
  });

  test('on peut changer de niveau en cours de partie', () {
    final game = TableGame(random: Random(1));
    game.botLevel = BotLevel.easy;
    expect(game.botLevel, BotLevel.easy);
    // Les robots continuent de jouer normalement.
    while (!game.isHumanTurn && game.advanceBot()) {}
    expect(game.phase, isNot(TablePhase.matchOver));
  });

  test('chaque réglage de difficulté correspond à un niveau de robot', () {
    expect(Difficulty.easy.botLevel, BotLevel.easy);
    expect(Difficulty.medium.botLevel, BotLevel.medium);
    expect(Difficulty.hard.botLevel, BotLevel.hard);
  });

  testWidgets('choisir « Difficile » dans les paramètres change les robots',
      (tester) async {
    final controller = TableController(
        game: TableGame(random: Random(1)), botDelay: const Duration(days: 1));
    final settings = SettingsController.inMemory();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller, settings: settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Difficile'));
    await tester.pumpAndSettle();

    expect(controller.game.botLevel, BotLevel.hard);
    controller.dispose();
  });
}
