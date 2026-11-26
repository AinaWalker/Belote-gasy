/// A team: North + South, or East + West (R-SETUP-01).
enum Team {
  ns,
  ew;

  Team get opponent => this == ns ? ew : ns;
}

/// A seat at the table, in playing order: counter-clockwise (R-SETUP-03).
/// Seen from South: East is on the right, West on the left.
enum Seat {
  south,
  east,
  north,
  west;

  /// The next player, counter-clockwise ("to the right of").
  Seat get next => Seat.values[(index + 1) % Seat.values.length];

  /// The partner, sitting opposite.
  Seat get partner => Seat.values[(index + 2) % Seat.values.length];

  Team get team => (this == south || this == north) ? Team.ns : Team.ew;
}
