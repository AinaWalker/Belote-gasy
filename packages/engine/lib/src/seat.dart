/// Une équipe : Nord + Sud ou Est + Ouest (R-SETUP-01).
enum Team {
  ns,
  eo;

  Team get opponent => this == ns ? eo : ns;
}

/// Une place à la table, dans l'ordre du jeu : sens inverse des aiguilles
/// d'une montre (R-SETUP-03). Vu de Sud : Est à droite, Ouest à gauche.
enum Seat {
  south,
  east,
  north,
  west;

  /// Le joueur suivant, en sens anti-horaire (« à droite de »).
  Seat get next => Seat.values[(index + 1) % Seat.values.length];

  /// Le coéquipier, assis en face.
  Seat get partner => Seat.values[(index + 2) % Seat.values.length];

  Team get team => (this == south || this == north) ? Team.ns : Team.eo;
}
