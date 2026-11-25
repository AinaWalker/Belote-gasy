import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';
import 'app_localizations_mg.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('mg')
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Belote Gasy'**
  String get appTitle;

  /// No description provided for @us.
  ///
  /// In fr, this message translates to:
  /// **'Nous'**
  String get us;

  /// No description provided for @them.
  ///
  /// In fr, this message translates to:
  /// **'Eux'**
  String get them;

  /// No description provided for @you.
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get you;

  /// No description provided for @partner.
  ///
  /// In fr, this message translates to:
  /// **'Partenaire'**
  String get partner;

  /// No description provided for @west.
  ///
  /// In fr, this message translates to:
  /// **'Ouest'**
  String get west;

  /// No description provided for @east.
  ///
  /// In fr, this message translates to:
  /// **'Est'**
  String get east;

  /// No description provided for @dealer.
  ///
  /// In fr, this message translates to:
  /// **'Donneur'**
  String get dealer;

  /// No description provided for @accept.
  ///
  /// In fr, this message translates to:
  /// **'Bonne'**
  String get accept;

  /// No description provided for @doubleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Contré'**
  String get doubleLabel;

  /// No description provided for @redoubleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Surcontré'**
  String get redoubleLabel;

  /// Contré ou Surcontré suivi du mode visé, ex. « Contré (Pique) ».
  ///
  /// In fr, this message translates to:
  /// **'{action} ({mode})'**
  String actionOnMode(String action, String mode);

  /// No description provided for @yourBid.
  ///
  /// In fr, this message translates to:
  /// **'À vous de parler'**
  String get yourBid;

  /// No description provided for @nextDeal.
  ///
  /// In fr, this message translates to:
  /// **'Donne suivante'**
  String get nextDeal;

  /// No description provided for @newMatch.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle partie'**
  String get newMatch;

  /// No description provided for @dealOver.
  ///
  /// In fr, this message translates to:
  /// **'Donne terminée'**
  String get dealOver;

  /// No description provided for @cardPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points de carte'**
  String get cardPoints;

  /// No description provided for @matchPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points de partie'**
  String get matchPoints;

  /// No description provided for @sweep.
  ///
  /// In fr, this message translates to:
  /// **'Capot !'**
  String get sweep;

  /// No description provided for @youWin.
  ///
  /// In fr, this message translates to:
  /// **'Victoire !'**
  String get youWin;

  /// No description provided for @youLose.
  ///
  /// In fr, this message translates to:
  /// **'Défaite'**
  String get youLose;

  /// No description provided for @modeClubs.
  ///
  /// In fr, this message translates to:
  /// **'Trèfle'**
  String get modeClubs;

  /// No description provided for @modeDiamonds.
  ///
  /// In fr, this message translates to:
  /// **'Carreau'**
  String get modeDiamonds;

  /// No description provided for @modeHearts.
  ///
  /// In fr, this message translates to:
  /// **'Cœur'**
  String get modeHearts;

  /// No description provided for @modeSpades.
  ///
  /// In fr, this message translates to:
  /// **'Pique'**
  String get modeSpades;

  /// No description provided for @modeNoTrumps.
  ///
  /// In fr, this message translates to:
  /// **'Sans Atout'**
  String get modeNoTrumps;

  /// No description provided for @modeAllTrumps.
  ///
  /// In fr, this message translates to:
  /// **'Tout Atout'**
  String get modeAllTrumps;

  /// No description provided for @languageCode.
  ///
  /// In fr, this message translates to:
  /// **'FR'**
  String get languageCode;

  /// No description provided for @languageTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageTooltip;

  /// No description provided for @menu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get sectionAppearance;

  /// No description provided for @sectionGame.
  ///
  /// In fr, this message translates to:
  /// **'Jeu'**
  String get sectionGame;

  /// No description provided for @tableColorLabel.
  ///
  /// In fr, this message translates to:
  /// **'Couleur du tapis'**
  String get tableColorLabel;

  /// No description provided for @cardBackLabel.
  ///
  /// In fr, this message translates to:
  /// **'Dos des cartes'**
  String get cardBackLabel;

  /// No description provided for @cardStyleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Style des cartes'**
  String get cardStyleLabel;

  /// No description provided for @cardStyleClassic.
  ///
  /// In fr, this message translates to:
  /// **'Classique (avec figures)'**
  String get cardStyleClassic;

  /// No description provided for @cardStyleSimple.
  ///
  /// In fr, this message translates to:
  /// **'Simple'**
  String get cardStyleSimple;

  /// No description provided for @difficultyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Difficulté'**
  String get difficultyLabel;

  /// No description provided for @difficultyEasy.
  ///
  /// In fr, this message translates to:
  /// **'Facile'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In fr, this message translates to:
  /// **'Difficile'**
  String get difficultyHard;

  /// No description provided for @speedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse de jeu'**
  String get speedLabel;

  /// No description provided for @speedSlow.
  ///
  /// In fr, this message translates to:
  /// **'Lente'**
  String get speedSlow;

  /// No description provided for @speedNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get speedNormal;

  /// No description provided for @speedFast.
  ///
  /// In fr, this message translates to:
  /// **'Rapide'**
  String get speedFast;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageSystem;

  /// No description provided for @colorGreen.
  ///
  /// In fr, this message translates to:
  /// **'Vert'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In fr, this message translates to:
  /// **'Bleu'**
  String get colorBlue;

  /// No description provided for @colorRed.
  ///
  /// In fr, this message translates to:
  /// **'Rouge'**
  String get colorRed;

  /// No description provided for @colorPurple.
  ///
  /// In fr, this message translates to:
  /// **'Violet'**
  String get colorPurple;

  /// No description provided for @colorBrown.
  ///
  /// In fr, this message translates to:
  /// **'Marron'**
  String get colorBrown;

  /// No description provided for @colorBlack.
  ///
  /// In fr, this message translates to:
  /// **'Noir'**
  String get colorBlack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr', 'mg'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
    case 'mg':
      return AppLocalizationsMg();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
