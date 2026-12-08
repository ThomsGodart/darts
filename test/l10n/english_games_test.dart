import 'package:darts_points_counter/game/game_screen.dart';
import 'package:darts_points_counter/game/screen_awake.dart';
import 'package:darts_points_counter/l10n/app_localizations_en.dart';
import 'package:darts_points_counter/l10n/app_localizations_fr.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_controller.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/theme/app_themes.dart';
import 'package:darts_points_counter/ui/game_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../l10n/english_screens_test.dart' show expectOnly;

const _ana = Player(id: 'ana', name: 'Ana');
const _bob = Player(id: 'bob', name: 'Bob');
const _cat = Player(id: 'cat', name: 'Cat');

class _Awake implements ScreenAwake {
  @override
  Future<void> keepOn() async {}

  @override
  Future<void> release() async {}
}

/// A game screen of [config] in English; the controller to play it.
Future<SessionController> pumpEnglishGame(
  WidgetTester tester,
  GameConfig config, {
  AppSettings? settings,
  List<Player> players = const [_ana, _bob],
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final controller = SessionController(Session(InMemoryJournal()))
    ..startGame(players, config: config);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeById(defaultThemeId),
      home: GameScreen(
        controller: controller,
        settings: settings,
        screenAwake: _Awake(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  final english = AppLocalizationsEn();
  final french = AppLocalizationsFr();

  test('every game has an English name; the translated ones differ', () {
    const translated = {
      GameKind.aroundTheClock: 'Around the Clock',
      GameKind.powersOfTwo: 'Powers of Two',
      GameKind.beerTap: 'Beer Tap',
      GameKind.horses: 'Ludo',
    };
    for (final kind in GameKind.values) {
      final name = kindLabel(kind, english);
      expect(name, isNotEmpty, reason: '$kind');
      if (translated.containsKey(kind)) {
        expect(name, translated[kind]);
        expect(name, isNot(kindLabel(kind, french)), reason: '$kind');
      } else {
        expect(name, kindLabel(kind, french), reason: '$kind');
      }
    }
  });

  test('rules labels in English', () {
    expect(configLabel(const X01Config(), english), '501 Double-out');
    expect(
      configLabel(
        const X01Config(
          startScore: 301,
          outRule: OutRule.straight,
          legsToWin: 3,
        ),
        english,
      ),
      '301 Straight-out · First to 3',
    );
    expect(
      configLabel(const AroundTheClockConfig(), english),
      startsWith('Around the Clock'),
    );
    expect(configLabel(const GolfConfig(), english), 'Golf 9 holes');
    expect(configLabel(const HorsesConfig(), english), startsWith('Ludo '));
  });

  testWidgets('X01 speaks English', (tester) async {
    await pumpEnglishGame(
      tester,
      const X01Config(),
      settings: AppSettings(InMemorySettingsStore())
        ..setX01Entry(X01Entry.darts),
    );
    expectOnly(
      ['501 Double-out', 'Darts', 'Total', 'End turn'],
      ['Fléchettes', 'Fin de tour'],
    );
    expect(find.byTooltip('Undo entry'), findsOneWidget);
    expect(find.byTooltip('Annuler la saisie'), findsNothing);
  });

  testWidgets('X01 game over speaks English', (tester) async {
    final controller = await pumpEnglishGame(
      tester,
      const X01Config(startScore: 60, outRule: OutRule.straight),
    );
    controller.submitVisitTotal(60, dartsAtCheckout: 3);
    await tester.pumpAndSettle();
    expectOnly(
      ['Ana wins!', 'Play again', 'End the session', 'Undo the checkout'],
      ['Ana gagne !', 'Rejouer', 'Terminer la session', 'Annuler le checkout'],
    );
  });

  testWidgets('Cricket speaks English', (tester) async {
    await pumpEnglishGame(tester, const CricketConfig());
    expectOnly(['Cricket', 'Round 1', 'End turn'], ['Fin de tour']);
  });

  testWidgets('Killer speaks English', (tester) async {
    await pumpEnglishGame(
      tester,
      const KillerConfig(),
      players: const [_ana, _bob, _cat],
    );
    expectOnly(
      ['Assigning numbers', 'Undo entry'],
      ['Attribution des chiffres', 'Annuler la saisie'],
    );
  });

  testWidgets('Shanghai speaks English', (tester) async {
    await pumpEnglishGame(tester, const ShanghaiConfig());
    expectOnly(
      ['Number 1', 'Miss', 'End turn'],
      ['Chiffre 1', 'Raté', 'Fin de tour'],
    );
  });

  testWidgets('Golf speaks English', (tester) async {
    await pumpEnglishGame(tester, const GolfConfig());
    expectOnly(
      ['Hole 1 / 9', 'The last dart counts: D 1 · T 3 · S 4 · miss 5'],
      [
        'Trou 1 / 9',
        'La dernière fléchette compte : D 1 · T 3 · S 4 · à côté 5',
      ],
    );
  });

  testWidgets('Beer Tap speaks English', (tester) async {
    await pumpEnglishGame(tester, const BeerTapConfig());
    expect(find.textContaining('Round 1 / '), findsOneWidget);
    expect(find.textContaining('Manche'), findsNothing);
    expect(find.textContaining('Beers · current glass'), findsOneWidget);
    expect(find.textContaining('Bières'), findsNothing);
  });

  testWidgets('Ludo speaks English', (tester) async {
    await pumpEnglishGame(tester, const HorsesConfig());
    expect(find.textContaining('Dice: '), findsOneWidget);
    expect(find.textContaining('Dés'), findsNothing);
    expect(find.textContaining('Hit the '), findsOneWidget);
    expect(find.textContaining('Touchez'), findsNothing);
  });
}
