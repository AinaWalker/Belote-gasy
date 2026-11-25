import 'dart:math';

import 'package:giretra_engine/giretra_engine.dart';

import 'master_card.dart';

/// Étape de la table.
enum TablePhase { bidding, playing, dealOver, matchOver }

/// Résumé d'une donne terminée.
class DealSummary {
  const DealSummary({
    required this.contract,
    required this.nsCardPoints,
    required this.eoCardPoints,
    required this.score,
  });

  final BidResult contract;
  final int nsCardPoints;
  final int eoCardPoints;
  final DealScore score;
}

/// Une table de 4 joueurs : l'humain (Sud) et 3 robots.
/// Logique pure, sans interface ni minuterie : l'interface appelle
/// [advanceBot] pour faire jouer les robots à son rythme.
class TableGame {
  TableGame({
    required Random random,
    this.human = Seat.south,
    BotLevel botLevel = BotLevel.medium,
  })  : _random = random,
        _botLevel = botLevel {
    _deck = Deck.shuffled(random); // R-DEAL-01
    _dealer = randomDealer(random); // R-DEAL-08
    _match = Match.start();
    _startDeal();
  }

  final Random _random;
  BotLevel _botLevel;
  late Bot _bot = Bot.forLevel(_botLevel, _random);

  /// Niveau des robots (partenaire et adversaires).
  BotLevel get botLevel => _botLevel;

  /// Change le niveau des robots ; s'applique dès leur prochain coup.
  set botLevel(BotLevel level) {
    if (level == _botLevel) return;
    _botLevel = level;
    _bot = Bot.forLevel(level, _random);
  }

  final Seat human;

  late Deck _deck;
  late Seat _dealer;
  late Match _match;
  late TablePhase _phase;
  late InitialDeal _initial;
  Negotiation? _negotiation;
  PlayPhase? _play;
  BidResult? _contract;
  DealSummary? _lastDeal;
  final Map<Seat, BidAction> _lastBids = {};
  List<Play> _lastTrick = const [];
  Card? _masterCard;

  TablePhase get phase => _phase;
  Seat get dealer => _dealer;
  Match get match => _match;
  Negotiation? get negotiation => _negotiation;
  PlayPhase? get play => _play;

  /// Le contrat joué, une fois les enchères terminées.
  BidResult? get contract => _contract;

  /// Le résumé de la dernière donne terminée.
  DealSummary? get lastDeal => _lastDeal;

  /// La dernière prise de parole de chaque joueur dans la donne en cours.
  Map<Seat, BidAction> get lastBids => Map.unmodifiable(_lastBids);

  /// Les cartes à afficher au centre : le pli en cours, ou le dernier pli
  /// terminé tant que le suivant n'a pas commencé.
  List<Play> get trickOnTable {
    final current = _play?.currentTrick.plays ?? const <Play>[];
    return current.isNotEmpty ? current : _lastTrick;
  }

  /// Le joueur qui doit agir, ou `null` entre deux donnes.
  Seat? get currentSeat => switch (_phase) {
        TablePhase.bidding => _negotiation!.currentSeat,
        TablePhase.playing => _play!.currentSeat,
        _ => null,
      };

  bool get isHumanTurn => currentSeat == human;

  /// Les cartes de l'humain : 5 pendant les enchères, puis celles qui restent.
  List<Card> get humanHand => switch (_phase) {
        TablePhase.bidding => _initial.hands[human]!,
        _ => _play?.hands[human] ?? const [],
      };

  /// Nombre de cartes en main d'un joueur (pour afficher les dos de cartes).
  int handSize(Seat seat) => switch (_phase) {
        TablePhase.bidding => _initial.hands[seat]!.length,
        _ => _play?.hands[seat]?.length ?? 0,
      };

  /// La carte maîtresse que l'humain vient de jouer, tant qu'elle est sur
  /// la table.
  Card? get masterCard {
    final card = _masterCard;
    if (card == null) return null;
    return trickOnTable.any((p) => p.seat == human && p.card == card)
        ? card
        : null;
  }

  /// Vrai si l'humain jouerait [card] comme carte maîtresse.
  bool isMaster(Card card) =>
      _phase == TablePhase.playing && isHumanTurn && isMasterPlay(_play!, card);

  List<BidAction> humanBids() => isHumanTurn && _phase == TablePhase.bidding
      ? _negotiation!.validActions()
      : const [];

  List<Card> humanPlays() => isHumanTurn && _phase == TablePhase.playing
      ? _play!.validPlays()
      : const [];

  /// Prise de parole de l'humain.
  void bid(BidAction action) {
    _requireHumanTurn(TablePhase.bidding);
    _applyBid(action);
  }

  /// Carte jouée par l'humain.
  void playCard(Card card) {
    _requireHumanTurn(TablePhase.playing);
    _applyPlay(card);
  }

  /// Fait jouer le robot dont c'est le tour. Retourne `false` si c'est à
  /// l'humain ou si la donne est terminée.
  bool advanceBot() {
    final seat = currentSeat;
    if (seat == null || seat == human) return false;
    if (_phase == TablePhase.bidding) {
      _applyBid(_bot.chooseBid(_negotiation!, _initial.hands[seat]!));
    } else {
      _applyPlay(_bot.chooseCard(_play!));
    }
    return true;
  }

  /// Passe à la donne suivante après un décompte.
  void nextDeal() {
    if (_phase != TablePhase.dealOver) {
      throw StateError("La donne en cours n'est pas terminée.");
    }
    _dealer = nextDealer(_dealer);
    _startDeal();
  }

  /// Nouvelle partie à la même table : le paquet n'est pas mélangé (R-DEAL-01).
  void newMatch() {
    _match = Match.start();
    _dealer = nextDealer(_dealer);
    _startDeal();
  }

  void _requireHumanTurn(TablePhase expected) {
    if (_phase != expected || !isHumanTurn) {
      throw StateError("Ce n'est pas à vous de jouer.");
    }
  }

  void _startDeal() {
    // La coupe est faite par le joueur à gauche du donneur (R-DEAL-02).
    // Pour l'instant, la coupe est tirée au hasard, y compris pour l'humain.
    final count = Deck.minCut + _random.nextInt(Deck.maxCut - Deck.minCut + 1);
    final from = _random.nextBool() ? CutFrom.top : CutFrom.bottom;
    _deck = _deck.cut(count, from: from);
    _initial = dealInitial(_deck, dealer: _dealer);
    _negotiation = Negotiation.start(dealer: _dealer);
    _play = null;
    _contract = null;
    _lastTrick = const [];
    _masterCard = null;
    _lastBids.clear();
    _phase = TablePhase.bidding;
  }

  void _applyBid(BidAction action) {
    _negotiation = _negotiation!.apply(action);
    _lastBids[action.seat] = action;
    if (_negotiation!.isComplete) {
      _contract = _negotiation!.result;
      _play = PlayPhase.start(
        dealer: _dealer,
        mode: _contract!.mode,
        hands: dealFinal(_initial, dealer: _dealer),
      );
      _phase = TablePhase.playing;
    }
  }

  void _applyPlay(Card card) {
    final before = _play!;
    if (before.currentSeat == human) {
      _masterCard = isMasterPlay(before, card) ? card : null;
    }
    _play = before.play(before.currentSeat, card);
    if (_play!.currentTrick.plays.isEmpty) {
      _lastTrick = [
        ...before.currentTrick.plays,
        Play(before.currentSeat, card)
      ];
    }
    if (_play!.isComplete) _finishDeal();
  }

  void _finishDeal() {
    final play = _play!;
    final contract = _contract!;
    final ns = play.cardPoints(Team.ns);
    final eo = play.cardPoints(Team.eo);
    final score = scoreDeal(
      mode: contract.mode,
      multiplier: contract.multiplier,
      announcer: contract.announcer,
      nsCardPoints: ns,
      eoCardPoints: eo,
      sweepingTeam: play.sweepingTeam,
    );
    _lastDeal = DealSummary(
        contract: contract, nsCardPoints: ns, eoCardPoints: eo, score: score);
    _match = _match.add(score);
    _deck = collectDeck(play.completedTricks, dealer: _dealer); // R-DEAL-09
    _phase = _match.isComplete ? TablePhase.matchOver : TablePhase.dealOver;
  }
}
