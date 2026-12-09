import 'package:darts_points_counter/app_version.dart';
import 'package:darts_points_counter/session/game_config.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../app_test_harness.dart';

void main() {
  // The bundle caches the privacy text across tests, in a future of the
  // test that asked first: it would never complete in the next one.
  setUp(rootBundle.clear);

  testWidgets('Home opens Settings with version and privacy', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());

    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('app-version')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('app-version')), findsOneWidget);
    expect(find.text(appVersionName), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('privacy-entry')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('privacy-entry')));
    await tester.pumpAndSettle();
    expect(find.text('Réglages'), findsOneWidget);
    expect(find.byKey(const Key('privacy-policy')), findsOneWidget);
    expect(find.textContaining('local-first'), findsOneWidget);
    expect(find.textContaining('Crashlytics'), findsOneWidget);
    expect(find.textContaining('analytics comportementaux'), findsOneWidget);

    await tester.tap(find.byKey(const Key('privacy-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('privacy-policy')), findsNothing);
  });

  testWidgets('Aide: opens the tracker, and says when it cannot', (
    tester,
  ) async {
    final launcher = _FailingLauncher();
    final before = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = before);
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('request-feature')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Signaler un bug'), findsOneWidget);

    await tester.tap(find.byKey(const Key('request-feature')));
    await tester.pumpAndSettle();
    expect(launcher.asked, [
      'https://github.com/ThomsGodart/darts/issues/new?labels=enhancement',
    ]);
    expect(find.textContaining('Impossible d’ouvrir'), findsOneWidget);
  });

  testWidgets('English UI shows the English privacy policy', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');

    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('privacy-entry')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('privacy-entry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('privacy-policy')), findsOneWidget);
    expect(find.textContaining('Privacy policy'), findsWidgets);
    expect(find.textContaining('behavioural analytics'), findsOneWidget);
    expect(find.textContaining('analytics comportementaux'), findsNothing);
  });

  group('Verrouiller en portrait', () {
    /// Every set of orientations the app asked the system to allow, in
    /// order, as the system names them.
    List<List<String>> orientationsAsked(WidgetTester tester) {
      final asked = <List<String>>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            asked.add([...call.arguments as List].cast<String>());
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      return asked;
    }

    testWidgets('off by default: the game screen follows the phone', (
      tester,
    ) async {
      final asked = orientationsAsked(tester);
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await launchGame(tester);

      expect(asked.last, contains('DeviceOrientation.landscapeLeft'));
      expect(asked.last, contains('DeviceOrientation.portraitUp'));
    });

    testWidgets('once on, the game screen only allows portrait', (
      tester,
    ) async {
      final asked = orientationsAsked(tester);
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('portrait-lock')));
      await tester.pumpAndSettle();
      await tester.goBack();
      await tester.pumpAndSettle();

      await launchGame(tester);
      expect(asked.last, ['DeviceOrientation.portraitUp']);
    });

    testWidgets('the choice is kept for the next launch', (tester) async {
      final store = InMemorySettingsStore();
      final storage = await AppStorage.withTwoPlayers();
      await pumpApp(tester, storage, settingsStore: store);
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('portrait-lock')));
      await tester.pumpAndSettle();

      // Relaunch on the same stores.
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, storage, settingsStore: store);
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('portrait-lock')))
            .value,
        isTrue,
      );
    });
  });

  group('Thème', () {
    Brightness brightness(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
    }

    testWidgets('dark by default', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      expect(brightness(tester), Brightness.dark);
    });

    testWidgets('Clair switches the app to light at once, and is kept', (
      tester,
    ) async {
      final store = InMemorySettingsStore();
      final storage = await AppStorage.withTwoPlayers();
      await pumpApp(tester, storage, settingsStore: store);
      await openSettings(tester);
      expect(find.text('Thème'), findsOneWidget);
      expect(find.text('Sombre'), findsOneWidget);
      expect(find.text('Système'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('theme-light')));
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.light);
      expect(await store.readString('themeMode'), 'light');

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, storage, settingsStore: store);
      expect(brightness(tester), Brightness.light);
    });

    testWidgets('Système follows the phone', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await openSettings(tester);
      await tester.tap(find.byKey(const Key('theme-system')));
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.dark);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.light);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(brightness(tester), Brightness.dark);
    });

    testWidgets('English labels', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');
      await openSettings(tester);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
    });
  });

  group('Partie', () {
    Future<InMemorySettingsStore> openSettings(WidgetTester tester) async {
      final store = InMemorySettingsStore();
      await pumpApp(
        tester,
        await AppStorage.withTwoPlayers(),
        settingsStore: store,
      );
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      return store;
    }

    /// Scrolls the setting [key] into view: a long list builds lazily.
    Future<void> reveal(WidgetTester tester, String key) =>
        tester.scrollUntilVisible(
          find.byKey(Key(key)),
          100,
          scrollable: find.byType(Scrollable).first,
        );

    /// Taps the segment [label] of the setting [key], scrolled into view.
    Future<void> choose(WidgetTester tester, String key, String label) async {
      final segment = find.descendant(
        of: find.byKey(Key(key)),
        matching: find.text(label),
      );
      await tester.scrollUntilVisible(
        segment,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(segment), alignment: 0.5);
      await tester.pump();
      await tester.tap(segment);
      await tester.pumpAndSettle();
    }

    Future<void> toggle(WidgetTester tester, String key) async {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.byKey(Key(key))),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    Future<void> back(WidgetTester tester) async {
      await tester.goBack();
      await tester.pumpAndSettle();
    }

    testWidgets('saisie X01: applies to the next game, the in-game switch '
        'leaves it alone', (tester) async {
      final store = await openSettings(tester);
      await choose(tester, 'x01-entry', 'Total');
      expect(await store.readString('x01Entry'), 'total');
      await back(tester);

      await launchGame(tester, const ['Joueur 1', 'Joueur 2'], null, [], false);
      expect(find.byKey(const Key('typed-total')), findsOneWidget);
      await tester.tap(find.text('Fléchettes'));
      await tester.pump();
      expect(await store.readString('x01Entry'), 'total');
    });

    testWidgets('saisie Cricket is stored and shown again', (tester) async {
      final store = await openSettings(tester);
      await choose(tester, 'cricket-entry', 'Fléchettes');
      expect(await store.readString('cricketEntry'), 'keypad');
      await tester.pumpWidget(const SizedBox());
      await pumpApp(
        tester,
        await AppStorage.withTwoPlayers(),
        settingsStore: store,
      );
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await reveal(tester, 'cricket-entry');
      expect(
        tester
            .widget<SegmentedButton<CricketInput>>(
              find.byKey(const Key('cricket-entry')),
            )
            .selected,
        {CricketInput.keypad},
      );
    });

    testWidgets('règles X01: the next setup opens on 701, sortie simple', (
      tester,
    ) async {
      final store = await openSettings(tester);
      await choose(tester, 'x01-start-score', '701');
      await choose(tester, 'x01-out-rule', 'Straight-out');
      expect(await store.readString('x01StartScore'), '701');
      expect(await store.readString('x01OutRule'), 'straight');
      await back(tester);

      await tester.tap(find.text('Nouvelle session'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
      await tester.pump();
      await chooseRules(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('out-rule')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      final start = tester.widget<SegmentedButton<int>>(
        find.byType(SegmentedButton<int>).first,
      );
      expect(start.selected, {701});
      expect(
        tester
            .widget<SegmentedButton<OutRule>>(find.byKey(const Key('out-rule')))
            .selected,
        {OutRule.straight},
      );
    });

    for (final (key, stored) in const [
      ('checkout-hints', 'checkoutHints'),
      ('haptic-on-throw', 'hapticOnThrow'),
      ('keep-screen-on', 'keepScreenOn'),
      ('confirm-game-end', 'confirmGameEnd'),
    ]) {
      testWidgets('$key: on by default, off is stored and shown again', (
        tester,
      ) async {
        final store = await openSettings(tester);
        await reveal(tester, key);
        expect(
          tester.widget<SwitchListTile>(find.byKey(Key(key))).value,
          isTrue,
        );
        await toggle(tester, key);
        expect(await store.readBool(stored), isFalse);
        expect(
          tester.widget<SwitchListTile>(find.byKey(Key(key))).value,
          isFalse,
        );
      });
    }

    testWidgets('board-entry: off by default, on is stored and shown again', (
      tester,
    ) async {
      final store = await openSettings(tester);
      await reveal(tester, 'board-entry');
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('board-entry')))
            .value,
        isFalse,
      );
      await toggle(tester, 'board-entry');
      expect(await store.readBool('boardEntry'), isTrue);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('board-entry')))
            .value,
        isTrue,
      );
    });

    testWidgets('côté des boutons: right by default, left is stored', (
      tester,
    ) async {
      final store = await openSettings(tester);
      await reveal(tester, 'input-side');
      expect(
        tester
            .widget<SegmentedButton<InputSide>>(
              find.byKey(const Key('input-side')),
            )
            .selected,
        {InputSide.right},
      );
      await choose(tester, 'input-side', 'Gauche');
      expect(await store.readString('inputSide'), 'left');
    });

    testWidgets('English labels', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buttons side'));
      expect(find.text('Buttons side'), findsOneWidget);
      expect(find.text('Score entry (X01)'), findsOneWidget);
    });
  });
}

/// A launcher with no browser: it records each link and opens none.
class _FailingLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final asked = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    asked.add(url);
    return false;
  }
}
