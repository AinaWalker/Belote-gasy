import 'card.dart';
import 'card_values.dart';
import 'play.dart';

/// True if [card], played now by the player whose turn it is, is a master
/// card: it wins the trick for now, and no card of its suit still in play
/// (in any hand) is stronger.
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
