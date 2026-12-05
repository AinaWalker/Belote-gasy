import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

TableController frozen() => TableController(
  game: TableGame(random: Random(5)),
  botDelay: const Duration(days: 1),
);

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
    expect(find.text('Le but du jeu'), findsOneWidget);

    var pages = 1;
    while (find.byKey(const Key('tutorial-next')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('tutorial-next')));
      await tester.pumpAndSettle();
      pages++;
      expect(pages, lessThan(20));
    }
    expect(pages, greaterThanOrEqualTo(6));

    // Last page: close the tutorial.
    await tester.tap(find.byKey(const Key('tutorial-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOneWidget);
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
}
