/// The 4 suits, from lowest to highest in the mode ranking.
enum Suit { clubs, diamonds, hearts, spades }

/// The 8 ranks. Their strength order depends on the mode (R-CARD-01 / 02).
enum Rank { seven, eight, nine, ten, jack, queen, king, ace }

/// A card. Two cards of the same suit and rank are equal (R-SETUP-02).
class Card {
  const Card(this.suit, this.rank);

  final Suit suit;
  final Rank rank;

  @override
  bool operator ==(Object other) =>
      other is Card && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  String toString() => '${rank.name} of ${suit.name}';
}
