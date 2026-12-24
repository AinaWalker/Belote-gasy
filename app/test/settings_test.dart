import 'package:belote_gasy/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('default values', () {
    const s = AppSettings.defaults;
    expect(s.tableColor, TableColor.green);
    expect(s.cardBack, CardBackColor.blue);
    expect(s.cardStyle, CardStyle.classic);
    expect(s.difficulty, Difficulty.medium);
    expect(s.speed, GameSpeed.normal);
    expect(s.cardNotation, CardNotation.french, reason: 'R D V by default');
    expect(s.languageCode, isNull, reason: 'phone language by default');
  });

  test('settings are saved then read back unchanged', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());
    const changed = AppSettings(
      tableColor: TableColor.blue,
      cardBack: CardBackColor.red,
      cardStyle: CardStyle.simple,
      difficulty: Difficulty.hard,
      speed: GameSpeed.fast,
      languageCode: 'mg',
      sortHand: false,
      cardNotation: CardNotation.english,
    );
    await store.save(changed);

    final reloaded = SettingsStore(await SharedPreferences.getInstance());
    expect(reloaded.load(), changed);
  });

  test('an unknown saved value falls back to the default', () async {
    SharedPreferences.setMockInitialValues({
      'tableColor': 'arc-en-ciel',
      'speed': 'turbo',
    });
    final store = SettingsStore(await SharedPreferences.getInstance());
    expect(store.load(), AppSettings.defaults);
  });

  test('the speed sets the bot delay and the end-of-trick pause', () {
    expect(GameSpeed.slow.botDelay > GameSpeed.normal.botDelay, isTrue);
    expect(GameSpeed.normal.botDelay > GameSpeed.fast.botDelay, isTrue);
    expect(GameSpeed.slow.trickPause > GameSpeed.fast.trickPause, isTrue);
  });

  test('the controller saves every change', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = SettingsController(SettingsStore(prefs));
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.update(
      controller.settings.copyWith(tableColor: TableColor.red),
    );

    expect(controller.settings.tableColor, TableColor.red);
    expect(notified, 1);
    expect(SettingsStore(prefs).load().tableColor, TableColor.red);
  });
}
