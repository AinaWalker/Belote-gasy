import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'multiplayer_screens_test.dart' show FakeServices, finish, openFriends;

const _height = 800.0;
const _bar = 48.0;

/// A phone whose navigation bar covers the bottom [_bar] pixels, and whose
/// status bar covers the top 24.
void phoneWithBars(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, _height);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24, bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: _bar);
  addTearDown(tester.view.reset);
}

void expectAboveBar(WidgetTester tester, Finder finder) => expect(
  tester.getRect(finder).bottom,
  lessThanOrEqualTo(_height - _bar),
  reason: '$finder ends under the navigation bar',
);

TableController frozen() => TableController(
  game: TableGame(random: Random(5)),
  botDelay: const Duration(days: 1),
);

void main() {
  testWidgets('home screen', (tester) async {
    phoneWithBars(tester);
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();
    expectAboveBar(tester, find.byKey(const Key('home-settings')));
    controller.dispose();
  });

  testWidgets('table: the hand stays above the bar', (tester) async {
    phoneWithBars(tester);
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-play')));
    await tester.pumpAndSettle();
    expectAboveBar(tester, find.byKey(const Key('hand')));
    controller.dispose();
  });

  testWidgets('tutorial: contents and lessons', (tester) async {
    phoneWithBars(tester);
    final controller = frozen();
    await tester.pumpWidget(BeloteGasyApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-tutorial')));
    await tester.pumpAndSettle();
    expectAboveBar(tester, find.byType(ListView));

    await tester.tap(find.byKey(const Key('tutorial-start')));
    await tester.pumpAndSettle();
    expectAboveBar(tester, find.byKey(const Key('tutorial-next')));
    controller.dispose();
  });

  testWidgets('play with friends: the list of games', (tester) async {
    phoneWithBars(tester);
    await openFriends(tester, FakeServices());
    expectAboveBar(tester, find.byType(ListView));
    await finish(tester);
  });

  testWidgets('play with friends: the lobby', (tester) async {
    phoneWithBars(tester);
    final services = FakeServices();
    await openFriends(tester, services);
    await tester.enterText(find.byKey(const Key('nickname')), 'Aina');
    await tester.pump();
    await tester.tap(find.byKey(const Key('host-game')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lobby')), findsOneWidget);
    expectAboveBar(tester, find.byType(ListView));
    await finish(tester);
  });
}
