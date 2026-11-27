import 'package:belote_engine/belote_engine.dart';
import 'package:flutter/foundation.dart';

import 'table_game.dart' show TablePhase;

/// What the table screen shows, seen from the local player, who always sits
/// at the bottom ([human] is South). Solo games and online games both
/// provide it.
abstract interface class TableModel {
  TablePhase get phase;
  Seat get dealer;
  Seat get human;

  /// The seat that must act, or `null` between deals.
  Seat? get currentSeat;
  bool get isHumanTurn;
  List<Card> get humanHand;
  List<BidAction> humanBids();
  List<Card> humanPlays();
  int handSize(Seat seat);

  /// Each seat's last bid in the current deal.
  Map<Seat, BidAction> get lastBids;
  BidResult? get contract;

  /// The current trick, or the last finished one until the next starts.
  List<Play> get trickOnTable;

  /// The winner of the finished trick still on the table, if any.
  Seat? get trickWinner;

  /// The master card the local player just played, while it is on the table.
  Card? get masterCard;
  DealSummary? get lastDeal;

  /// Match points; [Team.ns] is always the local player's team ("us").
  int score(Team team);
  int get target;
  Team? get winner;

  /// The name to show for [seat], or `null` to use the default label.
  String? nameOf(Seat seat);

  /// When the player whose turn it is runs out of time, in local
  /// milliseconds since the epoch, or `null` without a timer.
  int? get deadline;

  /// Whether the local player may start a new match.
  bool get canStartNewMatch;
}

/// A table the UI can drive: the model plus the local player's actions.
abstract class TableSession extends ChangeNotifier {
  TableModel get game;

  void bid(BidAction action);
  void playCard(Card card);
  void nextDeal();
  void newMatch();
}
