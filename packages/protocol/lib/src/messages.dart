import 'dart:convert';

import 'package:belote_engine/belote_engine.dart';

/// Protocol version spoken by this package (P-FRAME-05).
const protocolVersion = 1;

/// Largest message accepted, in bytes (P-FRAME-02).
const maxMessageBytes = 8 * 1024;

/// Encodes [message] as one JSON text (P-FRAME-01).
String encodeMessage(Message message) => jsonEncode(message.toJson());

/// Decodes one JSON text into a phone → host message. Throws
/// [FormatException] if it is too long or not understood.
ClientMessage decodeClient(String text) =>
    ClientMessage.fromJson(_decode(text));

/// Decodes one JSON text into a host → phone message.
HostMessage decodeHost(String text) => HostMessage.fromJson(_decode(text));

Map<String, Object?> _decode(String text) {
  if (utf8.encode(text).length > maxMessageBytes) {
    throw const FormatException('Message too long');
  }
  final json = jsonDecode(text);
  if (json is! Map) throw FormatException('Not an object', text);
  return json.cast<String, Object?>();
}

T _field<T>(Map<String, Object?> json, String name) {
  final value = json[name];
  if (value is! T) throw FormatException('Bad field "$name"', json);
  return value;
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map) throw FormatException('Not an object', value);
  return value.cast<String, Object?>();
}

/// Any protocol message.
sealed class Message {
  const Message();

  /// The type tag `t`.
  String get type;

  Map<String, Object?> toJson() => {'t': type, ..._body()};

  Map<String, Object?> _body();
}

// ----------------------------------------------------------- phone → host

/// A message from a phone to the host (P-UP).
sealed class ClientMessage extends Message {
  const ClientMessage();

  factory ClientMessage.fromJson(Map<String, Object?> json) {
    switch (json['t']) {
      case 'hello':
        return Hello(
          version: _field<int>(json, 'v'),
          device: _field<String>(json, 'device'),
          nick: _field<String>(json, 'nick'),
          token: json['token'] as String?,
          lastEvent: json['lastEvent'] as int?,
        );
      case 'ready':
        return Ready(_field<bool>(json, 'ready'));
      case 'settings':
        return Settings(
            BotLevel.values.byName(_field<String>(json, 'difficulty')));
      case 'teams':
        final partner = json['partner'];
        if (partner != null && partner is! String) {
          throw const FormatException('partner must be a nickname or null');
        }
        return Teams(partner as String?);
      case 'start':
        return const Start();
      case 'bid':
        return BidMessage(_field<int>(json, 'seq'), _map(json['bid']));
      case 'play':
        return PlayMessage(_field<int>(json, 'seq'),
            cardFromCode(_field<String>(json, 'card')));
      case 'next':
        return const Next();
      case 'newMatch':
        return NewMatch(reroll: json['reroll'] == true);
      case 'leave':
        return const Leave();
      case 'ping':
        return const Ping();
    }
    throw FormatException('Unknown message', json);
  }
}

class Hello extends ClientMessage {
  const Hello({
    this.version = protocolVersion,
    required this.device,
    required this.nick,
    this.token,
    this.lastEvent,
  });

  final int version;
  final String device;
  final String nick;
  final String? token;
  final int? lastEvent;

  @override
  String get type => 'hello';

  @override
  Map<String, Object?> _body() => {
        'v': version,
        'device': device,
        'nick': nick,
        if (token != null) 'token': token,
        if (lastEvent != null) 'lastEvent': lastEvent,
      };
}

class Ready extends ClientMessage {
  const Ready(this.ready);

  final bool ready;

  @override
  String get type => 'ready';

  @override
  Map<String, Object?> _body() => {'ready': ready};
}

class Settings extends ClientMessage {
  const Settings(this.difficulty);

  final BotLevel difficulty;

  @override
  String get type => 'settings';

  @override
  Map<String, Object?> _body() => {'difficulty': difficulty.name};
}

/// How teams are made (R-MP-DICE-06): the creator's partner, or null for
/// dice.
class Teams extends ClientMessage {
  const Teams(this.partner);

  final String? partner;

  @override
  String get type => 'teams';

  @override
  Map<String, Object?> _body() => {'partner': partner};
}

class Start extends ClientMessage {
  const Start();

  @override
  String get type => 'start';

  @override
  Map<String, Object?> _body() => const {};
}

/// A bid. The seat is the sender's: [bid] holds the bid without its seat.
class BidMessage extends ClientMessage {
  const BidMessage(this.seq, this.bid);

  final int seq;
  final Map<String, Object?> bid;

  @override
  String get type => 'bid';

  @override
  Map<String, Object?> _body() => {'seq': seq, 'bid': bid};
}

class PlayMessage extends ClientMessage {
  const PlayMessage(this.seq, this.card);

  final int seq;
  final Card card;

  @override
  String get type => 'play';

  @override
  Map<String, Object?> _body() => {'seq': seq, 'card': cardCode(card)};
}

class Next extends ClientMessage {
  const Next();

  @override
  String get type => 'next';

  @override
  Map<String, Object?> _body() => const {};
}

class NewMatch extends ClientMessage {
  const NewMatch({this.reroll = false});

  final bool reroll;

  @override
  String get type => 'newMatch';

  @override
  Map<String, Object?> _body() => {'reroll': reroll};
}

class Leave extends ClientMessage {
  const Leave();

  @override
  String get type => 'leave';

  @override
  Map<String, Object?> _body() => const {};
}

class Ping extends ClientMessage {
  const Ping();

  @override
  String get type => 'ping';

  @override
  Map<String, Object?> _body() => const {};
}

// ----------------------------------------------------------- host → phone

/// A message from the host to a phone (P-DOWN).
sealed class HostMessage extends Message {
  const HostMessage();

  factory HostMessage.fromJson(Map<String, Object?> json) {
    switch (json['t']) {
      case 'welcome':
        return Welcome(
          token: _field<String>(json, 'token'),
          seat: json['seat'] == null
              ? null
              : seatFromCode(_field<String>(json, 'seat')),
          room: RoomInfo.fromJson(_map(json['room'])),
        );
      case 'room':
        return RoomMessage(RoomInfo.fromJson(_map(json['room'])));
      case 'dice':
        return DiceMessage(
          rounds: [
            for (final round in _field<List>(json, 'rounds'))
              _map(round).map((nick, roll) => MapEntry(nick, roll as int)),
          ],
          seating: _map(json['seating']).map(
              (nick, seat) => MapEntry(nick, seatFromCode(seat as String))),
        );
      case 'event':
        return EventMessage(
          n: _field<int>(json, 'n'),
          hostNow: _field<int>(json, 'hostNow'),
          event: _map(json['e']),
          view: PlayerView.fromJson(_map(json['view'])),
          deadline: json['deadline'] as int?,
        );
      case 'error':
        return ErrorMessage(
            _field<String>(json, 'code'), json['message'] as String? ?? '');
      case 'closed':
        return Closed(_field<String>(json, 'reason'));
    }
    throw FormatException('Unknown message', json);
  }
}

/// A player as shown in the lobby.
class PlayerInfo {
  const PlayerInfo({
    required this.nick,
    required this.ready,
    required this.connected,
    this.seat,
    this.bot = false,
  });

  final String nick;
  final bool ready;
  final bool connected;
  final Seat? seat;

  /// True when a bot currently plays this player's seat.
  final bool bot;

  Map<String, Object?> toJson() => {
        'nick': nick,
        'ready': ready,
        'connected': connected,
        if (seat != null) 'seat': seatCode(seat!),
        if (bot) 'bot': true,
      };

  factory PlayerInfo.fromJson(Map<String, Object?> json) => PlayerInfo(
        nick: _field<String>(json, 'nick'),
        ready: _field<bool>(json, 'ready'),
        connected: _field<bool>(json, 'connected'),
        seat: json['seat'] == null
            ? null
            : seatFromCode(_field<String>(json, 'seat')),
        bot: json['bot'] == true,
      );
}

/// The lobby: players, creator, bot level and phase.
class RoomInfo {
  const RoomInfo({
    required this.players,
    required this.creator,
    required this.difficulty,
    this.partner,
    required this.phase,
  });

  final List<PlayerInfo> players;
  final String creator;
  final BotLevel difficulty;

  /// The creator's chosen partner, or null when teams are made by dice.
  final String? partner;

  /// `lobby`, `playing` or `over`.
  final String phase;

  Map<String, Object?> toJson() => {
        'players': [for (final p in players) p.toJson()],
        'creator': creator,
        'difficulty': difficulty.name,
        'partner': partner,
        'phase': phase,
      };

  factory RoomInfo.fromJson(Map<String, Object?> json) => RoomInfo(
        players: [
          for (final p in _field<List>(json, 'players'))
            PlayerInfo.fromJson(_map(p)),
        ],
        creator: _field<String>(json, 'creator'),
        difficulty: BotLevel.values.byName(_field<String>(json, 'difficulty')),
        partner: json['partner'] is String ? json['partner'] as String : null,
        phase: _field<String>(json, 'phase'),
      );
}

class Welcome extends HostMessage {
  const Welcome({required this.token, this.seat, required this.room});

  final String token;
  final Seat? seat;
  final RoomInfo room;

  @override
  String get type => 'welcome';

  @override
  Map<String, Object?> _body() => {
        'token': token,
        'seat': seat == null ? null : seatCode(seat!),
        'room': room.toJson(),
      };
}

class RoomMessage extends HostMessage {
  const RoomMessage(this.room);

  final RoomInfo room;

  @override
  String get type => 'room';

  @override
  Map<String, Object?> _body() => {'room': room.toJson()};
}

/// The dice rolls for the teams (R-MP-DICE): each round maps a name (player
/// nick or bot name) to its roll; [seating] gives the resulting seats.
class DiceMessage extends HostMessage {
  const DiceMessage({required this.rounds, required this.seating});

  final List<Map<String, int>> rounds;
  final Map<String, Seat> seating;

  @override
  String get type => 'dice';

  @override
  Map<String, Object?> _body() => {
        'rounds': rounds,
        'seating': seating.map((nick, seat) => MapEntry(nick, seatCode(seat))),
      };
}

/// One numbered game event, with the receiver's full view after it, the host
/// clock and the current turn deadline.
class EventMessage extends HostMessage {
  const EventMessage({
    required this.n,
    required this.hostNow,
    required this.event,
    required this.view,
    this.deadline,
  });

  final int n;
  final int hostNow;
  final Map<String, Object?> event;
  final PlayerView view;
  final int? deadline;

  @override
  String get type => 'event';

  @override
  Map<String, Object?> _body() => {
        'n': n,
        'hostNow': hostNow,
        'e': event,
        'view': view.toJson(),
        'deadline': deadline,
      };
}

class ErrorMessage extends HostMessage {
  const ErrorMessage(this.code, [this.message = '']);

  /// One of P-ERR: `version`, `full`, `nick`, `started`, `notCreator`,
  /// `notReady`, `turn`, `illegal`, `bad`, `rate`.
  final String code;
  final String message;

  @override
  String get type => 'error';

  @override
  Map<String, Object?> _body() => {'code': code, 'message': message};
}

class Closed extends HostMessage {
  const Closed(this.reason);

  /// `hostLeft`, `kicked` or `roomClosed`.
  final String reason;

  @override
  String get type => 'closed';

  @override
  Map<String, Object?> _body() => {'reason': reason};
}
