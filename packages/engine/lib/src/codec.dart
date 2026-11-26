import 'card.dart';
import 'game_mode.dart';
import 'negotiation.dart';
import 'seat.dart';

/// Wire encodings shared by the host and the phones (P-ENC).

const _suitLetters = {
  Suit.clubs: 'C',
  Suit.diamonds: 'D',
  Suit.hearts: 'H',
  Suit.spades: 'S',
};

const _rankLetters = {
  Rank.ace: 'A',
  Rank.king: 'K',
  Rank.queen: 'Q',
  Rank.jack: 'J',
  Rank.ten: 'T',
  Rank.nine: '9',
  Rank.eight: '8',
  Rank.seven: '7',
};

const _seatLetters = {
  Seat.south: 'S',
  Seat.east: 'E',
  Seat.north: 'N',
  Seat.west: 'W',
};

K _keyOf<K>(Map<K, String> map, String value, String what) {
  for (final entry in map.entries) {
    if (entry.value == value) return entry.key;
  }
  throw FormatException('Unknown $what', value);
}

/// A card as suit letter + rank letter: `HJ` is the jack of hearts.
String cardCode(Card card) =>
    '${_suitLetters[card.suit]}${_rankLetters[card.rank]}';

Card cardFromCode(String code) {
  if (code.length != 2) throw FormatException('Unknown card', code);
  return Card(_keyOf(_suitLetters, code[0], 'card'),
      _keyOf(_rankLetters, code[1], 'card'));
}

String seatCode(Seat seat) => _seatLetters[seat]!;

Seat seatFromCode(String code) => _keyOf(_seatLetters, code, 'seat');

String teamCode(Team team) => team == Team.ns ? 'NS' : 'EW';

Team teamFromCode(String code) => switch (code) {
      'NS' => Team.ns,
      'EW' => Team.ew,
      _ => throw FormatException('Unknown team', code),
    };

GameMode modeFromName(String name) {
  for (final mode in GameMode.values) {
    if (mode.name == name) return mode;
  }
  throw FormatException('Unknown mode', name);
}

/// A bid without its seat: the seat travels next to it.
Map<String, Object?> bidToJson(BidAction action) => switch (action) {
      Announce(:final mode) => {'k': 'announce', 'mode': mode.name},
      Accept() => {'k': 'accept'},
      Double(:final target) => {'k': 'double', 'target': target.name},
      Redouble(:final target) => {'k': 'redouble', 'target': target.name},
    };

BidAction bidFromJson(Seat seat, Map<String, Object?> json) {
  String field(String name) {
    final value = json[name];
    if (value is! String) throw FormatException('Missing $name', json);
    return value;
  }

  return switch (json['k']) {
    'announce' => Announce(seat, modeFromName(field('mode'))),
    'accept' => Accept(seat),
    'double' => Double(seat, modeFromName(field('target'))),
    'redouble' => Redouble(seat, modeFromName(field('target'))),
    _ => throw FormatException('Unknown bid', json),
  };
}
