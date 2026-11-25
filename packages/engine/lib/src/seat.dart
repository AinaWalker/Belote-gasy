/// Une équipe : Nord + Sud ou Est + Ouest (R-SETUP-01).
enum Team {
  ns,
  eo;

  Team get opponent => this == ns ? eo : ns;
}

/// Une place à la table, dans le sens horaire (R-SETUP-03).
enum Seat {
  south,
  west,
  north,
  east;

  /// Le joueur suivant en sens horaire (« à gauche de »).
  Seat get next => Seat.values[(index + 1) % Seat.values.length];

  /// Le coéquipier, assis en face.
  Seat get partner => Seat.values[(index + 2) % Seat.values.length];

  Team get team => (this == south || this == north) ? Team.ns : Team.eo;
}
