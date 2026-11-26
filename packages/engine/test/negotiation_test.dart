import 'package:giretra_engine/giretra_engine.dart';
import 'package:test/test.dart';

// Donneur Ouest : Sud parle en premier, puis Est, Nord, Ouest.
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
  expect(negotiation.isComplete, isTrue, reason: 'négociation terminée');
  final result = negotiation.result;
  expect(result.mode, mode);
  expect(result.announcer, announcer);
  expect(result.multiplier, multiplier);
}

void main() {
  group('R-BID-02 / R-BID-03 — ordre de parole', () {
    test('le joueur à droite du donneur parle en premier', () {
      expect(Negotiation.start(dealer: Seat.west).currentSeat, s);
      expect(Negotiation.start(dealer: Seat.south).currentSeat, w);
    });

    test('on parle ensuite en sens anti-horaire', () {
      final after = play([Announce(s, GameMode.hearts)]);
      expect(after.currentSeat, w);
    });

    test('un joueur ne peut pas parler hors de son tour', () {
      expect(() => play([Announce(w, GameMode.hearts)]), illegal);
    });

    test('EX-BID-05 — le premier joueur ne peut pas dire Bonne', () {
      expect(() => play([Accept(s)]), illegal);
    });
  });

  group('R-BID-04 / R-BID-05 — annonces', () {
    test('EX-BID-04 — il faut annoncer plus haut que l\'enchère en cours', () {
      expect(
          () => play(
              [Announce(s, GameMode.hearts), Announce(w, GameMode.diamonds)]),
          illegal);
      expect(
          () => play(
              [Announce(s, GameMode.hearts), Announce(w, GameMode.hearts)]),
          illegal);
    });

    test('EX-BID-03 — une seule annonce Couleur par équipe', () {
      final base = [Announce(s, GameMode.diamonds), Accept(w)];
      expect(() => play([...base, Announce(n, GameMode.spades)]), illegal);
      expect(play([...base, Announce(n, GameMode.noTrumps)]).currentBid,
          GameMode.noTrumps);
    });
  });

  group('R-BID-06 — annoncer après Bonne', () {
    test('EX-BID-18 — une nouvelle annonce rend la parole d\'annonce', () {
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

  group('R-BID-07 / R-BID-08 — verrous', () {
    test('EX-BID-09 — après un Contré, plus personne n\'annonce', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Double(w, GameMode.hearts),
                Announce(n, GameMode.allTrumps),
              ]),
          illegal);
    });

    test('EX-BID-11 — Bonne adverse sur Trèfle verrouille, ×1', () {
      final base = [Announce(s, GameMode.clubs), Accept(w)];
      expect(() => play([...base, Announce(n, GameMode.allTrumps)]), illegal);
      expectResult(play([...base, Accept(n), Accept(e)]), GameMode.clubs,
          Team.ns, Multiplier.normal);
    });

    test('Bonne adverse sur Sans Atout verrouille aussi', () {
      expect(
          () => play([
                Announce(s, GameMode.noTrumps),
                Accept(w),
                Announce(n, GameMode.allTrumps),
              ]),
          illegal);
    });

    test('Bonne du partenaire sur Trèfle ne verrouille pas', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Accept(n),
        Accept(e),
        Announce(s, GameMode.noTrumps),
      ]);
      expect(negotiation.currentBid, GameMode.noTrumps);
    });

    test('EX-BID-13 — pas de verrou si l\'enchère en cours n\'est pas Trèfle',
        () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Accept(n),
        Announce(e, GameMode.allTrumps),
      ]);
      expect(negotiation.currentBid, GameMode.allTrumps);
    });
  });

  group('R-BID-09 — Contré', () {
    test('EX-BID-10 — on ne contre pas son partenaire', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Accept(w),
                Double(n, GameMode.hearts),
              ]),
          illegal);
    });

    test('on ne contre pas un mode qui n\'a pas été annoncé', () {
      expect(
          () =>
              play([Announce(s, GameMode.hearts), Double(w, GameMode.spades)]),
          illegal);
    });

    test('on ne contre pas deux fois le même mode', () {
      expect(
          () => play([
                Announce(s, GameMode.hearts),
                Double(w, GameMode.hearts),
                Accept(n),
                Double(e, GameMode.hearts),
              ]),
          illegal);
    });

    test('EX-BID-15 — on peut contrer une enchère adverse plus ancienne', () {
      final negotiation = play([
        Announce(s, GameMode.clubs),
        Announce(w, GameMode.hearts),
        Double(n, GameMode.hearts),
        Double(e, GameMode.clubs),
      ]);
      expect(negotiation.currentSeat, s);
    });

    test(
        'EX-BID-17 — (a) pas de contre sur une enchère faite avant sa première parole',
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

    test('(b) pas de contre sur une enchère annoncée après l\'enchère contrée',
        () {
      expect(
          () => play([
                Announce(s, GameMode.diamonds),
                Announce(w, GameMode.hearts),
                Double(n, GameMode.diamonds),
              ]),
          illegal,
          reason: 'Nord ne peut pas contrer Carreau : c\'est son équipe');
      expect(
          () => play([
                Announce(s, GameMode.diamonds),
                Announce(w, GameMode.hearts),
                Announce(n, GameMode.noTrumps),
                Double(e, GameMode.diamonds),
                Double(s, GameMode.hearts),
              ]),
          illegal,
          reason: 'Cœur a été annoncé après Carreau, déjà contré');
    });
  });

  group('R-BID-10 — Surcontré', () {
    test('EX-BID-08 — impossible en Sans Atout', () {
      expect(
          () => play([
                Announce(s, GameMode.noTrumps),
                Double(w, GameMode.noTrumps),
                Redouble(n, GameMode.noTrumps),
              ]),
          illegal);
    });

    test('seule l\'équipe de l\'annonceur surcontre', () {
      expect(
          () => play([
                Announce(s, GameMode.spades),
                Double(w, GameMode.spades),
                Accept(n),
                Redouble(e, GameMode.spades),
              ]),
          illegal);
    });

    test('on ne surcontre pas un mode non contré', () {
      expect(
          () => play([
                Announce(s, GameMode.spades),
                Accept(w),
                Redouble(n, GameMode.spades)
              ]),
          illegal);
    });

    test('un mode ne se surcontre qu\'une fois', () {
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

    test('EX-BID-16 — seule l\'enchère contrée prioritaire se surcontre', () {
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

  group('R-BID-11 — fin après 3 Bonne consécutives', () {
    test('2 Bonne ne suffisent pas', () {
      expect(
          play([Announce(s, GameMode.hearts), Accept(w), Accept(n)]).isComplete,
          isFalse);
    });

    test('un Contré remet le compteur à zéro', () {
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

    test('plus aucune action après la fin', () {
      final done =
          play([Announce(s, GameMode.hearts), Accept(w), Accept(n), Accept(e)]);
      expect(() => done.apply(Accept(s)), illegal);
      expect(done.validActions(), isEmpty);
    });

    test('le résultat n\'existe qu\'après la fin', () {
      expect(
          () => play([Announce(s, GameMode.hearts)]).result, throwsStateError);
    });
  });

  group('R-BID-12 — enchère jouée', () {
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
          Team.eo,
          Multiplier.normal);
    });

    test('EX-BID-06 — contré ×2', () {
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

    test('EX-BID-07 — surcontré ×4', () {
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

    test('EX-BID-12 — Trèfle contré puis surcontré', () {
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

    test('EX-BID-14 — la première enchère contrée est prioritaire', () {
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

  group('actions possibles', () {
    test('le premier joueur peut annoncer les 6 modes, rien d\'autre', () {
      final actions = Negotiation.start(dealer: Seat.west).validActions();
      expect(actions, [for (final m in GameMode.values) Announce(s, m)]);
    });

    test('chaque action proposée est acceptée, et aucune autre', () {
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
