import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/l10n/gen/app_localizations.dart';
import 'package:belote_gasy/ui/labels.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

Set<String> arbKeys(String file) =>
    (jsonDecode(File('lib/l10n/$file').readAsStringSync())
            as Map<String, dynamic>)
        .keys
        .where((k) => !k.startsWith('@'))
        .toSet();

TableController controllerFor(int seed) => TableController(
      game: TableGame(random: Random(seed)),
      botDelay: const Duration(days: 1),
    );

void main() {
  test('Malagasy translates exactly the same texts as French', () {
    expect(arbKeys('app_mg.arb'), arbKeys('app_fr.arb'));
  });

  test('modes and bids are named in each language', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final mg = lookupAppLocalizations(const Locale('mg'));
    expect(modeName(fr, GameMode.hearts), 'Cœur');
    expect(modeName(mg, GameMode.hearts), 'Kera');
    expect(modeName(mg, GameMode.clubs), 'Trefla');
    expect(bidLabel(mg, const Accept(Seat.south)), 'Bonne');
    expect(bidLabel(fr, const Double(Seat.west, GameMode.spades)),
        'Contré (Pique)');
  });

  testWidgets('the interface shows in Malagasy', (tester) async {
    final controller = controllerFor(1);
    await tester.pumpWidget(BeloteGasyApp(
        showHome: false,
        controller: controller,
        initialLocale: const Locale('mg')));

    expect(find.text('Namana'), findsOneWidget);
    expect(find.text('Isika'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('French is the default language', (tester) async {
    final controller = controllerFor(1);
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    expect(find.text('Partenaire'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('the language button switches between French and Malagasy',
      (tester) async {
    final controller = controllerFor(1);
    await tester
        .pumpWidget(BeloteGasyApp(showHome: false, controller: controller));

    await tester.tap(find.byKey(const Key('language-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Namana'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Partenaire'), findsOneWidget);
    controller.dispose();
  });
}
