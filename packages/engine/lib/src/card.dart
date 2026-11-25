/// Les 4 enseignes, de la plus basse à la plus haute dans la hiérarchie des modes.
enum Suit { clubs, diamonds, hearts, spades }

/// Les 8 rangs. L'ordre de force dépend du mode (R-CARD-01 / 02).
enum Rank { seven, eight, nine, ten, jack, queen, king, ace }

/// Une carte. Deux cartes de même enseigne et même rang sont égales (R-SETUP-02).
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
