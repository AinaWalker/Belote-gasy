import 'game_mode.dart';
import 'seat.dart';

/// Multiplicateur des points de partie (R-SCORE-03).
enum Multiplier {
  normal(1),
  doubled(2),
  redoubled(4);

  const Multiplier(this.factor);

  final int factor;
}

/// Une prise de parole pendant la négociation.
sealed class BidAction {
  const BidAction(this.seat);

  final Seat seat;
}

/// Annoncer un mode.
final class Announce extends BidAction {
  const Announce(super.seat, this.mode);

  final GameMode mode;

  @override
  bool operator ==(Object other) =>
      other is Announce && other.seat == seat && other.mode == mode;

  @override
  int get hashCode => Object.hash('announce', seat, mode);

  @override
  String toString() => 'Announce(${seat.name}, ${mode.name})';
}

/// Dire « Bonne ».
final class Accept extends BidAction {
  const Accept(super.seat);

  @override
  bool operator ==(Object other) => other is Accept && other.seat == seat;

  @override
  int get hashCode => Object.hash('accept', seat);

  @override
  String toString() => 'Accept(${seat.name})';
}

/// Contrer une enchère adverse.
final class Double extends BidAction {
  const Double(super.seat, this.target);

  final GameMode target;

  @override
  bool operator ==(Object other) =>
      other is Double && other.seat == seat && other.target == target;

  @override
  int get hashCode => Object.hash('double', seat, target);

  @override
  String toString() => 'Double(${seat.name}, ${target.name})';
}

/// Surcontrer l'enchère contrée de son équipe.
final class Redouble extends BidAction {
  const Redouble(super.seat, this.target);

  final GameMode target;

  @override
  bool operator ==(Object other) =>
      other is Redouble && other.seat == seat && other.target == target;

  @override
  int get hashCode => Object.hash('redouble', seat, target);

  @override
  String toString() => 'Redouble(${seat.name}, ${target.name})';
}

/// Action refusée par les règles de la négociation.
class IllegalBidException implements Exception {
  IllegalBidException(this.message);

  final String message;

  @override
  String toString() => 'IllegalBidException: $message';
}

/// L'enchère jouée à l'issue de la négociation (R-BID-12).
class BidResult {
  const BidResult(this.mode, this.announcer, this.multiplier);

  final GameMode mode;
  final Team announcer;
  final Multiplier multiplier;
}

/// État immuable d'une négociation (R-BID).
class Negotiation {
  Negotiation._({
    required this.dealer,
    required this.actions,
    required this.currentSeat,
    required this.isComplete,
    required int consecutiveAccepts,
    required Set<Seat> acceptedSinceAnnounce,
    required this.announcementsLocked,
    required Map<GameMode, int> doubled,
    required Set<GameMode> redoubled,
  })  : _consecutiveAccepts = consecutiveAccepts,
        _acceptedSinceAnnounce = acceptedSinceAnnounce,
        _doubled = doubled,
        _redoubled = redoubled;

  /// Début de la négociation : le joueur à gauche du donneur parle (R-BID-02).
  factory Negotiation.start({required Seat dealer}) => Negotiation._(
        dealer: dealer,
        actions: const [],
        currentSeat: dealer.next,
        isComplete: false,
        consecutiveAccepts: 0,
        acceptedSinceAnnounce: const {},
        announcementsLocked: false,
        doubled: const {},
        redoubled: const {},
      );

  final Seat dealer;

  /// Toutes les prises de parole, dans l'ordre.
  final List<BidAction> actions;
  final Seat currentSeat;
  final bool isComplete;

  /// Vrai après un Contré (R-BID-07) ou un verrou Trèfle / Sans Atout (R-BID-08).
  final bool announcementsLocked;

  final int _consecutiveAccepts;
  final Set<Seat> _acceptedSinceAnnounce;

  /// Mode contré → index de l'action de Contré.
  final Map<GameMode, int> _doubled;
  final Set<GameMode> _redoubled;

  Iterable<Announce> get _announcements => actions.whereType<Announce>();

  Announce? get _lastAnnouncement =>
      _announcements.isEmpty ? null : _announcements.last;

  /// L'enchère en cours (la dernière annonce).
  GameMode? get currentBid => _lastAnnouncement?.mode;

  int _announcementIndex(GameMode mode) =>
      actions.indexWhere((a) => a is Announce && a.mode == mode);

  Announce? _announcementOf(GameMode mode) {
    final index = _announcementIndex(mode);
    return index < 0 ? null : actions[index] as Announce;
  }

  /// La première enchère contrée, dans l'ordre des annonces (R-BID-12).
  GameMode? get _priorityDoubled {
    for (final announce in _announcements) {
      if (_doubled.containsKey(announce.mode)) return announce.mode;
    }
    return null;
  }

  /// Index de la première annonce ou Bonne de [seat], ou -1 (R-BID-09 a).
  int _firstSpokeIndex(Seat seat) => actions
      .indexWhere((a) => a.seat == seat && (a is Announce || a is Accept));

  /// Raison du refus de [action], ou `null` si elle est permise.
  String? validate(BidAction action) {
    if (isComplete) return 'La négociation est terminée.';
    if (action.seat != currentSeat) {
      return "C'est à ${currentSeat.name} de parler.";
    }
    return switch (action) {
      Announce(:final mode) => _validateAnnounce(action.seat, mode),
      Accept() => currentBid == null
          ? 'Le premier joueur doit annoncer (R-BID-02).'
          : null,
      Double(:final target) => _validateDouble(action.seat, target),
      Redouble(:final target) => _validateRedouble(action.seat, target),
    };
  }

  String? _validateAnnounce(Seat seat, GameMode mode) {
    if (announcementsLocked) {
      return 'Les annonces sont verrouillées (R-BID-07, R-BID-08).';
    }
    if (_acceptedSinceAnnounce.contains(seat)) {
      return 'Ce joueur a dit Bonne depuis la dernière annonce (R-BID-06).';
    }
    final bid = currentBid;
    if (bid != null && !mode.isHigherThan(bid)) {
      return 'Il faut annoncer plus haut que ${bid.name} (R-BID-04).';
    }
    if (mode.isColour &&
        _announcements
            .any((a) => a.mode.isColour && a.seat.team == seat.team)) {
      return 'Une seule annonce Couleur par équipe (R-BID-05).';
    }
    return null;
  }

  String? _validateDouble(Seat seat, GameMode target) {
    final announce = _announcementOf(target);
    if (announce == null) return "${target.name} n'a pas été annoncé.";
    if (announce.seat.team == seat.team) {
      return 'On ne contre pas son équipe (R-BID-09).';
    }
    if (_doubled.containsKey(target)) return '${target.name} est déjà contré.';
    final targetIndex = _announcementIndex(target);
    final spoke = _firstSpokeIndex(seat);
    if (spoke >= 0 && targetIndex < spoke) {
      return 'Enchère faite avant la première prise de parole (R-BID-09 a).';
    }
    final priority = _priorityDoubled;
    if (priority != null && targetIndex > _announcementIndex(priority)) {
      return '${priority.name} est contré et prioritaire (R-BID-09 b).';
    }
    return null;
  }

  String? _validateRedouble(Seat seat, GameMode target) {
    if (target == GameMode.noTrumps) {
      return 'Pas de Surcontré en Sans Atout (R-BID-10).';
    }
    if (!_doubled.containsKey(target)) {
      return "${target.name} n'est pas contré.";
    }
    if (_redoubled.contains(target)) {
      return '${target.name} est déjà surcontré.';
    }
    if (_priorityDoubled != target) {
      return "Seule l'enchère contrée prioritaire se surcontre (R-BID-10).";
    }
    if (_announcementOf(target)!.seat.team != seat.team) {
      return "Seule l'équipe de l'annonceur surcontre (R-BID-10).";
    }
    return null;
  }

  /// Applique [action] et retourne le nouvel état.
  /// Lance [IllegalBidException] si l'action est refusée.
  Negotiation apply(BidAction action) {
    final error = validate(action);
    if (error != null) throw IllegalBidException(error);

    final index = actions.length;
    final newActions = List<BidAction>.unmodifiable([...actions, action]);
    var accepts = 0;
    var accepted = _acceptedSinceAnnounce;
    var locked = announcementsLocked;
    var doubled = _doubled;
    var redoubled = _redoubled;

    switch (action) {
      case Announce():
        accepted = const {};
      case Accept():
        accepts = _consecutiveAccepts + 1;
        accepted = {..._acceptedSinceAnnounce, action.seat};
        final bidder = _lastAnnouncement!;
        final locksOnAccept =
            bidder.mode == GameMode.clubs || bidder.mode == GameMode.noTrumps;
        if (locksOnAccept && bidder.seat.team != action.seat.team) {
          locked = true; // R-BID-08
        }
      case Double(:final target):
        doubled = {..._doubled, target: index};
        locked = true; // R-BID-07
      case Redouble(:final target):
        redoubled = {..._redoubled, target};
        locked = true;
    }

    final complete = accepts >= 3; // R-BID-11
    return Negotiation._(
      dealer: dealer,
      actions: newActions,
      currentSeat: complete ? currentSeat : currentSeat.next,
      isComplete: complete,
      consecutiveAccepts: accepts,
      acceptedSinceAnnounce: Set.unmodifiable(accepted),
      announcementsLocked: locked,
      doubled: Map.unmodifiable(doubled),
      redoubled: Set.unmodifiable(redoubled),
    );
  }

  /// Toutes les actions permises au joueur qui doit parler.
  List<BidAction> validActions() {
    if (isComplete) return const [];
    final seat = currentSeat;
    final candidates = <BidAction>[
      for (final mode in GameMode.values) Announce(seat, mode),
      Accept(seat),
      for (final announce in _announcements) Double(seat, announce.mode),
      for (final mode in _doubled.keys) Redouble(seat, mode),
    ];
    return [
      for (final action in candidates)
        if (validate(action) == null) action,
    ];
  }

  /// L'enchère jouée (R-BID-12). Disponible une fois la négociation terminée.
  BidResult get result {
    if (!isComplete) throw StateError("La négociation n'est pas terminée.");
    final priority = _priorityDoubled;
    if (priority != null) {
      return BidResult(
        priority,
        _announcementOf(priority)!.seat.team,
        _redoubled.contains(priority)
            ? Multiplier.redoubled
            : Multiplier.doubled,
      );
    }
    final last = _lastAnnouncement!;
    return BidResult(last.mode, last.seat.team, Multiplier.normal);
  }
}
