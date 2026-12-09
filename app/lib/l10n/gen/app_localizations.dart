import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('mg'),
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

  /// Double or Redouble followed by the targeted mode, e.g. « Contré (Pique) ».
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

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'La belote malgache'**
  String get homeSubtitle;

  /// No description provided for @play.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get play;

  /// No description provided for @learn.
  ///
  /// In fr, this message translates to:
  /// **'Apprendre à jouer'**
  String get learn;

  /// No description provided for @tutorialNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get tutorialNext;

  /// No description provided for @tutorialPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get tutorialPrevious;

  /// No description provided for @tutorialDone.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti !'**
  String get tutorialDone;

  /// No description provided for @normalOrder.
  ///
  /// In fr, this message translates to:
  /// **'Ordre normal'**
  String get normalOrder;

  /// No description provided for @trumpOrder.
  ///
  /// In fr, this message translates to:
  /// **'À l\'atout'**
  String get trumpOrder;

  /// No description provided for @lessonGoalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le but du jeu'**
  String get lessonGoalTitle;

  /// No description provided for @lessonGoalBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous jouez à 4, en 2 équipes de 2. Votre partenaire est assis en face de vous.\n\nOn joue dans le sens inverse des aiguilles d\'une montre : après vous, c\'est au joueur de droite.\n\nChaque donne rapporte des points. La première équipe à 150 points gagne la partie.'**
  String get lessonGoalBody;

  /// No description provided for @lessonCardsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les cartes'**
  String get lessonCardsTitle;

  /// No description provided for @lessonCardsBody.
  ///
  /// In fr, this message translates to:
  /// **'Le jeu a 32 cartes, du 7 à l\'As.\n\nOrdre normal : As, 10, Roi, Dame, Valet, 9, 8, 7.\n\nÀ l\'atout, le Valet et le 9 deviennent les plus forts : Valet, 9, As, 10, Roi, Dame, 8, 7. Le Valet d\'atout vaut 20 points, le 9 d\'atout 14.'**
  String get lessonCardsBody;

  /// No description provided for @lessonDealTitle.
  ///
  /// In fr, this message translates to:
  /// **'La donne'**
  String get lessonDealTitle;

  /// No description provided for @lessonDealBody.
  ///
  /// In fr, this message translates to:
  /// **'Les cartes ne sont jamais mélangées : on coupe seulement le paquet.\n\nChacun reçoit d\'abord 5 cartes. On choisit le mode de jeu par les enchères, puis chacun reçoit 3 cartes de plus.\n\nLe jeton D montre le donneur. Il passe au joueur suivant à chaque donne.'**
  String get lessonDealBody;

  /// No description provided for @lessonBidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les enchères'**
  String get lessonBidTitle;

  /// No description provided for @lessonBidBody.
  ///
  /// In fr, this message translates to:
  /// **'Le premier joueur doit annoncer un mode. Ensuite, chacun peut annoncer un mode plus fort, ou dire « Bonne » pour accepter.\n\nTrois « Bonne » de suite terminent les enchères.\n\n« Contré » double les points (×2). L\'équipe qui a annoncé peut répondre « Surcontré » (×4). Après un Contré, plus personne n\'annonce.\n\nSi un adversaire dit « Bonne » sur Trèfle ou Sans Atout, les annonces sont fermées.'**
  String get lessonBidBody;

  /// No description provided for @lessonPlayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les plis'**
  String get lessonPlayTitle;

  /// No description provided for @lessonPlayBody.
  ///
  /// In fr, this message translates to:
  /// **'Celui qui gagne un pli joue en premier au suivant.\n\nVous devez fournir la couleur demandée. Si vous n\'en avez pas, en mode Couleur vous devez couper avec un atout, sauf si votre partenaire est déjà maître du pli.\n\nSi un atout est déjà posé, mettez un atout plus fort si vous pouvez. À l\'atout et en Tout Atout, il faut monter : battre la carte la plus forte si possible.\n\nLes cartes que vous pouvez jouer sont soulevées, les autres sont grisées.'**
  String get lessonPlayBody;

  /// No description provided for @lessonScoreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les points'**
  String get lessonScoreTitle;

  /// No description provided for @lessonScoreBody.
  ///
  /// In fr, this message translates to:
  /// **'À la fin, chaque équipe compte ses points de carte. Le dernier pli vaut 10 de plus.\n\nL\'équipe qui a annoncé doit faire plus de la moitié des points. Sinon, ce sont les adversaires qui marquent.\n\nPoints gagnés : Trèfle 32 ; Carreau, Cœur et Pique 16 ; Sans Atout 52 ; Tout Atout 26 (souvent partagés). Contré ×2, Surcontré ×4.'**
  String get lessonScoreBody;

  /// No description provided for @lessonCapotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le capot'**
  String get lessonCapotTitle;

  /// No description provided for @lessonCapotBody.
  ///
  /// In fr, this message translates to:
  /// **'Faire les 8 plis, c\'est faire capot !\n\nEn mode Couleur, le capot fait gagner la partie tout de suite. En Tout Atout, il rapporte 35 (45 pour la défense). En Sans Atout, 90.\n\nAstuce : jouez une carte maître, la plus forte encore en jeu dans sa couleur, et regardez la table trembler !'**
  String get lessonCapotBody;

  /// No description provided for @sortHandLabel.
  ///
  /// In fr, this message translates to:
  /// **'Trier mes cartes'**
  String get sortHandLabel;

  /// No description provided for @sortHandHint.
  ///
  /// In fr, this message translates to:
  /// **'Par couleur, de la plus forte à la plus faible selon le mode joué'**
  String get sortHandHint;

  /// No description provided for @playWithFriends.
  ///
  /// In fr, this message translates to:
  /// **'Jouer entre amis'**
  String get playWithFriends;

  /// No description provided for @nicknameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre pseudo'**
  String get nicknameLabel;

  /// No description provided for @hostGame.
  ///
  /// In fr, this message translates to:
  /// **'Créer une partie'**
  String get hostGame;

  /// No description provided for @gamesNearby.
  ///
  /// In fr, this message translates to:
  /// **'Parties à proximité'**
  String get gamesNearby;

  /// No description provided for @searchingGames.
  ///
  /// In fr, this message translates to:
  /// **'Recherche des parties sur le Wi-Fi et en Bluetooth…'**
  String get searchingGames;

  /// No description provided for @reconnecting.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue, reconnexion…'**
  String get reconnecting;

  /// No description provided for @viaWifi.
  ///
  /// In fr, this message translates to:
  /// **'Wi-Fi'**
  String get viaWifi;

  /// No description provided for @viaNearby.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth'**
  String get viaNearby;

  /// No description provided for @noGamesHint.
  ///
  /// In fr, this message translates to:
  /// **'Soyez sur le même Wi-Fi que l\'hôte, ou connectez-vous au partage de connexion de son téléphone.'**
  String get noGamesHint;

  /// No description provided for @joinByAddress.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec l\'adresse'**
  String get joinByAddress;

  /// No description provided for @addressHint.
  ///
  /// In fr, this message translates to:
  /// **'ex. 192.168.1.20'**
  String get addressHint;

  /// No description provided for @join.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get join;

  /// No description provided for @playersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} joueur(s)'**
  String playersCount(int count);

  /// No description provided for @lobbyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Salle d\'attente'**
  String get lobbyTitle;

  /// No description provided for @hostAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de la partie : {address}'**
  String hostAddress(String address);

  /// No description provided for @creatorBadge.
  ///
  /// In fr, this message translates to:
  /// **'hôte'**
  String get creatorBadge;

  /// No description provided for @readyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prêt'**
  String get readyLabel;

  /// No description provided for @notReadyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pas prêt'**
  String get notReadyLabel;

  /// No description provided for @iAmReady.
  ///
  /// In fr, this message translates to:
  /// **'Je suis prêt'**
  String get iAmReady;

  /// No description provided for @emptySeatBot.
  ///
  /// In fr, this message translates to:
  /// **'Place libre : un robot jouera'**
  String get emptySeatBot;

  /// No description provided for @startGame.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la partie'**
  String get startGame;

  /// No description provided for @waitingForReady.
  ///
  /// In fr, this message translates to:
  /// **'En attente que tout le monde soit prêt'**
  String get waitingForReady;

  /// No description provided for @leaveGame.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get leaveGame;

  /// No description provided for @diceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lancer de dés'**
  String get diceTitle;

  /// No description provided for @diceReroll.
  ///
  /// In fr, this message translates to:
  /// **'Égalité : on relance'**
  String get diceReroll;

  /// No description provided for @teamsByDice.
  ///
  /// In fr, this message translates to:
  /// **'Au hasard (dés)'**
  String get teamsByDice;

  /// No description provided for @partnerWith.
  ///
  /// In fr, this message translates to:
  /// **'Avec {nick}'**
  String partnerWith(String nick);

  /// No description provided for @partnersAre.
  ///
  /// In fr, this message translates to:
  /// **'{a} avec {b}'**
  String partnersAre(String a, String b);

  /// No description provided for @teamsChosenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Équipes choisies'**
  String get teamsChosenTitle;

  /// No description provided for @teamsAre.
  ///
  /// In fr, this message translates to:
  /// **'Équipes'**
  String get teamsAre;

  /// No description provided for @tapToContinue.
  ///
  /// In fr, this message translates to:
  /// **'Touchez pour continuer'**
  String get tapToContinue;

  /// No description provided for @hostLeftMessage.
  ///
  /// In fr, this message translates to:
  /// **'L\'hôte a quitté la partie.'**
  String get hostLeftMessage;

  /// No description provided for @connectionLostMessage.
  ///
  /// In fr, this message translates to:
  /// **'La connexion avec la partie est perdue.'**
  String get connectionLostMessage;

  /// No description provided for @joinFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre cette partie.'**
  String get joinFailedMessage;

  /// No description provided for @nicknameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est déjà pris dans cette partie.'**
  String get nicknameTaken;

  /// No description provided for @gameFull.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie est complète.'**
  String get gameFull;

  /// No description provided for @gameStarted.
  ///
  /// In fr, this message translates to:
  /// **'Cette partie a déjà commencé.'**
  String get gameStarted;

  /// No description provided for @backHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get backHome;

  /// No description provided for @robot.
  ///
  /// In fr, this message translates to:
  /// **'Robot'**
  String get robot;

  /// No description provided for @continueGame.
  ///
  /// In fr, this message translates to:
  /// **'Continuer la partie'**
  String get continueGame;

  /// No description provided for @resumeScore.
  ///
  /// In fr, this message translates to:
  /// **'Nous {us} – {them} Eux'**
  String resumeScore(int us, int them);

  /// No description provided for @newGameConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commencer une nouvelle partie ?'**
  String get newGameConfirmTitle;

  /// No description provided for @newGameConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'La partie en cours sera perdue.'**
  String get newGameConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;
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
    'that was used.',
  );
}
