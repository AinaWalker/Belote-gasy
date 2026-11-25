import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

TableController controllerFor(int seed) => TableController(
      game: TableGame(random: Random(seed)),
      botDelay: Duration.zero,
      trickPause: Duration.zero,
    );

Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
  expect(done(), isTrue, reason: 'condition jamais atteinte');
}

Finder handCards() => find.descendant(
    of: find.byKey(const Key('hand')), matching: find.byType(GestureDetector));

Key cardKey(Card card) => Key('hand-${card.suit.name}-${card.rank.name}');

/// Avance la donne sans l'interface jusqu'à [until], puis rafraîchit l'écran.
void driveGame(TableController controller, bool Function(TableGame) until) {
  final game = controller.game;
  while (!until(game)) {
    if (game.isHumanTurn) {
      game.phase == TablePhase.bidding
          ? game.bid(game.humanBids().first)
          : game.playCard(game.humanPlays().first);
    } else if (!game.advanceBot()) {
      break;
    }
  }
}

void main() {
  testWidgets('affiche la table, le score et les 5 cartes de la main',
      (tester) async {
    final controller = controllerFor(1);
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    expect(find.text('Nous'), findsOneWidget);
    expect(find.text('Eux'), findsOneWidget);
    expect(find.text('Partenaire'), findsOneWidget);
    expect(handCards(), findsNWidgets(5));
    controller.dispose();
  });

  testWidgets("les robots jouent jusqu'à mon tour, puis je choisis une enchère",
      (tester) async {
    final controller = controllerFor(4);
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await pumpUntil(tester, () => controller.game.isHumanTurn);

    expect(find.byKey(const Key('bid-panel')), findsOneWidget);
    final options = find.descendant(
        of: find.byKey(const Key('bid-panel')),
        matching: find.byType(FilledButton));
    expect(options, findsWidgets);
    await tester.tap(options.first);
    await tester.pump();

    expect(controller.game.lastBids[Seat.south], isNotNull);
    controller.dispose();
  });

  testWidgets('je joue une carte autorisée en la touchant', (tester) async {
    final controller = controllerFor(8);
    driveGame(
        controller,
        (g) =>
            g.phase != TablePhase.bidding &&
            (g.isHumanTurn || g.currentSeat == null));
    controller.refresh();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle(); // les cartes ont fini d'arriver
    expect(controller.game.isHumanTurn, isTrue);

    final before = controller.game.humanHand.length;
    final card = controller.game.humanPlays().first;
    await tester.tap(find.byKey(cardKey(card)));
    await tester.pump();

    expect(controller.game.humanHand, hasLength(before - 1));
    controller.dispose();
  });

  testWidgets('une carte interdite ne se joue pas', (tester) async {
    final controller = controllerFor(8);
    driveGame(controller, (g) {
      if (g.phase != TablePhase.playing || !g.isHumanTurn) return false;
      return g.humanPlays().length < g.humanHand.length;
    });
    controller.refresh();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle(); // les cartes ont fini d'arriver
    final game = controller.game;
    expect(game.phase, TablePhase.playing);
    expect(game.isHumanTurn, isTrue);

    final forbidden =
        game.humanHand.firstWhere((c) => !game.humanPlays().contains(c));
    final before = game.humanHand.length;
    await tester.tap(find.byKey(cardKey(forbidden)), warnIfMissed: false);
    await tester.pump();

    expect(game.humanHand, hasLength(before));
    controller.dispose();
  });

  testWidgets('fin de donne : décompte puis donne suivante', (tester) async {
    final controller = controllerFor(11);
    driveGame(controller, (g) => g.phase == TablePhase.dealOver);
    controller.refresh();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    expect(find.byKey(const Key('deal-summary')), findsOneWidget);
    await tester.tap(find.text('Donne suivante'));
    await tester.pump();

    expect(controller.game.phase, TablePhase.bidding);
    controller.dispose();
  });

  testWidgets('fin de partie : vainqueur puis nouvelle partie', (tester) async {
    final controller = controllerFor(21);
    final game = controller.game;
    while (game.phase != TablePhase.matchOver) {
      driveGame(
          controller,
          (g) =>
              g.phase == TablePhase.dealOver ||
              g.phase == TablePhase.matchOver);
      if (game.phase == TablePhase.dealOver) game.nextDeal();
    }
    controller.refresh();
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    expect(find.byKey(const Key('match-over')), findsOneWidget);
    await tester.tap(find.text('Nouvelle partie'));
    await tester.pump();

    expect(game.phase, TablePhase.bidding);
    controller.dispose();
  });
}
