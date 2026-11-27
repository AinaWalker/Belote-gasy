import 'dart:math';

import 'package:belote_engine/belote_engine.dart';
import 'package:belote_protocol/belote_protocol.dart';

import 'dice.dart';
import 'scheduler.dart';

/// A connection to one phone, whatever the transport (local Wi-Fi WebSocket,
/// Nearby Connections, in-process for the creator's own phone…).
abstract interface class Link {
  /// Sends one encoded message.
  void send(String text);

  /// Closes the connection from the host's side.
  void close();
}

class _Player {
  _Player(this.nick, this.device, this.token);

  final String nick;
  final String device;
  final String token;
  bool ready = false;
  Link? link;
  Seat? seat;
  int lastSeq = 0;

  /// Automatic actions in a row (R-MP-LINK-04).
  int autos = 0;
  bool botControlled = false;
  bool left = false;
  bool pressedNext = false;
  Scheduled? silence;

  bool get connected => link != null;
}

/// The authoritative host of one game room (specs/multiplayer.md).
///
/// Transport-agnostic: a transport calls [connect], [receive] and [disconnect]
/// for each phone, and the room answers through [Link.send]. All timing goes
/// through a [Scheduler], so tests run on a fake clock.
class Room {
  Room({
    required this.seed,
    Scheduler? scheduler,
    this.turnTimeout = const Duration(seconds: 60),
    this.botDelay = const Duration(milliseconds: 700),
    this.trickPause = const Duration(milliseconds: 1200),
    this.nextDealTimeout = const Duration(seconds: 20),
    this.silenceTimeout = const Duration(seconds: 15),
    this.maxMessagesPerSecond = 10,
  }) : scheduler = scheduler ?? const RealScheduler();

  /// Seed of the game (shuffle, cuts, dealer) and of the dice.
  final int seed;
  final Scheduler scheduler;
  final Duration turnTimeout;
  final Duration botDelay;
  final Duration trickPause;
  final Duration nextDealTimeout;
  final Duration silenceTimeout;
  final int maxMessagesPerSecond;

  final List<_Player> _players = [];
  final Map<Link, _Player?> _links = {};
  final Map<Link, List<int>> _recent = {};
  final Random _tokens = Random.secure();

  BotLevel _difficulty = BotLevel.medium;

  /// The creator's chosen partner, or null for dice (R-MP-DICE-06).
  String? _partner;
  Game? _game;
  Bot? _bot;
  int _diceRolls = 0;
  int _eventNumber = 0;
  int? _deadline;
  Scheduled? _timer;
  bool _closed = false;

  /// The seat of every name, players and bots alike, once the game started.
  Map<String, Seat> _seating = {};

  /// The game, once the creator has started it.
  Game? get game => _game;

  bool get isClosed => _closed;

  bool isConnected(String nick) =>
      _players.any((p) => p.nick == nick && p.connected);

  /// True if a bot plays [seat]: an empty seat, a player who left, or a
  /// disconnected player after 2 automatic actions.
  bool isBotControlled(Seat seat) {
    final player = _playerAt(seat);
    return player == null || player.botControlled;
  }

  /// Closes the room: every phone is told the host left (R-MP-LINK-07).
  void close() {
    if (!_closed) _closeRoom();
  }

  // -------------------------------------------------------------- transport

  void connect(Link link) {
    if (_closed) {
      link.close();
      return;
    }
    _links[link] = null;
  }

  void disconnect(Link link) {
    final player = _links.remove(link);
    _recent.remove(link);
    if (player == null || player.link != link) return;
    player.link = null;
    player.silence?.cancel();
    if (_game == null && !player.left) {
      // Still in the lobby: the place is kept so the phone can come back.
      player.ready = false;
    }
    _broadcastRoom();
  }

  void receive(Link link, String text) {
    if (_closed || !_links.containsKey(link)) return;
    if (!_withinRate(link)) {
      _error(link, 'rate', 'Too many messages');
      _drop(link);
      return;
    }
    final ClientMessage message;
    try {
      message = decodeClient(text);
    } on FormatException catch (e) {
      _error(link, 'bad', e.message);
      return;
    }
    final player = _links[link];
    if (player == null) {
      if (message is Hello) {
        _hello(link, message);
      } else {
        _error(link, 'bad', 'Say hello first');
      }
      return;
    }
    _listen(player);
    switch (message) {
      case Hello():
        _error(link, 'bad', 'Already said hello');
      case Ready(:final ready):
        if (_game == null) {
          player.ready = ready;
          _broadcastRoom();
        }
      case Settings(:final difficulty):
        if (!_isCreator(player)) return _error(link, 'notCreator');
        _difficulty = difficulty;
        _broadcastRoom();
      case Teams(:final partner):
        _teams(player, partner);
      case Start():
        _start(player);
      case BidMessage(:final seq, :final bid):
        _act(player, seq, (seat) {
          try {
            return BidCommand(bidFromJson(seat, bid));
          } on FormatException {
            return null;
          }
        });
      case PlayMessage(:final seq, :final card):
        _act(player, seq, (seat) => PlayCommand(seat, card));
      case Next():
        _next(player);
      case NewMatch(:final reroll):
        _newMatch(player, reroll: reroll);
      case Leave():
        _leave(player);
      case Ping():
        break;
    }
  }

  // ----------------------------------------------------------------- lobby

  void _hello(Link link, Hello hello) {
    if (hello.version != protocolVersion) {
      _error(link, 'version', 'Protocol $protocolVersion only');
      return _drop(link);
    }
    final token = hello.token;
    if (token != null) {
      final player = _players.where((p) => p.token == token).firstOrNull;
      if (player != null && !player.left) return _rejoin(link, player);
    }
    if (_game != null) {
      _error(link, 'started', 'The game has already started');
      return _drop(link);
    }
    final nick = hello.nick.trim();
    final taken =
        _players.any((p) => p.nick.toLowerCase() == nick.toLowerCase());
    if (nick.isEmpty ||
        nick.length > 16 ||
        taken ||
        RegExp(r'^bot \d$', caseSensitive: false).hasMatch(nick)) {
      _error(link, 'nick', 'Nickname invalid or taken');
      return _drop(link);
    }
    if (_players.length >= 4) {
      _error(link, 'full', 'The room is full');
      return _drop(link);
    }
    final player = _Player(nick, hello.device, _newToken());
    _players.add(player);
    _attach(link, player);
    link.send(encodeMessage(Welcome(token: player.token, room: _roomInfo())));
    _broadcastRoom(except: player);
  }

  void _rejoin(Link link, _Player player) {
    final old = player.link;
    if (old != null) {
      _links.remove(old);
      old.close();
    }
    _attach(link, player);
    player
      ..botControlled = false
      ..autos = 0;
    link.send(encodeMessage(
        Welcome(token: player.token, seat: player.seat, room: _roomInfo())));
    final game = _game;
    final seat = player.seat;
    if (game != null && seat != null) {
      _sendEvent(player, {'k': 'sync'});
      _schedule();
    }
    _broadcastRoom(except: player);
  }

  void _attach(Link link, _Player player) {
    _links[link] = player;
    player.link = link;
    _listen(player);
  }

  void _teams(_Player player, String? partner) {
    final link = player.link!;
    if (!_isCreator(player)) return _error(link, 'notCreator');
    if (_game != null) return _error(link, 'started');
    if (partner != null &&
        !_players.skip(1).any((p) => p.nick == partner && !p.left)) {
      return _error(link, 'bad', 'The partner must be another player here');
    }
    _partner = partner;
    _broadcastRoom();
  }

  void _start(_Player player) {
    if (!_isCreator(player)) return _error(player.link!, 'notCreator');
    if (_game != null) return _error(player.link!, 'started');
    final waiting = _players.skip(1).any((p) => !p.ready);
    if (waiting) return _error(player.link!, 'notReady');
    _game = Game(seed: seed);
    _bot = Bot.forLevel(_difficulty, Random(seed + 1));
    _rollDice();
    _afterChange({'k': 'start'});
  }

  void _rollDice() {
    final names = [for (final p in _players.where((p) => !p.left)) p.nick];
    for (var i = 1; names.length < 4; i++) {
      names.add('bot $i');
    }
    final partner = _partner;
    final DiceResult dice;
    if (partner != null && names.contains(partner)) {
      // R-MP-DICE-07: creator South, partner North, the rest East and West.
      final others = names.where((n) => n != names.first && n != partner);
      final order = [names.first, partner, ...others];
      const seats = [Seat.south, Seat.north, Seat.east, Seat.west];
      dice = DiceResult(
          const [], {for (var i = 0; i < 4; i++) order[i]: seats[i]});
    } else {
      dice = rollTeams(names, dieFrom(seed * 31 + _diceRolls++));
    }
    _seating = dice.seating;
    for (final player in _players) {
      player.seat = player.left ? null : _seating[player.nick];
    }
    _broadcast(DiceMessage(rounds: dice.rounds, seating: dice.seating));
    _broadcastRoom();
  }

  // ------------------------------------------------------------------ game

  void _act(_Player player, int seq, GameCommand? Function(Seat seat) command) {
    final link = player.link!;
    final game = _game;
    final seat = player.seat;
    if (game == null || seat == null) return _error(link, 'turn');
    if (seq <= player.lastSeq) return; // Sent twice (R-MP-LINK-08).
    if (game.currentSeat != seat || player.botControlled) {
      return _error(link, 'turn');
    }
    final cmd = command(seat);
    if (cmd == null) return _error(link, 'bad', 'Bid not understood');
    final master = cmd is PlayCommand &&
        game.phase == GamePhase.playing &&
        isMasterPlay(game.play!, cmd.card);
    try {
      game.apply(cmd);
    } on IllegalCommandException catch (e) {
      return _error(link, 'illegal', e.message);
    }
    player
      ..lastSeq = seq
      ..autos = 0;
    _afterChange(_eventOf(cmd, auto: false, master: master));
  }

  void _autoPlay(Seat seat) {
    final game = _game!;
    final GameCommand cmd = game.phase == GamePhase.bidding
        ? BidCommand(automaticBid(game.negotiation!))
        : PlayCommand(seat, lowestLegalCard(game.play!));
    game.apply(cmd);
    final player = _playerAt(seat);
    if (player != null) {
      player.autos++;
      if (!player.connected && player.autos >= 2) {
        player.botControlled = true; // R-MP-LINK-04
        _broadcastRoom();
      }
    }
    _afterChange(_eventOf(cmd, auto: true));
  }

  void _botPlay(Seat seat) {
    final game = _game!;
    final bot = _bot!;
    final GameCommand cmd = game.phase == GamePhase.bidding
        ? BidCommand(bot.chooseBid(game.negotiation!, game.hand(seat)))
        : PlayCommand(seat, bot.chooseCard(game.play!));
    final master = cmd is PlayCommand && isMasterPlay(game.play!, cmd.card);
    game.apply(cmd);
    _afterChange(_eventOf(cmd, auto: false, master: master));
  }

  Map<String, Object?> _eventOf(GameCommand cmd,
          {required bool auto, bool master = false}) =>
      switch (cmd) {
        BidCommand(:final action) => {
            'k': 'bid',
            'seat': seatCode(action.seat),
            'bid': bidToJson(action),
            'auto': auto,
          },
        PlayCommand(:final seat, :final card) => {
            'k': 'card',
            'seat': seatCode(seat),
            'card': cardCode(card),
            'auto': auto,
            'master': master,
          },
        NextDealCommand() => {'k': 'nextDeal'},
        NewMatchCommand() => {'k': 'newMatch'},
      };

  void _next(_Player player) {
    final game = _game;
    if (game == null || game.phase != GamePhase.dealOver) return;
    player.pressedNext = true;
    final waiting = _players.any((p) =>
        p.seat != null && p.connected && !p.botControlled && !p.pressedNext);
    if (!waiting) _nextDeal();
  }

  void _nextDeal() {
    final game = _game!;
    if (game.phase != GamePhase.dealOver) return;
    game.apply(const NextDealCommand());
    _afterChange({'k': 'nextDeal'});
  }

  void _newMatch(_Player player, {required bool reroll}) {
    if (!_isCreator(player)) return _error(player.link!, 'notCreator');
    final game = _game;
    if (game == null || game.phase != GamePhase.matchOver) return;
    if (reroll) _rollDice();
    game.apply(const NewMatchCommand());
    _afterChange({'k': 'newMatch'});
  }

  void _leave(_Player player) {
    if (_isCreator(player)) return _closeRoom();
    player.left = true;
    final link = player.link;
    if (link != null) _drop(link);
    if (_game == null) {
      _players.remove(player);
      if (_partner == player.nick) _partner = null; // R-MP-DICE-08
    } else {
      player.botControlled = true; // R-MP-LINK-06
      _schedule();
    }
    _broadcastRoom();
  }

  void _closeRoom() {
    _closed = true;
    _timer?.cancel();
    for (final player in _players) {
      player.silence?.cancel();
      final link = player.link;
      if (link == null) continue;
      if (!_isCreator(player)) {
        link.send(encodeMessage(const Closed('hostLeft')));
      }
      link.close();
    }
    _links.clear();
  }

  /// After every change of the game: plan what comes next, then tell everyone.
  void _afterChange(Map<String, Object?> event) {
    _eventNumber++;
    _schedule();
    for (final player in _players) {
      _sendEvent(player, event);
    }
  }

  void _sendEvent(_Player player, Map<String, Object?> event) {
    final link = player.link;
    final seat = player.seat;
    final game = _game;
    if (link == null || seat == null || game == null) return;
    link.send(encodeMessage(EventMessage(
      n: _eventNumber,
      hostNow: scheduler.now(),
      event: event,
      view: game.viewFor(seat),
      deadline: _deadline,
    )));
  }

  /// Plans the next step: a bot move, a player's turn timer, or the next
  /// deal.
  void _schedule() {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
    final game = _game;
    if (game == null || _closed) return;
    switch (game.phase) {
      case GamePhase.bidding || GamePhase.playing:
        final seat = game.currentSeat!;
        if (isBotControlled(seat)) {
          final play = game.play;
          final trickJustEnded = play != null &&
              play.currentTrick.plays.isEmpty &&
              play.completedTricks.isNotEmpty;
          _timer = scheduler.after(
              trickJustEnded ? trickPause : botDelay, () => _botPlay(seat));
        } else {
          _deadline = scheduler.now() + turnTimeout.inMilliseconds;
          _timer = scheduler.after(turnTimeout, () => _autoPlay(seat));
        }
      case GamePhase.dealOver:
        for (final player in _players) {
          player.pressedNext = false;
        }
        _timer = scheduler.after(nextDealTimeout, _nextDeal);
      case GamePhase.matchOver:
        break;
    }
  }

  // --------------------------------------------------------------- helpers

  bool _isCreator(_Player player) =>
      _players.isNotEmpty && identical(_players.first, player);

  _Player? _playerAt(Seat seat) =>
      _players.where((p) => p.seat == seat && !p.left).firstOrNull;

  RoomInfo _roomInfo() => RoomInfo(
        players: [
          for (final p in _players)
            PlayerInfo(
              nick: p.nick,
              ready: p.ready || _isCreator(p),
              connected: p.connected,
              seat: p.seat,
              bot: p.botControlled,
            ),
        ],
        creator: _players.isEmpty ? '' : _players.first.nick,
        difficulty: _difficulty,
        partner: _partner,
        phase: _game == null
            ? 'lobby'
            : _game!.phase == GamePhase.matchOver
                ? 'over'
                : 'playing',
      );

  void _broadcastRoom({_Player? except}) {
    final message = RoomMessage(_roomInfo());
    for (final player in _players) {
      if (player != except) player.link?.send(encodeMessage(message));
    }
  }

  void _broadcast(HostMessage message) {
    final text = encodeMessage(message);
    for (final player in _players) {
      player.link?.send(text);
    }
  }

  void _error(Link link, String code, [String message = '']) =>
      link.send(encodeMessage(ErrorMessage(code, message)));

  void _drop(Link link) {
    link.close();
    disconnect(link);
  }

  void _listen(_Player player) {
    player.silence?.cancel();
    final link = player.link;
    if (link == null) return;
    player.silence = scheduler.after(silenceTimeout, () {
      if (player.link == link) _drop(link); // R-MP-LINK-02
    });
  }

  bool _withinRate(Link link) {
    final now = scheduler.now();
    final times = _recent.putIfAbsent(link, () => [])
      ..removeWhere((t) => now - t >= 1000)
      ..add(now);
    return times.length <= maxMessagesPerSecond;
  }

  String _newToken() => List.generate(
      16, (_) => _tokens.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
