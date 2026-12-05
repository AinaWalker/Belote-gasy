import 'dart:math';
import 'dart:ui' as ui;

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/ui/master_strike.dart';
import 'package:belote_gasy/ui/table_screen.dart';
import 'package:belote_gasy/ui/playing_card.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

void main() {
  testWidgets('the opponents\' card backs are not clipped', (tester) async {
    final controller = TableController(
      game: TableGame(random: Random(3)),
      botDelay: const Duration(days: 1),
    );
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    for (final seat in [Seat.north, Seat.west, Seat.east]) {
      final fan = find.byKey(Key('fan-${seat.name}'));
      expect(fan, findsOneWidget);
      final box = tester.getRect(fan);
      final backs = find.descendant(of: fan, matching: find.byType(CardBack));
      expect(backs, findsWidgets);
      for (final back in backs.evaluate()) {
        final rect = tester.getRect(find.byWidget(back.widget));
        expect(
          rect.right,
          lessThanOrEqualTo(box.right + 0.01),
          reason: '${seat.name}: right edge clipped',
        );
        expect(
          rect.bottom,
          lessThanOrEqualTo(box.bottom + 0.01),
          reason: '${seat.name}: bottom edge clipped',
        );
      }
    }
    controller.dispose();
  });

  testWidgets('a master card played by the human triggers the effect', (
    tester,
  ) async {
    // Find a game where the human has a master card to play.
    late TableController controller;
    Card? master;
    for (var seed = 0; seed < 200 && master == null; seed++) {
      controller = TableController(
        game: TableGame(random: Random(seed)),
        botDelay: const Duration(days: 1),
      );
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

    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MasterStrike), findsNothing);

    controller.playCard(master!);
    await tester.pump();
    expect(controller.game.masterCard, master);
    expect(find.byType(MasterStrike), findsOneWidget);
    expect(find.byKey(const Key('table-crack')), findsOneWidget);

    // The card is still flying to the table: no crack yet.
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      find.byKey(const Key('crack-paint')),
      findsNothing,
      reason: 'the table only cracks when the card touches it',
    );
    // The card has touched the table: the crack appears.
    await tester.pump(masterImpactDelay + const Duration(milliseconds: 50));
    expect(find.byKey(const Key('crack-paint')), findsOneWidget);

    // The effect ends: the screen calms down.
    await tester.pumpAndSettle();
    controller.dispose();
  });

  testWidgets('no veil over the table at impact, away from the card', (
    tester,
  ) async {
    late TableController controller;
    Card? master;
    for (var seed = 0; seed < 200 && master == null; seed++) {
      controller = TableController(
        game: TableGame(random: Random(seed)),
        botDelay: const Duration(days: 1),
      );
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
    await tester.pumpWidget(
      BeloteGasyApp(showHome: false, controller: controller),
    );
    await tester.pumpAndSettle();

    Future<Color> pixel() async {
      final image = await captureImage(
        tester.element(find.byType(TableScreen)),
      );
      final data = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      // Bottom-left corner of the table, far from the impact point.
      final x = 8, y = image.height - 260;
      final i = (y * image.width + x) * 4;
      return Color.fromARGB(
        255,
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
    }

    final before = await pixel();
    controller.playCard(master!);
    await tester.pump();
    // Just after contact.
    await tester.pump(masterImpactDelay + const Duration(milliseconds: 40));
    final after = await pixel();
    expect(((after.r - before.r).abs() * 255), lessThan(12));
    expect(((after.g - before.g).abs() * 255), lessThan(12));
    expect(((after.b - before.b).abs() * 255), lessThan(12));
    await tester.pumpAndSettle();
    controller.dispose();
  });
}
