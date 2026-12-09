import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../session/game_config.dart' show CricketInput, GameKind, OutRule;

/// The language the person chose: the phone's, or one of the two. The names
/// are stored: never rename one.
enum LocaleChoice { system, fr, en }

/// How an X01 visit is entered when a game opens: as its total, or dart by
/// dart. The names are stored: never rename one.
enum X01Entry { total, darts }

/// The side of the screen the buttons are on, where the screen is split in
/// two. The names are stored: never rename one.
enum InputSide { right, left }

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
  static const _x01EntryKey = 'x01Entry';
  static const _cricketEntryKey = 'cricketEntry';
  static const _x01StartScoreKey = 'x01StartScore';
  static const _x01OutRuleKey = 'x01OutRule';
  static const _checkoutHintsKey = 'checkoutHints';
  static const _hapticOnThrowKey = 'hapticOnThrow';
  static const _keepScreenOnKey = 'keepScreenOn';
  static const _confirmGameEndKey = 'confirmGameEnd';
  static const _inputSideKey = 'inputSide';
  static const _boardEntryKey = 'boardEntry';
  static const _hiddenGamesKey = 'hiddenGames';

  /// Start scores the setting offers.
  static const x01StartScores = [301, 501, 701];

  /// Out rules the setting offers.
  static const x01OutRules = [OutRule.straight, OutRule.double];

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

  X01Entry _x01Entry = X01Entry.darts;

  /// How an X01 visit opens: dart by dart by default. The switch in the game
  /// changes the visit, not this.
  X01Entry get x01Entry => _x01Entry;

  CricketInput _cricketEntry = CricketInput.board;

  /// Where a new cricket game is entered: on the board by default.
  CricketInput get cricketEntry => _cricketEntry;

  int _x01StartScore = 501;

  /// The start score a new X01 setup opens on.
  int get x01StartScore => _x01StartScore;

  OutRule _x01OutRule = OutRule.double;

  /// The out rule a new X01 setup opens on.
  OutRule get x01OutRule => _x01OutRule;

  bool _checkoutHints = true;

  /// Whether the scoreboard suggests how to check out.
  bool get checkoutHints => _checkoutHints;

  bool _hapticOnThrow = true;

  /// Whether each dart or visit entered makes the phone vibrate.
  bool get hapticOnThrow => _hapticOnThrow;

  bool _keepScreenOn = true;

  /// Whether the screen stays on during a game.
  bool get keepScreenOn => _keepScreenOn;

  bool _confirmGameEnd = true;

  /// Whether ending a game asks first.
  bool get confirmGameEnd => _confirmGameEnd;

  bool _boardEntry = false;

  /// Whether the in-game entry switch offers the Cible entry (touching a
  /// drawn board). Off by default.
  bool get boardEntry => _boardEntry;

  InputSide _inputSide = InputSide.right;

  /// The side of the screen the buttons are on, where it is split in two.
  InputSide get inputSide => _inputSide;

  Set<GameKind> _hiddenGames = const {};

  /// The games left out of the setup. Kept as what is hidden rather than
  /// what is shown, so that a game added later shows up. Never all of them.
  Set<GameKind> get hiddenGames => _hiddenGames;

  /// Whether the setup offers [kind].
  bool isGameVisible(GameKind kind) => !_hiddenGames.contains(kind);

  /// The games the setup offers, in their usual order; never none.
  List<GameKind> get visibleGames => [
    for (final kind in GameKind.values)
      if (isGameVisible(kind)) kind,
  ];

  Set<String> _statsHiddenPlayers = const {};

  /// Ids of the players left out of the stats screen. Kept as who is
  /// hidden rather than who is shown, so that a new player shows up.
  Set<String> get statsHiddenPlayers => _statsHiddenPlayers;

  /// Reads the stored settings; until it completes, defaults apply. A
  /// store that cannot be read leaves the defaults in place.
  Future<void> load() async {
    // One key at a time: a value that cannot be read leaves its default and
    // none of the others.
    Future<void> each(String key, Future<void> Function() read) async {
      try {
        await read();
      } catch (error) {
        debugPrint('Setting $key not read: $error');
      }
    }

    await each(_portraitLockKey, () async {
      _portraitLock = await _store.readBool(_portraitLockKey) ?? false;
    });
    await each(_playsOfflineKey, () async {
      _playsOffline = await _store.readBool(_playsOfflineKey) ?? false;
    });
    await each(_localeKey, () async {
      final stored = await _store.readString(_localeKey);
      _locale = LocaleChoice.values.firstWhere(
        (choice) => choice.name == stored,
        orElse: () => LocaleChoice.system,
      );
    });
    await each(_themeModeKey, () async {
      final storedTheme = await _store.readString(_themeModeKey);
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == storedTheme,
        orElse: () => ThemeMode.dark,
      );
    });
    await each(_x01EntryKey, () async {
      _x01Entry = _named(
        X01Entry.values,
        await _store.readString(_x01EntryKey),
        X01Entry.darts,
      );
    });
    await each(_cricketEntryKey, () async {
      _cricketEntry = _named(
        CricketInput.values,
        await _store.readString(_cricketEntryKey),
        CricketInput.board,
      );
    });
    await each(_x01StartScoreKey, () async {
      final storedStart = await _store.readString(_x01StartScoreKey);
      _x01StartScore = x01StartScores.firstWhere(
        (score) => '$score' == storedStart,
        orElse: () => 501,
      );
    });
    await each(_x01OutRuleKey, () async {
      _x01OutRule = _named(
        x01OutRules,
        await _store.readString(_x01OutRuleKey),
        OutRule.double,
      );
    });
    await each(_checkoutHintsKey, () async {
      _checkoutHints = await _store.readBool(_checkoutHintsKey) ?? true;
    });
    await each(_hapticOnThrowKey, () async {
      _hapticOnThrow = await _store.readBool(_hapticOnThrowKey) ?? true;
    });
    await each(_keepScreenOnKey, () async {
      _keepScreenOn = await _store.readBool(_keepScreenOnKey) ?? true;
    });
    await each(_confirmGameEndKey, () async {
      _confirmGameEnd = await _store.readBool(_confirmGameEndKey) ?? true;
    });
    await each(_boardEntryKey, () async {
      _boardEntry = await _store.readBool(_boardEntryKey) ?? false;
    });
    await each(_inputSideKey, () async {
      _inputSide = _named(
        InputSide.values,
        await _store.readString(_inputSideKey),
        InputSide.right,
      );
    });
    await each(_hiddenGamesKey, () async {
      final hiddenGames = await _store.readString(_hiddenGamesKey);
      if (hiddenGames == null) return;
      final hiddenKinds = {
        for (final kind in GameKind.values)
          if ((jsonDecode(hiddenGames) as List).contains(kind.name)) kind,
      };
      // Hiding every game would leave nothing to play.
      if (hiddenKinds.length < GameKind.values.length) {
        _hiddenGames = hiddenKinds;
      }
    });
    await each(_statsHiddenPlayersKey, () async {
      final hidden = await _store.readString(_statsHiddenPlayersKey);
      if (hidden != null) {
        _statsHiddenPlayers = {...(jsonDecode(hidden) as List).cast<String>()};
      }
    });
    _loaded = true;
    notifyListeners();
  }

  /// Changes the choice at once, then stores it.
  Future<void> setPlaysOffline(bool value) async {
    _playsOffline = value;
    notifyListeners();
    try {
      await _store.writeBool(_playsOfflineKey, value: value);
    } catch (error) {
      debugPrint('Setting not stored: $error');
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
    } catch (error) {
      debugPrint('Setting not stored: $error');
      // Nothing to undo: the setting still applies until the app closes.
    }
  }

  /// Changes the language at once, then stores it.
  Future<void> setLocale(LocaleChoice value) async {
    _locale = value;
    notifyListeners();
    try {
      await _store.writeString(_localeKey, value.name);
    } catch (error) {
      debugPrint('Setting not stored: $error');
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  /// Changes the look at once, then stores it.
  Future<void> setThemeMode(ThemeMode value) async {
    _themeMode = value;
    notifyListeners();
    try {
      await _store.writeString(_themeModeKey, value.name);
    } catch (error) {
      debugPrint('Setting not stored: $error');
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
    } catch (error) {
      debugPrint('Setting not stored: $error');
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  /// The value of [values] named [stored]; [fallback] for any other text.
  static T _named<T extends Enum>(List<T> values, String? stored, T fallback) =>
      values.firstWhere((v) => v.name == stored, orElse: () => fallback);

  Future<void> _storeBool(String key, bool value) async {
    try {
      await _store.writeBool(key, value: value);
    } catch (error) {
      debugPrint('Setting not stored: $error');
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  Future<void> _storeString(String key, String value) async {
    try {
      await _store.writeString(key, value);
    } catch (error) {
      debugPrint('Setting not stored: $error');
      // Nothing to undo: the choice still applies until the app closes.
    }
  }

  /// The setters below change the choice at once, then store it.
  Future<void> setX01Entry(X01Entry value) {
    _x01Entry = value;
    notifyListeners();
    return _storeString(_x01EntryKey, value.name);
  }

  Future<void> setCricketEntry(CricketInput value) {
    _cricketEntry = value;
    notifyListeners();
    return _storeString(_cricketEntryKey, value.name);
  }

  Future<void> setX01StartScore(int value) {
    _x01StartScore = value;
    notifyListeners();
    return _storeString(_x01StartScoreKey, '$value');
  }

  Future<void> setX01OutRule(OutRule value) {
    _x01OutRule = value;
    notifyListeners();
    return _storeString(_x01OutRuleKey, value.name);
  }

  Future<void> setCheckoutHints(bool value) {
    _checkoutHints = value;
    notifyListeners();
    return _storeBool(_checkoutHintsKey, value);
  }

  Future<void> setHapticOnThrow(bool value) {
    _hapticOnThrow = value;
    notifyListeners();
    return _storeBool(_hapticOnThrowKey, value);
  }

  Future<void> setKeepScreenOn(bool value) {
    _keepScreenOn = value;
    notifyListeners();
    return _storeBool(_keepScreenOnKey, value);
  }

  Future<void> setConfirmGameEnd(bool value) {
    _confirmGameEnd = value;
    notifyListeners();
    return _storeBool(_confirmGameEndKey, value);
  }

  Future<void> setBoardEntry(bool value) {
    _boardEntry = value;
    notifyListeners();
    return _storeBool(_boardEntryKey, value);
  }

  /// Shows or hides [kind]. Hiding the last game shown does nothing.
  Future<void> setGameVisible(GameKind kind, {required bool visible}) async {
    final hidden = {..._hiddenGames};
    if (visible ? !hidden.remove(kind) : !hidden.add(kind)) return;
    if (hidden.length == GameKind.values.length) return;
    _hiddenGames = Set.unmodifiable(hidden);
    notifyListeners();
    await _storeString(
      _hiddenGamesKey,
      jsonEncode([for (final k in hidden) k.name]..sort()),
    );
  }

  Future<void> setInputSide(InputSide value) {
    _inputSide = value;
    notifyListeners();
    return _storeString(_inputSideKey, value.name);
  }
}
