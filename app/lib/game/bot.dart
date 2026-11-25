import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';

/// Joueur automatique simple : il choisit au hasard parmi les coups permis.
/// Pendant les enchères, il dit « Bonne » deux fois sur trois quand il le peut.
class RandomBot {
  RandomBot(this._random);

  final Random _random;

  BidAction chooseBid(Negotiation negotiation) {
    final actions = negotiation.validActions();
    final accept = actions.whereType<Accept>();
    if (accept.isNotEmpty && _random.nextInt(3) > 0) return accept.first;
    return actions[_random.nextInt(actions.length)];
  }

  Card chooseCard(PlayPhase play) {
    final cards = play.validPlays();
    return cards[_random.nextInt(cards.length)];
  }

  /// Une coupe valide au hasard (R-DEAL-03).
  (int, CutFrom) chooseCut() => (
        Deck.minCut + _random.nextInt(Deck.maxCut - Deck.minCut + 1),
        _random.nextBool() ? CutFrom.top : CutFrom.bottom,
      );
}
