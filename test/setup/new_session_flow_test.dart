import 'dart:convert';

import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import '../game/game_screen_test.dart' show activeRemaining, playVisits;

/// Taps [finder] and counts it: the flow is measured in touches.
class _Taps {
  _Taps(this.tester);

  final WidgetTester tester;
  int count = 0;

  Future<void> tap(Finder finder) async {
    count++;
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }
}

String step(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('setup-step'))).data!;

/// Joueur 2 then Joueur 1 play a 501 and end the session: the next new
/// session opens on them, in that order.
Future<AppStorage> afterASession(WidgetTester tester) async {
  final storage = await AppStorage.withTwoPlayers();
  await pumpApp(tester, storage);
  await launchGame(tester, const ['Joueur 2', 'Joueur 1']);
  await playVisits(tester, [180, 26, 180, 26, 141]);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Terminer la session'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Terminer'));
  await tester.pumpAndSettle();
  return storage;
}

void main() {
  testWidgets('a 501 with the two recent players starts in 4 touches from '
      'Jouer: Nouvelle session, Suivant, X01, Commencer', (tester) async {
    await afterASession(tester);

    final taps = _Taps(tester);
    await taps.tap(find.text('Nouvelle session'));
    // Same players, same order: nothing to pick again.
    expect(step(tester), '1/3');
    await taps.tap(find.byKey(const Key('setup-next')));
    expect(step(tester), '2/3');
    await taps.tap(find.byKey(const Key('game-x01')));
    expect(step(tester), '3/3');
    await taps.tap(find.byKey(const Key('setup-start')));

    expect(taps.count, 4);
    expect(activeRemaining(tester), '501');
    expect(
      tester.widget<Text>(find.byKey(const Key('active-name'))).data,
      'Joueur 2',
    );
  });

  testWidgets('back goes from the rules to the games to the players to Jouer, '
      'and never leaves the app', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await chooseRules(tester);
    expect(step(tester), '3/3');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(step(tester), '2/3');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(step(tester), '1/3');
    // The choice of players is still there.
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Joueur 1'),
          )
          .value,
      isTrue,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('setup-step')), findsNothing);
    expect(find.text('Nouvelle session'), findsOneWidget);
  });

  testWidgets('the arrow in the bar steps back too', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();

    await tester.goBack();
    await tester.pumpAndSettle();
    expect(step(tester), '1/3');
  });

  testWidgets('Suivant is disabled with its reason until someone is picked', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();

    FilledButton next() =>
        tester.widget<FilledButton>(find.byKey(const Key('setup-next')));
    expect(next().onPressed, isNull);
    expect(find.text('Choisissez au moins un joueur'), findsOneWidget);
    expect(find.text('Suivant (0)'), findsOneWidget);

    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    expect(next().onPressed, isNotNull);
    expect(find.text('Suivant (1)'), findsOneWidget);
    expect(find.byKey(const Key('setup-next-reason')), findsNothing);
  });

  testWidgets('the grid shows only the games ticked in the settings', (
    tester,
  ) async {
    final store = InMemorySettingsStore();
    await store.writeString('hiddenGames', jsonEncode(['golf', 'killer']));
    await pumpApp(
      tester,
      await AppStorage.withTwoPlayers(),
      settingsStore: store,
    );
    // Tall enough for the whole grid to be built.
    tester.view.physicalSize = const Size(1080, 6000);
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('game-x01')), findsOneWidget);
    expect(find.byKey(const Key('game-cricket')), findsOneWidget);
    expect(find.byKey(const Key('game-golf')), findsNothing);
    expect(find.byKey(const Key('game-killer')), findsNothing);
    expect(find.byKey(const Key('random-game')), findsOneWidget);
    expect(find.text('Aléatoire'), findsOneWidget);
  });

  testWidgets('a game the players cannot play is dimmed and says why when '
      'tapped', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    for (final name in ['Joueur 1', 'Joueur 2']) {
      await tester.tap(find.widgetWithText(CheckboxListTile, name));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();

    final killer = find.byKey(const Key('game-killer'));
    await tester.scrollUntilVisible(
      killer,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: killer, matching: find.byType(Opacity)),
          )
          .opacity,
      lessThan(1),
    );
    await tester.tap(killer);
    await tester.pump();

    expect(find.text('Killer : au moins 3 joueurs'), findsOneWidget);
    // Still on the games.
    expect(step(tester), '2/3');
  });

  testWidgets('Aléatoire leads to the rules of a game the players can play', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('random-game')));
    await tester.pumpAndSettle();
    expect(step(tester), '3/3');
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('setup-start')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Autre jeu keeps the players and their order, on the games', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, const ['Joueur 2', 'Joueur 1']);
    await playVisits(tester, [180, 26, 180, 26, 141]);
    await tester.pumpAndSettle();
    expect(find.text('Joueur 2 gagne !'), findsOneWidget);

    await tester.tap(find.text('Autre jeu'));
    await tester.pumpAndSettle();
    expect(step(tester), '2/3');
    await tester.tap(find.byKey(const Key('game-cricket')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup-start')));
    await tester.pumpAndSettle();

    // Same order: Joueur 2 throws first again, not Joueur 1.
    expect(find.byKey(const Key('cricket-board')), findsOneWidget);
    final board = find.byKey(const Key('cricket-board'));
    final names = [
      for (final name in ['Joueur 2', 'Joueur 1'])
        tester
            .getCenter(find.descendant(of: board, matching: find.text(name)))
            .dx,
    ];
    expect(names.first, lessThan(names.last));
  });

  testWidgets('Revanche plays the same rules again', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(
      tester,
      const ['Joueur 1', 'Joueur 2'],
      'X01',
      ['Master-out'],
    );
    expect(find.text('501 Master-out'), findsOneWidget);
    await playVisits(tester, [180, 26, 180, 26, 141]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Revanche'));
    await tester.pumpAndSettle();

    expect(find.text('501 Master-out'), findsOneWidget);
    expect(activeRemaining(tester), '501');
  });

  testWidgets('Terminer la session ends it and goes home', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester);
    await playVisits(tester, [180, 26, 180, 26, 141]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Terminer la session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Terminer'));
    await tester.pumpAndSettle();

    expect(find.text('Nouvelle session'), findsOneWidget);
    expect(find.text('Reprendre'), findsNothing);
  });
}
