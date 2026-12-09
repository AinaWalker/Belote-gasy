import 'dart:convert';
import 'dart:math';

import 'package:belote_engine/belote_engine.dart' show BotLevel;
import 'package:shared_preferences/shared_preferences.dart';

import 'table_game.dart';

/// Keeps the game against the bots on the phone, so it can be continued
/// after the app is closed.
class GameStore {
  GameStore(this._prefs);

  static const _key = 'soloGame';

  final SharedPreferences _prefs;

  /// The saved game, or `null` if there is none or it cannot be replayed.
  TableGame? load({
    required Random random,
    BotLevel botLevel = BotLevel.medium,
  }) {
    final text = _prefs.getString(_key);
    if (text == null) return null;
    try {
      final json = (jsonDecode(text) as Map).cast<String, Object?>();
      return TableGame.fromJson(json, random: random, botLevel: botLevel);
    } on Object {
      return null;
    }
  }

  Future<void> save(TableGame game) =>
      _prefs.setString(_key, jsonEncode(game.toJson()));
}
