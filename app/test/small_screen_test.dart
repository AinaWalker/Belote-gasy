import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

void drive(TableGame g, bool Function(TableGame) until) {
  while (!until(g)) {
    if (g.isHumanTurn) {
      g.phase == TablePhase.bidding
          ? g.bid(g.humanBids().first)
          : g.playCard(g.humanPlays().first);
    } else if (!g.advanceBot()) {
      break;
    }
  }
}

/// A seed that gives a redoubled contract taken by the opponents: the
/// longest contract label.
int seedWithLongContract() {
  for (var seed = 0; ; seed++) {
    // "Easy" bots: only they double and redouble at random.
    final g = TableGame(random: Random(seed), botLevel: BotLevel.easy);
    drive(g, (g) => g.phase != TablePhase.bidding);
    if (g.contract?.multiplier == Multiplier.redoubled &&
        g.contract?.announcer == Team.ew) {
      return seed;
    }
  }
}

void main() {
  for (final locale in const [Locale('fr'), Locale('mg')]) {
    testWidgets('small phone (360 × 760), ${locale.languageCode}: '
        'nothing overflows with a long contract', (tester) async {
      tester.view.physicalSize = const Size(720, 1520);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final controller = TableController(
        game: TableGame(
          random: Random(seedWithLongContract()),
          botLevel: BotLevel.easy,
        ),
        botDelay: const Duration(days: 1),
      );
      drive(
        controller.game,
        (g) => g.phase == TablePhase.playing && g.trickOnTable.length >= 3,
      );
      await tester.pumpWidget(
        BeloteGasyApp(
          showHome: false,
          controller: controller,
          initialLocale: locale,
        ),
      );

      expect(tester.takeException(), isNull);
      controller.dispose();
    });
  }
}
