import 'dart:math';
import 'dart:ui' as ui;

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/ui/master_strike.dart';
import 'package:belote_gasy/ui/table_screen.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

void main() {
  testWidgets('les dos de cartes des adversaires ne sont pas coupés',
      (tester) async {
    final controller = TableController(
        game: TableGame(random: Random(3)), botDelay: const Duration(days: 1));
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();

    for (final seat in [Seat.north, Seat.west, Seat.east]) {
      final fan = find.byKey(Key('fan-${seat.name}'));
      expect(fan, findsOneWidget);
      final box = tester.getRect(fan);
      final backs = find.descendant(of: fan, matching: find.byType(CardBack));
      expect(backs, findsWidgets);
      for (final back in backs.evaluate()) {
        final rect = tester.getRect(find.byWidget(back.widget));
        expect(rect.right, lessThanOrEqualTo(box.right + 0.01),
            reason: '${seat.name} : bord droit coupé');
        expect(rect.bottom, lessThanOrEqualTo(box.bottom + 0.01),
            reason: '${seat.name} : bord bas coupé');
      }
    }
    controller.dispose();
  });

  testWidgets("une carte maîtresse jouée par l'humain déclenche l'effet",
      (tester) async {
    // On cherche une partie où l'humain a une carte maîtresse à jouer.
    late TableController controller;
    Card? master;
    for (var seed = 0; seed < 200 && master == null; seed++) {
      controller = TableController(
          game: TableGame(random: Random(seed)),
          botDelay: const Duration(days: 1));
      final game = controller.game;
      while (game.phase != TablePhase.dealOver && master == null) {
        if (game.isHumanTurn && game.phase == TablePhase.playing) {
          master = game.humanPlays().where(game.isMaster).firstOrNull;
          if (master == null) game.playCard(game.humanPlays().first);
        } else if (game.isHumanTurn) {
          game.bid(game.humanBids().first);
        } else if (!game.advanceBot()) {
          break;
        }
      }
      if (master == null) controller.dispose();
    }
    expect(master, isNotNull);

    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();
    expect(find.byType(MasterStrike), findsNothing);

    controller.playCard(master!);
    await tester.pump();
    expect(controller.game.masterCard, master);
    expect(find.byType(MasterStrike), findsOneWidget);
    expect(find.byKey(const Key('table-crack')), findsOneWidget);

    // La carte vole encore vers la table : pas encore de fissure.
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(const Key('crack-paint')), findsNothing,
        reason: 'la table ne se fend qu’au contact de la carte');
    // La carte a touché la table : la fissure apparaît.
    await tester.pump(masterImpactDelay + const Duration(milliseconds: 50));
    expect(find.byKey(const Key('crack-paint')), findsOneWidget);

    // L'effet a une fin : l'écran redevient calme.
    await tester.pumpAndSettle();
    controller.dispose();
  });

  testWidgets("aucun voile sur la table à l'impact, loin de la carte",
      (tester) async {
    late TableController controller;
    Card? master;
    for (var seed = 0; seed < 200 && master == null; seed++) {
      controller = TableController(
          game: TableGame(random: Random(seed)),
          botDelay: const Duration(days: 1));
      final game = controller.game;
      while (game.phase != TablePhase.dealOver && master == null) {
        if (game.isHumanTurn && game.phase == TablePhase.playing) {
          master = game.humanPlays().where(game.isMaster).firstOrNull;
          if (master == null) game.playCard(game.humanPlays().first);
        } else if (game.isHumanTurn) {
          game.bid(game.humanBids().first);
        } else if (!game.advanceBot()) {
          break;
        }
      }
    }
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));
    await tester.pumpAndSettle();

    Future<Color> pixel() async {
      final image =
          await captureImage(tester.element(find.byType(TableScreen)));
      final data = (await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
      // Coin bas gauche de la table, loin du point d'impact.
      final x = 8, y = image.height - 260;
      final i = (y * image.width + x) * 4;
      return Color.fromARGB(
          255, data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
    }

    final before = await pixel();
    controller.playCard(master!);
    await tester.pump();
    // Juste après le contact.
    await tester.pump(masterImpactDelay + const Duration(milliseconds: 40));
    final after = await pixel();
    expect((after.red - before.red).abs(), lessThan(12));
    expect((after.green - before.green).abs(), lessThan(12));
    expect((after.blue - before.blue).abs(), lessThan(12));
    await tester.pumpAndSettle();
    controller.dispose();
  });
}
