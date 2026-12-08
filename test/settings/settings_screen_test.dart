import 'package:darts_points_counter/app_version.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

void main() {
  // The bundle caches the privacy text across tests, in a future of the
  // test that asked first: it would never complete in the next one.
  setUp(rootBundle.clear);

  testWidgets('Home opens Settings with version and privacy', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());

    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();

    expect(find.text('Réglages'), findsOneWidget);
    expect(find.byKey(const Key('app-version')), findsOneWidget);
    expect(find.text(appVersionName), findsOneWidget);
    expect(find.byKey(const Key('privacy-policy')), findsOneWidget);
    expect(find.textContaining('local-first'), findsOneWidget);
    expect(find.textContaining('Crashlytics'), findsOneWidget);
    expect(find.textContaining('analytics comportementaux'), findsOneWidget);
  });

  testWidgets('English UI shows the English privacy policy', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');

    await tester.tap(find.byKey(const Key('settings-button')));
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
}
