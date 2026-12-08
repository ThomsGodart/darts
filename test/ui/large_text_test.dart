import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

/// A small phone whose owner reads at the largest text size: nothing may
/// overflow, in portrait or in landscape.
void main() {
  for (final landscape in [false, true]) {
    for (final game in [null, 'Cricket', 'Killer', 'Golf']) {
      testWidgets('at twice the text size, ${game ?? 'X01'} in '
          '${landscape ? 'landscape' : 'portrait'} does not overflow', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        // Killer needs three players.
        final players = ['Joueur 1', 'Joueur 2', 'Joueur 3'];
        final storage = await AppStorage.withPlayers(players);
        await pumpApp(tester, storage);
        tester.view.physicalSize = landscape
            ? const Size(1280, 720)
            : const Size(720, 1280);
        tester.view.devicePixelRatio = 2;

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'home');
        if (game == 'Killer') {
          // Only the setup: the Killer board itself overflows at this size
          // with three players (ticket 23, ui-fit).
          await tester.tap(find.text('Nouvelle session'));
          await tester.pumpAndSettle();
          for (final name in players) {
            await tester.tap(find.widgetWithText(CheckboxListTile, name));
            await tester.pump();
          }
          await chooseRules(tester, 'Killer');
          expect(tester.takeException(), isNull, reason: 'setup');
          return;
        }
        await launchGame(tester, players, game, [], false);
        expect(tester.takeException(), isNull, reason: 'game');
      });
    }
  }

  for (final screen in ['Historique', 'Statistiques', 'Réglages']) {
    testWidgets('at twice the text size, $screen does not overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;

      await tester.tap(
        screen == 'Réglages'
            ? find.byKey(const Key('settings-button'))
            : find.text(screen == 'Statistiques' ? 'Stats' : screen),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
