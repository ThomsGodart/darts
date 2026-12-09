import 'dart:async';

import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'account_screen_test.dart' show fill, submit;
import 'fakes.dart';

void main() {
  late AppStorage storage;
  late AccountRig rig;
  late InMemorySettingsStore settings;

  // Made inside each test, not in setUp: the account's streams and its
  // sync must run in the test's zone, where pumping moves them on.
  void prepare() {
    storage = AppStorage();
    rig = AccountRig(playerStorage: storage.players);
    rig.gateway.register('ana@example.com', 'Secret-123');
    settings = InMemorySettingsStore();
  }

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    storage,
    settingsStore: settings,
    account: rig.controller,
  );

  testWidgets('signed out, the app opens on signing in, with playing '
      'offline under it; that choice is kept', (tester) async {
    prepare();
    await open(tester);
    expect(find.byKey(const Key('welcome')), findsOneWidget);
    expect(find.byKey(const Key('account-submit')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('play-offline')));
    await tester.tap(find.byKey(const Key('play-offline')));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle session'), findsOneWidget);
    expect(await settings.readBool('playsOffline'), isTrue);
  });

  testWidgets('signing in from the first screen leads home, with the own '
      'player picked for a new session', (tester) async {
    prepare();
    await open(tester);
    await fill(tester, 'ana@example.com', 'Secret-123');
    await submit(tester);

    expect(find.text('Nouvelle session'), findsOneWidget);
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    final own = find.widgetWithText(CheckboxListTile, 'ana (vous)');
    expect(own, findsOneWidget);
    expect(tester.widget<CheckboxListTile>(own).value, isTrue);

    // It cannot be removed.
    await tester.tap(find.byTooltip('Options de ana'));
    await tester.pumpAndSettle();
    expect(find.text('Renommer'), findsOneWidget);
    expect(find.text('Supprimer'), findsNothing);
  });

  testWidgets('signing out leads back to the first screen', (tester) async {
    prepare();
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await open(tester);
    expect(find.text('Nouvelle session'), findsOneWidget);

    unawaited(rig.controller.signOut());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome')), findsOneWidget);
  });
}
