import 'dart:convert';
import 'dart:io';

import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  // The bundle caches the privacy text across tests (see the settings tests).
  setUp(rootBundle.clear);

  test('both ARB files have the same keys', () {
    Set<String> keys(String name) =>
        _arb(name).keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys('app_en'), keys('app_fr'));
  });

  group('resolveLocale', () {
    test('French stays French, English stays English', () {
      expect(resolveLocale(const Locale('fr', 'CA')), const Locale('fr'));
      expect(resolveLocale(const Locale('en', 'GB')), const Locale('en'));
    });

    test('anything else, or nothing, is English', () {
      expect(resolveLocale(const Locale('de')), const Locale('en'));
      expect(resolveLocale(null), const Locale('en'));
    });
  });

  group('the locale setting', () {
    test('is the phone\'s until chosen, and is kept', () async {
      final store = InMemorySettingsStore();
      final settings = AppSettings(store);
      await settings.load();
      expect(settings.locale, LocaleChoice.system);

      await settings.setLocale(LocaleChoice.en);
      expect(settings.locale, LocaleChoice.en);

      final reloaded = AppSettings(store);
      await reloaded.load();
      expect(reloaded.locale, LocaleChoice.en);
    });

    test('an unknown stored value means the phone\'s', () async {
      final store = InMemorySettingsStore();
      await store.writeString('locale', 'klingon');
      final settings = AppSettings(store);
      await settings.load();
      expect(settings.locale, LocaleChoice.system);
    });

    testWidgets('changes the UI language at once', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      expect(find.text('Langue'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Langue'), findsNothing);
    });

    testWidgets('is kept when the app restarts', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      final store = InMemorySettingsStore();
      await pumpApp(tester, storage, settingsStore: store);
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, storage, settingsStore: store);
      await tester.tap(find.byKey(const Key('settings-button')));
      await tester.pumpAndSettle();
      expect(find.text('Language'), findsOneWidget);
    });
  });
}
