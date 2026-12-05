import 'dart:math';

import '../dealing.dart';
import '../deck.dart';
import '../play.dart';
import '../scoring.dart';
import '../seat.dart';
import '../negotiation.dart';
import 'bot.dart';

/// Plays a full match between bots; useful to measure the difficulty levels.
Match playMatch({required Random random, required Map<Seat, BotLevel> levels}) {
  final bots = {
    for (final seat in Seat.values) seat: Bot.forLevel(levels[seat]!, random),
  };
  var deck = Deck.shuffled(random);
  var dealer = randomDealer(random);
  var match = Match.start();
  var deals = 0;
  while (!match.isComplete) {
    if (++deals > 1000) throw StateError('Abnormally long match.');
    deck = deck.cut(
      Deck.minCut + random.nextInt(Deck.maxCut - Deck.minCut + 1),
      from: random.nextBool() ? CutFrom.top : CutFrom.bottom,
    );
    final initial = dealInitial(deck, dealer: dealer);
    var negotiation = Negotiation.start(dealer: dealer);
    while (!negotiation.isComplete) {
      final seat = negotiation.currentSeat;
      negotiation = negotiation.apply(
        bots[seat]!.chooseBid(negotiation, initial.hands[seat]!),
      );
    }
    final bid = negotiation.result;
    var play = PlayPhase.start(
      dealer: dealer,
      mode: bid.mode,
      hands: dealFinal(initial, dealer: dealer),
    );
    while (!play.isComplete) {
      play = play.play(
        play.currentSeat,
        bots[play.currentSeat]!.chooseCard(play),
      );
    }
    match = match.add(
      scoreDeal(
        mode: bid.mode,
        multiplier: bid.multiplier,
        announcer: bid.announcer,
        nsCardPoints: play.cardPoints(Team.ns),
        ewCardPoints: play.cardPoints(Team.ew),
        sweepingTeam: play.sweepingTeam,
      ),
    );
    deck = collectDeck(play.completedTricks, dealer: dealer);
    dealer = nextDealer(dealer);
  }
  return match;
}
