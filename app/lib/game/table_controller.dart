import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:giretra_engine/giretra_engine.dart';

import 'table_game.dart';

/// Fait vivre une [TableGame] pour l'interface : relaie les actions de
/// l'humain et fait jouer les robots avec un délai, pour qu'on voie les coups.
class TableController extends ChangeNotifier {
  TableController({
    required this.game,
    this.botDelay = const Duration(milliseconds: 700),
    this.trickPause = const Duration(milliseconds: 1200),
  }) {
    _scheduleBot();
  }

  final TableGame game;

  /// Délai avant chaque coup d'un robot.
  Duration botDelay;

  /// Délai pendant lequel un pli terminé reste visible.
  Duration trickPause;

  /// Change le rythme des robots (réglage « vitesse de jeu »).
  void setPace({required Duration botDelay, required Duration trickPause}) {
    this.botDelay = botDelay;
    this.trickPause = trickPause;
  }

  Timer? _timer;
  bool _disposed = false;

  void bid(BidAction action) {
    game.bid(action);
    _changed();
  }

  /// Joue [card] si elle est permise ; sinon ne fait rien.
  void playCard(Card card) {
    if (!game.humanPlays().contains(card)) return;
    game.playCard(card);
    _changed();
  }

  void nextDeal() {
    game.nextDeal();
    _changed();
  }

  void newMatch() {
    game.newMatch();
    _changed();
  }

  /// À appeler si la partie a été modifiée directement.
  void refresh() => _changed();

  void _changed() {
    if (_disposed) return;
    notifyListeners();
    _scheduleBot();
  }

  void _scheduleBot() {
    _timer?.cancel();
    if (game.currentSeat == null || game.isHumanTurn) return;
    final trickJustEnded = game.phase == TablePhase.playing &&
        game.play!.currentTrick.plays.isEmpty &&
        game.trickOnTable.isNotEmpty;
    _timer = Timer(trickJustEnded ? trickPause : botDelay, () {
      if (_disposed) return;
      game.advanceBot();
      _changed();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
