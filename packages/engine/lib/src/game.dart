import 'dart:math';

import 'card.dart';
import 'codec.dart';
import 'deck.dart';
import 'dealing.dart';
import 'negotiation.dart';
import 'play.dart';
import 'scoring.dart';
import 'seat.dart';

/// Stage of a game.
enum GamePhase { bidding, playing, dealOver, matchOver }

/// Summary of a finished deal.
class DealSummary {
  const DealSummary({
    required this.contract,
    required this.nsCardPoints,
    required this.ewCardPoints,
    required this.score,
  });

  final BidResult contract;
  final int nsCardPoints;
  final int ewCardPoints;
  final DealScore score;
}

/// Something a seat (or the table) does. A game is its seed plus the list of
/// commands applied to it: replaying them gives the same state.
sealed class GameCommand {
  const GameCommand();

  Map<String, Object?> toJson();

  static GameCommand fromJson(Map<String, Object?> json) {
    switch (json['c']) {
      case 'bid':
        final seat = seatFromCode(json['seat'] as String);
        return BidCommand(
            bidFromJson(seat, (json['bid'] as Map).cast<String, Object?>()));
      case 'play':
        return PlayCommand(seatFromCode(json['seat'] as String),
            cardFromCode(json['card'] as String));
      case 'next':
        return const NextDealCommand();
      case 'newMatch':
        return const NewMatchCommand();
    }
    throw FormatException('Unknown command', json);
  }
}

/// A bid by the seat named in [action].
final class BidCommand extends GameCommand {
  const BidCommand(this.action);

  final BidAction action;

  @override
  Map<String, Object?> toJson() =>
      {'c': 'bid', 'seat': seatCode(action.seat), 'bid': bidToJson(action)};
}

/// [seat] plays [card].
final class PlayCommand extends GameCommand {
  const PlayCommand(this.seat, this.card);

  final Seat seat;
  final Card card;

  @override
  Map<String, Object?> toJson() =>
      {'c': 'play', 'seat': seatCode(seat), 'card': cardCode(card)};
}

/// Start the next deal after a score summary.
final class NextDealCommand extends GameCommand {
  const NextDealCommand();

  @override
  Map<String, Object?> toJson() => {'c': 'next'};
}

/// Start a new match at the same table, after the end of a match.
final class NewMatchCommand extends GameCommand {
  const NewMatchCommand();

  @override
  Map<String, Object?> toJson() => {'c': 'newMatch'};
}

/// A command rejected by the rules or out of turn.
class IllegalCommandException implements Exception {
  IllegalCommandException(this.message);

  final String message;

  @override
  String toString() => 'IllegalCommandException: $message';
}

/// A whole game at one table: deals, bidding, tricks and the match score.
/// Pure and deterministic: everything random comes from [seed] (the shuffle,
/// the first dealer, the cuts), so the seed and the [log] are enough to
/// rebuild it.
class Game {
  Game({required this.seed}) : _random = Random(seed) {
    _deck = Deck.shuffled(_random); // R-DEAL-01
    _dealer = randomDealer(_random); // R-DEAL-08
    _match = Match.start();
    _startDeal();
  }

  /// Rebuilds a game by replaying [log] from [seed].
  factory Game.replay({required int seed, required List<GameCommand> log}) {
    final game = Game(seed: seed);
    for (final command in log) {
      game.apply(command);
    }
    return game;
  }

  factory Game.fromJson(Map<String, Object?> json) => Game.replay(
        seed: json['seed'] as int,
        log: [
          for (final command in json['log'] as List)
            GameCommand.fromJson((command as Map).cast<String, Object?>()),
        ],
      );

  /// The seed of every random draw in this game, recorded so that a game can
  /// be checked afterwards.
  final int seed;
  final Random _random;
  final List<GameCommand> _log = [];

  late Deck _deck;
  late Seat _dealer;
  late Match _match;
  late GamePhase _phase;
  late InitialDeal _initial;
  Negotiation? _negotiation;
  PlayPhase? _play;
  BidResult? _contract;
  DealSummary? _lastDeal;
  final Map<Seat, BidAction> _lastBids = {};
  List<Play> _lastTrick = const [];

  /// Every command applied so far, in order.
  List<GameCommand> get log => List.unmodifiable(_log);

  GamePhase get phase => _phase;
  Seat get dealer => _dealer;
  Match get match => _match;
  Negotiation? get negotiation => _negotiation;
  PlayPhase? get play => _play;

  /// The contract played, once bidding is over.
  BidResult? get contract => _contract;

  /// The summary of the last finished deal.
  DealSummary? get lastDeal => _lastDeal;

  /// Each seat's last bidding action in the current deal.
  Map<Seat, BidAction> get lastBids => Map.unmodifiable(_lastBids);

  /// The last finished trick of the current deal, in playing order.
  List<Play> get lastTrick => _lastTrick;

  /// The cards shown in the middle: the current trick, or the last finished
  /// trick until the next one starts.
  List<Play> get trickOnTable {
    final current = _play?.currentTrick.plays ?? const <Play>[];
    return current.isNotEmpty ? current : _lastTrick;
  }

  /// The seat that must act, or `null` between deals.
  Seat? get currentSeat => switch (_phase) {
        GamePhase.bidding => _negotiation!.currentSeat,
        GamePhase.playing => _play!.currentSeat,
        _ => null,
      };

  /// A seat's cards: 5 during bidding, then those left.
  List<Card> hand(Seat seat) => switch (_phase) {
        GamePhase.bidding => _initial.hands[seat]!,
        _ => _play?.hands[seat] ?? const [],
      };

  int handSize(Seat seat) => hand(seat).length;

  /// The bids allowed to the seat whose turn it is.
  List<BidAction> legalBids() =>
      _phase == GamePhase.bidding ? _negotiation!.validActions() : const [];

  /// The cards allowed to the seat whose turn it is.
  List<Card> legalCards() =>
      _phase == GamePhase.playing ? _play!.validPlays() : const [];

  /// Applies [command], or throws [IllegalCommandException] and changes
  /// nothing.
  void apply(GameCommand command) {
    switch (command) {
      case BidCommand(:final action):
        if (_phase != GamePhase.bidding) {
          throw IllegalCommandException('Not in the bidding phase.');
        }
        final error = _negotiation!.validate(action);
        if (error != null) throw IllegalCommandException(error);
        _applyBid(action);
      case PlayCommand(:final seat, :final card):
        if (_phase != GamePhase.playing) {
          throw IllegalCommandException('Not in the playing phase.');
        }
        if (seat != _play!.currentSeat) {
          throw IllegalCommandException('It is not ${seat.name}\'s turn.');
        }
        if (!_play!.validPlays().contains(card)) {
          throw IllegalCommandException('$card cannot be played.');
        }
        _applyPlay(card);
      case NextDealCommand():
        if (_phase != GamePhase.dealOver) {
          throw IllegalCommandException('The deal is not over.');
        }
        _dealer = nextDealer(_dealer);
        _startDeal();
      case NewMatchCommand():
        if (_phase != GamePhase.matchOver) {
          throw IllegalCommandException('The match is not over.');
        }
        _match = Match.start();
        _dealer = nextDealer(_dealer);
        _startDeal();
    }
    _log.add(command);
  }

  /// What [seat] is allowed to see (R-MP-VIEW).
  PlayerView viewFor(Seat seat) {
    final play = _play;
    return PlayerView(
      seat: seat,
      phase: _phase,
      dealer: _dealer,
      currentSeat: currentSeat,
      hand: List.unmodifiable(hand(seat)),
      handSizes: {for (final s in Seat.values) s: handSize(s)},
      bids: _negotiation?.actions ?? const [],
      contract: _contract,
      trick: play?.currentTrick.plays ?? const [],
      lastTrick: _lastTrick,
      tricksWon: {
        for (final team in Team.values) team: play?.tricksWon(team) ?? 0,
      },
      score: {for (final team in Team.values) team: _match.score(team)},
      target: _match.target,
      winner: _match.winner,
      lastDeal: _lastDeal,
      legalBids: currentSeat == seat ? legalBids() : const [],
      legalCards: currentSeat == seat ? legalCards() : const [],
    );
  }

  Map<String, Object?> toJson() => {
        'seed': seed,
        'log': [for (final command in _log) command.toJson()],
      };

  void _startDeal() {
    // The cut is made by the player to the right of the dealer (R-DEAL-02).
    // It is always random (product decision, see specs/multiplayer.md).
    final count = Deck.minCut + _random.nextInt(Deck.maxCut - Deck.minCut + 1);
    final from = _random.nextBool() ? CutFrom.top : CutFrom.bottom;
    _deck = _deck.cut(count, from: from);
    _initial = dealInitial(_deck, dealer: _dealer);
    _negotiation = Negotiation.start(dealer: _dealer);
    _play = null;
    _contract = null;
    _lastTrick = const [];
    _lastBids.clear();
    _phase = GamePhase.bidding;
  }

  void _applyBid(BidAction action) {
    _negotiation = _negotiation!.apply(action);
    _lastBids[action.seat] = action;
    if (_negotiation!.isComplete) {
      _contract = _negotiation!.result;
      _play = PlayPhase.start(
        dealer: _dealer,
        mode: _contract!.mode,
        hands: dealFinal(_initial, dealer: _dealer),
      );
      _phase = GamePhase.playing;
    }
  }

  void _applyPlay(Card card) {
    final before = _play!;
    _play = before.play(before.currentSeat, card);
    if (_play!.currentTrick.plays.isEmpty) {
      _lastTrick = [
        ...before.currentTrick.plays,
        Play(before.currentSeat, card),
      ];
    }
    if (_play!.isComplete) _finishDeal();
  }

  void _finishDeal() {
    final play = _play!;
    final contract = _contract!;
    final ns = play.cardPoints(Team.ns);
    final ew = play.cardPoints(Team.ew);
    final score = scoreDeal(
      mode: contract.mode,
      multiplier: contract.multiplier,
      announcer: contract.announcer,
      nsCardPoints: ns,
      ewCardPoints: ew,
      sweepingTeam: play.sweepingTeam,
    );
    _lastDeal = DealSummary(
        contract: contract, nsCardPoints: ns, ewCardPoints: ew, score: score);
    _match = _match.add(score);
    _deck = collectDeck(play.completedTricks, dealer: _dealer); // R-DEAL-09
    _phase = _match.isComplete ? GamePhase.matchOver : GamePhase.dealOver;
  }
}

/// What one seat is allowed to see of a game (R-MP-VIEW): its own hand, how
/// many cards the others hold, and everything public. It never holds another
/// seat's cards or the deck.
class PlayerView {
  const PlayerView({
    required this.seat,
    required this.phase,
    required this.dealer,
    required this.currentSeat,
    required this.hand,
    required this.handSizes,
    required this.bids,
    required this.contract,
    required this.trick,
    required this.lastTrick,
    required this.tricksWon,
    required this.score,
    required this.target,
    required this.winner,
    required this.lastDeal,
    required this.legalBids,
    required this.legalCards,
  });

  final Seat seat;
  final GamePhase phase;
  final Seat dealer;
  final Seat? currentSeat;
  final List<Card> hand;
  final Map<Seat, int> handSizes;

  /// Every bidding action of the current deal, in order.
  final List<BidAction> bids;
  final BidResult? contract;

  /// The trick in progress, in playing order.
  final List<Play> trick;

  /// The last finished trick of the current deal.
  final List<Play> lastTrick;
  final Map<Team, int> tricksWon;
  final Map<Team, int> score;
  final int target;
  final Team? winner;
  final DealSummary? lastDeal;

  /// Legal moves, only when it is this seat's turn (R-MP-VIEW-04).
  final List<BidAction> legalBids;
  final List<Card> legalCards;

  Map<String, Object?> toJson() => {
        'seat': seatCode(seat),
        'phase': phase.name,
        'dealer': seatCode(dealer),
        'turn': currentSeat == null ? null : seatCode(currentSeat!),
        'hand': hand.map(cardCode).toList(),
        'handSizes': {
          for (final e in handSizes.entries) seatCode(e.key): e.value
        },
        'bids': [for (final b in bids) _seatedBidToJson(b)],
        'contract': contract == null ? null : _contractToJson(contract!),
        'trick': _playsToJson(trick),
        'lastTrick': _playsToJson(lastTrick),
        'tricksWon': _teamsToJson(tricksWon),
        'score': _teamsToJson(score),
        'target': target,
        'winner': winner == null ? null : teamCode(winner!),
        'lastDeal': lastDeal == null ? null : _dealToJson(lastDeal!),
        'legalBids': [for (final b in legalBids) bidToJson(b)],
        'legalCards': legalCards.map(cardCode).toList(),
      };

  factory PlayerView.fromJson(Map<String, Object?> json) {
    final seat = seatFromCode(json['seat'] as String);
    final turn = json['turn'] as String?;
    final currentSeat = turn == null ? null : seatFromCode(turn);
    List<Object?> list(String key) => json[key] as List;
    Map<String, Object?> map(Object? value) =>
        (value as Map).cast<String, Object?>();
    return PlayerView(
      seat: seat,
      phase: GamePhase.values.byName(json['phase'] as String),
      dealer: seatFromCode(json['dealer'] as String),
      currentSeat: currentSeat,
      hand: [for (final c in list('hand')) cardFromCode(c as String)],
      handSizes: {
        for (final e in map(json['handSizes']).entries)
          seatFromCode(e.key): e.value as int,
      },
      bids: [for (final b in list('bids')) _seatedBidFromJson(map(b))],
      contract: json['contract'] == null
          ? null
          : _contractFromJson(map(json['contract'])),
      trick: _playsFromJson(list('trick')),
      lastTrick: _playsFromJson(list('lastTrick')),
      tricksWon: _teamsFromJson(map(json['tricksWon'])),
      score: _teamsFromJson(map(json['score'])),
      target: json['target'] as int,
      winner: json['winner'] == null
          ? null
          : teamFromCode(json['winner'] as String),
      lastDeal: json['lastDeal'] == null
          ? null
          : _dealFromJson(map(json['lastDeal'])),
      legalBids: [
        for (final b in list('legalBids')) bidFromJson(seat, map(b)),
      ],
      legalCards: [
        for (final c in list('legalCards')) cardFromCode(c as String),
      ],
    );
  }
}

Map<String, Object?> _seatedBidToJson(BidAction action) =>
    {'seat': seatCode(action.seat), ...bidToJson(action)};

BidAction _seatedBidFromJson(Map<String, Object?> json) =>
    bidFromJson(seatFromCode(json['seat'] as String), json);

List<Object?> _playsToJson(List<Play> plays) => [
      for (final p in plays)
        {'seat': seatCode(p.seat), 'card': cardCode(p.card)}
    ];

List<Play> _playsFromJson(List<Object?> json) => [
      for (final p in json.cast<Map>())
        Play(seatFromCode(p['seat'] as String),
            cardFromCode(p['card'] as String)),
    ];

Map<String, Object?> _teamsToJson(Map<Team, int> values) =>
    {for (final e in values.entries) teamCode(e.key): e.value};

Map<Team, int> _teamsFromJson(Map<String, Object?> json) =>
    {for (final e in json.entries) teamFromCode(e.key): e.value as int};

Map<String, Object?> _contractToJson(BidResult contract) => {
      'mode': contract.mode.name,
      'multiplier': contract.multiplier.factor,
      'announcer': teamCode(contract.announcer),
    };

BidResult _contractFromJson(Map<String, Object?> json) => BidResult(
      modeFromName(json['mode'] as String),
      teamFromCode(json['announcer'] as String),
      Multiplier.values
          .firstWhere((m) => m.factor == json['multiplier'] as int),
    );

Map<String, Object?> _dealToJson(DealSummary deal) => {
      'contract': _contractToJson(deal.contract),
      'cardPoints': {'NS': deal.nsCardPoints, 'EW': deal.ewCardPoints},
      'points': {
        'NS': deal.score.points(Team.ns),
        'EW': deal.score.points(Team.ew),
      },
      'sweep': deal.score.sweepingTeam == null
          ? null
          : teamCode(deal.score.sweepingTeam!),
      'instantWin': deal.score.instantWin,
    };

DealSummary _dealFromJson(Map<String, Object?> json) {
  final cardPoints = (json['cardPoints'] as Map).cast<String, Object?>();
  final points = (json['points'] as Map).cast<String, Object?>();
  final sweep = json['sweep'] as String?;
  return DealSummary(
    contract: _contractFromJson((json['contract'] as Map).cast()),
    nsCardPoints: cardPoints['NS'] as int,
    ewCardPoints: cardPoints['EW'] as int,
    score: DealScore.points(
      ns: points['NS'] as int,
      ew: points['EW'] as int,
      sweepingTeam: sweep == null ? null : teamFromCode(sweep),
      instantWin: json['instantWin'] as bool,
    ),
  );
}
