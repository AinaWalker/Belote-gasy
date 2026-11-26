import 'dart:math';

import 'package:belote_engine/belote_engine.dart';

import 'table_model.dart';

/// Stage of the table.
enum TablePhase { bidding, playing, dealOver, matchOver }

/// A 4-player table: the human (South) and 3 bots.
/// Pure logic, with no UI and no timers: the UI calls [advanceBot] to let
/// the bots play at its own pace.
class TableGame implements TableModel {
  TableGame({
    required Random random,
    this.human = Seat.south,
    BotLevel botLevel = BotLevel.medium,
  })  : _random = random,
        _botLevel = botLevel {
    _deck = Deck.shuffled(random); // R-DEAL-01
    _dealer = randomDealer(random); // R-DEAL-08
    _match = Match.start();
    _startDeal();
  }

  final Random _random;
  BotLevel _botLevel;
  late Bot _bot = Bot.forLevel(_botLevel, _random);

  /// Bot level (partner and opponents).
  BotLevel get botLevel => _botLevel;

  /// Changes the bot level; applies from their next move.
  set botLevel(BotLevel level) {
    if (level == _botLevel) return;
    _botLevel = level;
    _bot = Bot.forLevel(level, _random);
  }

  @override
  final Seat human;

  late Deck _deck;
  late Seat _dealer;
  late Match _match;
  late TablePhase _phase;
  late InitialDeal _initial;
  Negotiation? _negotiation;
  PlayPhase? _play;
  BidResult? _contract;
  DealSummary? _lastDeal;
  final Map<Seat, BidAction> _lastBids = {};
  List<Play> _lastTrick = const [];
  Card? _masterCard;

  @override
  TablePhase get phase => _phase;
  @override
  Seat get dealer => _dealer;
  Match get match => _match;
  Negotiation? get negotiation => _negotiation;
  PlayPhase? get play => _play;

  /// The contract played, once bidding is over.
  @override
  BidResult? get contract => _contract;

  /// The summary of the last finished deal.
  @override
  DealSummary? get lastDeal => _lastDeal;

  /// Each player's last bidding action in the current deal.
  @override
  Map<Seat, BidAction> get lastBids => Map.unmodifiable(_lastBids);

  /// The cards shown in the middle: the current trick, or the last finished
  /// trick until the next one starts.
  @override
  List<Play> get trickOnTable {
    final current = _play?.currentTrick.plays ?? const <Play>[];
    return current.isNotEmpty ? current : _lastTrick;
  }

  /// The player who must act, or `null` between deals.
  @override
  Seat? get currentSeat => switch (_phase) {
        TablePhase.bidding => _negotiation!.currentSeat,
        TablePhase.playing => _play!.currentSeat,
        _ => null,
      };

  @override
  bool get isHumanTurn => currentSeat == human;

  @override
  Seat? get trickWinner {
    final play = _play;
    if (play == null ||
        play.currentTrick.plays.isNotEmpty ||
        play.completedTricks.isEmpty ||
        _lastTrick.length != 4) {
      return null;
    }
    return play.completedTricks.last.winner;
  }

  @override
  int score(Team team) => _match.score(team);

  @override
  int get target => _match.target;

  @override
  Team? get winner => _match.winner;

  @override
  String? nameOf(Seat seat) => null;

  @override
  int? get deadline => null;

  @override
  bool get canStartNewMatch => true;

  /// The human's cards: 5 during bidding, then those left.
  @override
  List<Card> get humanHand => switch (_phase) {
        TablePhase.bidding => _initial.hands[human]!,
        _ => _play?.hands[human] ?? const [],
      };

  /// Number of cards in a player's hand (to draw the card backs).
  @override
  int handSize(Seat seat) => switch (_phase) {
        TablePhase.bidding => _initial.hands[seat]!.length,
        _ => _play?.hands[seat]?.length ?? 0,
      };

  /// The master card the human just played, while it is on the table.
  @override
  Card? get masterCard {
    final card = _masterCard;
    if (card == null) return null;
    return trickOnTable.any((p) => p.seat == human && p.card == card)
        ? card
        : null;
  }

  /// True if [card] would be a master card if the human played it.
  bool isMaster(Card card) =>
      _phase == TablePhase.playing && isHumanTurn && isMasterPlay(_play!, card);

  @override
  List<BidAction> humanBids() => isHumanTurn && _phase == TablePhase.bidding
      ? _negotiation!.validActions()
      : const [];

  @override
  List<Card> humanPlays() => isHumanTurn && _phase == TablePhase.playing
      ? _play!.validPlays()
      : const [];

  /// The human's bidding action.
  void bid(BidAction action) {
    _requireHumanTurn(TablePhase.bidding);
    _applyBid(action);
  }

  /// A card played by the human.
  void playCard(Card card) {
    _requireHumanTurn(TablePhase.playing);
    _applyPlay(card);
  }

  /// Lets the bot whose turn it is play. Returns `false` if it is the
  /// human's turn or if the deal is over.
  bool advanceBot() {
    final seat = currentSeat;
    if (seat == null || seat == human) return false;
    if (_phase == TablePhase.bidding) {
      _applyBid(_bot.chooseBid(_negotiation!, _initial.hands[seat]!));
    } else {
      _applyPlay(_bot.chooseCard(_play!));
    }
    return true;
  }

  /// Moves on to the next deal after the score summary.
  void nextDeal() {
    if (_phase != TablePhase.dealOver) {
      throw StateError('The current deal is not over.');
    }
    _dealer = nextDealer(_dealer);
    _startDeal();
  }

  /// New match at the same table: the deck is not shuffled (R-DEAL-01).
  void newMatch() {
    _match = Match.start();
    _dealer = nextDealer(_dealer);
    _startDeal();
  }

  void _requireHumanTurn(TablePhase expected) {
    if (_phase != expected || !isHumanTurn) {
      throw StateError('It is not your turn.');
    }
  }

  void _startDeal() {
    // The cut is made by the player to the right of the dealer (R-DEAL-02).
    // For now the cut is random, including for the human.
    final count = Deck.minCut + _random.nextInt(Deck.maxCut - Deck.minCut + 1);
    final from = _random.nextBool() ? CutFrom.top : CutFrom.bottom;
    _deck = _deck.cut(count, from: from);
    _initial = dealInitial(_deck, dealer: _dealer);
    _negotiation = Negotiation.start(dealer: _dealer);
    _play = null;
    _contract = null;
    _lastTrick = const [];
    _masterCard = null;
    _lastBids.clear();
    _phase = TablePhase.bidding;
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
      _phase = TablePhase.playing;
    }
  }

  void _applyPlay(Card card) {
    final before = _play!;
    if (before.currentSeat == human) {
      _masterCard = isMasterPlay(before, card) ? card : null;
    }
    _play = before.play(before.currentSeat, card);
    if (_play!.currentTrick.plays.isEmpty) {
      _lastTrick = [
        ...before.currentTrick.plays,
        Play(before.currentSeat, card)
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
    _phase = _match.isComplete ? TablePhase.matchOver : TablePhase.dealOver;
  }
}
