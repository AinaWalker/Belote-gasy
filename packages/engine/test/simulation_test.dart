import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

/// Joue une partie entière avec des joueurs qui choisissent au hasard parmi
/// les actions permises, et vérifie les invariants à chaque donne.
Match playRandomMatch(Random random) {
  var deck = Deck.shuffled(random);
  var dealer = randomDealer(random);
  var match = Match.start();
  var deals = 0;

  while (!match.isComplete) {
    deals++;
    expect(deals, lessThan(500), reason: 'la partie doit se terminer');

    deck = deck.cut(Deck.minCut + random.nextInt(Deck.maxCut - Deck.minCut + 1),
        from: random.nextBool() ? CutFrom.top : CutFrom.bottom);
    final initial = dealInitial(deck, dealer: dealer);

    var negotiation = Negotiation.start(dealer: dealer);
    while (!negotiation.isComplete) {
      final actions = negotiation.validActions();
      expect(actions, isNotEmpty);
      // Dire « Bonne » plus souvent, pour des négociations réalistes.
      final accept = actions.whereType<Accept>();
      final action = accept.isNotEmpty && random.nextInt(3) > 0
          ? accept.first
          : actions[random.nextInt(actions.length)];
      negotiation = negotiation.apply(action);
    }
    final bid = negotiation.result;

    var play = PlayPhase.start(
        dealer: dealer,
        mode: bid.mode,
        hands: dealFinal(initial, dealer: dealer));
    while (!play.isComplete) {
      final cards = play.validPlays();
      expect(cards, isNotEmpty);
      play = play.play(play.currentSeat, cards[random.nextInt(cards.length)]);
    }

    final ns = play.cardPoints(Team.ns);
    final eo = play.cardPoints(Team.eo);
    expect(ns + eo, totalCardPoints(bid.mode));

    match = match.add(scoreDeal(
      mode: bid.mode,
      multiplier: bid.multiplier,
      announcer: bid.announcer,
      nsCardPoints: ns,
      eoCardPoints: eo,
      sweepingTeam: play.sweepingTeam,
    ));

    deck = collectDeck(play.completedTricks, dealer: dealer);
    expect(deck.cards.toSet(), hasLength(32));
    dealer = nextDealer(dealer);
  }
  return match;
}

void main() {
  test(
      '200 parties aléatoires se jouent jusqu\'au bout sans enfreindre de règle',
      () {
    final random = Random(2026);
    for (var i = 0; i < 200; i++) {
      final match = playRandomMatch(random);
      expect(match.winner, isNotNull);
    }
  });
}
