import 'dart:math';

import 'package:belote_engine/belote_engine.dart' show Team;
import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

TableController frozen() => TableController(
  game: TableGame(random: Random(5)),
  botDelay: const Duration(days: 1),
);

/// A frozen table where the human has already acted.
TableController started() {
  final game = TableGame(random: Random(5));
  while (!game.isHumanTurn) {
    game.advanceBot();
  }
  game.bid(game.humanBids().first);
  return TableController(game: game, botDelay: const Duration(days: 1));
}

void main() {
  testWidgets('the app opens on the home screen', (tester) async {
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home')), findsOneWidget);
    expect(find.byKey(const Key('hand')), findsNothing);
    expect(find.text('Jouer'), findsOneWidget);
    expect(find.text('Apprendre à jouer'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('"Jouer" (Play) opens the table, back returns home', (
    tester,
  ) async {
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-play')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hand')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOneWidget);
    controller.dispose();
  });

  testWidgets('the tutorial reads page by page to the end', (tester) async {
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-tutorial')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorial')), findsOneWidget);

    await tester.tap(find.byKey(const Key('tutorial-start')));
    await tester.pumpAndSettle();
    expect(find.text('Le but du jeu'), findsWidgets);

    var pages = 1;
    while (find.byKey(const Key('tutorial-next')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('tutorial-next')));
      await tester.pumpAndSettle();
      pages++;
      expect(pages, lessThan(40));
    }
    expect(pages, greaterThanOrEqualTo(17));

    // Last page: back to the contents, then home.
    await tester.tap(find.byKey(const Key('tutorial-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorial')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOneWidget);
    controller.dispose();
  });

  testWidgets('the tutorial is split into chapters, each lesson opens alone', (
    tester,
  ) async {
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-tutorial')));
    await tester.pumpAndSettle();

    for (final chapter in [
      'Les bases',
      'Les enchères',
      'Le jeu de la carte',
      'Le comptage des points',
      'La partie',
    ]) {
      await tester.scrollUntilVisible(find.textContaining(chapter), 200);
      expect(find.textContaining(chapter), findsOneWidget);
    }

    // A lesson of the scoring chapter opens straight on its page.
    final values = find.byKey(const Key('lesson-values'));
    await tester.scrollUntilVisible(values, -200);
    await tester.tap(values);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorial-lessons')), findsOneWidget);
    expect(find.text('La valeur des cartes'), findsOneWidget);
    expect(find.text('Le comptage des points'), findsOneWidget);
    expect(find.textContaining('Valet 20'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('the tutorial also exists in Malagasy', (tester) async {
    final controller = frozen();
    await tester.pumpWidget(
      BeloteGasyApp(controller: controller, initialLocale: const Locale('mg')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-tutorial')));
    await tester.pumpAndSettle();
    expect(find.text('Le but du jeu'), findsNothing);
    expect(find.byKey(const Key('tutorial')), findsOneWidget);
    controller.dispose();
  });

  testWidgets('the dealer is marked by a "D" chip, with no text', (
    tester,
  ) async {
    final controller = frozen();
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dealer-chip')), findsOneWidget);
    expect(find.textContaining('Donneur'), findsNothing);
    controller.dispose();
  });

  group('continuing a game', () {
    testWidgets('a fresh game offers "Jouer", not "Continuer"', (tester) async {
      final controller = frozen();
      await tester.pumpWidget(BeloteGasyApp(controller: controller));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-play')), findsOneWidget);
      expect(find.byKey(const Key('home-continue')), findsNothing);
      controller.dispose();
    });

    testWidgets('a game under way can be continued', (tester) async {
      final controller = started();
      await tester.pumpWidget(BeloteGasyApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-play')), findsNothing);
      expect(find.text('Continuer la partie'), findsOneWidget);
      expect(find.text('Nous 0 – 0 Eux'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home-continue')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hand')), findsOneWidget);
      controller.dispose();
    });

    testWidgets('a new game asks first, then starts over', (tester) async {
      final controller = started();
      final before = controller.game.dealer;
      await tester.pumpWidget(BeloteGasyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home-new-game')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-game-cancel')));
      await tester.pumpAndSettle();
      expect(controller.game.hasProgress, isTrue, reason: 'cancelled');
      expect(find.byKey(const Key('home')), findsOneWidget);

      await tester.tap(find.byKey(const Key('home-new-game')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-game-confirm')));
      await tester.pumpAndSettle();
      expect(controller.game.hasProgress, isFalse);
      expect(controller.game.score(Team.ns), 0);
      expect(controller.game.dealer, isNot(before));
      expect(find.byKey(const Key('hand')), findsOneWidget);
      controller.dispose();
    });

    testWidgets('every move is handed over to be saved', (tester) async {
      var saves = 0;
      final game = TableGame(random: Random(5));
      final controller = TableController(
        game: game,
        botDelay: const Duration(milliseconds: 10),
        onChanged: (_) => saves++,
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (game.isHumanTurn) controller.bid(game.humanBids().first);
      expect(saves, greaterThan(0));
      controller.dispose();
    });
  });

  testWidgets('the table has a button back to the home screen', (tester) async {
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-play')));
    await tester.pumpAndSettle();
    // Open the settings from the table, then go home from the table.
    await tester.tap(find.byKey(const Key('menu-button')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOneWidget);
    expect(find.byKey(const Key('hand')), findsNothing);
    controller.dispose();
  });

  testWidgets('without a home screen, the table has no home button', (
    tester,
  ) async {
    final controller = frozen();
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-button')), findsNothing);
    controller.dispose();
  });
}
