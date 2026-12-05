import 'package:belote_engine/belote_engine.dart';
import 'package:belote_protocol/belote_protocol.dart';
import 'package:test/test.dart';

T roundTrip<T extends Message>(T message, Message Function(String) decode) {
  final text = encodeMessage(message);
  final copy = decode(text);
  expect(encodeMessage(copy), text, reason: message.type);
  return copy as T;
}

void main() {
  group('P-UP — phone → host', () {
    test('every message round-trips through JSON', () {
      final messages = <ClientMessage>[
        const Hello(device: 'd-1', nick: 'Bema'),
        const Hello(device: 'd-1', nick: 'Bema', token: 'r-9', lastEvent: 12),
        const Ready(true),
        const Settings(BotLevel.hard),
        const Teams('Cela'),
        const Teams(null),
        const Start(),
        BidMessage(3, bidToJson(Accept(Seat.south))),
        PlayMessage(4, cardFromCode('HJ')),
        const Next(),
        const NewMatch(reroll: true),
        const Leave(),
        const Ping(),
      ];
      for (final message in messages) {
        roundTrip(message, decodeClient);
      }
    });

    test('hello carries the protocol version', () {
      expect(
        const Hello(device: 'd', nick: 'n').toJson()['v'],
        protocolVersion,
      );
      expect(encodeMessage(const Ping()), '{"t":"ping"}');
    });

    test('P-FRAME-03 — unknown fields are ignored', () {
      final message = decodeClient('{"t":"ready","ready":false,"extra":1}');
      expect((message as Ready).ready, isFalse);
    });

    test('P-FRAME-02 — a message over 8 KB is rejected', () {
      final nick = 'x' * (maxMessageBytes + 1);
      expect(
        () => decodeClient('{"t":"hello","v":1,"device":"d","nick":"$nick"}'),
        throwsFormatException,
      );
    });

    test('a message that is not understood is rejected', () {
      for (final text in [
        'not json',
        '[1,2]',
        '{"t":"dance"}',
        '{"t":"play","seq":1,"card":"ZZ"}',
        '{"t":"ready"}',
      ]) {
        expect(() => decodeClient(text), throwsFormatException, reason: text);
      }
    });
  });

  group('P-DOWN — host → phone', () {
    final room = RoomInfo(
      players: const [
        PlayerInfo(nick: 'Aina', ready: true, connected: true),
        PlayerInfo(
          nick: 'Bema',
          ready: false,
          connected: false,
          seat: Seat.west,
          bot: true,
        ),
      ],
      creator: 'Aina',
      difficulty: BotLevel.medium,
      phase: 'lobby',
    );

    test('every message round-trips through JSON', () {
      final game = Game(seed: 3);
      final messages = <HostMessage>[
        Welcome(token: 'r-1', room: room),
        Welcome(token: 'r-1', seat: Seat.north, room: room),
        RoomMessage(room),
        const DiceMessage(
          rounds: [
            {'Aina': 6, 'Bema': 6, 'bot1': 2, 'bot2': 1},
            {'Aina': 3, 'Bema': 5},
          ],
          seating: {
            'Bema': Seat.south,
            'Aina': Seat.north,
            'bot1': Seat.east,
            'bot2': Seat.west,
          },
        ),
        EventMessage(
          n: 1,
          hostNow: 1764190000000,
          event: const {'k': 'deal', 'dealer': 'N'},
          view: game.viewFor(Seat.south),
          deadline: 1764190060000,
        ),
        const ErrorMessage('nick', 'Nickname taken'),
        const Closed('hostLeft'),
      ];
      for (final message in messages) {
        roundTrip(message, decodeHost);
      }
    });
  });
}
