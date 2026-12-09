import 'dart:async';

import 'package:belote_engine/belote_engine.dart';

import 'table_game.dart';
import 'table_model.dart';

/// Drives a [TableGame] for the UI: relays the human's actions and lets the
/// bots play with a delay, so their moves can be seen.
class TableController extends TableSession {
  TableController({
    required this.game,
    this.botDelay = const Duration(milliseconds: 700),
    this.trickPause = const Duration(milliseconds: 1200),
    this.onChanged,
  }) {
    _scheduleBot();
  }

  @override
  final TableGame game;

  /// Delay before each bot move.
  Duration botDelay;

  /// How long a finished trick stays visible.
  Duration trickPause;

  /// Called after every move, to save the game.
  final void Function(TableGame game)? onChanged;

  /// Minimum display time of a trick won by a master card.
  static const masterPause = Duration(milliseconds: 1800);

  /// Changes the bots' pace ("game speed" setting).
  void setPace({required Duration botDelay, required Duration trickPause}) {
    this.botDelay = botDelay;
    this.trickPause = trickPause;
  }

  Timer? _timer;
  bool _disposed = false;

  @override
  void bid(BidAction action) {
    game.bid(action);
    _changed();
  }

  /// Plays [card] if it is allowed; otherwise does nothing.
  @override
  void playCard(Card card) {
    if (!game.humanPlays().contains(card)) return;
    game.playCard(card);
    _changed();
  }

  @override
  void nextDeal() {
    game.nextDeal();
    _changed();
  }

  @override
  void newMatch() {
    game.newMatch();
    _changed();
  }

  /// Call this if the game was changed directly.
  void refresh() => _changed();

  void _changed() {
    if (_disposed) return;
    onChanged?.call(game);
    notifyListeners();
    _scheduleBot();
  }

  void _scheduleBot() {
    _timer?.cancel();
    if (game.currentSeat == null || game.isHumanTurn) return;
    final trickJustEnded =
        game.phase == TablePhase.playing &&
        game.play!.currentTrick.plays.isEmpty &&
        game.trickOnTable.isNotEmpty;
    var delay = trickJustEnded ? trickPause : botDelay;
    // Leave time to admire a master card.
    if (trickJustEnded && game.masterCard != null && delay < masterPause) {
      delay = masterPause;
    }
    _timer = Timer(delay, () {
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
