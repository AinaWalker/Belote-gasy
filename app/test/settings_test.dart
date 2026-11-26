import 'package:belote_gasy/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('valeurs par défaut', () {
    const s = AppSettings.defaults;
    expect(s.tableColor, TableColor.green);
    expect(s.cardBack, CardBackColor.blue);
    expect(s.cardStyle, CardStyle.classic);
    expect(s.difficulty, Difficulty.medium);
    expect(s.speed, GameSpeed.normal);
    expect(s.languageCode, isNull, reason: 'langue du téléphone par défaut');
  });

  test('les réglages sont enregistrés puis relus à l\'identique', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());
    const changed = AppSettings(
      tableColor: TableColor.blue,
      cardBack: CardBackColor.red,
      cardStyle: CardStyle.simple,
      difficulty: Difficulty.hard,
      speed: GameSpeed.fast,
      languageCode: 'mg',
      sortHand: false,
    );
    await store.save(changed);

    final reloaded = SettingsStore(await SharedPreferences.getInstance());
    expect(reloaded.load(), changed);
  });

  test('une valeur enregistrée inconnue revient à la valeur par défaut',
      () async {
    SharedPreferences.setMockInitialValues(
        {'tableColor': 'arc-en-ciel', 'speed': 'turbo'});
    final store = SettingsStore(await SharedPreferences.getInstance());
    expect(store.load(), AppSettings.defaults);
  });

  test('la vitesse règle le délai des robots et la pause en fin de pli', () {
    expect(GameSpeed.slow.botDelay > GameSpeed.normal.botDelay, isTrue);
    expect(GameSpeed.normal.botDelay > GameSpeed.fast.botDelay, isTrue);
    expect(GameSpeed.slow.trickPause > GameSpeed.fast.trickPause, isTrue);
  });

  test('le contrôleur enregistre chaque changement', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = SettingsController(SettingsStore(prefs));
    var notified = 0;
    controller.addListener(() => notified++);

    await controller
        .update(controller.settings.copyWith(tableColor: TableColor.red));

    expect(controller.settings.tableColor, TableColor.red);
    expect(notified, 1);
    expect(SettingsStore(prefs).load().tableColor, TableColor.red);
  });
}
