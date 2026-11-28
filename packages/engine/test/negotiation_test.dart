import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

// West deals: South speaks first, then East, North, West.
const s = Seat.south, w = Seat.east, n = Seat.north, e = Seat.west;

Negotiation play(List<BidAction> actions) {
  var negotiation = Negotiation.start(dealer: Seat.west);
  for (final action in actions) {
    negotiation = negotiation.apply(action);
  }
  return negotiation;
}

Matcher get illegal => throwsA(isA<IllegalBidException>());

void expectResult(Negotiation negotiation, GameMode mode, Team announcer,
    Multiplier multiplier) {
  expect(negotiation.isComplete, isTrue, reason: 'negotiation over');
  final result = negotiation.result;
  expect(result.mode, mode);
  expect(result.announcer, announcer);
  expect(result.multiplier, multiplier);
}

void main() {
  group('R-BID-02 / R-BID-03 — speaking order', () {
    test('the player to the right of the dealer speaks first', () {
      expect(Negotiation.start(dealer: Seat.west).currentSeat, s);
      expect(Negotiation.start(dealer: Seat.south).currentSeat, w);
    });

    test('players then speak counter-clockwise', () {
      final after = play([Announce(s, GameMode.hearts)]);
      expect(after.currentSeat, w);
    });

    test('a player cannot speak out of turn', () {
      expect(() => play([Announce(w, GameMode.hearts)]), illegal);
    });

    test('EX-BID-05 — the first player cannot say Bonne', () {
      expect(() => play([Accept(s)]), illegal);
    });
  });

  group('R-BID-04 / R-BID-05 — announcements', () {
    test('EX-BID-04 — you must announce higher than the current bid', () {
      expect(
          () => play(
              [Announce(s, GameMode.hearts), Announce(w, GameMode.diamonds)]),
          illegal);
      expect(
          () => play(
              [Announce(s, GameMode.hearts), Announce(w, GameMode.hearts)]),
          illegal);
    });

    test('EX-BID-03 — only one Colour announcement per team', () {
      final base = [Announce(s, GameMode.diamonds), Accept(w)];
      expect(() => play([...base, Announce(n, GameMode.spades)]), illegal);
      expect(play([...base, Announce(n, GameMode.noTrumps)]).currentBid,
          GameMode.noTrumps);
    });
  });

  group('R-BID-06 — announcing after Bonne', () {
    test('EX-BID-18 — a new announcement restores the right to announce', () {
      final negotiation = play([
        Announce(s, GameMode.diamonds),
        Accept(w),
        Accept(n),
        Announce(e, GameMode.hearts),
        Announce(s, GameMode.noTrumps),
        Announce(w, GameMode.allTrumps),
      ]);
      expect(negotiation.currentBid, GameMode.allTrumps);
    });
  });

  group('R-BID-07 / R-BID-08 — locks', () {
    test('EX-BID-09 — after a Double, nobody announces', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Double(w, GameMode.hearts),
                Announce(n, GameMode.allTrumps),
              ]),
          illegal);
    });

    test('EX-BID-11 — an opponent\'s Bonne on Clubs locks, ×1', () {
      final base = [Announce(s, GameMode.clubs), Accept(w)];
      expect(() => play([...base, Announce(n, GameMode.allTrumps)]), illegal);
      expectResult(play([...base, Accept(n), Accept(e)]), GameMode.clubs,
          Team.ns, Multiplier.normal);
    });

    test('an opponent\'s Bonne on No Trumps also locks', () {
      expect(
          () => play([
                Announce(s, GameMode.noTrumps),
                Accept(w),
                Announce(n, GameMode.allTrumps),
              ]),
          illegal);
    });

    test('the partner\'s Bonne on Clubs does not lock', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Accept(n),
        Accept(e),
        Announce(s, GameMode.noTrumps),
      ]);
      expect(negotiation.currentBid, GameMode.noTrumps);
    });

    test('EX-BID-13 — no lock if the current bid is not Clubs', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Accept(n),
        Announce(e, GameMode.allTrumps),
      ]);
      expect(negotiation.currentBid, GameMode.allTrumps);
    });
  });

  group('R-BID-09 — Double', () {
    test('EX-BID-10 — you cannot double your partner', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Accept(w),
                Double(n, GameMode.hearts),
              ]),
          illegal);
    });

    test('you cannot double a mode that was not announced', () {
      expect(
          () =>
              play([Announce(s, GameMode.hearts), Double(w, GameMode.spades)]),
          illegal);
    });

    test('you cannot double the same mode twice', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Double(w, GameMode.hearts),
                Accept(n),
                Double(e, GameMode.hearts),
              ]),
          illegal);
    });

    test('EX-BID-15 — you may double an earlier opponent bid', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Double(n, GameMode.hearts),
        Double(e, GameMode.clubs),
      ]);
      expect(negotiation.currentSeat, s);
    });

    test(
        'EX-BID-17 — (a) no Double on a bid made before your first turn to speak',
        () {
      final base = [
        Announce(s, GameMode.diamonds),
        Accept(w),
        Announce(n, GameMode.noTrumps),
        Accept(e),
        Accept(s),
      ];
      expect(() => play([...base, Double(w, GameMode.diamonds)]), illegal);
      expect(play([...base, Double(w, GameMode.noTrumps)]).currentSeat, n);
    });

    test('(b) no Double on a bid announced after the doubled bid', () {
      expect(
          () => play([
                Announce(s, GameMode.diamonds),
                Announce(w, GameMode.hearts),
                Double(n, GameMode.diamonds),
              ]),
          illegal,
          reason: 'North cannot double Diamonds: it is their own team');
      expect(
          () => play([
                Announce(s, GameMode.diamonds),
                Announce(w, GameMode.hearts),
                Announce(n, GameMode.noTrumps),
                Double(e, GameMode.diamonds),
                Double(s, GameMode.hearts),
              ]),
          illegal,
          reason: 'Hearts was announced after Diamonds, already doubled');
    });
  });

  group('R-BID-10 — Redouble', () {
    test('EX-BID-08 — not allowed in No Trumps', () {
      expect(
          () => play([
                Announce(s, GameMode.noTrumps),
                Double(w, GameMode.noTrumps),
                Redouble(n, GameMode.noTrumps),
              ]),
          illegal);
    });

    test('only the announcer\'s team may redouble', () {
      expect(
          () => play([
                Announce(s, GameMode.spades),
                Double(w, GameMode.spades),
                Accept(n),
                Redouble(e, GameMode.spades),
              ]),
          illegal);
    });

    test('you cannot redouble a mode that is not doubled', () {
      expect(
          () => play([
                Announce(s, GameMode.spades),
                Accept(w),
                Redouble(n, GameMode.spades)
              ]),
          illegal);
    });

    test('a mode can be redoubled only once', () {
      expect(
          () => play([
                Announce(s, GameMode.spades),
                Double(w, GameMode.spades),
                Redouble(n, GameMode.spades),
                Accept(e),
                Redouble(s, GameMode.spades),
              ]),
          illegal);
    });

    test('EX-BID-16 — only the priority doubled bid may be redoubled', () {
      final base = [
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Double(n, GameMode.hearts),
        Double(e, GameMode.clubs),
        Redouble(s, GameMode.clubs),
      ];
      expect(() => play([...base, Redouble(w, GameMode.hearts)]), illegal);
      expectResult(play([...base, Accept(w), Accept(n), Accept(e)]),
          GameMode.clubs, Team.ns, Multiplier.redoubled);
    });
  });

  group('R-BID-11 — ends after 3 consecutive Bonne', () {
    test('2 Bonne are not enough', () {
      expect(
          play([Announce(s, GameMode.hearts), Accept(w), Accept(n)]).isComplete,
          isFalse);
    });

    test('a Double resets the count', () {
      final negotiation = play([
        Announce(s, GameMode.hearts),
        Accept(w),
        Accept(n),
        Double(e, GameMode.hearts),
        Accept(s),
        Accept(w),
      ]);
      expect(negotiation.isComplete, isFalse);
    });

    test('no action after the end', () {
      final done =
          play([Announce(s, GameMode.hearts), Accept(w), Accept(n), Accept(e)]);
      expect(() => done.apply(Accept(s)), illegal);
      expect(done.validActions(), isEmpty);
    });

    test('the result only exists after the end', () {
      expect(
          () => play([Announce(s, GameMode.hearts)]).result, throwsStateError);
    });
  });

  group('R-BID-12 — bid played', () {
    test('EX-BID-01', () {
      expectResult(
          play([Announce(s, GameMode.hearts), Accept(w), Accept(n), Accept(e)]),
          GameMode.hearts,
          Team.ns,
          Multiplier.normal);
    });

    test('EX-BID-02', () {
      expectResult(
          play([
            Announce(s, GameMode.clubs),
            Announce(w, GameMode.spades),
            Accept(n),
            Accept(e),
            Accept(s),
          ]),
          GameMode.spades,
          Team.ew,
          Multiplier.normal);
    });

    test('EX-BID-06 — doubled ×2', () {
      expectResult(
          play([
            Announce(s, GameMode.spades),
            Double(w, GameMode.spades),
            Accept(n),
            Accept(e),
            Accept(s),
          ]),
          GameMode.spades,
          Team.ns,
          Multiplier.doubled);
    });

    test('EX-BID-07 — redoubled ×4', () {
      expectResult(
          play([
            Announce(s, GameMode.spades),
            Double(w, GameMode.spades),
            Accept(n),
            Accept(e),
            Redouble(s, GameMode.spades),
            Accept(w),
            Accept(n),
            Accept(e),
          ]),
          GameMode.spades,
          Team.ns,
          Multiplier.redoubled);
    });

    test('EX-BID-12 — Clubs doubled then redoubled', () {
      expectResult(
          play([
            Announce(s, GameMode.clubs),
            Accept(w),
            Accept(n),
            Double(e, GameMode.clubs),
            Redouble(s, GameMode.clubs),
            Accept(w),
            Accept(n),
            Accept(e),
          ]),
          GameMode.clubs,
          Team.ns,
          Multiplier.redoubled);
    });

    test('EX-BID-14 — the first doubled bid has priority', () {
      expectResult(
          play([
            Announce(s, GameMode.clubs),
            Announce(w, GameMode.hearts),
            Double(n, GameMode.hearts),
            Double(e, GameMode.clubs),
            Accept(s),
            Accept(w),
            Accept(n),
          ]),
          GameMode.clubs,
          Team.ns,
          Multiplier.doubled);
    });
  });

  group('possible actions', () {
    test('the first player may announce the 6 modes, nothing else', () {
      final actions = Negotiation.start(dealer: Seat.west).validActions();
      expect(actions, [for (final m in GameMode.values) Announce(s, m)]);
    });

    test('every offered action is accepted, and no other', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Double(n, GameMode.hearts),
      ]);
      final valid = negotiation.validActions();
      expect(valid, containsAll([Accept(e), Double(e, GameMode.clubs)]));
      expect(valid.whereType<Announce>(), isEmpty);
      for (final action in valid) {
        expect(negotiation.validate(action), isNull, reason: '$action');
      }
    });
  });
}
