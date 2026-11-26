import 'package:flutter/widgets.dart';
import 'package:giretra_engine/giretra_engine.dart' show BotLevel;
import 'package:shared_preferences/shared_preferences.dart';

/// Couleur du tapis de jeu.
enum TableColor {
  green(Color(0xFF1B5E20)),
  blue(Color(0xFF0D47A1)),
  red(Color(0xFF7F1D1D)),
  purple(Color(0xFF4A148C)),
  brown(Color(0xFF4E342E));

  const TableColor(this.color);

  final Color color;
}

/// Couleur du dos des cartes.
enum CardBackColor {
  blue(Color(0xFF1A237E)),
  red(Color(0xFFB71C1C)),
  green(Color(0xFF1B5E20)),
  black(Color(0xFF212121));

  const CardBackColor(this.color);

  final Color color;
}

/// Apparence des faces : classique (figures dessinées) ou simple.
enum CardStyle { classic, simple }

/// Niveau des robots.
enum Difficulty {
  easy(BotLevel.easy),
  medium(BotLevel.medium),
  hard(BotLevel.hard);

  const Difficulty(this.botLevel);

  final BotLevel botLevel;
}

/// Rythme des robots.
enum GameSpeed {
  slow(Duration(milliseconds: 1200), Duration(milliseconds: 1800)),
  normal(Duration(milliseconds: 700), Duration(milliseconds: 1200)),
  fast(Duration(milliseconds: 300), Duration(milliseconds: 600));

  const GameSpeed(this.botDelay, this.trickPause);

  /// Délai avant chaque coup d'un robot.
  final Duration botDelay;

  /// Temps pendant lequel un pli terminé reste visible.
  final Duration trickPause;
}

/// Réglages de l'application, enregistrés sur le téléphone.
@immutable
class AppSettings {
  const AppSettings({
    this.tableColor = TableColor.green,
    this.cardBack = CardBackColor.blue,
    this.cardStyle = CardStyle.classic,
    this.difficulty = Difficulty.medium,
    this.speed = GameSpeed.normal,
    this.languageCode,
    this.sortHand = true,
  });

  static const defaults = AppSettings();

  final TableColor tableColor;
  final CardBackColor cardBack;
  final CardStyle cardStyle;
  final Difficulty difficulty;
  final GameSpeed speed;

  /// `fr`, `mg`, ou `null` pour suivre la langue du téléphone.
  final String? languageCode;

  /// Trier les cartes de la main par couleur et par force.
  final bool sortHand;

  AppSettings copyWith({
    TableColor? tableColor,
    CardBackColor? cardBack,
    CardStyle? cardStyle,
    Difficulty? difficulty,
    GameSpeed? speed,
    String? languageCode,
    bool? sortHand,
  }) =>
      AppSettings(
        tableColor: tableColor ?? this.tableColor,
        cardBack: cardBack ?? this.cardBack,
        cardStyle: cardStyle ?? this.cardStyle,
        difficulty: difficulty ?? this.difficulty,
        speed: speed ?? this.speed,
        languageCode: languageCode ?? this.languageCode,
        sortHand: sortHand ?? this.sortHand,
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.tableColor == tableColor &&
      other.cardBack == cardBack &&
      other.cardStyle == cardStyle &&
      other.difficulty == difficulty &&
      other.speed == speed &&
      other.languageCode == languageCode &&
      other.sortHand == sortHand;

  @override
  int get hashCode => Object.hash(tableColor, cardBack, cardStyle, difficulty,
      speed, languageCode, sortHand);
}

/// Lecture et écriture des réglages dans les préférences du téléphone.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static T _read<T extends Enum>(
      SharedPreferences prefs, String key, List<T> values, T fallback) {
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
      difficulty: _read(_prefs, 'difficulty', Difficulty.values, d.difficulty),
      speed: _read(_prefs, 'speed', GameSpeed.values, d.speed),
      languageCode: language == 'fr' || language == 'mg' ? language : null,
      sortHand: _prefs.getBool('sortHand') ?? d.sortHand,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString('tableColor', s.tableColor.name);
    await _prefs.setString('cardBack', s.cardBack.name);
    await _prefs.setString('cardStyle', s.cardStyle.name);
    await _prefs.setString('difficulty', s.difficulty.name);
    await _prefs.setString('speed', s.speed.name);
    await _prefs.setBool('sortHand', s.sortHand);
    final language = s.languageCode;
    if (language == null) {
      await _prefs.remove('languageCode');
    } else {
      await _prefs.setString('languageCode', language);
    }
  }
}

/// Réglages courants, partagés par toute l'interface.
class SettingsController extends ChangeNotifier {
  /// Réglages enregistrés sur le téléphone.
  SettingsController(SettingsStore store)
      : _store = store,
        _settings = store.load();

  /// Réglages en mémoire seulement (tests, aperçus).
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

/// Donne accès aux réglages dans l'arbre de widgets.
class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope(
      {super.key, required SettingsController controller, required super.child})
      : super(notifier: controller);

  static SettingsController of(BuildContext context) => maybeOf(context)!;

  static SettingsController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()?.notifier;
}
