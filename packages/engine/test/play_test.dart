import 'package:belote_engine/belote_engine.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const s = Seat.south, w = Seat.east, n = Seat.north, e = Seat.west;

/// A trick in progress led by South, with the cards already played.
Trick trick(String played) {
  var t = Trick.start(s);
  for (final card in cards(played)) {
    t = t.add(card);
  }
  return t;
}

/// The cards the next player of the trick may play.
Set<Card> allowed(GameMode mode, String played, String hand) {
  final t = trick(played);
  return validPlays(cards(hand), t, mode).toSet();
}

void main() {
  group('R-PLAY-02 — free lead', () {
    test('the trick\'s first player may play any card', () {
      expect(
        allowed(GameMode.hearts, '', '♠A ♥7 ♦K'),
        cards('♠A ♥7 ♦K').toSet(),
      );
    });
  });

  group('R-PLAY-04 — follow suit', () {
    test('you must play the suit led if you have it', () {
      expect(allowed(GameMode.hearts, '♠10', '♠7 ♥J ♦A'), {c('♠7')});
    });
  });

  group('R-PLAY-05 — go higher', () {
    test('EX-PLAY-07 — Colour, trump led: you must go higher', () {
      expect(allowed(GameMode.hearts, '♥10', '♥A ♥7'), {c('♥A')});
    });

    test('EX-PLAY-08 — Colour, non-trump led: no obligation', () {
      expect(allowed(GameMode.hearts, '♠10', '♠A ♠7'), cards('♠A ♠7').toSet());
    });

    test('EX-PLAY-09 — All Trumps: you must go higher', () {
      expect(allowed(GameMode.allTrumps, '♣A', '♣J ♣7 ♦A'), {c('♣J')});
    });

    test(
      'EX-PLAY-10 — All Trumps: if you cannot go higher, you follow suit',
      () {
        expect(
          allowed(GameMode.allTrumps, '♣J', '♣9 ♣7'),
          cards('♣9 ♣7').toSet(),
        );
      },
    );

    test('All Trumps: you also go higher than your partner', () {
      // South leads ♣7, East ♣8, North (South's partner) must beat ♣8.
      expect(allowed(GameMode.allTrumps, '♣7 ♣8', '♣9 ♣Q'), {c('♣9'), c('♣Q')});
      expect(allowed(GameMode.allTrumps, '♣7 ♣A', '♣9 ♣Q'), {c('♣9')});
    });

    test('EX-PLAY-11 — No Trumps: no obligation to go higher', () {
      expect(
        allowed(GameMode.noTrumps, '♠10', '♠7 ♠A'),
        cards('♠7 ♠A').toSet(),
      );
    });
  });

  group('R-PLAY-06 / R-PLAY-07 — trumping', () {
    test('EX-PLAY-01 — void in the suit led, you must trump', () {
      expect(allowed(GameMode.hearts, '♠A', '♥7 ♦K'), {c('♥7')});
    });

    test('EX-PLAY-02 — partner winning with a non-trump: you may discard', () {
      expect(
        allowed(GameMode.hearts, '♠A ♠7', '♥J ♦7'),
        cards('♥J ♦7').toSet(),
      );
    });

    test('opponent winning with a non-trump: you must trump', () {
      // South ♠7, East ♠A (winning), North has no ♠.
      expect(allowed(GameMode.hearts, '♠7 ♠A', '♥J ♦7'), {c('♥J')});
    });
  });

  group('R-PLAY-08 / R-PLAY-09 — overtrump, undertrump', () {
    test('EX-PLAY-03 — you must overtrump', () {
      expect(allowed(GameMode.hearts, '♠7 ♥9', '♥J ♥8'), {c('♥J')});
    });

    test('EX-PLAY-04 — overtrump the trick\'s highest trump', () {
      expect(allowed(GameMode.hearts, '♠7 ♠A ♥10', '♥9 ♣A'), {c('♥9')});
    });

    test('EX-PLAY-05 — unable to overtrump, you must undertrump', () {
      expect(allowed(GameMode.hearts, '♠7 ♥J', '♥8 ♦A'), {c('♥8')});
    });

    test('EX-PLAY-06 — you overtrump even your partner', () {
      expect(allowed(GameMode.hearts, '♠A ♥8 ♦7', '♥J ♣7'), {c('♥J')});
    });
  });

  group('R-PLAY-10 — discard', () {
    test('void in the suit led and no trump: any card', () {
      expect(allowed(GameMode.hearts, '♠A', '♦7 ♣K'), cards('♦7 ♣K').toSet());
    });

    test('No Trumps / All Trumps: void in the suit led, any card', () {
      expect(allowed(GameMode.noTrumps, '♠A', '♦7 ♣K'), cards('♦7 ♣K').toSet());
      expect(
        allowed(GameMode.allTrumps, '♠A', '♦7 ♣K'),
        cards('♦7 ♣K').toSet(),
      );
    });
  });

  group('R-PLAY-11 — winning the trick', () {
    test('EX-PLAY-12 — the only trump wins', () {
      expect(trick('♦10 ♦A ♠7 ♦K').winner(GameMode.spades), n);
    });

    test('EX-PLAY-13 — No Trumps: the highest card of the suit led', () {
      expect(trick('♦9 ♠A ♦J ♦7').winner(GameMode.noTrumps), n);
    });

    test('EX-PLAY-14 — All Trumps: another suit never wins', () {
      expect(trick('♥A ♥9 ♣J ♥K').winner(GameMode.allTrumps), w);
    });

    test('the higher of two trumps wins', () {
      expect(trick('♠7 ♥9 ♥J ♠A').winner(GameMode.hearts), n);
    });

    test('an incomplete trick has no winner', () {
      expect(() => trick('♠7 ♥9').winner(GameMode.hearts), throwsStateError);
    });
  });

  group('R-PLAY-01 / R-PLAY-03 — playing a deal', () {
    // West deals. Hands chosen so that each player holds a single suit.
    PlayPhase start(GameMode mode) => PlayPhase.start(
      dealer: e,
      mode: mode,
      hands: {
        s: cards('♠A ♠10 ♠K ♠Q ♠J ♠9 ♠8 ♠7'),
        w: cards('♥A ♥10 ♥K ♥Q ♥J ♥9 ♥8 ♥7'),
        n: cards('♦A ♦10 ♦K ♦Q ♦J ♦9 ♦8 ♦7'),
        e: cards('♣A ♣10 ♣K ♣Q ♣J ♣9 ♣8 ♣7'),
      },
    );

    test('R-PLAY-02 — the player to the right of the dealer leads', () {
      expect(start(GameMode.noTrumps).currentSeat, s);
    });

    test('each player plays in turn, counter-clockwise', () {
      final phase = start(GameMode.noTrumps).play(s, c('♠A'));
      expect(phase.currentSeat, w);
      expect(
        () => phase.play(n, c('♦A')),
        throwsA(isA<IllegalPlayException>()),
      );
    });

    test('a forbidden card, or one not in the hand, is rejected', () {
      final phase = start(GameMode.hearts);
      expect(
        () => phase.play(s, c('♥A')),
        throwsA(isA<IllegalPlayException>()),
      );
    });

    test('R-PLAY-03 — the trick winner leads the next one', () {
      // Hearts trump: East trumps South's ♠A and wins the trick.
      var phase = start(GameMode.hearts)
          .play(s, c('♠A'))
          .play(w, c('♥7'))
          .play(n, c('♦7'))
          .play(e, c('♣7'));
      expect(phase.completedTricks.single.winner, w);
      expect(phase.currentSeat, w);
      phase = phase.play(w, c('♥8'));
      expect(phase.currentSeat, n);
    });

    test(
      'R-PLAY-01 / R-SCORE-01 — 8 tricks, card points and last trick bonus',
      () {
        // Hearts trump: East wins every trick.
        var phase = start(GameMode.hearts);
        var leader = s;
        for (var i = 0; i < 8; i++) {
          var seat = leader;
          for (var j = 0; j < 4; j++) {
            phase = phase.play(seat, phase.validPlays().first);
            seat = seat.next;
          }
          leader = phase.completedTricks.last.winner;
        }
        expect(phase.isComplete, isTrue);
        expect(phase.completedTricks, hasLength(8));
        expect(phase.cardPoints(Team.ew) + phase.cardPoints(Team.ns), 162);
        expect(phase.cardPoints(Team.ew), 162);
        expect(phase.sweepingTeam, Team.ew);
        expect(phase.validPlays(), isEmpty);
      },
    );
  });
}
