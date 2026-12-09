import 'package:darts_points_counter/session/game_config.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_settings_store.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';

class _BrokenStore implements SettingsStore {
  @override
  Future<bool?> readBool(String key) => throw StateError('no disk');

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      throw StateError('no disk');

  @override
  Future<String?> readString(String key) => throw StateError('no disk');

  @override
  Future<void> writeString(String key, String value) =>
      throw StateError('no disk');
}

/// A store that cannot read one key.
class _FlakyStore extends InMemorySettingsStore {
  _FlakyStore(this.broken);

  final String broken;

  void seed(String key, String value) => writeString(key, value);

  @override
  Future<String?> readString(String key) =>
      key == broken ? throw StateError('bad sector') : super.readString(key);
}

void main() {
  test('the game screen follows the phone until asked otherwise', () async {
    final settings = AppSettings(InMemorySettingsStore());
    await settings.load();
    expect(settings.portraitLock, isFalse);
  });

  test('a change applies at once, tells who listens, and is kept', () async {
    final store = InMemorySettingsStore();
    final settings = AppSettings(store);
    var notified = 0;
    settings.addListener(() => notified++);

    await settings.setPortraitLock(true);
    expect(settings.portraitLock, isTrue);
    expect(notified, 1);

    final relaunched = AppSettings(store);
    await relaunched.load();
    expect(relaunched.portraitLock, isTrue);
  });

  test('a store that cannot be used leaves the app working', () async {
    final settings = AppSettings(_BrokenStore());
    await settings.load();
    expect(settings.portraitLock, isFalse);

    await settings.setPortraitLock(true);
    expect(settings.portraitLock, isTrue);
  });

  test(
    'a setting that cannot be read leaves the ones after it alone',
    () async {
      final store = _FlakyStore('locale')
        ..seed('inputSide', 'left')
        ..seed('statsHiddenPlayers', '{not a list');
      final settings = AppSettings(store);
      await settings.load();
      expect(settings.inputSide, InputSide.left);
      expect(settings.statsHiddenPlayers, isEmpty);
    },
  );

  test('the device database keeps settings across launches', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final store = DriftSettingsStore(database);

    expect(await store.readBool('portraitLock'), isNull);
    await store.writeBool('portraitLock', value: true);
    expect(await store.readBool('portraitLock'), isTrue);
    await store.writeBool('portraitLock', value: false);
    expect(await store.readBool('portraitLock'), isFalse);
  });

  group('themeMode', () {
    test('is dark until asked otherwise', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.load();
      expect(settings.themeMode, ThemeMode.dark);
    });

    test('applies at once and is kept', () async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      var notified = 0;
      settings.addListener(() => notified++);

      await settings.setThemeMode(ThemeMode.light);
      expect(settings.themeMode, ThemeMode.light);
      expect(notified, 1);
      expect(await store.readString('themeMode'), 'light');

      final relaunched = AppSettings(store);
      await relaunched.load();
      expect(relaunched.themeMode, ThemeMode.light);
      await relaunched.setThemeMode(ThemeMode.system);
      expect(await store.readString('themeMode'), 'system');
    });

    test('an unknown stored value means dark', () async {
      final store = InMemorySettingsStore();
      await store.writeString('themeMode', 'sepia');
      final settings = AppSettings(store);
      await settings.load();
      expect(settings.themeMode, ThemeMode.dark);
    });

    test('a store that cannot be written keeps the choice for now', () async {
      final settings = AppSettings(_BrokenStore());
      await settings.setThemeMode(ThemeMode.light);
      expect(settings.themeMode, ThemeMode.light);
    });
  });

  group('game settings', () {
    Future<AppSettings> relaunch(SettingsStore store) async {
      final settings = AppSettings(store);
      await settings.load();
      return settings;
    }

    test('defaults when nothing is stored', () async {
      final s = await relaunch(InMemorySettingsStore());
      expect(s.x01Entry, X01Entry.darts);
      expect(s.cricketEntry, CricketInput.board);
      expect(s.x01StartScore, 501);
      expect(s.x01OutRule, OutRule.double);
      expect(s.checkoutHints, isTrue);
      expect(s.hapticOnThrow, isTrue);
      expect(s.keepScreenOn, isTrue);
      expect(s.confirmGameEnd, isTrue);
      expect(s.inputSide, InputSide.right);
      expect(s.boardEntry, isFalse);
    });

    test('boardEntry is off by default, stored, and kept', () async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      await settings.setBoardEntry(true);
      expect(await store.readBool('boardEntry'), isTrue);
      expect((await relaunch(store)).boardEntry, isTrue);
      await store.writeString('boardEntry', 'junk');
      expect((await relaunch(store)).boardEntry, isFalse);
    });

    // One row per setting: how to change it, what the store holds, and what
    // a relaunch reads back.
    final cases =
        <
          ({
            String key,
            String stored,
            Future<void> Function(AppSettings) change,
            Object? Function(AppSettings) read,
            Object? expected,
            String bad,
          })
        >[
          (
            key: 'x01Entry',
            stored: 'darts',
            change: (s) => s.setX01Entry(X01Entry.darts),
            read: (s) => s.x01Entry,
            expected: X01Entry.darts,
            bad: 'both',
          ),
          (
            key: 'cricketEntry',
            stored: 'keypad',
            change: (s) => s.setCricketEntry(CricketInput.keypad),
            read: (s) => s.cricketEntry,
            expected: CricketInput.keypad,
            bad: 'laser',
          ),
          (
            key: 'x01StartScore',
            stored: '701',
            change: (s) => s.setX01StartScore(701),
            read: (s) => s.x01StartScore,
            expected: 701,
            bad: '1001',
          ),
          (
            key: 'x01OutRule',
            stored: 'straight',
            change: (s) => s.setX01OutRule(OutRule.straight),
            read: (s) => s.x01OutRule,
            expected: OutRule.straight,
            bad: 'master',
          ),
          (
            key: 'inputSide',
            stored: 'left',
            change: (s) => s.setInputSide(InputSide.left),
            read: (s) => s.inputSide,
            expected: InputSide.left,
            bad: 'middle',
          ),
        ];

    for (final c in cases) {
      test('${c.key} applies at once, is stored and is kept', () async {
        final store = InMemorySettingsStore();
        final settings = AppSettings(store);
        var notified = 0;
        settings.addListener(() => notified++);

        await c.change(settings);
        expect(c.read(settings), c.expected);
        expect(notified, 1);
        expect(await store.readString(c.key), c.stored);
        expect(c.read(await relaunch(store)), c.expected);
      });

      test('${c.key}: an unknown stored value means the default', () async {
        final store = InMemorySettingsStore();
        final fresh = await relaunch(InMemorySettingsStore());
        await store.writeString(c.key, c.bad);
        expect(c.read(await relaunch(store)), c.read(fresh));
      });
    }

    final switches =
        <
          ({
            String key,
            Future<void> Function(AppSettings, bool) change,
            bool Function(AppSettings) read,
          })
        >[
          (
            key: 'checkoutHints',
            change: (s, v) => s.setCheckoutHints(v),
            read: (s) => s.checkoutHints,
          ),
          (
            key: 'hapticOnThrow',
            change: (s, v) => s.setHapticOnThrow(v),
            read: (s) => s.hapticOnThrow,
          ),
          (
            key: 'keepScreenOn',
            change: (s, v) => s.setKeepScreenOn(v),
            read: (s) => s.keepScreenOn,
          ),
          (
            key: 'confirmGameEnd',
            change: (s, v) => s.setConfirmGameEnd(v),
            read: (s) => s.confirmGameEnd,
          ),
        ];

    for (final c in switches) {
      test('${c.key} applies at once, is stored and is kept', () async {
        final store = InMemorySettingsStore();
        final settings = AppSettings(store);
        var notified = 0;
        settings.addListener(() => notified++);

        await c.change(settings, false);
        expect(c.read(settings), isFalse);
        expect(notified, 1);
        expect(await store.readBool(c.key), isFalse);
        expect(c.read(await relaunch(store)), isFalse);
      });
    }

    test('a store that cannot be written keeps the choices for now', () async {
      final settings = AppSettings(_BrokenStore());
      await settings.setX01StartScore(301);
      await settings.setKeepScreenOn(false);
      expect(settings.x01StartScore, 301);
      expect(settings.keepScreenOn, isFalse);
    });
  });
}
