import 'package:giretra_engine/giretra_engine.dart';

/// Vrai si [card], jouée maintenant par le joueur dont c'est le tour, est une
/// carte maîtresse : elle remporte le pli pour l'instant et aucune carte
/// encore en jeu (dans aucune main) de son enseigne n'est plus forte.
bool isMasterPlay(PlayPhase before, Card card) {
  if (before.isComplete || !before.validPlays().contains(card)) return false;
  final mode = before.mode;
  final seat = before.currentSeat;
  final trick = before.currentTrick.add(card);
  if (trick.currentWinner(mode)!.seat != seat) return false;
  final strength = card.strength(mode);
  for (final hand in before.hands.values) {
    for (final other in hand) {
      if (other != card &&
          other.suit == card.suit &&
          other.strength(mode) > strength) {
        return false;
      }
    }
  }
  return true;
}
