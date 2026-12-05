import 'dart:math';

import 'package:belote_gasy/app.dart';
import 'package:belote_gasy/game/hand_sort.dart';
import 'package:belote_gasy/game/table_controller.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:belote_gasy/settings/settings.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

const h = Suit.hearts, s = Suit.spades, d = Suit.diamonds, k = Suit.clubs;
Card c(Suit suit, Rank rank) => Card(suit, rank);

void main() {
  group('hand sorting', () {
    test('no mode: cards grouped by suit, normal order', () {
      final hand = [
        c(h, Rank.seven), c(s, Rank.jack), c(h, Rank.ace), //
        c(s, Rank.nine), c(h, Rank.ten),
      ];
      expect(sortHand(hand, null), [
        c(s, Rank.jack), c(s, Rank.nine), //
        c(h, Rank.ace), c(h, Rank.ten), c(h, Rank.seven),
      ]);
    });

    test('in Colour, the trump suit comes first, in trump order', () {
      final hand = [
        c(s, Rank.ace), c(h, Rank.ace), c(h, Rank.nine), //
        c(h, Rank.jack), c(k, Rank.king),
      ];
      expect(sortHand(hand, GameMode.hearts), [
        c(h, Rank.jack), c(h, Rank.nine), c(h, Rank.ace), //
        c(s, Rank.ace), c(k, Rank.king),
      ]);
    });

    test('in All Trumps, every suit follows the trump order', () {
      final hand = [c(d, Rank.ace), c(d, Rank.nine), c(d, Rank.jack)];
      expect(sortHand(hand, GameMode.allTrumps), [
        c(d, Rank.jack),
        c(d, Rank.nine),
        c(d, Rank.ace),
      ]);
    });

    test('in No Trumps, the Jack stays below the Queen', () {
      final hand = [c(d, Rank.jack), c(d, Rank.queen), c(d, Rank.nine)];
      expect(sortHand(hand, GameMode.noTrumps), [
        c(d, Rank.queen),
        c(d, Rank.jack),
        c(d, Rank.nine),
      ]);
    });

    test('suits alternate black / red when possible', () {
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

    test('the sorted hand holds exactly the same cards', () {
      final deck = Deck.shuffled(Random(1)).cards.take(8).toList();
      final sorted = sortHand(deck, GameMode.clubs);
      expect(sorted.toSet(), deck.toSet());
      expect(sorted.length, deck.length);
    });
  });

  test('"sort my cards" setting: on by default', () {
    expect(AppSettings.defaults.sortHand, isTrue);
    expect(AppSettings.defaults.copyWith(sortHand: false).sortHand, isFalse);
  });

  Future<List<Card>> shownHand(WidgetTester tester, bool sort) async {
    final controller = TableController(
      game: TableGame(random: Random(4)),
      botDelay: const Duration(days: 1),
    );
    await tester.pumpWidget(
      BeloteGasyApp(
        showHome: false,
        controller: controller,
        settings: SettingsController.inMemory(
          AppSettings.defaults.copyWith(sortHand: sort),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hand = controller.game.humanHand;
    final x = {
      for (final card in hand)
        card: tester
            .getTopLeft(
              find.byKey(Key('hand-${card.suit.name}-${card.rank.name}')),
            )
            .dx,
    };
    controller.dispose();
    return [...hand]..sort((a, b) => x[a]!.compareTo(x[b]!));
  }

  testWidgets('the displayed hand is sorted when the setting is on', (
    tester,
  ) async {
    final game = TableGame(random: Random(4));
    final expected = sortHand(game.humanHand, game.contract?.mode);
    expect(await shownHand(tester, true), expected);
  });

  testWidgets('without sorting, the hand keeps the dealing order', (
    tester,
  ) async {
    final game = TableGame(random: Random(4));
    expect(await shownHand(tester, false), game.humanHand);
  });
}
