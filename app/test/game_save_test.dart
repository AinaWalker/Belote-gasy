import 'dart:convert';
import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:belote_gasy/game/game_store.dart';
import 'package:belote_gasy/game/table_game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One step: the human's first allowed action, or a bot move.
void step(TableGame game) {
  if (game.isHumanTurn) {
    if (game.phase == TablePhase.bidding) {
      game.bid(game.humanBids().first);
    } else {
      game.playCard(game.humanPlays().first);
    }
  } else {
    game.advanceBot();
  }
}

void playDeal(TableGame game) {
  var steps = 0;
  while (game.phase == TablePhase.bidding || game.phase == TablePhase.playing) {
    expect(steps++, lessThan(1000));
    step(game);
  }
}

/// Saves [game] through JSON text, as on the phone, and reads it back.
TableGame reload(TableGame game) => TableGame.fromJson(
  jsonDecode(jsonEncode(game.toJson())) as Map<String, Object?>,
  random: Random(99),
);

/// Everything the table shows must survive a reload.
void expectSameTable(TableGame a, TableGame b) {
  expect(b.phase, a.phase);
  expect(b.dealer, a.dealer);
  expect(b.currentSeat, a.currentSeat);
  expect(b.humanHand, a.humanHand);
  for (final seat in Seat.values) {
    expect(b.handSize(seat), a.handSize(seat), reason: seat.name);
  }
  expect(b.lastBids, a.lastBids);
  expect(b.contract?.mode, a.contract?.mode);
  expect(b.contract?.multiplier, a.contract?.multiplier);
  expect(
    b.trickOnTable.map((p) => (p.seat, p.card)).toList(),
    a.trickOnTable.map((p) => (p.seat, p.card)).toList(),
  );
  for (final team in Team.values) {
    expect(b.score(team), a.score(team), reason: team.name);
  }
  expect(b.target, a.target);
  expect(b.winner, a.winner);
  expect(b.hasProgress, a.hasProgress);
}

void main() {
  group('saving a solo game', () {
    test('a game reloads identically at every step of a deal', () {
      final game = TableGame(random: Random(1));
      var steps = 0;
      while (game.phase == TablePhase.bidding ||
          game.phase == TablePhase.playing) {
        expectSameTable(game, reload(game));
        step(game);
        expect(steps++, lessThan(1000));
      }
      expectSameTable(game, reload(game));
    });

    test('the scores of earlier deals are kept', () {
      final game = TableGame(random: Random(7));
      for (var i = 0; i < 3 && game.phase != TablePhase.matchOver; i++) {
        playDeal(game);
        if (game.phase == TablePhase.dealOver) game.nextDeal();
      }
      final copy = reload(game);
      expectSameTable(game, copy);

      // And the copy plays on like the original.
      while (game.isHumanTurn == false && game.currentSeat != null) {
        game.advanceBot();
        copy.advanceBot();
      }
      expect(copy.currentSeat, game.currentSeat);
    });

    test('a finished deal reloads with its summary', () {
      final game = TableGame(random: Random(3));
      playDeal(game);
      final copy = reload(game);
      expectSameTable(game, copy);
      expect(
        copy.lastDeal?.score.points(Team.ns),
        game.lastDeal!.score.points(Team.ns),
      );
      if (copy.phase == TablePhase.dealOver) copy.nextDeal();
    });

    test('a finished match reloads as finished', () {
      final game = TableGame(random: Random(21));
      var deals = 0;
      while (game.phase != TablePhase.matchOver) {
        playDeal(game);
        if (game.phase == TablePhase.dealOver) game.nextDeal();
        expect(deals++, lessThan(100));
      }
      final copy = reload(game);
      expect(copy.phase, TablePhase.matchOver);
      expect(copy.winner, game.winner);
    });

    test('a saved game that cannot be replayed is rejected', () {
      final json = TableGame(random: Random(1)).toJson();
      expect(
        () => TableGame.fromJson({
          ...json,
          'deck': ['HJ'],
        }, random: Random(1)),
        throwsFormatException,
      );
      expect(
        () => TableGame.fromJson({
          ...json,
          'actions': [
            {'s': 'S', 'card': 'HJ'},
          ],
        }, random: Random(1)),
        throwsFormatException,
      );
      expect(
        () => TableGame.fromJson({'v': 1}, random: Random(1)),
        throwsFormatException,
      );
    });
  });

  group('progress', () {
    test('a new game has no progress, even after the bots speak', () {
      final game = TableGame(random: Random(5));
      while (!game.isHumanTurn) {
        game.advanceBot();
      }
      expect(game.hasProgress, isFalse);
    });

    test('the human acting makes progress', () {
      final game = TableGame(random: Random(5));
      while (!game.isHumanTurn) {
        game.advanceBot();
      }
      game.bid(game.humanBids().first);
      expect(game.hasProgress, isTrue);
    });

    test('a new match clears the progress', () {
      final game = TableGame(random: Random(5));
      playDeal(game);
      expect(game.hasProgress, isTrue);
      game.newMatch();
      expect(game.hasProgress, isFalse);
      expect(game.score(Team.ns), 0);
    });
  });

  group('game store', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('saves then loads the game', () async {
      final store = GameStore(await SharedPreferences.getInstance());
      expect(store.load(random: Random(1)), isNull);

      final game = TableGame(random: Random(2));
      playDeal(game);
      await store.save(game);

      final again = GameStore(await SharedPreferences.getInstance());
      final loaded = again.load(random: Random(1));
      expect(loaded, isNotNull);
      expectSameTable(game, loaded!);
    });

    test('a damaged save is ignored', () async {
      SharedPreferences.setMockInitialValues({'soloGame': '{not json'});
      final store = GameStore(await SharedPreferences.getInstance());
      expect(store.load(random: Random(1)), isNull);
    });

    test('the bot level is applied to the loaded game', () async {
      final store = GameStore(await SharedPreferences.getInstance());
      await store.save(TableGame(random: Random(2)));
      final loaded = store.load(random: Random(1), botLevel: BotLevel.hard);
      expect(loaded!.botLevel, BotLevel.hard);
    });
  });
}
