import 'dart:math';

import '../card.dart';
import '../card_values.dart';
import '../game_mode.dart';
import '../negotiation.dart';
import '../play.dart';
import 'card_memory.dart';
import 'hand_evaluation.dart';

/// Niveaux de difficulté des joueurs automatiques.
enum BotLevel { easy, medium, hard }

/// Un joueur automatique.
abstract class Bot {
  /// Le joueur du niveau demandé.
  factory Bot.forLevel(BotLevel level, Random random) => switch (level) {
        BotLevel.easy => RandomBot(random),
        BotLevel.medium => HeuristicBot(random, memory: false),
        BotLevel.hard => HeuristicBot(random, memory: true),
      };

  /// Prise de parole pendant la négociation, avec les 5 cartes en main.
  BidAction chooseBid(Negotiation negotiation, List<Card> hand);

  /// Carte à jouer pour le joueur dont c'est le tour.
  Card chooseCard(PlayPhase play);
}

/// Facile : un coup permis au hasard ; dit « Bonne » deux fois sur trois.
class RandomBot implements Bot {
  RandomBot(this._random);

  final Random _random;

  @override
  BidAction chooseBid(Negotiation negotiation, List<Card> hand) {
    final actions = negotiation.validActions();
    final accept = actions.whereType<Accept>();
    if (accept.isNotEmpty && _random.nextInt(3) > 0) return accept.first;
    return actions[_random.nextInt(actions.length)];
  }

  @override
  Card chooseCard(PlayPhase play) {
    final cards = play.validPlays();
    return cards[_random.nextInt(cards.length)];
  }
}

/// Moyen et Difficile : évaluation de la main, jeu économe.
/// Avec [memory], le joueur retient les cartes tombées (Difficile).
class HeuristicBot implements Bot {
  HeuristicBot(this._random, {required this.memory});

  // ignore: unused_field
  final Random _random;

  /// Retient les cartes jouées et les couleurs manquantes des autres joueurs.
  final bool memory;

  // ---------------------------------------------------------------- enchères

  @override
  BidAction chooseBid(Negotiation negotiation, List<Card> hand) {
    final actions = negotiation.validActions();
    final announces = actions.whereType<Announce>().toList();
    final accept = actions.whereType<Accept>().firstOrNull;

    Announce? best;
    var bestRatio = 0.0;
    for (final a in announces) {
      final ratio = handStrength(hand, a.mode) / bidThreshold(a.mode);
      if (ratio > bestRatio ||
          (ratio == bestRatio &&
              best != null &&
              a.mode.isHigherThan(best.mode))) {
        best = a;
        bestRatio = ratio;
      }
    }
    if (best != null && (bestRatio >= 1 || accept == null)) return best;
    if (accept != null) return accept;
    // Rien d'autre de permis (cas théorique) : première action possible.
    return actions.first;
  }

  // ------------------------------------------------------------------- jeu

  @override
  Card chooseCard(PlayPhase play) {
    final legal = play.validPlays();
    if (legal.length == 1) return legal.single;
    final trick = play.currentTrick;
    if (trick.isEmpty) return _lead(play, legal);

    final mode = play.mode;
    final seat = play.currentSeat;
    final lead = trick.leadSuit!;
    final winning = trick.currentWinner(mode)!;
    final isLast = trick.plays.length == 3;
    final partnerWinning = winning.seat.team == seat.team;

    if (partnerWinning) {
      if (isLast || _partnerIsSafe(play, winning)) {
        return _richest(legal, mode);
      }
      return _cheapest(legal, mode);
    }

    final beating = legal
        .where((card) => compareCards(card, winning.card, lead, mode) > 0)
        .toList();
    if (beating.isEmpty) return _cheapest(legal, mode);
    if (isLast) return _cheapest(beating, mode);

    if (memory) {
      // Gagner avec une carte que personne ne pourra battre.
      final safe = beating
          .where((card) => _isUnbeatable(play, card, trick.plays.length))
          .toList();
      if (safe.isNotEmpty) return _cheapest(safe, mode);
    }
    // Sans certitude : prendre si le pli vaut quelque chose.
    final value = trick.plays.fold<int>(0, (s, p) => s + p.card.points(mode));
    if (value >= 10) return _strongest(beating, mode);
    return _cheapest(legal, mode);
  }

  Card _lead(PlayPhase play, List<Card> legal) {
    final mode = play.mode;
    final seat = play.currentSeat;
    final known = memory ? CardMemory.from(play) : null;

    // Difficile : l'équipe qui a pris fait tomber les atouts avec un atout maître.
    final trump = mode.trumpSuit;
    if (known != null && trump != null) {
      final trumps = legal.where((c) => c.suit == trump).toList();
      final masters = trumps.where((c) => known.isMaster(c, mode)).toList();
      final othersHaveTrump = known.opponentsMayHave(seat, trump);
      if (masters.isNotEmpty && othersHaveTrump && trumps.length >= 2) {
        return _strongest(masters, mode);
      }
    }

    // Une carte maîtresse hors atout : elle remporte le pli.
    final masters = legal.where((c) {
      if (c.suit == trump) return false;
      return known != null ? known.isMaster(c, mode) : _isTopRank(c, mode);
    }).toList();
    if (masters.isNotEmpty) return _richest(masters, mode);

    // Sinon : une petite carte, de préférence hors atout.
    final nonTrump = legal.where((c) => c.suit != trump).toList();
    return _cheapest(nonTrump.isEmpty ? legal : nonTrump, mode);
  }

  /// Le partenaire gagne-t-il le pli à coup sûr ?
  bool _partnerIsSafe(PlayPhase play, Play winning) {
    if (!memory) return _isTopRank(winning.card, play.mode);
    return _isUnbeatable(play, winning.card, play.currentTrick.plays.length,
        alreadyPlayed: true);
  }

  /// Aucun joueur restant ne peut battre [card] dans ce pli.
  bool _isUnbeatable(PlayPhase play, Card card, int playedSoFar,
      {bool alreadyPlayed = false}) {
    final mode = play.mode;
    final known = CardMemory.from(play);
    final trick = play.currentTrick;
    final lead = trick.leadSuit ?? card.suit;
    final trump = mode.trumpSuit;
    // Joueurs qui jouent après la carte considérée.
    final remaining = 4 - playedSoFar - (alreadyPlayed ? 0 : 1);
    var seat = play.currentSeat;
    if (!alreadyPlayed) seat = seat.next;
    for (var i = 0; i < remaining; i++, seat = seat.next) {
      for (final other in known.unseen()) {
        if (!known.mayHold(seat, other.suit)) continue;
        // Il ne coupe que s'il n'a plus de la couleur demandée.
        if (other.suit == trump &&
            other.suit != lead &&
            known.mayHold(seat, lead)) {
          continue;
        }
        if (compareCards(other, card, lead, mode) > 0) return false;
      }
    }
    return true;
  }

  bool _isTopRank(Card card, GameMode mode) => Rank.values.every((r) =>
      r == card.rank ||
      Card(card.suit, r).strength(mode) < card.strength(mode));

  /// Le coût de donner une carte : ses points, et l'atout vaut cher.
  double _cost(Card card, GameMode mode) {
    final trumpPenalty = card.suit == mode.trumpSuit ? 8 : 0;
    return card.points(mode) + trumpPenalty + card.strength(mode) * 0.1;
  }

  Card _cheapest(List<Card> cards, GameMode mode) =>
      cards.reduce((a, b) => _cost(a, mode) <= _cost(b, mode) ? a : b);

  Card _richest(List<Card> cards, GameMode mode) {
    // Les points vont au partenaire, mais on garde ses atouts.
    final nonTrump = cards.where((c) => c.suit != mode.trumpSuit).toList();
    final pool = nonTrump.isEmpty ? cards : nonTrump;
    return pool.reduce((a, b) => a.points(mode) > b.points(mode) ||
            (a.points(mode) == b.points(mode) &&
                a.strength(mode) < b.strength(mode))
        ? a
        : b);
  }

  Card _strongest(List<Card> cards, GameMode mode) {
    final lead = cards.first.suit;
    return cards.reduce((a, b) => compareCards(a, b, lead, mode) >= 0 ? a : b);
  }
}
