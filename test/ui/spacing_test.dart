import 'package:darts_points_counter/theme/darts_space.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

void main() {
  testWidgets('Réglages: a section header has clear space above and below', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();

    final portrait = tester.getRect(find.byKey(const Key('portrait-lock')));
    final title = tester.getRect(find.text('Langue'));
    final firstChoice = tester.getRect(find.byKey(const Key('locale-system')));
    expect(title.top - portrait.bottom, greaterThanOrEqualTo(DartsSpace.xl));
    expect(
      firstChoice.top - title.bottom,
      greaterThanOrEqualTo(DartsSpace.sectionBelow),
    );
  });

  testWidgets('Nouvelle session, players: the add field is set apart', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();

    final last = tester.getRect(
      find.widgetWithText(CheckboxListTile, 'Joueur 2'),
    );
    final field = tester.getRect(find.byType(TextField));
    expect(
      field.top - last.bottom,
      greaterThanOrEqualTo(DartsSpace.sectionAbove),
    );
  });

  testWidgets('Nouvelle session, rules: the options are spaced apart', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    for (final name in ['Joueur 1', 'Joueur 2']) {
      await tester.tap(find.widgetWithText(CheckboxListTile, name));
      await tester.pump();
    }
    await chooseRules(tester);

    final legs = tester.getRect(find.byKey(const Key('legs-to-win')));
    final switches = tester.getRect(find.byType(SwitchListTile).last);
    expect(
      legs.top - switches.bottom,
      greaterThanOrEqualTo(DartsSpace.itemGap),
    );
  });
}
