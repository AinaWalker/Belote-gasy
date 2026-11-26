import 'dart:math';
import 'dart:ui' show AccessibilityFeatures;

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/hand_sort.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

import 'small_screen_test.dart' show drive;

class _NoAnimations implements AccessibilityFeatures {
  @override
  bool get disableAnimations => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => false;
}

/// Une table arrêtée juste avant le coup d'un robot, en plein pli.
TableController beforeBotPlay() {
  final controller = TableController(
      game: TableGame(random: Random(8)), botDelay: const Duration(days: 1));
  drive(
      controller.game,
      (g) =>
          g.phase == TablePhase.playing &&
          !g.isHumanTurn &&
          g.play!.currentTrick.plays.isNotEmpty);
  return controller;
}

void main() {
  testWidgets('une carte jouée arrive du côté de son joueur', (tester) async {
    final controller = beforeBotPlay();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();

    final seat = controller.game.currentSeat!;
    controller.game.advanceBot();
    controller.refresh();
    await tester.pump();

    final card = find.descendant(
        of: find.byKey(Key('trick-${seat.name}')),
        matching: find.byType(PlayingCardView));
    final start = tester.getCenter(card);
    await tester.pumpAndSettle();
    final end = tester.getCenter(card);

    expect(start, isNot(end), reason: 'la carte doit bouger');
    final travel = start - end;
    switch (seat) {
      case Seat.west:
        expect(travel.dx, lessThan(0), reason: 'vient de la gauche');
      case Seat.east:
        expect(travel.dx, greaterThan(0), reason: 'vient de la droite');
      case Seat.north:
        expect(travel.dy, lessThan(0), reason: 'vient du haut');
      case Seat.south:
        expect(travel.dy, greaterThan(0), reason: 'vient du bas');
    }
    controller.dispose();
  });

  testWidgets(
      'si le téléphone désactive les animations, la carte est posée directement',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = _NoAnimations();
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final controller = beforeBotPlay();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();

    final seat = controller.game.currentSeat!;
    controller.game.advanceBot();
    controller.refresh();
    await tester.pump();
    final card = find.descendant(
        of: find.byKey(Key('trick-${seat.name}')),
        matching: find.byType(PlayingCardView));
    final start = tester.getCenter(card);
    await tester.pumpAndSettle();

    expect(tester.getCenter(card), start);
    controller.dispose();
  });

  testWidgets('la carte qui remporte le pli est mise en valeur',
      (tester) async {
    final controller = TableController(
        game: TableGame(random: Random(8)), botDelay: const Duration(days: 1));
    drive(
        controller.game,
        (g) =>
            g.phase == TablePhase.playing &&
            g.play!.currentTrick.plays.isEmpty &&
            g.trickOnTable.length == 4);
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('trick-winner')), findsOneWidget);
    final winner = controller.game.play!.completedTricks.last.winner;
    expect(
        find.descendant(
            of: find.byKey(Key('trick-${winner.name}')),
            matching: find.byKey(const Key('trick-winner'))),
        findsOneWidget);
    controller.dispose();
  });

  testWidgets('les cartes de la main arrivent une à une en début de donne',
      (tester) async {
    final controller = TableController(
        game: TableGame(random: Random(1)), botDelay: const Duration(days: 1));
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    // La main s'affiche triée (réglage par défaut).
    final hand =
        sortHand(controller.game.humanHand, controller.game.contract?.mode);
    Finder slot(int i) =>
        find.byKey(Key('hand-${hand[i].suit.name}-${hand[i].rank.name}'));
    final first = slot(0);
    final last = slot(4);
    expect(first, findsOneWidget);
    expect(last, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 150));
    final firstOpacity = tester
        .widget<Opacity>(
            find.descendant(of: first, matching: find.byType(Opacity)).first)
        .opacity;
    final lastOpacity = tester
        .widget<Opacity>(
            find.descendant(of: last, matching: find.byType(Opacity)).first)
        .opacity;
    expect(firstOpacity, greaterThan(lastOpacity),
        reason: 'la première carte apparaît avant la dernière');

    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      final opacity = tester
          .widget<Opacity>(find
              .descendant(of: slot(i), matching: find.byType(Opacity))
              .first)
          .opacity;
      expect(opacity, 1.0);
    }
    controller.dispose();
  });
}
