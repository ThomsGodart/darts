import 'package:darts_points_counter/account/account_controller.dart';
import 'package:darts_points_counter/app.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/share/share_transport.dart';
import 'package:darts_points_counter/ui/app_fullscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Storage that outlives one pumped app, to simulate relaunches.
class AppStorage {
  final sessions = InMemorySessionStorage();
  final players = InMemoryPlayerStorage();

  /// A catalog already holding "Joueur 1" and "Joueur 2".
  static Future<AppStorage> withTwoPlayers() =>
      withPlayers(const ['Joueur 1', 'Joueur 2']);

  static Future<AppStorage> withPlayers(List<String> names) async {
    final storage = AppStorage();
    final catalog = InMemoryPlayerCatalog(storage.players);
    for (final name in names) {
      await catalog.add(name);
    }
    return storage;
  }
}

/// Pumps the app at phone size on [storage].
Future<void> pumpApp(
  WidgetTester tester,
  AppStorage storage, {
  SessionRepository? repository,
  SettingsStore? settingsStore,
  ShareTransport? shareTransport,
  AppFullscreen? fullscreen,
  AccountController? account,
  String locale = 'fr',
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  // The existing tests find widgets by their French text: unless the store
  // already holds a choice (a relaunch), the app starts in [locale], not in
  // the test device's language.
  final store = settingsStore ?? InMemorySettingsStore();
  if (await store.readString('locale') == null) {
    await store.writeString('locale', locale);
  }
  await tester.pumpWidget(
    DartsApp(
      repository: repository ?? InMemorySessionRepository(storage.sessions),
      catalog: InMemoryPlayerCatalog(storage.players),
      settingsStore: store,
      shareTransport: shareTransport,
      fullscreen: fullscreen,
      account: account,
    ),
  );
  await tester.pumpAndSettle();
}

/// From the home screen: a new session with [players], in that order,
/// playing [game] with the setup [options] tapped. With [totals], a game
/// that opens dart by dart is switched to totals.
Future<void> launchGame(
  WidgetTester tester, [
  List<String> players = const ['Joueur 1', 'Joueur 2'],
  String? game,
  List<String> options = const [],
  bool totals = true,
]) async {
  await tester.tap(find.text('Nouvelle session'));
  await tester.pumpAndSettle();
  for (final name in players) {
    await tester.tap(find.widgetWithText(CheckboxListTile, name));
    await tester.pump();
  }
  await chooseRules(tester, game ?? 'X01', options);
  await tester.tap(find.text('Commencer'));
  await tester.pumpAndSettle();
  if (totals) await switchToTotals(tester);
}

/// From the players step: on to the games, the one wanted, then the setup
/// [options] of its rules tapped; 'Commencer' is left to tap.
Future<void> chooseRules(
  WidgetTester tester, [
  String game = 'X01',
  List<String> options = const [],
]) async {
  await tester.tap(find.byKey(const Key('setup-next')));
  await tester.pumpAndSettle();
  await tapInSetup(tester, game);
  await tester.pumpAndSettle();
  for (final option in options) {
    await tapInSetup(tester, option);
  }
}

/// X01 opens dart by dart; most tests enter totals. Switches once: the
/// screen then keeps opening visits on the totals.
Future<void> switchToTotals(WidgetTester tester) async {
  final onDarts = find.byKey(const Key('darts-in-visit')).evaluate().isNotEmpty;
  if (!onDarts || find.text('Total').evaluate().isEmpty) return;
  await tester.tap(find.text('Total'));
  await tester.pump();
}

/// Taps [text] on the setup screen, scrolling it clear of the edges
/// first: the rules sit under a list of games that fills the screen.
Future<void> tapInSetup(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

extension FrenchBackButton on WidgetTester {
  /// What [pageBack] does, for an app whose back button says "Retour".
  Future<void> goBack() => tap(find.byTooltip('Retour'));
}

/// [home] alone in an app speaking [locale], for tests of a single screen.
Widget screenApp(Widget home, {String locale = 'fr'}) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// A settings store where X01 visits open dart by dart (the default is by
/// total), for the tests of the keys.
Future<InMemorySettingsStore> dartsEntryStore() async =>
    InMemorySettingsStore()..writeString('x01Entry', 'darts');
