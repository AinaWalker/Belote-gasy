import 'card.dart';

/// Les 6 modes, du plus bas au plus haut dans la hiérarchie (R-MODE-01, R-MODE-02).
enum GameMode {
  clubs,
  diamonds,
  hearts,
  spades,
  noTrumps,
  allTrumps;

  /// Le mode Couleur dont [suit] est l'atout.
  static GameMode fromSuit(Suit suit) => switch (suit) {
        Suit.clubs => clubs,
        Suit.diamonds => diamonds,
        Suit.hearts => hearts,
        Suit.spades => spades,
      };

  bool get isColour => index <= spades.index;

  /// L'enseigne qui coupe, en Couleur uniquement (R-MODE-03).
  Suit? get trumpSuit => switch (this) {
        clubs => Suit.clubs,
        diamonds => Suit.diamonds,
        hearts => Suit.hearts,
        spades => Suit.spades,
        noTrumps || allTrumps => null,
      };

  bool isHigherThan(GameMode other) => index > other.index;

  /// Vrai si [suit] utilise l'ordre et les valeurs « atout » dans ce mode
  /// (R-CARD-01, R-CARD-03).
  bool usesTrumpRanking(Suit suit) => this == allTrumps || trumpSuit == suit;
}
