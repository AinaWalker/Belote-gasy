import 'package:belote_gasy/game/master_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:belote_engine/belote_engine.dart';

Card c(Suit suit, Rank rank) => Card(suit, rank);

/// A deal where North deals, so West leads, and everyone holds 8 cards.
PlayPhase deal(GameMode mode, Map<Seat, List<Card>> hands) =>
    PlayPhase.start(dealer: Seat.north, mode: mode, hands: hands);

const h = Suit.hearts, s = Suit.spades, d = Suit.diamonds, k = Suit.clubs;
const ace = Rank.ace, ten = Rank.ten, king = Rank.king;
const jack = Rank.jack,
    nine = Rank.nine,
    eight = Rank.eight,
    seven = Rank.seven;

Map<Seat, List<Card>> hands() => {
      Seat.west: [for (final r in Rank.values) c(h, r)],
      Seat.south: [for (final r in Rank.values) c(s, r)],
      Seat.east: [for (final r in Rank.values) c(d, r)],
      Seat.north: [for (final r in Rank.values) c(k, r)],
    };

void main() {
  test('a discard does not count as a master card', () {
    // West leads (North deals → West), then South plays.
    final phase = deal(GameMode.noTrumps, hands());
    expect(phase.currentSeat, Seat.west);
    // West leads the 7 of hearts; South cannot follow suit and discards.
    final afterEast = phase.play(Seat.west, c(h, seven));
    expect(isMasterPlay(afterEast, c(s, ace)), isFalse,
        reason: 'a discard does not win the trick');
  });

  test('the highest remaining card of its suit that wins the trick is master',
      () {
    final all = hands();
    // South holds the ace of hearts instead of the 7 of spades; West holds the 7 of spades.
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ace)];
    all[Seat.west] = [...all[Seat.west]!..remove(c(h, ace)), c(s, seven)];
    final phase = deal(GameMode.noTrumps, all);
    final afterEast = phase.play(Seat.west, c(h, king));
    expect(isMasterPlay(afterEast, c(h, ace)), isTrue);
  });

  test('a card that wins but that a remaining card beats is not master', () {
    final all = hands();
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ten)];
    all[Seat.west] = [...all[Seat.west]!..remove(c(h, ten)), c(s, seven)];
    final phase = deal(GameMode.noTrumps, all);
    final afterEast = phase.play(Seat.west, c(h, king));
    // The ace of hearts is still in West's hand.
    expect(isMasterPlay(afterEast, c(h, ten)), isFalse);
  });

  test('in trump, the Jack is master', () {
    final all = hands();
    // North deals → West leads; South plays second.
    final phase = deal(GameMode.spades, all);
    final p1 = phase.play(Seat.west, c(h, seven));
    // South trumps with the jack of spades: the highest trump left.
    expect(isMasterPlay(p1, c(s, jack)), isTrue);
    // The 9 of spades would be beaten by the Jack still in hand.
    expect(isMasterPlay(p1, c(s, nine)), isFalse);
  });

  test('cards already played no longer count', () {
    final all = hands();
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ten)];
    all[Seat.west] = [
      ...all[Seat.west]!..removeWhere((x) => x == c(h, ten) || x == c(h, ace)),
      c(s, seven),
      c(d, seven),
    ];
    all[Seat.east] = [...all[Seat.east]!..remove(c(d, seven)), c(h, ace)];
    var phase = deal(GameMode.noTrumps, all);
    expect(isMasterPlay(phase.play(Seat.west, c(s, seven)), c(h, ten)), isFalse,
        reason: 'South must follow in spades');
    // Trick 1: East discards their ace of hearts, South wins with the 8 of spades.
    phase = phase.play(Seat.west, c(s, seven));
    phase = phase.play(Seat.south, c(s, eight));
    phase = phase.play(Seat.east, c(h, ace));
    phase = phase.play(Seat.north, c(k, seven));
    expect(phase.currentSeat, Seat.south);
    // Trick 2: the ace has gone, South's 10 of hearts is master.
    expect(isMasterPlay(phase, c(h, ten)), isTrue);
  });

  test('only applies to a valid card of the player whose turn it is', () {
    final phase = deal(GameMode.noTrumps, hands());
    // It is West's turn: South does not play.
    expect(isMasterPlay(phase, c(s, ace)), isFalse);
  });
}
