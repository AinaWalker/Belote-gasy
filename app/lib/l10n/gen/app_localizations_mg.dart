import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malagasy (`mg`).
class AppLocalizationsMg extends AppLocalizations {
  AppLocalizationsMg([String locale = 'mg']) : super(locale);

  @override
  String get appTitle => 'Belote Gasy';

  @override
  String get us => 'Isika';

  @override
  String get them => 'Izy ireo';

  @override
  String get you => 'Ianao';

  @override
  String get partner => 'Namana';

  @override
  String get west => 'Andrefana';

  @override
  String get east => 'Atsinanana';

  @override
  String get dealer => 'Mpizara';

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
  String get yourBid => 'Anjaranao ny milaza';

  @override
  String get nextDeal => 'Fizarana manaraka';

  @override
  String get newMatch => 'Lalao vaovao';

  @override
  String get dealOver => 'Vita ny fizarana';

  @override
  String get cardPoints => 'Isan\'ny katra';

  @override
  String get matchPoints => 'Isan\'ny lalao';

  @override
  String get sweep => 'Capot!';

  @override
  String get youWin => 'Nandresy!';

  @override
  String get youLose => 'Resy';

  @override
  String get modeClubs => 'Trefla';

  @override
  String get modeDiamonds => 'Karo';

  @override
  String get modeHearts => 'Kera';

  @override
  String get modeSpades => 'Pika';

  @override
  String get modeNoTrumps => 'Sans A';

  @override
  String get modeAllTrumps => 'Tout A';

  @override
  String get languageCode => 'MG';

  @override
  String get languageTooltip => 'Fiteny';
}
