import 'dart:math';
import 'dart:ui' show AccessibilityFeatures;

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/hand_sort.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

import 'small_screen_test.dart' show drive;

class _NoAnimations implements AccessibilityFeatures {
  @override
  bool get disableAnimations => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => false;
}

/// A table stopped just before a bot's move, in the middle of a trick.
TableController beforeBotPlay() {
  final controller = TableController(
    game: TableGame(random: Random(8)),
    botDelay: const Duration(days: 1),
  );
  drive(
    controller.game,
    (g) =>
        g.phase == TablePhase.playing &&
        !g.isHumanTurn &&
        g.play!.currentTrick.plays.isNotEmpty,
  );
  return controller;
}

void main() {
  testWidgets('a played card arrives from its player\'s side', (tester) async {
    final controller = beforeBotPlay();
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    final seat = controller.game.currentSeat!;
    controller.game.advanceBot();
    controller.refresh();
    await tester.pump();

    final card = find.descendant(
      of: find.byKey(Key('trick-${seat.name}')),
      matching: find.byType(PlayingCardView),
    );
    final start = tester.getCenter(card);
    await tester.pumpAndSettle();
    final end = tester.getCenter(card);

    expect(start, isNot(end), reason: 'the card must move');
    final travel = start - end;
    switch (seat) {
      case Seat.west:
        expect(travel.dx, lessThan(0), reason: 'comes from the left');
      case Seat.east:
        expect(travel.dx, greaterThan(0), reason: 'comes from the right');
      case Seat.north:
        expect(travel.dy, lessThan(0), reason: 'comes from the top');
      case Seat.south:
        expect(travel.dy, greaterThan(0), reason: 'comes from the bottom');
    }
    controller.dispose();
  });

  testWidgets('if the phone disables animations, the card is placed directly', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = _NoAnimations();
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final controller = beforeBotPlay();
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    final seat = controller.game.currentSeat!;
    controller.game.advanceBot();
    controller.refresh();
    await tester.pump();
    final card = find.descendant(
      of: find.byKey(Key('trick-${seat.name}')),
      matching: find.byType(PlayingCardView),
    );
    final start = tester.getCenter(card);
    await tester.pumpAndSettle();

    expect(tester.getCenter(card), start);
    controller.dispose();
  });

  testWidgets('the card that wins the trick is highlighted', (tester) async {
    final controller = TableController(
      game: TableGame(random: Random(8)),
      botDelay: const Duration(days: 1),
    );
    drive(
      controller.game,
      (g) =>
          g.phase == TablePhase.playing &&
          g.play!.currentTrick.plays.isEmpty &&
          g.trickOnTable.length == 4,
    );
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('trick-winner')), findsOneWidget);
    final winner = controller.game.play!.completedTricks.last.winner;
    expect(
      find.descendant(
        of: find.byKey(Key('trick-${winner.name}')),
        matching: find.byKey(const Key('trick-winner')),
      ),
      findsOneWidget,
    );
    controller.dispose();
  });

  testWidgets('the hand\'s cards arrive one by one at the start of a deal', (
    tester,
  ) async {
    final controller = TableController(
      game: TableGame(random: Random(1)),
      botDelay: const Duration(days: 1),
    );
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );

    // The hand is shown sorted (default setting).
    final hand = sortHand(
      controller.game.humanHand,
      controller.game.contract?.mode,
    );
    Finder slot(int i) =>
        find.byKey(Key('hand-${hand[i].suit.name}-${hand[i].rank.name}'));
    final first = slot(0);
    final last = slot(4);
    expect(first, findsOneWidget);
    expect(last, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    final firstOpacity = tester
        .widget<Opacity>(
          find.descendant(of: first, matching: find.byType(Opacity)).first,
        )
        .opacity;
    final lastOpacity = tester
        .widget<Opacity>(
          find.descendant(of: last, matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(
      firstOpacity,
      greaterThan(lastOpacity),
      reason: 'the first card appears before the last',
    );

    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      final opacity = tester
          .widget<Opacity>(
            find.descendant(of: slot(i), matching: find.byType(Opacity)).first,
          )
          .opacity;
      expect(opacity, 1.0);
    }
    controller.dispose();
  });
}
