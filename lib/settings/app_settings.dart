import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

/// The language the person chose: the phone's, or one of the two. The names
/// are stored: never rename one.
enum LocaleChoice { system, fr, en }

/// Where the app's settings are kept between launches.
abstract interface class SettingsStore {
  /// The value stored under [key]; null when it was never set.
  Future<bool?> readBool(String key);

  Future<void> writeBool(String key, {required bool value});

  /// The text stored under [key]; null when it was never set.
  Future<String?> readString(String key);

  Future<void> writeString(String key, String value);
}

/// Settings kept in memory: for tests, and for running without storage.
class InMemorySettingsStore implements SettingsStore {
  final Map<String, Object> _values = {};

  @override
  Future<bool?> readBool(String key) async => _values[key] as bool?;

  @override
  Future<void> writeBool(String key, {required bool value}) async =>
      _values[key] = value;

  @override
  Future<String?> readString(String key) async => _values[key] as String?;

  @override
  Future<void> writeString(String key, String value) async =>
      _values[key] = value;
}

/// The app's settings, as the screens read and change them.
class AppSettings extends ChangeNotifier {
  AppSettings(this._store);

  /// Keys are stored: never rename one.
  static const _portraitLockKey = 'portraitLock';
  static const _statsHiddenPlayersKey = 'statsHiddenPlayers';
  static const _playsOfflineKey = 'playsOffline';
  static const _localeKey = 'locale';
  static const _themeModeKey = 'themeMode';

  final SettingsStore _store;
  bool _portraitLock = false;

  /// Whether the game screen stays in portrait when the phone is turned.
  /// Off by default: the game screen follows the phone.
  bool get portraitLock => _portraitLock;

  bool _loaded = false;

  /// Whether the stored settings were read: until then, defaults apply.
  bool get loaded => _loaded;

  bool _playsOffline = false;

  /// Whether the person chose to play without an account, rather than
  /// sign in from the welcome screen. Signing out asks again.
  bool get playsOffline => _playsOffline;

  LocaleChoice _locale = LocaleChoice.system;

  /// The language of the UI; the phone's by default.
  LocaleChoice get locale => _locale;

  ThemeMode _themeMode = ThemeMode.dark;

  /// The look of the UI: dark by default, light, or the phone's.
  ThemeMode get themeMode => _themeMode;

  Set<String> _statsHiddenPlayers = const {};

  /// Ids of the players left out of the stats screen. Kept as who is
  /// hidden rather than who is shown, so that a new player shows up.
  Set<String> get statsHiddenPlayers => _statsHiddenPlayers;

  /// Reads the stored settings; until it completes, defaults apply. A
  /// store that cannot be read leaves the defaults in place.
  Future<void> load() async {
    try {
      _portraitLock = await _store.readBool(_portraitLockKey) ?? false;
      _playsOffline = await _store.readBool(_playsOfflineKey) ?? false;
      final stored = await _store.readString(_localeKey);
      _locale = LocaleChoice.values.firstWhere(
        (choice) => choice.name == stored,
        orElse: () => LocaleChoice.system,
      );
      final storedTheme = await _store.readString(_themeModeKey);
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == storedTheme,
        orElse: () => ThemeMode.dark,
      );
      final hidden = await _store.readString(_statsHiddenPlayersKey);
      if (hidden != null) {
        _statsHiddenPlayers = {...(jsonDecode(hidden) as List).cast<String>()};
      }
    } catch (_) {
      // The defaults stay.
    }
    _loaded = true;
    notifyListeners();
  }

  /// Changes the choice at once, then stores it.
  Future<void> setPlaysOffline(bool value) async {
    _playsOffline = value;
    notifyListeners();
    try {
      await _store.writeBool(_playsOfflineKey, value: value);
    } catch (_) {
      // The choice still applies until the app closes.
    }
  }

  /// Changes the setting at once, then stores it. A store that cannot be
  /// written keeps the choice for this launch only.
  Future<void> setPortraitLock(bool value) async {
    _portraitLock = value;
    notifyListeners();
    try {
      await _store.writeBool(_portraitLockKey, value: value);
    } catch (_) {
      // Nothing to undo: the setting still applies until the app closes.
    }
  }

  /// Changes the language at once, then stores it.
  Future<void> setLocale(LocaleChoice value) async {
    _locale = value;
    notifyListeners();
    try {
      await _store.writeString(_localeKey, value.name);
    } catch (_) {
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  /// Changes the look at once, then stores it.
  Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    notifyListeners();
    try {
      await _store.writeString(_themeModeKey, value.name);
    } catch (_) {
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  /// Changes who the stats leave out at once, then stores it.
  Future<void> setStatsHiddenPlayers(Set<String> ids) async {
    _statsHiddenPlayers = Set.unmodifiable(ids);
    notifyListeners();
    try {
      await _store.writeString(
        _statsHiddenPlayersKey,
        jsonEncode(ids.toList()..sort()),
      );
    } catch (_) {
      // Nothing to undo: the choice still applies until the app closes.
    }
  }
}
