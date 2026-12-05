import 'dart:math';

import '../card.dart';
import '../card_values.dart';
import '../game_mode.dart';
import '../negotiation.dart';
import '../play.dart';
import 'card_memory.dart';
import 'hand_evaluation.dart';

/// Difficulty levels of the bots.
enum BotLevel { easy, medium, hard }

/// A bot player.
abstract class Bot {
  /// The bot for the requested level.
  factory Bot.forLevel(BotLevel level, Random random) => switch (level) {
    BotLevel.easy => RandomBot(random),
    BotLevel.medium => HeuristicBot(random, memory: false),
    BotLevel.hard => HeuristicBot(random, memory: true),
  };

  /// Action during the negotiation, holding 5 cards.
  BidAction chooseBid(Negotiation negotiation, List<Card> hand);

  /// Card to play for the player whose turn it is.
  Card chooseCard(PlayPhase play);
}

/// Easy: a random legal move; says "Bonne" two times out of three.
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

/// Medium and Hard: evaluates the hand, plays economically.
/// With [memory], the bot remembers the cards played (Hard).
class HeuristicBot implements Bot {
  HeuristicBot(this._random, {required this.memory});

  // ignore: unused_field
  final Random _random;

  /// Remembers the cards played and the other players' void suits.
  final bool memory;

  // ----------------------------------------------------------------- bidding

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
    // Nothing else allowed (theoretical case): first possible action.
    return actions.first;
  }

  // ------------------------------------------------------------------ play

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
      // Win with a card nobody can beat.
      final safe = beating
          .where((card) => _isUnbeatable(play, card, trick.plays.length))
          .toList();
      if (safe.isNotEmpty) return _cheapest(safe, mode);
    }
    // Not certain: take the trick if it is worth something.
    final value = trick.plays.fold<int>(0, (s, p) => s + p.card.points(mode));
    if (value >= 10) return _strongest(beating, mode);
    return _cheapest(legal, mode);
  }

  Card _lead(PlayPhase play, List<Card> legal) {
    final mode = play.mode;
    final seat = play.currentSeat;
    final known = memory ? CardMemory.from(play) : null;

    // Hard: the announcing team draws trumps with a master trump.
    final trump = mode.trumpSuit;
    if (known != null && trump != null) {
      final trumps = legal.where((c) => c.suit == trump).toList();
      final masters = trumps.where((c) => known.isMaster(c, mode)).toList();
      final othersHaveTrump = known.opponentsMayHave(seat, trump);
      if (masters.isNotEmpty && othersHaveTrump && trumps.length >= 2) {
        return _strongest(masters, mode);
      }
    }

    // A non-trump master card: it wins the trick.
    final masters = legal.where((c) {
      if (c.suit == trump) return false;
      return known != null ? known.isMaster(c, mode) : _isTopRank(c, mode);
    }).toList();
    if (masters.isNotEmpty) return _richest(masters, mode);

    // Otherwise: a low card, preferably not a trump.
    final nonTrump = legal.where((c) => c.suit != trump).toList();
    return _cheapest(nonTrump.isEmpty ? legal : nonTrump, mode);
  }

  /// Is the partner certain to win the trick?
  bool _partnerIsSafe(PlayPhase play, Play winning) {
    if (!memory) return _isTopRank(winning.card, play.mode);
    return _isUnbeatable(
      play,
      winning.card,
      play.currentTrick.plays.length,
      alreadyPlayed: true,
    );
  }

  /// No remaining player can beat [card] in this trick.
  bool _isUnbeatable(
    PlayPhase play,
    Card card,
    int playedSoFar, {
    bool alreadyPlayed = false,
  }) {
    final mode = play.mode;
    final known = CardMemory.from(play);
    final trick = play.currentTrick;
    final lead = trick.leadSuit ?? card.suit;
    final trump = mode.trumpSuit;
    // Players who play after the card in question.
    final remaining = 4 - playedSoFar - (alreadyPlayed ? 0 : 1);
    var seat = play.currentSeat;
    if (!alreadyPlayed) seat = seat.next;
    for (var i = 0; i < remaining; i++, seat = seat.next) {
      for (final other in known.unseen()) {
        if (!known.mayHold(seat, other.suit)) continue;
        // They can only trump if they are void in the suit led.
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

  bool _isTopRank(Card card, GameMode mode) => Rank.values.every(
    (r) =>
        r == card.rank ||
        Card(card.suit, r).strength(mode) < card.strength(mode),
  );

  /// The cost of giving up a card: its points, and trumps are expensive.
  double _cost(Card card, GameMode mode) {
    final trumpPenalty = card.suit == mode.trumpSuit ? 8 : 0;
    return card.points(mode) + trumpPenalty + card.strength(mode) * 0.1;
  }

  Card _cheapest(List<Card> cards, GameMode mode) =>
      cards.reduce((a, b) => _cost(a, mode) <= _cost(b, mode) ? a : b);

  Card _richest(List<Card> cards, GameMode mode) {
    // The points go to the partner, but keep your trumps.
    final nonTrump = cards.where((c) => c.suit != mode.trumpSuit).toList();
    final pool = nonTrump.isEmpty ? cards : nonTrump;
    return pool.reduce(
      (a, b) =>
          a.points(mode) > b.points(mode) ||
              (a.points(mode) == b.points(mode) &&
                  a.strength(mode) < b.strength(mode))
          ? a
          : b,
    );
  }

  Card _strongest(List<Card> cards, GameMode mode) {
    final lead = cards.first.suit;
    return cards.reduce((a, b) => compareCards(a, b, lead, mode) >= 0 ? a : b);
  }
}
