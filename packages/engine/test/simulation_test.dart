import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

/// Plays a whole match with players choosing randomly among the legal
/// actions, and checks the invariants on every deal.
Match playRandomMatch(Random random) {
  var deck = Deck.shuffled(random);
  var dealer = randomDealer(random);
  var match = Match.start();
  var deals = 0;

  while (!match.isComplete) {
    deals++;
    expect(deals, lessThan(500), reason: 'the match must end');

    deck = deck.cut(
      Deck.minCut + random.nextInt(Deck.maxCut - Deck.minCut + 1),
      from: random.nextBool() ? CutFrom.top : CutFrom.bottom,
    );
    final initial = dealInitial(deck, dealer: dealer);

    var negotiation = Negotiation.start(dealer: dealer);
    while (!negotiation.isComplete) {
      final actions = negotiation.validActions();
      expect(actions, isNotEmpty);
      // Say "Bonne" more often, for realistic negotiations.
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
      hands: dealFinal(initial, dealer: dealer),
    );
    while (!play.isComplete) {
      final cards = play.validPlays();
      expect(cards, isNotEmpty);
      play = play.play(play.currentSeat, cards[random.nextInt(cards.length)]);
    }

    final ns = play.cardPoints(Team.ns);
    final ew = play.cardPoints(Team.ew);
    expect(ns + ew, totalCardPoints(bid.mode));

    match = match.add(
      scoreDeal(
        mode: bid.mode,
        multiplier: bid.multiplier,
        announcer: bid.announcer,
        nsCardPoints: ns,
        ewCardPoints: ew,
        sweepingTeam: play.sweepingTeam,
      ),
    );

    deck = collectDeck(play.completedTricks, dealer: dealer);
    expect(deck.cards.toSet(), hasLength(32));
    dealer = nextDealer(dealer);
  }
  return match;
}

void main() {
  test('200 random matches play to the end without breaking a rule', () {
    final random = Random(2026);
    for (var i = 0; i < 200; i++) {
      final match = playRandomMatch(random);
      expect(match.winner, isNotNull);
    }
  });
}
