import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Belote Gasy';

  @override
  String get us => 'Nous';

  @override
  String get them => 'Eux';

  @override
  String get you => 'Vous';

  @override
  String get partner => 'Partenaire';

  @override
  String get west => 'Ouest';

  @override
  String get east => 'Est';

  @override
  String get dealer => 'Donneur';

  @override
  String get accept => 'Bonne';

  @override
  String get doubleLabel => 'Contré';

  @override
  String get redoubleLabel => 'Surcontré';

  @override
  String actionOnMode(String action, String mode) {
    return '$action ($mode)';
  }

  @override
  String get yourBid => 'À vous de parler';

  @override
  String get nextDeal => 'Donne suivante';

  @override
  String get newMatch => 'Nouvelle partie';

  @override
  String get dealOver => 'Donne terminée';

  @override
  String get cardPoints => 'Points de carte';

  @override
  String get matchPoints => 'Points de partie';

  @override
  String get sweep => 'Capot !';

  @override
  String get youWin => 'Victoire !';

  @override
  String get youLose => 'Défaite';

  @override
  String get modeClubs => 'Trèfle';

  @override
  String get modeDiamonds => 'Carreau';

  @override
  String get modeHearts => 'Cœur';

  @override
  String get modeSpades => 'Pique';

  @override
  String get modeNoTrumps => 'Sans Atout';

  @override
  String get modeAllTrumps => 'Tout Atout';

  @override
  String get languageCode => 'FR';

  @override
  String get languageTooltip => 'Langue';
}
