import 'package:darts_points_counter/account/account_screen.dart';
import 'package:darts_points_counter/account/welcome_screen.dart';
import 'package:darts_points_counter/friends/friends_screen.dart';
import 'package:darts_points_counter/friends/in_memory_friends_gateway.dart';
import 'package:darts_points_counter/game/game_screen.dart';
import 'package:darts_points_counter/game/screen_awake.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_controller.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/settings/players_screen.dart';
import 'package:darts_points_counter/settings/settings_screen.dart';
import 'package:darts_points_counter/settings/visible_games_screen.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/setup/setup_screen.dart';
import 'package:darts_points_counter/theme/app_themes.dart';
import 'package:darts_points_counter/ui/avatar_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../app_test_harness.dart';
import '../friends/friends_screen_test.dart' show accounts;

/// Where a screen is drawn: a window, a text size, a language, a theme.
class Env {
  const Env(this.size, this.scale, this.locale, {this.light = false});

  final Size size;
  final double scale;
  final String locale;
  final bool light;

  @override
  String toString() =>
      '${size.width.toInt()}x${size.height.toInt()} '
      'text x$scale $locale${light ? ' clair' : ''}';
}

const _small = Size(320, 568);
const _phone = Size(360, 640);
const _tall = Size(412, 915);
const _wide = Size(1280, 800);

/// The combinations every screen is drawn in (the ticket's full product is
/// too slow for a widget test): the smallest phone at the largest text in
/// French (the longest labels), the same in English at the normal size, a
/// big phone, a wide window, and the light theme on the smallest phone.
const envs = [
  Env(_small, 2, 'fr'),
  Env(_phone, 2, 'fr'),
  Env(_phone, 1, 'en'),
  Env(_tall, 1, 'fr'),
  Env(_wide, 1, 'en'),
  Env(_wide, 2, 'fr'),
  Env(_phone, 2, 'en', light: true),
];

const _names = ['Alexandre', 'Charlotte', 'Maximilien', 'Joueur 4'];

List<Player> _playersFor(GameConfig config) {
  final count = config.minPlayers > 2 ? config.minPlayers : 2;
  return [
    for (var i = 0; i < count && i < _names.length; i++)
      Player(id: 'p$i', name: _names[i]),
  ];
}

class _Awake implements ScreenAwake {
  @override
  Future<void> keepOn() async {}

  @override
  Future<void> release() async {}
}

void _fit(WidgetTester tester, Env env) {
  tester.view.physicalSize = env.size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = env.scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// [home] alone, drawn in [env].
Future<void> pumpScreen(WidgetTester tester, Env env, Widget home) async {
  _fit(tester, env);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(env.locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: env.light ? lightAppTheme : themeById(defaultThemeId),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// The whole app on [storage], drawn in [env].
Future<void> pumpAppIn(
  WidgetTester tester,
  Env env,
  AppStorage storage, {
  InMemorySettingsStore? store,
}) async {
  store ??= InMemorySettingsStore();
  if (env.light) await store.writeString('themeMode', 'light');
  await pumpApp(tester, storage, settingsStore: store, locale: env.locale);
  _fit(tester, env);
  await tester.pumpAndSettle();
}

/// Scrolls to [finder] (a lazy list may not have built it yet) and taps it.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fails when anything overflowed or threw since the last check.
void expectFits(WidgetTester tester, String where) =>
    expect(tester.takeException(), isNull, reason: where);

Future<void> _playedSession(
  AppStorage storage,
  GameKind kind, {
  bool end = true,
}) async {
  final config = defaultConfigOf(kind);
  final session = await InMemorySessionRepository(storage.sessions).create();
  session.startGame(_playersFor(config), config: config);
  if (end) session.endSession();
}

Future<AppStorage> _storageWith(
  Iterable<GameKind> kinds, {
  bool open = false,
}) async {
  final storage = await AppStorage.withPlayers(_names);
  final list = kinds.toList();
  for (var i = 0; i < list.length; i++) {
    await _playedSession(
      storage,
      list[i],
      end: !(open && i == list.length - 1),
    );
  }
  return storage;
}

SessionController _controllerFor(GameConfig config) =>
    SessionController(Session(InMemoryJournal()))
      ..startGame(_playersFor(config), config: config);

Widget _gameScreen(SessionController controller) =>
    GameScreen(controller: controller, screenAwake: _Awake());

void main() {
  for (final env in envs) {
    group('$env', () {
      testWidgets('Jouer, nothing played', (tester) async {
        await pumpAppIn(tester, env, await AppStorage.withPlayers(_names));
        expectFits(tester, 'home');
      });

      testWidgets('Jouer, with sessions and one to resume', (tester) async {
        final storage = await _storageWith([
          GameKind.x01,
          GameKind.cricket,
          GameKind.golf,
          GameKind.killer,
        ], open: true);
        await pumpAppIn(tester, env, storage);
        expectFits(tester, 'home');
      });

      testWidgets('new session, three steps', (tester) async {
        await pumpAppIn(tester, env, await AppStorage.withPlayers(_names));
        await tester.tap(find.byKey(const Key('home-new-session')));
        await tester.pumpAndSettle();
        expectFits(tester, 'step 1');
        for (final name in _names.take(2)) {
          await reveal(tester, find.widgetWithText(CheckboxListTile, name));
        }
        expectFits(tester, 'step 1, players picked');
        await tester.tap(find.byKey(const Key('setup-next')));
        await tester.pumpAndSettle();
        expectFits(tester, 'step 2');
      });

      for (final kind in GameKind.values) {
        testWidgets('setup rules of ${kind.name}', (tester) async {
          final config = defaultConfigOf(kind);
          final catalog = InMemoryPlayerCatalog();
          final setup = SetupController(
            catalog,
            from: (players: _playersFor(config), config: config),
          );
          addTearDown(setup.dispose);
          await pumpScreen(
            tester,
            env,
            SetupScreen(controller: setup, initialStep: SetupStep.rules),
          );
          expectFits(tester, 'rules');
        });

        testWidgets('game screen of ${kind.name}', (tester) async {
          await pumpScreen(
            tester,
            env,
            _gameScreen(_controllerFor(defaultConfigOf(kind))),
          );
          expectFits(tester, 'game');
        });

        testWidgets('stats of ${kind.name}', (tester) async {
          await pumpAppIn(tester, env, await _storageWith([kind]));
          await tester.tap(find.byType(NavigationDestination).at(2));
          await tester.pumpAndSettle();
          expectFits(tester, 'stats');
        });
      }

      testWidgets('end of a game, a winner', (tester) async {
        final controller = SessionController(Session(InMemoryJournal()))
          ..startGame(
            _playersFor(const X01Config()),
            config: const X01Config(startScore: 40),
          )
          ..submitVisitTotal(40, dartsAtCheckout: 1);
        await pumpScreen(tester, env, _gameScreen(controller));
        expectFits(tester, 'winner');
      });

      testWidgets('end of a game, Égalité', (tester) async {
        final controller = _controllerFor(defaultConfigOf(GameKind.golf));
        for (var i = 0; i < 18; i++) {
          controller.endVisit();
        }
        await pumpScreen(tester, env, _gameScreen(controller));
        expectFits(tester, 'tie');
      });

      testWidgets('history, list and detail', (tester) async {
        final storage = await _storageWith([
          GameKind.x01,
          GameKind.cricket,
          GameKind.killer,
        ]);
        await pumpAppIn(tester, env, storage);
        await tester.tap(find.byType(NavigationDestination).at(1));
        await tester.pumpAndSettle();
        expectFits(tester, 'history');
        await tester.tap(find.textContaining('Alexandre').first);
        await tester.pumpAndSettle();
        expectFits(tester, 'detail');
      });

      testWidgets('history, empty', (tester) async {
        await pumpAppIn(tester, env, await AppStorage.withPlayers(_names));
        await tester.tap(find.byType(NavigationDestination).at(1));
        await tester.pumpAndSettle();
        expectFits(tester, 'history');
      });

      testWidgets('stats, empty', (tester) async {
        await pumpAppIn(tester, env, await AppStorage.withPlayers(_names));
        await tester.tap(find.byType(NavigationDestination).at(2));
        await tester.pumpAndSettle();
        expectFits(tester, 'stats');
      });

      testWidgets('Réglages, Jeux affichés, Joueurs', (tester) async {
        final storage = await AppStorage.withPlayers(_names);
        final settings = AppSettings(InMemorySettingsStore());
        await pumpScreen(
          tester,
          env,
          SettingsScreen(
            settings: settings,
            catalog: InMemoryPlayerCatalog(storage.players),
          ),
        );
        expectFits(tester, 'settings');
        await pumpScreen(tester, env, VisibleGamesScreen(settings: settings));
        expectFits(tester, 'visible games');
        await pumpScreen(
          tester,
          env,
          PlayersScreen(catalog: InMemoryPlayerCatalog(storage.players)),
        );
        expectFits(tester, 'players');
      });

      testWidgets('Mon compte, signed out', (tester) async {
        final rig = AccountRig();
        await pumpScreen(tester, env, AccountScreen(account: rig.controller));
        expectFits(tester, 'signed out');
        await reveal(
          tester,
          find.text(
            env.locale == 'fr' ? 'Créer un compte' : 'Create an account',
          ),
        );
        expectFits(tester, 'sign up');
      });

      testWidgets('Mon compte, signed in', (tester) async {
        final rig = AccountRig();
        rig.gateway.register('alexandre.longnom@example.com', 'secret-123');
        await rig.controller.signIn(
          'alexandre.longnom@example.com',
          'secret-123',
        );
        await pumpScreen(tester, env, AccountScreen(account: rig.controller));
        expectFits(tester, 'signed in');
      });

      testWidgets('welcome', (tester) async {
        final rig = AccountRig();
        await pumpScreen(
          tester,
          env,
          WelcomeScreen(account: rig.controller, onPlayOffline: () {}),
        );
        expectFits(tester, 'welcome');
      });

      testWidgets('Amis', (tester) async {
        final (ana, bob) = await accounts();
        await bob.requestFriend(await ana.myFriendCode());
        await pumpScreen(
          tester,
          env,
          FriendsScreen(
            friends: InMemoryFriendsGateway(ana),
            onFriendsChanged: () async {},
          ),
        );
        expectFits(tester, 'friends, a request');
        await reveal(tester, find.byKey(const Key('friend-accept-bob')));
        expectFits(tester, 'friends, a friend');
        await tester.tap(find.byKey(const Key('friends-add')));
        await tester.pumpAndSettle();
        expectFits(tester, 'friends, add dialog');
      });

      testWidgets('avatar picker', (tester) async {
        await pumpScreen(tester, env, const Scaffold());
        showAvatarPicker(
          tester.element(find.byType(Scaffold)),
          const Player(id: 'p0', name: 'Alexandre'),
        );
        await tester.pumpAndSettle();
        expectFits(tester, 'avatar picker');
      });
    });
  }
}
