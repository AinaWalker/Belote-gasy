import '../card.dart';
import '../game_mode.dart';

/// Force estimée d'une main de 5 cartes pour jouer [mode].
double handStrength(List<Card> hand, GameMode mode) {
  var score = 0.0;
  final trump = mode.trumpSuit;
  for (final card in hand) {
    final isTrump = mode == GameMode.allTrumps || card.suit == trump;
    if (isTrump) {
      score += switch (card.rank) {
        Rank.jack => 3,
        Rank.nine => 2.4,
        Rank.ace => 1.5,
        Rank.ten => 1,
        Rank.king || Rank.queen => 0.6,
        Rank.eight || Rank.seven => 0.4,
      };
    } else {
      score += switch (card.rank) {
        Rank.ace => mode == GameMode.noTrumps ? 2 : 1,
        Rank.ten => mode == GameMode.noTrumps ? 1 : 0.3,
        Rank.king => mode == GameMode.noTrumps ? 0.4 : 0,
        _ => 0,
      };
    }
  }
  return score;
}

/// Force à partir de laquelle on annonce [mode].
double bidThreshold(GameMode mode) => switch (mode) {
      GameMode.noTrumps => 5.5,
      GameMode.allTrumps => 8.5,
      _ => 5.0,
    };
