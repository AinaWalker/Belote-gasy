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
      'Les cartes ne sont mélangées qu\'une seule fois, au tout début. Ensuite, on coupe seulement : le joueur à droite du donneur coupe entre 6 et 26 cartes, par le haut ou par le bas.\n\nChacun reçoit d\'abord 5 cartes (3 puis 2). On choisit le mode de jeu par les enchères, puis chacun reçoit 3 cartes de plus.\n\nLe jeton D montre le donneur. Il passe au joueur de droite à chaque donne.';

  @override
  String get lessonBidTitle => 'Annoncer et dire Bonne';

  @override
  String get lessonBidBody =>
      'Le joueur à droite du donneur parle en premier et doit annoncer un mode.\n\nEnsuite, chacun à son tour peut annoncer un mode plus fort, ou dire « Bonne » pour accepter. Après avoir dit Bonne, on ne peut plus annoncer… sauf si quelqu\'un fait une nouvelle annonce.\n\nChaque équipe ne peut annoncer qu\'une seule Couleur par donne (elle peut encore monter en Sans Atout ou en Tout Atout).\n\nTrois « Bonne » de suite terminent les enchères : le dernier mode annoncé est joué.';

  @override
  String get lessonPlayTitle => 'Jouer un pli';

  @override
  String get lessonPlayBody =>
      'Le joueur à droite du donneur entame le premier pli, quelle que soit l\'équipe qui a annoncé. Ensuite, celui qui gagne un pli entame le suivant.\n\nChacun pose une carte, à tour de rôle vers la droite. Vous devez fournir : jouer la couleur demandée si vous en avez.\n\nLes cartes que vous pouvez jouer sont soulevées, les autres sont grisées.';

  @override
  String get lessonScoreTitle => 'Gagner la donne';

  @override
  String get lessonScoreBody =>
      'L\'équipe qui a annoncé gagne la donne si elle fait au moins 82 en Couleur, 65 en Sans Atout ou 129 en Tout Atout. Sinon, ce sont les adversaires qui marquent.\n\nLe gagnant marque les points du mode : Trèfle 32 ; Carreau, Cœur et Pique 16 ; Sans Atout 52 ; Tout Atout 26 (souvent partagés, voir la leçon suivante). Contré ×2, Surcontré ×4.\n\nÉgalité parfaite (81-81, 65-65, 129-129) : personne ne marque.\n\nExemple : Cœur annoncé par Nous, 90 contre 72 → Nous +16.';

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

  @override
  String get tutorialIntro =>
      'Choisissez une rubrique, ou lisez tout dans l\'ordre.';

  @override
  String get tutorialStart => 'Tout lire depuis le début';

  @override
  String lessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leçons',
      one: '1 leçon',
    );
    return '$_temp0';
  }

  @override
  String get chapterBasics => 'Les bases';

  @override
  String get chapterBidding => 'Les enchères';

  @override
  String get chapterPlay => 'Le jeu de la carte';

  @override
  String get chapterScoring => 'Le comptage des points';

  @override
  String get chapterMatch => 'La partie';

  @override
  String get lessonModesTitle => 'Les modes de jeu';

  @override
  String get lessonModesBody =>
      'Il y a 6 modes, du plus faible au plus fort : Trèfle, Carreau, Cœur, Pique, Sans Atout, Tout Atout.\n\nEn Couleur (Trèfle, Carreau, Cœur ou Pique), la couleur choisie est l\'atout : elle bat toutes les autres.\n\nEn Sans Atout, il n\'y a pas d\'atout : toutes les couleurs suivent l\'ordre normal.\n\nEn Tout Atout, toutes les couleurs suivent l\'ordre et les valeurs de l\'atout, mais aucune ne coupe les autres.';

  @override
  String get lessonDoubleTitle => 'Contré et Surcontré';

  @override
  String get lessonDoubleBody =>
      'Si vous pensez que l\'adversaire va perdre, dites « Contré » : les points de la donne sont doublés (×2). Vous pouvez contrer une annonce adverse, même plus ancienne que la dernière.\n\nL\'équipe contrée peut répondre « Surcontré » : ×4. Pas de Surcontré en Sans Atout.\n\nAprès un Contré, plus personne ne peut annoncer.\n\nSi plusieurs annonces sont contrées, c\'est la première annoncée qui est jouée.';

  @override
  String get lessonLockTitle => 'Le verrou Trèfle et Sans Atout';

  @override
  String get lessonLockBody =>
      'Quand l\'annonce en cours est Trèfle ou Sans Atout et qu\'un adversaire de l\'annonceur dit « Bonne », les annonces sont fermées : plus personne ne peut annoncer.\n\nOn peut encore contrer, et les points ne changent pas (×1).\n\nExemple : vous annoncez Trèfle, Est dit Bonne. Votre partenaire ne peut plus annoncer Tout Atout. Si votre partenaire et Ouest disent Bonne, on joue Trèfle.\n\nRappel : le Trèfle rapporte 32 points, deux fois plus que les autres couleurs.';

  @override
  String get lessonTrumpTitle => 'Couper et surcouper';

  @override
  String get lessonTrumpBody =>
      'En mode Couleur, si vous n\'avez pas la couleur demandée, vous devez couper : jouer un atout. Exception : si votre partenaire est maître du pli sans atout, vous pouvez jouer ce que vous voulez.\n\nSi un atout est déjà dans le pli, vous devez surcouper (mettre un atout plus fort) si vous pouvez, même si votre partenaire gagne.\n\nSi vous ne pouvez pas surcouper, vous devez quand même jouer un atout plus petit.\n\nSans la couleur ni atout, ou en Sans Atout et en Tout Atout, vous jouez la carte de votre choix.';

  @override
  String get lessonHigherTitle => 'Monter';

  @override
  String get lessonHigherBody =>
      'En Tout Atout, et en Couleur quand l\'atout est demandé, vous devez monter : jouer une carte plus forte que la plus forte du pli si vous pouvez, même si c\'est celle de votre partenaire.\n\nEn Sans Atout, et quand une couleur qui n\'est pas l\'atout est demandée, pas d\'obligation de monter : fournissez simplement.\n\nExemple : Cœur atout, vous entamez le 10 de Cœur. Est a l\'As et le 7 de Cœur : il doit jouer l\'As (à l\'atout, l\'As bat le 10).';

  @override
  String get lessonTrickWinnerTitle => 'Qui gagne le pli ?';

  @override
  String get lessonTrickWinnerBody =>
      'S\'il y a de l\'atout dans le pli (mode Couleur), le plus fort atout gagne.\n\nSinon, c\'est la plus forte carte de la couleur demandée qui gagne. Une carte d\'une autre couleur ne gagne jamais, même un As.\n\nExemple : Pique atout. Vous jouez le 10 de Carreau, Est l\'As de Carreau, votre partenaire le 7 de Pique, Ouest le Roi de Carreau : votre partenaire gagne avec son petit atout.';

  @override
  String get lessonValuesTitle => 'La valeur des cartes';

  @override
  String get lessonValuesBody =>
      'À la fin de la donne, chaque équipe compte les points des cartes qu\'elle a gagnées dans ses plis.\n\nÀ l\'atout (la couleur d\'atout, ou toutes les couleurs en Tout Atout) : Valet 20, 9 14, As 11, 10 10, Roi 4, Dame 3, 8 et 7 rien. Soit 62 points par couleur.\n\nHors atout (et toutes les couleurs en Sans Atout) : As 11, 10 10, Roi 4, Dame 3, Valet 2, 9, 8 et 7 rien. Soit 30 points par couleur.';

  @override
  String get lessonTotalsTitle => 'Le total de la donne';

  @override
  String get lessonTotalsBody =>
      'Le dernier pli rapporte 10 points de plus : c\'est le « dix de der ».\n\nLe total des points d\'une donne dépend donc du mode :\n• Couleur : 62 + 3 × 30 + 10 = 162\n• Sans Atout : 4 × 30 + 10 = 130\n• Tout Atout : 4 × 62 + 10 = 258\n\nPour gagner, l\'équipe qui a annoncé doit faire plus de la moitié de ce total.';

  @override
  String get lessonSplitTitle => 'Le partage en Tout Atout';

  @override
  String get lessonSplitBody =>
      'En Tout Atout non contré, si l\'équipe qui a annoncé fait au moins 129, les 26 points se partagent.\n\nChaque équipe divise ses points par 10 et arrondit (5 arrondit au-dessus). Si les deux nombres sont égaux : 0-0. Si la défense a moins de 6 : 26 pour l\'annonceur. Sinon l\'annonceur marque au plus 20, la défense au moins 6, et le total ne dépasse pas 26.\n\nExemple : 150 contre 108 → 15 et 11.\n\nEn Tout Atout contré ou surcontré, pas de partage : le gagnant prend 26 × 2 ou 26 × 4.';

  @override
  String get lessonMatchEndTitle => 'Gagner la partie';

  @override
  String get lessonMatchEndBody =>
      'Les points de chaque donne s\'additionnent. La partie se joue en 150.\n\nAprès une donne, si une seule équipe a atteint 150 et qu\'elle a plus de points que l\'autre, elle gagne.\n\nSi les deux équipes ont atteint 150, l\'objectif monte de 100 (250, puis 350…) et on continue.\n\nUn capot en Couleur fait gagner la partie tout de suite.\n\nExemple : 140 à 100, Nous marquons 16 → 156 à 100 : victoire !';

  @override
  String get lastTrickBonus => 'Dernier pli : +10';

  @override
  String trumpIs(String mode) {
    return 'Atout : $mode';
  }

  @override
  String get cardNotationLabel => 'Lettres des figures';
}
