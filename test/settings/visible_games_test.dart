import 'dart:math';

import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/settings/visible_games_screen.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/setup/setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

Future<AppSettings> relaunch(SettingsStore store) async {
  final settings = AppSettings(store);
  await settings.load();
  return settings;
}

Future<SetupController> setupWith(
  AppSettings settings, {
  GameSetup? from,
  List<String> names = const ['Ana', 'Bob'],
}) async {
  final catalog = InMemoryPlayerCatalog();
  for (final name in names) {
    await catalog.add(name);
  }
  final setup = SetupController(catalog, from: from, settings: settings);
  await setup.load();
  for (final player in setup.players) {
    setup.toggle(player);
  }
  return setup;
}

void main() {
  group('hiddenGames setting', () {
    test('every game is shown by default', () async {
      final s = await relaunch(InMemorySettingsStore());
      expect(s.hiddenGames, isEmpty);
      expect(s.visibleGames, GameKind.values);
    });

    test('hiding applies at once, is stored sorted and is kept', () async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      var notified = 0;
      settings.addListener(() => notified++);

      await settings.setGameVisible(GameKind.golf, visible: false);
      await settings.setGameVisible(GameKind.cricket, visible: false);
      expect(notified, 2);
      expect(settings.isGameVisible(GameKind.golf), isFalse);
      expect(settings.visibleGames, isNot(contains(GameKind.cricket)));
      expect(await store.readString('hiddenGames'), '["cricket","golf"]');

      final again = await relaunch(store);
      expect(again.hiddenGames, {GameKind.cricket, GameKind.golf});

      await again.setGameVisible(GameKind.golf, visible: true);
      expect(await store.readString('hiddenGames'), '["cricket"]');
    });

    test('the last shown game cannot be hidden', () async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      for (final kind in GameKind.values.skip(1)) {
        await settings.setGameVisible(kind, visible: false);
      }
      expect(settings.visibleGames, [GameKind.values.first]);

      await settings.setGameVisible(GameKind.values.first, visible: false);
      expect(settings.visibleGames, [GameKind.values.first]);
      expect(settings.hiddenGames.length, GameKind.values.length - 1);
    });

    test(
      'stored names that mean nothing are ignored, never all hidden',
      () async {
        final store = InMemorySettingsStore();
        await store.writeString('hiddenGames', '["golf","chess"]');
        expect((await relaunch(store)).hiddenGames, {GameKind.golf});

        await store.writeString(
          'hiddenGames',
          '[${GameKind.values.map((k) => '"${k.name}"').join(',')}]',
        );
        expect((await relaunch(store)).hiddenGames, isEmpty);

        await store.writeString('hiddenGames', 'not json');
        expect((await relaunch(store)).hiddenGames, isEmpty);
      },
    );
  });

  group('setup', () {
    test('offers every game by default', () async {
      final setup = await setupWith(AppSettings(InMemorySettingsStore()));
      expect(setup.offeredKinds, GameKind.values);
    });

    test('a hidden game is not offered', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setGameVisible(GameKind.golf, visible: false);
      final setup = await setupWith(settings);
      expect(setup.offeredKinds, isNot(contains(GameKind.golf)));
      expect(setup.offeredKinds.length, GameKind.values.length - 1);
    });

    test('a new setup opens on a shown game when X01 is hidden', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setGameVisible(GameKind.x01, visible: false);
      final setup = await setupWith(settings);
      expect(setup.kind, isNot(GameKind.x01));
      expect(setup.offeredKinds, contains(setup.kind));
    });

    test('Aléatoire never draws a hidden game', () async {
      final settings = AppSettings(InMemorySettingsStore());
      for (final kind in GameKind.values) {
        if (kind != GameKind.cricket && kind != GameKind.golf) {
          await settings.setGameVisible(kind, visible: false);
        }
      }
      final setup = await setupWith(settings);
      final random = Random(7);
      final seen = <GameKind>{};
      for (var i = 0; i < 300; i++) {
        setup.pickRandom(random);
        seen.add(setup.kind);
        expect(setup.canStart, isTrue, reason: '${setup.config}');
      }
      expect(seen, {GameKind.cricket, GameKind.golf});
    });

    test('Aléatoire has nothing to draw when no shown game fits', () async {
      final settings = AppSettings(InMemorySettingsStore());
      for (final kind in GameKind.values) {
        if (kind != GameKind.football) {
          await settings.setGameVisible(kind, visible: false);
        }
      }
      final setup = await setupWith(settings, names: ['Ana', 'Bob', 'Cy']);
      expect(setup.canPickRandom, isFalse);
      final two = await setupWith(settings);
      expect(two.canPickRandom, isTrue);
    });

    test('a prefilled hidden game stays offered, others stay hidden', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setGameVisible(GameKind.golf, visible: false);
      await settings.setGameVisible(GameKind.cricket, visible: false);
      final setup = await setupWith(
        settings,
        from: (
          players: const [
            Player(id: 'a', name: 'Ana'),
            Player(id: 'b', name: 'Bob'),
          ],
          config: const GolfConfig(),
        ),
      );
      expect(setup.kind, GameKind.golf);
      expect(setup.offeredKinds, contains(GameKind.golf));
      expect(setup.offeredKinds, isNot(contains(GameKind.cricket)));
    });
  });

  group('screens', () {
    Future<void> pumpList(WidgetTester tester, AppSettings settings) =>
        tester.pumpWidget(
          MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: VisibleGamesScreen(settings: settings),
          ),
        );

    bool ticked(WidgetTester tester, GameKind kind) => tester
        .widget<CheckboxListTile>(find.byKey(Key('visible-game-${kind.name}')))
        .value!;

    testWidgets('every game is ticked; unticking hides it and is stored', (
      tester,
    ) async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      await pumpList(tester, settings);
      for (final kind in GameKind.values) {
        await tester.scrollUntilVisible(
          find.byKey(Key('visible-game-${kind.name}')),
          200,
        );
        expect(ticked(tester, kind), isTrue);
      }
      await tester.scrollUntilVisible(
        find.byKey(const Key('visible-game-golf')),
        -200,
      );
      await tester.tap(find.byKey(const Key('visible-game-golf')));
      await tester.pump();
      expect(ticked(tester, GameKind.golf), isFalse);
      expect(await store.readString('hiddenGames'), '["golf"]');
    });

    testWidgets('the last ticked game cannot be unticked', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      for (final kind in GameKind.values.skip(1)) {
        await settings.setGameVisible(kind, visible: false);
      }
      await pumpList(tester, settings);
      final tile = tester.widget<CheckboxListTile>(
        find.byKey(Key('visible-game-${GameKind.values.first.name}')),
      );
      expect(tile.value, isTrue);
      expect(tile.onChanged, isNull);
    });

    testWidgets('Settings opens the list from its entry', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('visible-games-entry')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('visible-games-entry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('visible-game-x01')), findsOneWidget);
    });

    testWidgets('the game grid follows the setting', (tester) async {
      // Tall enough for the whole grid to be built.
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setGameVisible(GameKind.golf, visible: false);
      final setup = await setupWith(settings);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SetupScreen(
            controller: setup,
            initialStep: SetupStep.game,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('game-cricket')), findsOneWidget);
      expect(find.byKey(const Key('game-golf')), findsNothing);
      expect(find.byKey(const Key('game-x01')), findsOneWidget);
      expect(find.byKey(const Key('random-game')), findsOneWidget);
      // Every game but the hidden one, and the draw.
      expect(
        find.byType(InkWell).evaluate().length,
        GameKind.values.length - 1 + 1,
      );
    });
  });
}
