import 'dart:async';

import 'package:belote_engine/belote_engine.dart';
import 'package:belote_protocol/belote_protocol.dart';

import '../net/connection.dart';
import 'table_game.dart' show TablePhase;
import 'table_model.dart';

/// Where a multiplayer session stands.
enum SessionStage { connecting, lobby, playing, closed }

/// A table played against a host (another phone, or this phone's own room):
/// it sends the local player's actions and shows the views the host sends.
///
/// The host speaks in engine seats; the table screen always shows the local
/// player at the bottom. This session rotates every seat so that the player's
/// engine seat becomes South, and swaps the teams so that NS is always "us".
class RemoteTableSession extends TableSession {
  RemoteTableSession(
    this._connection, {
    required this.nick,
    required this.device,
    String? token,
    this.pingEvery = const Duration(seconds: 5),
    this.reconnect,
    this.retryDelays = defaultRetryDelays,
  }) : _token = token {
    _attach(_connection);
    _ping = Timer.periodic(pingEvery, (_) {
      if (!_reconnecting) _connection.send(const Ping());
    });
  }

  /// Waits between reconnection attempts: about a minute in all, after which
  /// the host has given the seat to a bot anyway (R-MP-LINK-03).
  static const defaultRetryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 8),
    Duration(seconds: 10),
    Duration(seconds: 15),
    Duration(seconds: 15),
  ];

  HostConnection _connection;
  final String nick;
  final String device;
  final Duration pingEvery;

  /// Opens a new link to the same host after a drop; null for the creator's
  /// own phone, whose room lives in this app.
  final Future<HostConnection> Function()? reconnect;
  final List<Duration> retryDelays;
  StreamSubscription<HostMessage>? _subscription;
  late final Timer _ping;
  bool _reconnecting = false;
  Timer? _retry;

  SessionStage _stage = SessionStage.connecting;
  String? _token;
  RoomInfo? _room;
  DiceMessage? _dice;
  PlayerView? _view;
  Map<String, Object?>? _lastEvent;
  int? _deadline;
  int _clockOffset = 0;
  int _seq = 0;
  String? _errorCode;
  String? _closedReason;
  bool _disposed = false;

  SessionStage get stage => _stage;
  RoomInfo? get room => _room;

  /// The team dice, once the game has started.
  DiceMessage? get dice => _dice;

  /// The reconnection token given by the host.
  String? get token => _token;

  /// The last error the host sent (P-ERR code), if any.
  String? get errorCode => _errorCode;

  /// Why the host closed the connection (`hostLeft`…), if it did.
  String? get closedReason => _closedReason;

  /// The link dropped and the session is trying to get back in.
  bool get reconnecting => _reconnecting;

  bool get isCreator => _room?.creator == nick;

  /// This player's seat in the host's game, once seated.
  Seat? get mySeat => _view?.seat ?? _seatInRoom;

  Seat? get _seatInRoom =>
      _room?.players.where((p) => p.nick == nick).firstOrNull?.seat;

  @override
  TableModel get game => _RemoteTable(this);

  // ------------------------------------------------------------- actions

  void setReady(bool ready) => _connection.send(Ready(ready));

  void setDifficulty(BotLevel level) => _connection.send(Settings(level));

  /// Teams by a chosen partner, or by dice when [partner] is null
  /// (R-MP-DICE-06, creator only).
  void setPartner(String? partner) => _connection.send(Teams(partner));

  void start() => _connection.send(const Start());

  @override
  void bid(BidAction action) =>
      _connection.send(BidMessage(++_seq, bidToJson(action)));

  @override
  void playCard(Card card) => _connection.send(PlayMessage(++_seq, card));

  @override
  void nextDeal() => _connection.send(const Next());

  @override
  void newMatch({bool reroll = false}) =>
      _connection.send(NewMatch(reroll: reroll));

  /// Leaves the room. For the creator, this ends the game for everyone.
  void leave() {
    _connection.send(const Leave());
    _close('left');
  }

  // ------------------------------------------------------------ messages

  void _onMessage(HostMessage message) {
    switch (message) {
      case Welcome(:final token, :final room):
        _token = token;
        _room = room;
        if (_stage == SessionStage.connecting) {
          _stage =
              room.phase == 'lobby' ? SessionStage.lobby : SessionStage.playing;
        }
      case RoomMessage(:final room):
        _room = room;
      case DiceMessage():
        _dice = message;
      case EventMessage(:final hostNow, :final event, :final view):
        _clockOffset = hostNow - DateTime.now().millisecondsSinceEpoch;
        _view = view;
        _lastEvent = event;
        _deadline = message.deadline;
        _stage = SessionStage.playing;
      case ErrorMessage(:final code):
        _errorCode = code;
      case Closed(:final reason):
        _closedReason = reason;
        _close(reason);
        return;
    }
    _notify();
  }

  void _attach(HostConnection connection) {
    _connection = connection;
    _subscription = connection.messages.listen(_onMessage, onDone: _onDone);
    connection.send(Hello(device: device, nick: nick, token: _token));
  }

  void _onDone() {
    // The host said why it closed, or it never let us in: nothing to retry.
    if (_closedReason != null ||
        _token == null ||
        reconnect == null ||
        _stage == SessionStage.closed) {
      return _close(_closedReason ?? 'connectionLost');
    }
    _reconnecting = true;
    _notify();
    _retryFrom(0);
  }

  void _retryFrom(int attempt) {
    if (attempt >= retryDelays.length) {
      _reconnecting = false;
      return _close('connectionLost');
    }
    _retry = Timer(retryDelays[attempt], () async {
      try {
        final connection = await reconnect!();
        if (_disposed || _stage == SessionStage.closed) {
          connection.close();
          return;
        }
        _reconnecting = false;
        _attach(connection);
        _notify();
      } on Object {
        if (!_disposed) _retryFrom(attempt + 1);
      }
    });
  }

  void _close(String reason) {
    if (_stage == SessionStage.closed) return;
    _closedReason ??= reason;
    _stage = SessionStage.closed;
    _reconnecting = false;
    _ping.cancel();
    _retry?.cancel();
    _subscription?.cancel();
    _connection.close();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ping.cancel();
    _retry?.cancel();
    _subscription?.cancel();
    _connection.close();
    super.dispose();
  }
}

/// The host's view of one player, rotated so that player sits at the bottom.
class _RemoteTable implements TableModel {
  _RemoteTable(this._session);

  final RemoteTableSession _session;

  PlayerView? get _view => _session._view;

  Seat get _me => _view?.seat ?? Seat.south;

  /// Engine seat → screen seat.
  Seat _shown(Seat seat) =>
      Seat.values[(seat.index - _me.index + 4) % Seat.values.length];

  /// Screen seat → engine seat.
  Seat _real(Seat seat) =>
      Seat.values[(seat.index + _me.index) % Seat.values.length];

  /// Engine team → screen team (NS is always the player's own team).
  Team _shownTeam(Team team) => _me.team == Team.ns ? team : team.opponent;

  BidAction _shownBid(BidAction action) =>
      bidFromJson(_shown(action.seat), bidToJson(action));

  BidResult _shownContract(BidResult contract) => BidResult(
      contract.mode, _shownTeam(contract.announcer), contract.multiplier);

  @override
  TablePhase get phase => switch (_view?.phase) {
        GamePhase.playing => TablePhase.playing,
        GamePhase.dealOver => TablePhase.dealOver,
        GamePhase.matchOver => TablePhase.matchOver,
        _ => TablePhase.bidding,
      };

  @override
  Seat get dealer => _shown(_view?.dealer ?? Seat.south);

  @override
  Seat get human => Seat.south;

  @override
  Seat? get currentSeat {
    final turn = _view?.currentSeat;
    return turn == null ? null : _shown(turn);
  }

  @override
  bool get isHumanTurn => currentSeat == human;

  @override
  List<Card> get humanHand => _view?.hand ?? const [];

  @override
  List<BidAction> humanBids() =>
      [for (final b in _view?.legalBids ?? const <BidAction>[]) _shownBid(b)];

  @override
  List<Card> humanPlays() => _view?.legalCards ?? const [];

  @override
  int handSize(Seat seat) => _view?.handSizes[_real(seat)] ?? 0;

  @override
  Map<Seat, BidAction> get lastBids => {
        for (final b in _view?.bids ?? const <BidAction>[])
          _shown(b.seat): _shownBid(b),
      };

  @override
  BidResult? get contract {
    final contract = _view?.contract;
    return contract == null ? null : _shownContract(contract);
  }

  List<Play> _shownPlays(List<Play> plays) =>
      [for (final p in plays) Play(_shown(p.seat), p.card)];

  @override
  List<Play> get trickOnTable {
    final view = _view;
    if (view == null) return const [];
    return _shownPlays(view.trick.isNotEmpty ? view.trick : view.lastTrick);
  }

  @override
  Seat? get trickWinner {
    final view = _view;
    final contract = view?.contract;
    if (view == null ||
        contract == null ||
        view.trick.isNotEmpty ||
        view.lastTrick.length != 4) {
      return null;
    }
    final lead = view.lastTrick.first.card.suit;
    var best = view.lastTrick.first;
    for (final p in view.lastTrick.skip(1)) {
      if (compareCards(p.card, best.card, lead, contract.mode) > 0) best = p;
    }
    return _shown(best.seat);
  }

  @override
  Card? get masterCard {
    final event = _session._lastEvent;
    final view = _view;
    if (event == null || view == null) return null;
    if (event['k'] != 'card' || event['master'] != true) return null;
    if (event['seat'] != seatCode(view.seat)) return null;
    final card = cardFromCode(event['card'] as String);
    return trickOnTable.any((p) => p.seat == human && p.card == card)
        ? card
        : null;
  }

  @override
  DealSummary? get lastDeal {
    final deal = _view?.lastDeal;
    if (deal == null) return null;
    final mine = _me.team;
    int cardPoints(Team team) =>
        team == Team.ns ? deal.nsCardPoints : deal.ewCardPoints;
    final sweep = deal.score.sweepingTeam;
    return DealSummary(
      contract: _shownContract(deal.contract),
      nsCardPoints: cardPoints(mine),
      ewCardPoints: cardPoints(mine.opponent),
      score: DealScore.points(
        ns: deal.score.points(mine),
        ew: deal.score.points(mine.opponent),
        sweepingTeam: sweep == null ? null : _shownTeam(sweep),
        instantWin: deal.score.instantWin,
      ),
    );
  }

  @override
  int score(Team team) =>
      _view?.score[_me.team == Team.ns ? team : team.opponent] ?? 0;

  @override
  int get target => _view?.target ?? 150;

  @override
  Team? get winner {
    final winner = _view?.winner;
    return winner == null ? null : _shownTeam(winner);
  }

  @override
  String? nameOf(Seat seat) {
    final real = _real(seat);
    if (real == _me) return _session.nick;
    final player =
        _session._room?.players.where((p) => p.seat == real).firstOrNull;
    return player?.nick;
  }

  @override
  int? get deadline {
    final deadline = _session._deadline;
    return deadline == null ? null : deadline - _session._clockOffset;
  }

  @override
  bool get canStartNewMatch => _session.isCreator;
}
