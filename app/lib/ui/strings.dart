import 'package:giretra_engine/giretra_engine.dart';

/// Textes de l'interface (français). La traduction malgache viendra avec
/// l'internationalisation.
abstract final class Strings {
  static const appTitle = 'Belote Gasy';
  static const us = 'Nous';
  static const them = 'Eux';
  static const partner = 'Partenaire';
  static const you = 'Vous';
  static const west = 'Ouest';
  static const east = 'Est';
  static const dealer = 'Donneur';
  static const yourTurn = 'À vous';
  static const accept = 'Bonne';
  static const double = 'Contré';
  static const redouble = 'Surcontré';
  static const yourBid = 'À vous de parler';
  static const nextDeal = 'Donne suivante';
  static const newMatch = 'Nouvelle partie';
  static const dealOver = 'Donne terminée';
  static const cardPoints = 'Points de carte';
  static const matchPoints = 'Points de partie';
  static const sweep = 'Capot !';
  static const youWin = 'Victoire !';
  static const youLose = 'Défaite';
  static const target = 'objectif';

  static String mode(GameMode mode) => switch (mode) {
        GameMode.clubs => 'Trèfle',
        GameMode.diamonds => 'Carreau',
        GameMode.hearts => 'Cœur',
        GameMode.spades => 'Pique',
        GameMode.noTrumps => 'Sans Atout',
        GameMode.allTrumps => 'Tout Atout',
      };

  static String seat(Seat seat) => switch (seat) {
        Seat.south => you,
        Seat.north => partner,
        Seat.west => west,
        Seat.east => east,
      };

  static String team(Team team) => team == Team.ns ? us : them;

  static String bid(BidAction action) => switch (action) {
        Announce(:final mode) => Strings.mode(mode),
        Accept() => accept,
        Double(:final target) => '$double (${mode(target)})',
        Redouble(:final target) => '$redouble (${mode(target)})',
      };

  static String multiplier(Multiplier multiplier) => switch (multiplier) {
        Multiplier.normal => '',
        Multiplier.doubled => ' ×2',
        Multiplier.redoubled => ' ×4',
      };
}
