import 'package:belote_gasy/game/master_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:giretra_engine/giretra_engine.dart';

Card c(Suit suit, Rank rank) => Card(suit, rank);

/// Une donne où Ouest entame (Nord donne) et où chacun a 8 cartes.
PlayPhase deal(GameMode mode, Map<Seat, List<Card>> hands) =>
    PlayPhase.start(dealer: Seat.north, mode: mode, hands: hands);

const h = Suit.hearts, s = Suit.spades, d = Suit.diamonds, k = Suit.clubs;
const ace = Rank.ace, ten = Rank.ten, king = Rank.king;
const jack = Rank.jack,
    nine = Rank.nine,
    eight = Rank.eight,
    seven = Rank.seven;

Map<Seat, List<Card>> hands() => {
      Seat.east: [for (final r in Rank.values) c(h, r)],
      Seat.south: [for (final r in Rank.values) c(s, r)],
      Seat.west: [for (final r in Rank.values) c(d, r)],
      Seat.north: [for (final r in Rank.values) c(k, r)],
    };

void main() {
  test("l'As joué en premier est maître en Sans Atout", () {
    // Est entame (Nord donne → Est), puis Sud joue.
    final phase = deal(GameMode.noTrumps, hands());
    expect(phase.currentSeat, Seat.east);
    // Est entame le 7 de cœur ; Sud ne peut pas fournir et défausse.
    final afterEast = phase.play(Seat.east, c(h, seven));
    expect(isMasterPlay(afterEast, c(s, ace)), isFalse,
        reason: 'une défausse ne gagne pas le pli');
  });

  test('la plus forte carte restante de sa couleur qui gagne le pli est maître',
      () {
    final all = hands();
    // Sud a l'As de cœur à la place du 7 de pique ; Est a le 7 de pique.
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ace)];
    all[Seat.east] = [...all[Seat.east]!..remove(c(h, ace)), c(s, seven)];
    final phase = deal(GameMode.noTrumps, all);
    final afterEast = phase.play(Seat.east, c(h, king));
    expect(isMasterPlay(afterEast, c(h, ace)), isTrue);
  });

  test("une carte qui gagne mais qu'une carte restante bat n'est pas maître",
      () {
    final all = hands();
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ten)];
    all[Seat.east] = [...all[Seat.east]!..remove(c(h, ten)), c(s, seven)];
    final phase = deal(GameMode.noTrumps, all);
    final afterEast = phase.play(Seat.east, c(h, king));
    // L'As de cœur est encore dans la main d'Est.
    expect(isMasterPlay(afterEast, c(h, ten)), isFalse);
  });

  test("à l'atout, le Valet joué en entame est maître", () {
    final all = hands();
    // Nord donne → Est entame ; on donne la main à Sud en jouant d'abord.
    final phase = deal(GameMode.spades, all);
    final p1 = phase.play(Seat.east, c(h, seven));
    // Sud coupe avec le Valet de pique : plus fort atout restant.
    expect(isMasterPlay(p1, c(s, jack)), isTrue);
    // Le 9 de pique serait battu par le Valet encore en main.
    expect(isMasterPlay(p1, c(s, nine)), isFalse);
  });

  test('les cartes déjà jouées ne comptent plus', () {
    final all = hands();
    all[Seat.south] = [...all[Seat.south]!..remove(c(s, seven)), c(h, ten)];
    all[Seat.east] = [
      ...all[Seat.east]!..removeWhere((x) => x == c(h, ten) || x == c(h, ace)),
      c(s, seven),
      c(d, seven),
    ];
    all[Seat.west] = [...all[Seat.west]!..remove(c(d, seven)), c(h, ace)];
    var phase = deal(GameMode.noTrumps, all);
    expect(isMasterPlay(phase.play(Seat.east, c(s, seven)), c(h, ten)), isFalse,
        reason: 'Sud doit fournir à pique');
    // Pli 1 : Ouest défausse son As de cœur, Sud gagne avec le 8 de pique.
    phase = phase.play(Seat.east, c(s, seven));
    phase = phase.play(Seat.south, c(s, eight));
    phase = phase.play(Seat.west, c(h, ace));
    phase = phase.play(Seat.north, c(k, seven));
    expect(phase.currentSeat, Seat.south);
    // Pli 2 : l'As est tombé, le 10 de cœur de Sud est maître.
    expect(isMasterPlay(phase, c(h, ten)), isTrue);
  });

  test('ne vaut que pour une carte valide du joueur dont c’est le tour', () {
    final phase = deal(GameMode.noTrumps, hands());
    // C'est à Est : Sud ne joue pas.
    expect(isMasterPlay(phase, c(s, ace)), isFalse);
  });
}
