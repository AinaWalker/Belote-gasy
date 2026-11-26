import '../card.dart';
import '../card_values.dart';
import '../game_mode.dart';
import '../play.dart';
import '../seat.dart';

/// Ce qu'un joueur attentif sait de la donne : cartes tombées et couleurs
/// qui manquent à chacun (un joueur qui n'a pas fourni n'en a plus).
class CardMemory {
  CardMemory._(this._played, this._void, this._hand);

  factory CardMemory.from(PlayPhase play) {
    final played = <Card>{};
    final voids = {for (final s in Seat.values) s: <Suit>{}};
    final mode = play.mode;

    void record(List<Play> plays) {
      if (plays.isEmpty) return;
      final lead = plays.first.card.suit;
      final trump = mode.trumpSuit;
      for (var i = 0; i < plays.length; i++) {
        final p = plays[i];
        played.add(p.card);
        if (p.card.suit == lead) continue;
        voids[p.seat]!.add(lead);
        // En couleur, défausser sans couper = plus d'atout… sauf si le
        // partenaire était maître avec une carte non-atout (R-PLAY-07).
        if (trump == null || p.card.suit == trump) continue;
        var best = plays.first;
        for (final q in plays.sublist(1, i)) {
          if (compareCards(q.card, best.card, lead, mode) > 0) best = q;
        }
        final trumpPlayed =
            plays.sublist(0, i).any((q) => q.card.suit == trump);
        final partnerFreed = best.seat.team == p.seat.team && !trumpPlayed;
        if (!partnerFreed) voids[p.seat]!.add(trump);
      }
    }

    // Entame de chaque pli terminé : le premier pli par le joueur à droite
    // du donneur, les suivants par le gagnant du pli précédent.
    final tricks = play.completedTricks;
    if (tricks.isNotEmpty) {
      final leaders = [
        play.firstLeader,
        for (var i = 0; i < tricks.length - 1; i++) tricks[i].winner,
      ];
      for (var i = 0; i < tricks.length; i++) {
        var seat = leaders[i];
        final plays = <Play>[];
        for (final card in tricks[i].cards) {
          plays.add(Play(seat, card));
          seat = seat.next;
        }
        record(plays);
      }
    }
    record(play.currentTrick.plays);
    return CardMemory._(played, voids, play.hands[play.currentSeat]!.toSet());
  }

  final Set<Card> _played;
  final Map<Seat, Set<Suit>> _void;
  final Set<Card> _hand;

  /// Cartes que le joueur ne voit pas : ni tombées, ni dans sa main.
  Iterable<Card> unseen() sync* {
    for (final suit in Suit.values) {
      for (final rank in Rank.values) {
        final card = Card(suit, rank);
        if (!_played.contains(card) && !_hand.contains(card)) yield card;
      }
    }
  }

  /// [seat] a peut-être encore des cartes de [suit].
  bool mayHold(Seat seat, Suit suit) => !_void[seat]!.contains(suit);

  /// Un adversaire de [seat] a peut-être encore de [suit].
  bool opponentsMayHave(Seat seat, Suit suit) =>
      Seat.values
          .where((s) => s.team != seat.team)
          .any((s) => mayHold(s, suit)) &&
      unseen().any((c) => c.suit == suit);

  /// Aucune carte non vue de la même enseigne n'est plus forte.
  bool isMaster(Card card, GameMode mode) => unseen()
      .where((c) => c.suit == card.suit)
      .every((c) => c.strength(mode) < card.strength(mode));
}
