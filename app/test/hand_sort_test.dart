import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/hand_sort.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/settings/settings.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

const h = Suit.hearts, s = Suit.spades, d = Suit.diamonds, k = Suit.clubs;
Card c(Suit suit, Rank rank) => Card(suit, rank);

void main() {
  group('tri de la main', () {
    test('sans mode : cartes groupées par couleur, ordre normal', () {
      final hand = [
        c(h, Rank.seven), c(s, Rank.jack), c(h, Rank.ace), //
        c(s, Rank.nine), c(h, Rank.ten),
      ];
      expect(sortHand(hand, null), [
        c(s, Rank.jack), c(s, Rank.nine), //
        c(h, Rank.ace), c(h, Rank.ten), c(h, Rank.seven),
      ]);
    });

    test("en Couleur, l'atout passe en premier, dans l'ordre atout", () {
      final hand = [
        c(s, Rank.ace), c(h, Rank.ace), c(h, Rank.nine), //
        c(h, Rank.jack), c(k, Rank.king),
      ];
      expect(sortHand(hand, GameMode.hearts), [
        c(h, Rank.jack), c(h, Rank.nine), c(h, Rank.ace), //
        c(s, Rank.ace), c(k, Rank.king),
      ]);
    });

    test('en Tout Atout, chaque couleur suit l’ordre atout', () {
      final hand = [c(d, Rank.ace), c(d, Rank.nine), c(d, Rank.jack)];
      expect(sortHand(hand, GameMode.allTrumps),
          [c(d, Rank.jack), c(d, Rank.nine), c(d, Rank.ace)]);
    });

    test('en Sans Atout, le Valet reste sous la Dame', () {
      final hand = [c(d, Rank.jack), c(d, Rank.queen), c(d, Rank.nine)];
      expect(sortHand(hand, GameMode.noTrumps),
          [c(d, Rank.queen), c(d, Rank.jack), c(d, Rank.nine)]);
    });

    test('les couleurs alternent noir / rouge quand c’est possible', () {
      final hand = [
        c(k, Rank.ace),
        c(s, Rank.ace),
        c(h, Rank.ace),
        c(d, Rank.ace),
      ];
      final suits = sortHand(hand, null).map((x) => x.suit).toList();
      bool red(Suit x) => x == h || x == d;
      for (var i = 1; i < suits.length; i++) {
        expect(red(suits[i]), isNot(red(suits[i - 1])));
      }
    });

    test('la main triée contient exactement les mêmes cartes', () {
      final deck = Deck.shuffled(Random(1)).cards.take(8).toList();
      final sorted = sortHand(deck, GameMode.clubs);
      expect(sorted.toSet(), deck.toSet());
      expect(sorted.length, deck.length);
    });
  });

  test('réglage « trier mes cartes » : activé par défaut', () {
    expect(AppSettings.defaults.sortHand, isTrue);
    expect(AppSettings.defaults.copyWith(sortHand: false).sortHand, isFalse);
  });

  Future<List<Card>> shownHand(WidgetTester tester, bool sort) async {
    final controller = TableController(
        game: TableGame(random: Random(4)), botDelay: const Duration(days: 1));
    await tester.pumpWidget(BeloteGasyApp(
        showHome: false,
        controller: controller,
        settings: SettingsController.inMemory(
            AppSettings.defaults.copyWith(sortHand: sort))));
    await tester.pumpAndSettle();
    final hand = controller.game.humanHand;
    final x = {
      for (final card in hand)
        card: tester
            .getTopLeft(
                find.byKey(Key('hand-${card.suit.name}-${card.rank.name}')))
            .dx
    };
    controller.dispose();
    return [...hand]..sort((a, b) => x[a]!.compareTo(x[b]!));
  }

  testWidgets('la main affichée est triée quand le réglage est activé',
      (tester) async {
    final game = TableGame(random: Random(4));
    final expected = sortHand(game.humanHand, game.contract?.mode);
    expect(await shownHand(tester, true), expected);
  });

  testWidgets('sans tri, la main garde l’ordre de la donne', (tester) async {
    final game = TableGame(random: Random(4));
    expect(await shownHand(tester, false), game.humanHand);
  });
}
