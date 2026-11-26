import 'card.dart';

/// The 6 modes, from lowest to highest (R-MODE-01, R-MODE-02).
enum GameMode {
  clubs,
  diamonds,
  hearts,
  spades,
  noTrumps,
  allTrumps;

  /// The Colour mode in which [suit] is trump.
  static GameMode fromSuit(Suit suit) => switch (suit) {
        Suit.clubs => clubs,
        Suit.diamonds => diamonds,
        Suit.hearts => hearts,
        Suit.spades => spades,
      };

  bool get isColour => index <= spades.index;

  /// The trump suit, in Colour modes only (R-MODE-03).
  Suit? get trumpSuit => switch (this) {
        clubs => Suit.clubs,
        diamonds => Suit.diamonds,
        hearts => Suit.hearts,
        spades => Suit.spades,
        noTrumps || allTrumps => null,
      };

  bool isHigherThan(GameMode other) => index > other.index;

  /// True if [suit] uses the "trump" order and values in this mode
  /// (R-CARD-01, R-CARD-03).
  bool usesTrumpRanking(Suit suit) => this == allTrumps || trumpSuit == suit;
}
