import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const s = Seat.south, w = Seat.west, n = Seat.north, e = Seat.east;

/// Une donne en cours de jeu, avec des mains choisies.
/// Donneur Est : Sud entame le premier pli.
PlayPhase phaseWith(GameMode mode, Map<Seat, String> hands) => PlayPhase.start(
      dealer: e,
      mode: mode,
      hands: {for (final e in hands.entries) e.key: cards(e.value)},
    );

PlayPhase playAll(PlayPhase phase, String played) {
  for (final card in cards(played)) {
    phase = phase.play(phase.currentSeat, card);
  }
  return phase;
}

/// Mains complètes de 8 cartes pour les tests de jeu.
const hands = {
  s: '♠A ♠7 ♥A ♥7 ♦A ♦7 ♣A ♣7',
  w: '♠10 ♠8 ♥10 ♥8 ♦10 ♦8 ♣10 ♣8',
  n: '♠R ♠9 ♥R ♥9 ♦R ♦9 ♣R ♣9',
  e: '♠D ♠V ♥D ♥V ♦D ♦V ♣D ♣V',
};

void main() {
  group('tous les niveaux ne jouent que des coups permis', () {
    for (final level in BotLevel.values) {
      test('$level : 30 parties complètes sans coup interdit', () {
        final random = Random(level.index);
        for (var i = 0; i < 30; i++) {
          final result = playMatch(
            random: random,
            levels: {for (final seat in Seat.values) seat: level},
          );
          expect(result.winner, isNotNull);
        }
      });
    }
  });

  group('jeu de la carte (Moyen et Difficile)', () {
    for (final level in [BotLevel.medium, BotLevel.hard]) {
      final bot = Bot.forLevel(level, Random(1));

      test('$level : partenaire maître en dernier, on lui donne des points',
          () {
        // Sans Atout. Ouest entame... non : Sud entame ♠7, Ouest ♠8,
        // Nord (partenaire de Sud) ♠R. Est est dernier et son partenaire
        // Ouest ne gagne pas : ce cas est testé plus bas.
        // Ici : Sud ♠A (maître), Ouest ♠10, Nord est 3e, Est 4e.
        // On prend la place d'Est, dernier, partenaire Ouest… on veut le
        // partenaire maître : Ouest entame ? Donneur Est => Sud entame.
        // Sud ♠7, Ouest ♠10 (maître), Nord ♠9, Est (partenaire d'Ouest)
        // doit fournir ♠ : ♠D (3 pts) ou ♠V (2 pts) -> il donne ♠D.
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♠7 ♠10 ♠9');
        expect(phase.currentSeat, e);
        expect(bot.chooseCard(phase), c('♠D'));
      });

      test('$level : dernier à jouer, il gagne le pli au moindre coût', () {
        // Sans Atout. Sud ♥7, Ouest ♥8, Nord ♥9 ; Est a ♥D et ♥V, aucun ne
        // bat… on prend un cas où Est peut gagner : Sud ♣7, Ouest ♣8,
        // Nord ♣9 : Est a ♣D (bat) et ♣V (bat, moins cher) -> ♣V.
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♣7 ♣8 ♣9');
        expect(bot.chooseCard(phase), c('♣V'));
      });

      test('$level : sans espoir de gagner, il garde ses points', () {
        // Sans Atout. Sud ♦A (imbattable), Ouest doit fournir ♦10 ou ♦8 :
        // il ne peut pas gagner -> ♦8 (0 pt) plutôt que ♦10.
        final phase = playAll(phaseWith(GameMode.noTrumps, hands), '♦A');
        expect(phase.currentSeat, w);
        expect(bot.chooseCard(phase), c('♦8'));
      });

      test('$level : en entame, il joue un As maître', () {
        // Sans Atout, Sud entame avec 4 As en main : il entame un As.
        final phase = phaseWith(GameMode.noTrumps, hands);
        expect(bot.chooseCard(phase).rank, Rank.ace);
      });
    }
  });

  group('enchères (Moyen et Difficile)', () {
    for (final level in [BotLevel.medium, BotLevel.hard]) {
      final bot = Bot.forLevel(level, Random(1));

      test('$level : le premier à parler annonce toujours', () {
        final negotiation = Negotiation.start(dealer: e);
        final action = bot.chooseBid(negotiation, cards('♣7 ♦8 ♥7 ♠8 ♣8'));
        expect(action, isA<Announce>());
      });

      test('$level : avec V, 9, A de Cœur, il annonce Cœur ou mieux', () {
        final negotiation =
            Negotiation.start(dealer: e).apply(Announce(s, GameMode.clubs));
        final action = bot.chooseBid(negotiation, cards('♥V ♥9 ♥A ♠7 ♦8'));
        expect(action, isA<Announce>());
        expect(
            (action as Announce).mode.isHigherThan(GameMode.diamonds), isTrue);
      });

      test('$level : avec une main faible, il dit Bonne', () {
        final negotiation =
            Negotiation.start(dealer: e).apply(Announce(s, GameMode.spades));
        final action = bot.chooseBid(negotiation, cards('♣7 ♦8 ♥7 ♠8 ♣8'));
        expect(action, isA<Accept>());
      });
    }
  });

  group('paliers de difficulté', () {
    double winRate(BotLevel strong, BotLevel weak, int matches, int seed) {
      final random = Random(seed);
      var wins = 0;
      for (var i = 0; i < matches; i++) {
        final result = playMatch(random: random, levels: {
          s: strong,
          n: strong,
          w: weak,
          e: weak,
        });
        if (result.winner == Team.ns) wins++;
      }
      return wins / matches;
    }

    test('Moyen bat nettement Facile', () {
      expect(
          winRate(BotLevel.medium, BotLevel.easy, 150, 7), greaterThan(0.65));
    });

    test('Difficile bat nettement Facile', () {
      expect(winRate(BotLevel.hard, BotLevel.easy, 150, 8), greaterThan(0.7));
    });

    test('Difficile fait au moins jeu égal avec Moyen', () {
      expect(winRate(BotLevel.hard, BotLevel.medium, 200, 9), greaterThan(0.5));
    });
  });
}
