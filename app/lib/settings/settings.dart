import 'package:flutter/widgets.dart';
import 'package:belote_engine/belote_engine.dart' show BotLevel;
import 'package:shared_preferences/shared_preferences.dart';

/// Colour of the felt.
enum TableColor {
  green(Color(0xFF1B5E20)),
  blue(Color(0xFF0D47A1)),
  red(Color(0xFF7F1D1D)),
  purple(Color(0xFF4A148C)),
  brown(Color(0xFF4E342E));

  const TableColor(this.color);

  final Color color;
}

/// Colour of the card backs.
enum CardBackColor {
  blue(Color(0xFF1A237E)),
  red(Color(0xFFB71C1C)),
  green(Color(0xFF1B5E20)),
  black(Color(0xFF212121));

  const CardBackColor(this.color);

  final Color color;
}

/// Card face style: classic (drawn court cards) or simple.
enum CardStyle { classic, simple }

/// Letters on the court cards: French (R D V) or English (K Q J).
enum CardNotation { french, english }

/// Bot level.
enum Difficulty {
  easy(BotLevel.easy),
  medium(BotLevel.medium),
  hard(BotLevel.hard);

  const Difficulty(this.botLevel);

  final BotLevel botLevel;
}

/// Bot pace.
enum GameSpeed {
  slow(Duration(milliseconds: 1200), Duration(milliseconds: 1800)),
  normal(Duration(milliseconds: 700), Duration(milliseconds: 1200)),
  fast(Duration(milliseconds: 300), Duration(milliseconds: 600));

  const GameSpeed(this.botDelay, this.trickPause);

  /// Delay before each bot move.
  final Duration botDelay;

  /// How long a finished trick stays visible.
  final Duration trickPause;
}

/// App settings, saved on the phone.
@immutable
class AppSettings {
  const AppSettings({
    this.tableColor = TableColor.green,
    this.cardBack = CardBackColor.blue,
    this.cardStyle = CardStyle.classic,
    this.cardNotation = CardNotation.french,
    this.difficulty = Difficulty.medium,
    this.speed = GameSpeed.normal,
    this.languageCode,
    this.sortHand = true,
    this.nickname,
  });

  static const defaults = AppSettings();

  final TableColor tableColor;
  final CardBackColor cardBack;
  final CardStyle cardStyle;
  final CardNotation cardNotation;
  final Difficulty difficulty;
  final GameSpeed speed;

  /// `fr`, `mg`, or `null` to follow the phone's language.
  final String? languageCode;

  /// Sort the hand by suit and by strength.
  final bool sortHand;

  /// Nickname used in "Play with friends", remembered between games.
  final String? nickname;

  AppSettings copyWith({
    TableColor? tableColor,
    CardBackColor? cardBack,
    CardStyle? cardStyle,
    CardNotation? cardNotation,
    Difficulty? difficulty,
    GameSpeed? speed,
    String? languageCode,
    bool? sortHand,
    String? nickname,
  }) => AppSettings(
    tableColor: tableColor ?? this.tableColor,
    cardBack: cardBack ?? this.cardBack,
    cardStyle: cardStyle ?? this.cardStyle,
    cardNotation: cardNotation ?? this.cardNotation,
    difficulty: difficulty ?? this.difficulty,
    speed: speed ?? this.speed,
    languageCode: languageCode ?? this.languageCode,
    sortHand: sortHand ?? this.sortHand,
    nickname: nickname ?? this.nickname,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.tableColor == tableColor &&
      other.cardBack == cardBack &&
      other.cardStyle == cardStyle &&
      other.cardNotation == cardNotation &&
      other.difficulty == difficulty &&
      other.speed == speed &&
      other.languageCode == languageCode &&
      other.sortHand == sortHand &&
      other.nickname == nickname;

  @override
  int get hashCode => Object.hash(
    tableColor,
    cardBack,
    cardStyle,
    cardNotation,
    difficulty,
    speed,
    languageCode,
    sortHand,
    nickname,
  );
}

/// Reads and writes the settings in the phone's preferences.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static T _read<T extends Enum>(
    SharedPreferences prefs,
    String key,
    List<T> values,
    T fallback,
  ) {
    final name = prefs.getString(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  AppSettings load() {
    const d = AppSettings.defaults;
    final language = _prefs.getString('languageCode');
    return AppSettings(
      tableColor: _read(_prefs, 'tableColor', TableColor.values, d.tableColor),
      cardBack: _read(_prefs, 'cardBack', CardBackColor.values, d.cardBack),
      cardStyle: _read(_prefs, 'cardStyle', CardStyle.values, d.cardStyle),
      cardNotation: _read(
        _prefs,
        'cardNotation',
        CardNotation.values,
        d.cardNotation,
      ),
      difficulty: _read(_prefs, 'difficulty', Difficulty.values, d.difficulty),
      speed: _read(_prefs, 'speed', GameSpeed.values, d.speed),
      languageCode: language == 'fr' || language == 'mg' ? language : null,
      sortHand: _prefs.getBool('sortHand') ?? d.sortHand,
      nickname: _prefs.getString('nickname'),
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString('tableColor', s.tableColor.name);
    await _prefs.setString('cardBack', s.cardBack.name);
    await _prefs.setString('cardStyle', s.cardStyle.name);
    await _prefs.setString('cardNotation', s.cardNotation.name);
    await _prefs.setString('difficulty', s.difficulty.name);
    await _prefs.setString('speed', s.speed.name);
    await _prefs.setBool('sortHand', s.sortHand);
    final nickname = s.nickname;
    if (nickname != null) await _prefs.setString('nickname', nickname);
    final language = s.languageCode;
    if (language == null) {
      await _prefs.remove('languageCode');
    } else {
      await _prefs.setString('languageCode', language);
    }
  }
}

/// Current settings, shared by the whole UI.
class SettingsController extends ChangeNotifier {
  /// Settings saved on the phone.
  SettingsController(SettingsStore store)
    : _store = store,
      _settings = store.load();

  /// In-memory settings only (tests, previews).
  SettingsController.inMemory([AppSettings initial = AppSettings.defaults])
    : _store = null,
      _settings = initial;

  final SettingsStore? _store;
  AppSettings _settings;

  AppSettings get settings => _settings;

  Future<void> update(AppSettings settings) async {
    if (settings == _settings) return;
    _settings = settings;
    notifyListeners();
    await _store?.save(settings);
  }
}

/// Gives access to the settings in the widget tree.
class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    super.key,
    required SettingsController controller,
    required super.child,
  }) : super(notifier: controller);

  static SettingsController of(BuildContext context) => maybeOf(context)!;

  static SettingsController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()?.notifier;
}
