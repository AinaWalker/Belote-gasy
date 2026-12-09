// ignore: unused_import
import 'package:intl/intl.dart' as intl;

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

  @override
  String get menu => 'Menu';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get sectionGame => 'Jeu';

  @override
  String get tableColorLabel => 'Couleur du tapis';

  @override
  String get cardBackLabel => 'Dos des cartes';

  @override
  String get cardStyleLabel => 'Style des cartes';

  @override
  String get cardStyleClassic => 'Classique (avec figures)';

  @override
  String get cardStyleSimple => 'Simple';

  @override
  String get difficultyLabel => 'Difficulté';

  @override
  String get difficultyEasy => 'Facile';

  @override
  String get difficultyMedium => 'Moyen';

  @override
  String get difficultyHard => 'Difficile';

  @override
  String get speedLabel => 'Vitesse de jeu';

  @override
  String get speedSlow => 'Lente';

  @override
  String get speedNormal => 'Normale';

  @override
  String get speedFast => 'Rapide';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get colorGreen => 'Vert';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorRed => 'Rouge';

  @override
  String get colorPurple => 'Violet';

  @override
  String get colorBrown => 'Marron';

  @override
  String get colorBlack => 'Noir';

  @override
  String get homeSubtitle => 'La belote malgache';

  @override
  String get play => 'Jouer';

  @override
  String get learn => 'Apprendre à jouer';

  @override
  String get tutorialNext => 'Suivant';

  @override
  String get tutorialPrevious => 'Précédent';

  @override
  String get tutorialDone => 'C\'est parti !';

  @override
  String get normalOrder => 'Ordre normal';

  @override
  String get trumpOrder => 'À l\'atout';

  @override
  String get lessonGoalTitle => 'Le but du jeu';

  @override
  String get lessonGoalBody =>
      'Vous jouez à 4, en 2 équipes de 2. Votre partenaire est assis en face de vous.\n\nOn joue dans le sens inverse des aiguilles d\'une montre : après vous, c\'est au joueur de droite.\n\nChaque donne rapporte des points. La première équipe à 150 points gagne la partie.';

  @override
  String get lessonCardsTitle => 'Les cartes';

  @override
  String get lessonCardsBody =>
      'Le jeu a 32 cartes, du 7 à l\'As.\n\nOrdre normal : As, 10, Roi, Dame, Valet, 9, 8, 7.\n\nÀ l\'atout, le Valet et le 9 deviennent les plus forts : Valet, 9, As, 10, Roi, Dame, 8, 7. Le Valet d\'atout vaut 20 points, le 9 d\'atout 14.';

  @override
  String get lessonDealTitle => 'La donne';

  @override
  String get lessonDealBody =>
      'Les cartes ne sont jamais mélangées : on coupe seulement le paquet.\n\nChacun reçoit d\'abord 5 cartes. On choisit le mode de jeu par les enchères, puis chacun reçoit 3 cartes de plus.\n\nLe jeton D montre le donneur. Il passe au joueur suivant à chaque donne.';

  @override
  String get lessonBidTitle => 'Les enchères';

  @override
  String get lessonBidBody =>
      'Le premier joueur doit annoncer un mode. Ensuite, chacun peut annoncer un mode plus fort, ou dire « Bonne » pour accepter.\n\nTrois « Bonne » de suite terminent les enchères.\n\n« Contré » double les points (×2). L\'équipe qui a annoncé peut répondre « Surcontré » (×4). Après un Contré, plus personne n\'annonce.\n\nSi un adversaire dit « Bonne » sur Trèfle ou Sans Atout, les annonces sont fermées.';

  @override
  String get lessonPlayTitle => 'Les plis';

  @override
  String get lessonPlayBody =>
      'Celui qui gagne un pli joue en premier au suivant.\n\nVous devez fournir la couleur demandée. Si vous n\'en avez pas, en mode Couleur vous devez couper avec un atout, sauf si votre partenaire est déjà maître du pli.\n\nSi un atout est déjà posé, mettez un atout plus fort si vous pouvez. À l\'atout et en Tout Atout, il faut monter : battre la carte la plus forte si possible.\n\nLes cartes que vous pouvez jouer sont soulevées, les autres sont grisées.';

  @override
  String get lessonScoreTitle => 'Les points';

  @override
  String get lessonScoreBody =>
      'À la fin, chaque équipe compte ses points de carte. Le dernier pli vaut 10 de plus.\n\nL\'équipe qui a annoncé doit faire plus de la moitié des points. Sinon, ce sont les adversaires qui marquent.\n\nPoints gagnés : Trèfle 32 ; Carreau, Cœur et Pique 16 ; Sans Atout 52 ; Tout Atout 26 (souvent partagés). Contré ×2, Surcontré ×4.';

  @override
  String get lessonCapotTitle => 'Le capot';

  @override
  String get lessonCapotBody =>
      'Faire les 8 plis, c\'est faire capot !\n\nEn mode Couleur, le capot fait gagner la partie tout de suite. En Tout Atout, il rapporte 35 (45 pour la défense). En Sans Atout, 90.\n\nAstuce : jouez une carte maître, la plus forte encore en jeu dans sa couleur, et regardez la table trembler !';

  @override
  String get sortHandLabel => 'Trier mes cartes';

  @override
  String get sortHandHint =>
      'Par couleur, de la plus forte à la plus faible selon le mode joué';

  @override
  String get playWithFriends => 'Jouer entre amis';

  @override
  String get nicknameLabel => 'Votre pseudo';

  @override
  String get hostGame => 'Créer une partie';

  @override
  String get gamesNearby => 'Parties à proximité';

  @override
  String get searchingGames =>
      'Recherche des parties sur le Wi-Fi et en Bluetooth…';

  @override
  String get reconnecting => 'Connexion perdue, reconnexion…';

  @override
  String get viaWifi => 'Wi-Fi';

  @override
  String get viaNearby => 'Bluetooth';

  @override
  String get noGamesHint =>
      'Soyez sur le même Wi-Fi que l\'hôte, ou connectez-vous au partage de connexion de son téléphone.';

  @override
  String get joinByAddress => 'Rejoindre avec l\'adresse';

  @override
  String get addressHint => 'ex. 192.168.1.20';

  @override
  String get join => 'Rejoindre';

  @override
  String playersCount(int count) {
    return '$count joueur(s)';
  }

  @override
  String get lobbyTitle => 'Salle d\'attente';

  @override
  String hostAddress(String address) {
    return 'Adresse de la partie : $address';
  }

  @override
  String get creatorBadge => 'hôte';

  @override
  String get readyLabel => 'Prêt';

  @override
  String get notReadyLabel => 'Pas prêt';

  @override
  String get iAmReady => 'Je suis prêt';

  @override
  String get emptySeatBot => 'Place libre : un robot jouera';

  @override
  String get startGame => 'Lancer la partie';

  @override
  String get waitingForReady => 'En attente que tout le monde soit prêt';

  @override
  String get leaveGame => 'Quitter';

  @override
  String get diceTitle => 'Lancer de dés';

  @override
  String get diceReroll => 'Égalité : on relance';

  @override
  String get teamsByDice => 'Au hasard (dés)';

  @override
  String partnerWith(String nick) {
    return 'Avec $nick';
  }

  @override
  String partnersAre(String a, String b) {
    return '$a avec $b';
  }

  @override
  String get teamsChosenTitle => 'Équipes choisies';

  @override
  String get teamsAre => 'Équipes';

  @override
  String get tapToContinue => 'Touchez pour continuer';

  @override
  String get hostLeftMessage => 'L\'hôte a quitté la partie.';

  @override
  String get connectionLostMessage => 'La connexion avec la partie est perdue.';

  @override
  String get joinFailedMessage => 'Impossible de rejoindre cette partie.';

  @override
  String get nicknameTaken => 'Ce pseudo est déjà pris dans cette partie.';

  @override
  String get gameFull => 'Cette partie est complète.';

  @override
  String get gameStarted => 'Cette partie a déjà commencé.';

  @override
  String get backHome => 'Retour à l\'accueil';

  @override
  String get robot => 'Robot';

  @override
  String get continueGame => 'Continuer la partie';

  @override
  String resumeScore(int us, int them) {
    return 'Nous $us – $them Eux';
  }

  @override
  String get newGameConfirmTitle => 'Commencer une nouvelle partie ?';

  @override
  String get newGameConfirmBody => 'La partie en cours sera perdue.';

  @override
  String get cancel => 'Annuler';
}
