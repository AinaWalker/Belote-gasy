import 'game_mode.dart';
import 'seat.dart';

/// Multiplier of the match points (R-SCORE-03).
enum Multiplier {
  normal(1),
  doubled(2),
  redoubled(4);

  const Multiplier(this.factor);

  final int factor;
}

/// A player's action during the negotiation.
sealed class BidAction {
  const BidAction(this.seat);

  final Seat seat;
}

/// Announce a mode.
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

/// Say "Bonne" (accept).
final class Accept extends BidAction {
  const Accept(super.seat);

  @override
  bool operator ==(Object other) => other is Accept && other.seat == seat;

  @override
  int get hashCode => Object.hash('accept', seat);

  @override
  String toString() => 'Accept(${seat.name})';
}

/// Double an opponent's bid.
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

/// Redouble your own team's doubled bid.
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

/// An action rejected by the negotiation rules.
class IllegalBidException implements Exception {
  IllegalBidException(this.message);

  final String message;

  @override
  String toString() => 'IllegalBidException: $message';
}

/// The bid played once the negotiation is over (R-BID-12).
class BidResult {
  const BidResult(this.mode, this.announcer, this.multiplier);

  final GameMode mode;
  final Team announcer;
  final Multiplier multiplier;
}

/// Immutable state of a negotiation (R-BID).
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

  /// Start of the negotiation: the player to the right of the dealer speaks (R-BID-02).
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

  /// All actions, in order.
  final List<BidAction> actions;
  final Seat currentSeat;
  final bool isComplete;

  /// True after a Double (R-BID-07) or a Clubs / No Trumps lock (R-BID-08).
  final bool announcementsLocked;

  final int _consecutiveAccepts;
  final Set<Seat> _acceptedSinceAnnounce;

  /// Doubled mode → index of the Double action.
  final Map<GameMode, int> _doubled;
  final Set<GameMode> _redoubled;

  Iterable<Announce> get _announcements => actions.whereType<Announce>();

  Announce? get _lastAnnouncement =>
      _announcements.isEmpty ? null : _announcements.last;

  /// The current bid (the last announcement).
  GameMode? get currentBid => _lastAnnouncement?.mode;

  int _announcementIndex(GameMode mode) =>
      actions.indexWhere((a) => a is Announce && a.mode == mode);

  Announce? _announcementOf(GameMode mode) {
    final index = _announcementIndex(mode);
    return index < 0 ? null : actions[index] as Announce;
  }

  /// The first doubled bid, in announcement order (R-BID-12).
  GameMode? get _priorityDoubled {
    for (final announce in _announcements) {
      if (_doubled.containsKey(announce.mode)) return announce.mode;
    }
    return null;
  }

  /// Index of [seat]'s first announcement or Bonne, or -1 (R-BID-09 a).
  int _firstSpokeIndex(Seat seat) => actions
      .indexWhere((a) => a.seat == seat && (a is Announce || a is Accept));

  /// Why [action] is rejected, or `null` if it is allowed.
  String? validate(BidAction action) {
    if (isComplete) return 'The negotiation is over.';
    if (action.seat != currentSeat) {
      return "It is ${currentSeat.name}'s turn to speak.";
    }
    return switch (action) {
      Announce(:final mode) => _validateAnnounce(action.seat, mode),
      Accept() => currentBid == null
          ? 'The first player must announce (R-BID-02).'
          : null,
      Double(:final target) => _validateDouble(action.seat, target),
      Redouble(:final target) => _validateRedouble(action.seat, target),
    };
  }

  String? _validateAnnounce(Seat seat, GameMode mode) {
    if (announcementsLocked) {
      return 'Announcements are locked (R-BID-07, R-BID-08).';
    }
    if (_acceptedSinceAnnounce.contains(seat)) {
      return 'This player said Bonne since the last announcement (R-BID-06).';
    }
    final bid = currentBid;
    if (bid != null && !mode.isHigherThan(bid)) {
      return 'You must announce higher than ${bid.name} (R-BID-04).';
    }
    if (mode.isColour &&
        _announcements
            .any((a) => a.mode.isColour && a.seat.team == seat.team)) {
      return 'Only one Colour announcement per team (R-BID-05).';
    }
    return null;
  }

  String? _validateDouble(Seat seat, GameMode target) {
    final announce = _announcementOf(target);
    if (announce == null) return '${target.name} was not announced.';
    if (announce.seat.team == seat.team) {
      return 'You cannot double your own team (R-BID-09).';
    }
    if (_doubled.containsKey(target)) {
      return '${target.name} is already doubled.';
    }
    final targetIndex = _announcementIndex(target);
    final spoke = _firstSpokeIndex(seat);
    if (spoke >= 0 && targetIndex < spoke) {
      return 'Bid made before your first turn to speak (R-BID-09 a).';
    }
    final priority = _priorityDoubled;
    if (priority != null && targetIndex > _announcementIndex(priority)) {
      return '${priority.name} is doubled and has priority (R-BID-09 b).';
    }
    return null;
  }

  String? _validateRedouble(Seat seat, GameMode target) {
    if (target == GameMode.noTrumps) {
      return 'No Redouble in No Trumps (R-BID-10).';
    }
    if (!_doubled.containsKey(target)) {
      return "${target.name} is not doubled.";
    }
    if (_redoubled.contains(target)) {
      return '${target.name} is already redoubled.';
    }
    if (_priorityDoubled != target) {
      return "Only the priority doubled bid may be redoubled (R-BID-10).";
    }
    if (_announcementOf(target)!.seat.team != seat.team) {
      return "Only the announcer's team may redouble (R-BID-10).";
    }
    return null;
  }

  /// Applies [action] and returns the new state.
  /// Throws [IllegalBidException] if the action is rejected.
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

  /// Every action allowed to the player whose turn it is.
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

  /// The bid played (R-BID-12). Available once the negotiation is over.
  BidResult get result {
    if (!isComplete) throw StateError('The negotiation is not over.');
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
