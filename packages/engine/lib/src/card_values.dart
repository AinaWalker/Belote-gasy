import 'card.dart';
import 'game_mode.dart';

/// Last trick bonus ("dix de der", R-CARD-05).
const lastTrickBonus = 10;

// Strength: the higher the value, the stronger the card.
const _trumpStrength = {
  Rank.jack: 7,
  Rank.nine: 6,
  Rank.ace: 5,
  Rank.ten: 4,
  Rank.king: 3,
  Rank.queen: 2,
  Rank.eight: 1,
  Rank.seven: 0,
};

const _normalStrength = {
  Rank.ace: 7,
  Rank.ten: 6,
  Rank.king: 5,
  Rank.queen: 4,
  Rank.jack: 3,
  Rank.nine: 2,
  Rank.eight: 1,
  Rank.seven: 0,
};

const _trumpPoints = {
  Rank.jack: 20,
  Rank.nine: 14,
  Rank.ace: 11,
  Rank.ten: 10,
  Rank.king: 4,
  Rank.queen: 3,
  Rank.eight: 0,
  Rank.seven: 0,
};

const _normalPoints = {
  Rank.ace: 11,
  Rank.ten: 10,
  Rank.king: 4,
  Rank.queen: 3,
  Rank.jack: 2,
  Rank.nine: 0,
  Rank.eight: 0,
  Rank.seven: 0,
};

extension CardValues on Card {
  /// Strength of the card within its suit (R-CARD-01, R-CARD-02).
  /// Only compares cards of the same suit.
  int strength(GameMode mode) => mode.usesTrumpRanking(suit)
      ? _trumpStrength[rank]!
      : _normalStrength[rank]!;

  /// Card points (R-CARD-03, R-CARD-04).
  int points(GameMode mode) =>
      mode.usesTrumpRanking(suit) ? _trumpPoints[rank]! : _normalPoints[rank]!;
}

/// Total card points in a deal, last trick bonus included (R-CARD-06).
int totalCardPoints(GameMode mode) {
  var total = lastTrickBonus;
  for (final suit in Suit.values) {
    for (final rank in Rank.values) {
      total += Card(suit, rank).points(mode);
    }
  }
  return total;
}
