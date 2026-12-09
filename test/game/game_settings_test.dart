import 'package:darts_points_counter/game/game_screen.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_controller.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/theme/app_themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shared_phone_test.dart' show FakeScreenAwake, alice, bob;

/// An app with [settings] and a game screen over [controller].
Future<void> pumpGame(
  WidgetTester tester,
  SessionController controller,
  AppSettings settings, {
  FakeScreenAwake? screenAwake,
  Size size = const Size(1080, 2340),
  Future<bool> Function(GameSetup)? onCancelGame,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeById(defaultThemeId),
      home: GameScreen(
        controller: controller,
        settings: settings,
        screenAwake: screenAwake ?? FakeScreenAwake(),
        onCancelGame: onCancelGame,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SessionController x01({int startScore = 501}) =>
    SessionController(Session(InMemoryJournal()))
      ..startGame([alice, bob], config: X01Config(startScore: startScore));

/// What the app asked the phone to do through the haptics.
List<String> hapticsAsked(WidgetTester tester) {
  final asked = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        asked.add(call.arguments as String);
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

void main() {
  group('Saisie X01', () {
    testWidgets('dart by dart by default; the switch does not change it', (
      tester,
    ) async {
      final settings = AppSettings(InMemorySettingsStore());
      await pumpGame(tester, x01(), settings);
      expect(find.byKey(const Key('darts-in-visit')), findsOneWidget);

      await tester.tap(find.text('Total'));
      await tester.pump();
      expect(find.byKey(const Key('typed-total')), findsOneWidget);
      expect(settings.x01Entry, X01Entry.darts);
    });

    testWidgets('by total when the setting says so, at once', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setX01Entry(X01Entry.total);
      await pumpGame(tester, x01(), settings);
      expect(find.byKey(const Key('typed-total')), findsOneWidget);
      expect(find.byKey(const Key('darts-in-visit')), findsNothing);
    });
  });

  group('Saisie Cricket and règles X01 par défaut', () {
    Future<SetupController> setupWith(
      AppSettings settings, {
      GameSetup? from,
    }) async {
      final setup = SetupController(
        InMemoryPlayerCatalog(),
        from: from,
        settings: settings,
      );
      await setup.load();
      return setup;
    }

    test('a new cricket setup opens on the stored entry', () async {
      final settings = AppSettings(InMemorySettingsStore());
      expect(
        (await setupWith(settings)).config,
        const X01Config(),
        reason: 'x01 is picked first',
      );
      expect(
        (defaultConfigOf(GameKind.cricket) as CricketConfig).input,
        CricketInput.board,
      );
      await settings.setCricketEntry(CricketInput.keypad);
      final setup = await setupWith(settings);
      setup.kind = GameKind.cricket;
      expect((setup.config as CricketConfig).input, CricketInput.keypad);
    });

    test('a new X01 setup opens on the stored start score and out', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setX01StartScore(701);
      await settings.setX01OutRule(OutRule.straight);
      final setup = await setupWith(settings);
      expect(
        setup.config,
        const X01Config(startScore: 701, outRule: OutRule.straight),
      );
    });

    test('a rematch keeps its own rules, whatever the settings say', () async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setX01StartScore(701);
      await settings.setCricketEntry(CricketInput.keypad);
      final setup = await setupWith(
        settings,
        from: (
          players: const [alice, bob],
          config: const X01Config(startScore: 301),
        ),
      );
      expect((setup.config as X01Config).startScore, 301);
      final cricket = await setupWith(
        settings,
        from: (players: const [alice, bob], config: const CricketConfig()),
      );
      expect((cricket.config as CricketConfig).input, CricketInput.board);
    });
  });

  group('Suggestions de sortie', () {
    testWidgets('shown by default', (tester) async {
      await pumpGame(
        tester,
        x01(startScore: 40),
        AppSettings(InMemorySettingsStore()),
      );
      expect(find.byKey(const Key('checkout-suggestion')), findsOneWidget);
    });

    testWidgets('left out when off', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setCheckoutHints(false);
      await pumpGame(tester, x01(startScore: 40), settings);
      expect(find.byKey(const Key('checkout-suggestion')), findsNothing);
    });
  });

  group('Vibration', () {
    testWidgets('each entry vibrates by default', (tester) async {
      final asked = hapticsAsked(tester);
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setX01Entry(X01Entry.total);
      await pumpGame(tester, x01(), settings);
      await tester.tap(find.widgetWithText(FilledButton, '60'));
      await tester.pump();
      expect(asked, contains('HapticFeedbackType.lightImpact'));
    });

    testWidgets('a dart vibrates too', (tester) async {
      final asked = hapticsAsked(tester);
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setX01Entry(X01Entry.darts);
      await pumpGame(tester, x01(), settings);
      await tester.tap(find.widgetWithText(FilledButton, '20').first);
      await tester.pump();
      expect(asked, contains('HapticFeedbackType.lightImpact'));
    });

    testWidgets('nothing when off, at once', (tester) async {
      final asked = hapticsAsked(tester);
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setHapticOnThrow(false);
      await settings.setX01Entry(X01Entry.total);
      await pumpGame(tester, x01(), settings);
      await tester.tap(find.widgetWithText(FilledButton, '60'));
      await tester.pump();
      expect(asked, isEmpty);
    });
  });

  group('Écran toujours allumé', () {
    testWidgets('on by default during a game', (tester) async {
      final awake = FakeScreenAwake();
      await pumpGame(
        tester,
        x01(),
        AppSettings(InMemorySettingsStore()),
        screenAwake: awake,
      );
      expect(awake.isOn, isTrue);
    });

    testWidgets('not asked when off', (tester) async {
      final awake = FakeScreenAwake();
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setKeepScreenOn(false);
      await pumpGame(tester, x01(), settings, screenAwake: awake);
      expect(awake.isOn, isFalse);
    });
  });

  group('Confirmer avant de finir', () {
    SessionController finished() {
      final controller = x01(startScore: 40);
      controller.submitVisitTotal(40, dartsAtCheckout: 1);
      return controller;
    }

    testWidgets('ending the session asks by default', (tester) async {
      await pumpGame(tester, finished(), AppSettings(InMemorySettingsStore()));
      await tester.tap(find.text('Terminer la session'));
      await tester.pumpAndSettle();
      expect(find.text('Terminer la session ?'), findsOneWidget);
    });

    testWidgets('ending the session does not ask when off', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setConfirmGameEnd(false);
      final controller = finished();
      await pumpGame(tester, controller, settings);
      await tester.tap(find.text('Terminer la session'));
      await tester.pumpAndSettle();
      expect(find.text('Terminer la session ?'), findsNothing);
      expect(controller.state.isEnded, isTrue);
    });

    testWidgets('cancelling a game in progress asks by default', (
      tester,
    ) async {
      final controller = x01()..submitVisitTotal(60);
      await pumpGame(
        tester,
        controller,
        AppSettings(InMemorySettingsStore()),
        onCancelGame: (_) async => true,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Annuler la partie ?'), findsOneWidget);
    });

    testWidgets('Back still asks when off: a slip must not lose a game', (
      tester,
    ) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setConfirmGameEnd(false);
      final controller = x01()..submitVisitTotal(60);
      await pumpGame(
        tester,
        controller,
        settings,
        onCancelGame: (_) async => true,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Annuler la partie ?'), findsOneWidget);
      expect(controller.state.game, isNotNull);

      await tester.tap(find.text('Annuler la partie'));
      await tester.pumpAndSettle();
      expect(controller.state.game, isNull);
    });
  });

  group('Côté des boutons', () {
    const landscape = Size(2340, 1080);

    testWidgets('on the right by default', (tester) async {
      await pumpGame(
        tester,
        x01(),
        AppSettings(InMemorySettingsStore()),
        size: landscape,
      );
      final state = tester.getCenter(find.byKey(const Key('game-shell-state')));
      final input = tester.getCenter(find.byKey(const Key('game-shell-input')));
      expect(input.dx, greaterThan(state.dx));
    });

    testWidgets('on the left when asked', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setInputSide(InputSide.left);
      await pumpGame(tester, x01(), settings, size: landscape);
      final state = tester.getCenter(find.byKey(const Key('game-shell-state')));
      final input = tester.getCenter(find.byKey(const Key('game-shell-input')));
      expect(input.dx, lessThan(state.dx));
    });

    testWidgets('portrait keeps the input under the score', (tester) async {
      final settings = AppSettings(InMemorySettingsStore());
      await settings.setInputSide(InputSide.left);
      await pumpGame(tester, x01(), settings);
      final state = tester.getCenter(find.byKey(const Key('game-shell-state')));
      final input = tester.getCenter(find.byKey(const Key('game-shell-input')));
      expect(input.dy, greaterThan(state.dy));
    });
  });
}
