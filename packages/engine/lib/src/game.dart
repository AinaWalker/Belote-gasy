import 'card.dart';
import 'negotiation.dart';
import 'play.dart';
import 'scoring.dart';
import 'seat.dart';

enum GamePhase { bidding, playing, dealOver, matchOver }

class DealSummary {
  const DealSummary();
}

sealed class GameCommand {
  const GameCommand();
}

final class BidCommand extends GameCommand {
  const BidCommand(this.action);
  final BidAction action;
}

final class PlayCommand extends GameCommand {
  const PlayCommand(this.seat, this.card);
  final Seat seat;
  final Card card;
}

final class NextDealCommand extends GameCommand {
  const NextDealCommand();
}

class IllegalCommandException implements Exception {}

class PlayerView {
  PlayerView();
  factory PlayerView.fromJson(Map<String, Object?> json) => PlayerView();
  List<Card> get hand => const [];
  Map<Seat, int> get handSizes => const {};
  List<BidAction> get legalBids => const [];
  Map<String, Object?> toJson() => const {};
}

class Game {
  Game({required this.seed});
  factory Game.replay({required int seed, required List<GameCommand> log}) =>
      Game(seed: seed);
  factory Game.fromJson(Map<String, Object?> json) => Game(seed: 0);
  final int seed;
  List<GameCommand> get log => const [];
  GamePhase get phase => GamePhase.bidding;
  Seat get dealer => Seat.south;
  Seat? get currentSeat => null;
  Match get match => Match.start();
  Negotiation? get negotiation => null;
  PlayPhase? get play => null;
  BidResult? get contract => null;
  DealSummary? get lastDeal => null;
  List<Card> hand(Seat seat) => const [];
  int handSize(Seat seat) => 0;
  List<BidAction> legalBids() => const [];
  List<Card> legalCards() => const [];
  void apply(GameCommand command) {}
  PlayerView viewFor(Seat seat) => PlayerView();
  Map<String, Object?> toJson() => const {};
}
