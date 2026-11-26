import 'dart:math';

import 'card.dart';
import 'deck.dart';
import 'seat.dart';

/// Le joueur qui coupe : celui à droite du donneur (R-DEAL-02).
Seat cutterFor(Seat dealer) => dealer.next;

/// Le premier donneur, tiré au hasard (R-DEAL-08).
Seat randomDealer(Random random) =>
    Seat.values[random.nextInt(Seat.values.length)];

/// Le donneur de la donne suivante, en sens anti-horaire (R-DEAL-08).
Seat nextDealer(Seat dealer) => dealer.next;

/// Résultat de la première distribution : 5 cartes par joueur, 12 restantes.
class InitialDeal {
  InitialDeal._(Map<Seat, List<Card>> hands, List<Card> remaining)
      : hands = Map.unmodifiable(hands.map(
            (seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards)))),
        remaining = List.unmodifiable(remaining);

  final Map<Seat, List<Card>> hands;
  final List<Card> remaining;
}

/// Ordre de distribution : à partir de la droite du donneur, en sens anti-horaire.
List<Seat> _dealOrder(Seat dealer) {
  final order = <Seat>[];
  var seat = dealer.next;
  for (var i = 0; i < Seat.values.length; i++) {
    order.add(seat);
    seat = seat.next;
  }
  return order;
}

/// Distribue des paquets de [counts] cartes, tour après tour, depuis [source].
/// Retourne le nombre de cartes prises.
int _deal(List<Card> source, Seat dealer, List<int> counts,
    Map<Seat, List<Card>> hands) {
  var taken = 0;
  for (final count in counts) {
    for (final seat in _dealOrder(dealer)) {
      hands[seat]!.addAll(source.sublist(taken, taken + count));
      taken += count;
    }
  }
  return taken;
}

/// Première distribution : 3 puis 2 cartes à chacun, depuis le dessus du paquet
/// (R-DEAL-05, R-DEAL-07).
InitialDeal dealInitial(Deck deck, {required Seat dealer}) {
  final hands = {for (final seat in Seat.values) seat: <Card>[]};
  final taken = _deal(deck.cards, dealer, const [3, 2], hands);
  return InitialDeal._(hands, deck.cards.sublist(taken));
}

/// Seconde distribution, après la négociation : 3 cartes à chacun (R-DEAL-06).
Map<Seat, List<Card>> dealFinal(InitialDeal initial, {required Seat dealer}) {
  final hands = {
    for (final seat in Seat.values) seat: [...initial.hands[seat]!],
  };
  _deal(initial.remaining, dealer, const [3], hands);
  return Map.unmodifiable(hands
      .map((seat, cards) => MapEntry(seat, List<Card>.unmodifiable(cards))));
}

/// Un pli terminé : ses 4 cartes dans l'ordre de jeu et son gagnant.
class CompletedTrick {
  CompletedTrick({required List<Card> cards, required this.winner})
      : cards = List.unmodifiable(cards) {
    if (cards.length != Seat.values.length) {
      throw ArgumentError.value(
          cards.length, 'cards', 'Un pli contient exactement 4 cartes.');
    }
  }

  final List<Card> cards;
  final Seat winner;
}

/// Reforme le paquet en fin de donne : les plis de l'équipe du donneur
/// au-dessus, puis ceux de l'autre équipe ; plis dans l'ordre où ils ont été
/// gagnés, cartes dans l'ordre de jeu (R-DEAL-09).
Deck collectDeck(List<CompletedTrick> tricks, {required Seat dealer}) {
  if (tricks.length != 8) {
    throw ArgumentError.value(
        tricks.length, 'tricks', 'Une donne compte exactement 8 plis.');
  }
  final topTeam = dealer.team;
  return Deck.fromCards([
    for (final team in [topTeam, topTeam.opponent])
      for (final trick in tricks)
        if (trick.winner.team == team) ...trick.cards,
  ]);
}
