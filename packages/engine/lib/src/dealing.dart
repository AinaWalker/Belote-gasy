import 'dart:math';

import 'card.dart';
import 'deck.dart';
import 'seat.dart';

/// The player who cuts: the one to the right of the dealer (R-DEAL-02).
Seat cutterFor(Seat dealer) => dealer.next;

/// The first dealer, drawn at random (R-DEAL-08).
Seat randomDealer(Random random) =>
    Seat.values[random.nextInt(Seat.values.length)];

/// The dealer of the next deal, counter-clockwise (R-DEAL-08).
Seat nextDealer(Seat dealer) => dealer.next;

/// Result of the first dealing round: 5 cards per player, 12 left.
class InitialDeal {
  InitialDeal._(Map<Seat, List<Card>> hands, List<Card> remaining)
    : hands = Map.unmodifiable(
        hands.map(
          (seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards)),
        ),
      ),
      remaining = List.unmodifiable(remaining);

  final Map<Seat, List<Card>> hands;
  final List<Card> remaining;
}

/// Dealing order: from the right of the dealer, counter-clockwise.
List<Seat> _dealOrder(Seat dealer) {
  final order = <Seat>[];
  var seat = dealer.next;
  for (var i = 0; i < Seat.values.length; i++) {
    order.add(seat);
    seat = seat.next;
  }
  return order;
}

/// Deals packets of [counts] cards, round after round, from [source].
/// Returns the number of cards taken.
int _deal(
  List<Card> source,
  Seat dealer,
  List<int> counts,
  Map<Seat, List<Card>> hands,
) {
  var taken = 0;
  for (final count in counts) {
    for (final seat in _dealOrder(dealer)) {
      hands[seat]!.addAll(source.sublist(taken, taken + count));
      taken += count;
    }
  }
  return taken;
}

/// First dealing round: 3 then 2 cards each, from the top of the deck
/// (R-DEAL-05, R-DEAL-07).
InitialDeal dealInitial(Deck deck, {required Seat dealer}) {
  final hands = {for (final seat in Seat.values) seat: <Card>[]};
  final taken = _deal(deck.cards, dealer, const [3, 2], hands);
  return InitialDeal._(hands, deck.cards.sublist(taken));
}

/// Second dealing round, after the negotiation: 3 cards each (R-DEAL-06).
Map<Seat, List<Card>> dealFinal(InitialDeal initial, {required Seat dealer}) {
  final hands = {
    for (final seat in Seat.values) seat: [...initial.hands[seat]!],
  };
  _deal(initial.remaining, dealer, const [3], hands);
  return Map.unmodifiable(
    hands.map((seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards))),
  );
}

/// A finished trick: its 4 cards in playing order, and its winner.
class CompletedTrick {
  CompletedTrick({required List<Card> cards, required this.winner})
    : cards = List.unmodifiable(cards) {
    if (cards.length != Seat.values.length) {
      throw ArgumentError.value(
        cards.length,
        'cards',
        'A trick holds exactly 4 cards.',
      );
    }
  }

  final List<Card> cards;
  final Seat winner;
}

/// Rebuilds the deck at the end of a deal: the dealer's team's tricks on top,
/// then the other team's; tricks in the order they were won, cards in playing
/// order (R-DEAL-09).
Deck collectDeck(List<CompletedTrick> tricks, {required Seat dealer}) {
  if (tricks.length != 8) {
    throw ArgumentError.value(
      tricks.length,
      'tricks',
      'A deal has exactly 8 tricks.',
    );
  }
  final topTeam = dealer.team;
  return Deck.fromCards([
    for (final team in [topTeam, topTeam.opponent])
      for (final trick in tricks)
        if (trick.winner.team == team) ...trick.cards,
  ]);
}
