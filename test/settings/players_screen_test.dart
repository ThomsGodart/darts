import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/settings/players_screen.dart';
import 'package:darts_points_counter/settings/settings_screen.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

Future<void> pumpPlayers(
  WidgetTester tester,
  PlayerCatalog catalog, {
  String? own,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PlayersScreen(catalog: catalog, ownPlayerId: own),
    ),
  );
  await tester.pumpAndSettle();
}

Key row(Player p) => Key('player-row-${p.id}');

void main() {
  _entryTests();
  testWidgets('remove 5 at once: never played is deleted, played archived', (
    tester,
  ) async {
    final catalog = InMemoryPlayerCatalog();
    final players = [for (final n in 'ABCDEFG'.split('')) await catalog.add(n)];
    await catalog.markPlayed([players[0], players[1]]);
    await pumpPlayers(tester, catalog);
    expect(find.byKey(const Key('players-remove')), findsNothing);

    for (final p in players.take(5)) {
      await tester.tap(find.byKey(row(p)));
      await tester.pump();
    }
    expect(find.text('Retirer (5)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('players-remove')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer ces 5 joueurs ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('players-remove-confirm')));
    await tester.pumpAndSettle();

    expect([for (final p in await catalog.active()) p.name], ['F', 'G']);
    expect([for (final p in await catalog.archived()) p.name], ['A', 'B']);
    expect(find.byKey(const Key('players-remove')), findsNothing);
    expect(find.text('Archivés (2)'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation removes nothing', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    await pumpPlayers(tester, catalog);

    await tester.tap(find.byKey(row(ana)));
    await tester.pump();
    await tester.tap(find.byKey(const Key('players-remove')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer ce joueur ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('players-remove-cancel')));
    await tester.pumpAndSettle();

    expect(await catalog.active(), [ana]);
    expect(find.text('Retirer (1)'), findsOneWidget);
  });

  testWidgets('archived players are hidden from the setup, restorable', (
    tester,
  ) async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    await catalog.add('Bob');
    await catalog.markPlayed([ana]);
    await pumpPlayers(tester, catalog);

    await tester.tap(find.byKey(row(ana)));
    await tester.pump();
    await tester.tap(find.byKey(const Key('players-remove')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('players-remove-confirm')));
    await tester.pumpAndSettle();

    final setup = SetupController(catalog);
    await setup.load();
    expect([for (final p in setup.players) p.name], ['Bob']);

    // Folded until opened.
    expect(find.byKey(Key('player-restore-${ana.id}')), findsNothing);
    await tester.tap(find.text('Archivés (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('player-restore-${ana.id}')));
    await tester.pumpAndSettle();

    expect([for (final p in await catalog.active()) p.name], ['Ana', 'Bob']);
    expect(find.text('Archivés (1)'), findsNothing);
    await setup.load();
    expect(setup.players, hasLength(2));
  });

  testWidgets('restoring a name an active player took says so', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    await catalog.markPlayed([ana]);
    await catalog.remove(ana);
    await catalog.add('Ana');
    await pumpPlayers(tester, catalog);

    await tester.tap(find.text('Archivés (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('player-restore-${ana.id}')));
    await tester.pumpAndSettle();

    expect(
      find.text('Impossible de restaurer : un joueur s’appelle déjà « Ana ».'),
      findsOneWidget,
    );
    expect(await catalog.archived(), [ana]);
  });

  testWidgets('the own player and friends have no box', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    final me = await catalog.add('Moi');
    final fred = await catalog.add('Fred');
    final bob = await catalog.add('Bob');
    catalog.setFriend(fred, friend: true);
    await pumpPlayers(tester, catalog, own: me.id);

    expect(find.byType(Checkbox), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(row(bob)),
        matching: find.byType(Checkbox),
      ),
      findsOneWidget,
    );
    expect(find.text('C’est vous : ne peut pas être retiré.'), findsOneWidget);
    expect(find.text('Ami : à retirer depuis vos amis.'), findsOneWidget);
    await tester.tap(find.byKey(row(me)));
    await tester.tap(find.byKey(row(fred)));
    await tester.pump();
    expect(find.byKey(const Key('players-remove')), findsNothing);
  });

  testWidgets('Lier à un ami archives the local player under the friend', (
    tester,
  ) async {
    final catalog = InMemoryPlayerCatalog();
    final fred = await catalog.add('Fred');
    final bobby = await catalog.add('Bobby');
    final other = await catalog.add('Carl');
    catalog.setFriend(fred, friend: true);
    await pumpPlayers(tester, catalog);
    // A friend has no menu.
    expect(find.byKey(Key('player-menu-${fred.id}')), findsNothing);

    await tester.tap(find.byKey(Key('player-menu-${bobby.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('player-link-${bobby.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Bobby est lequel de vos amis ?'), findsOneWidget);
    expect(find.byKey(Key('link-friend-${other.id}')), findsNothing);
    await tester.tap(find.byKey(Key('link-friend-${fred.id}')));
    await tester.pumpAndSettle();

    expect(await catalog.archived(), [bobby]);
    expect(find.byKey(row(bobby)), findsNothing);
  });

  testWidgets('an archived player keeps their games in history and stats', (
    tester,
  ) async {
    final storage = await AppStorage.withTwoPlayers();
    final catalog = InMemoryPlayerCatalog(storage.players);
    final players = await catalog.active();
    (await InMemorySessionRepository(storage.sessions).create())
      ..startGame(players, config: const X01Config(startScore: 40))
      ..submitVisitTotal(40, dartsAtCheckout: 1)
      ..endSession();
    await catalog.markPlayed(players);
    await catalog.remove(players.first);

    await pumpApp(tester, storage);
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Joueur 1'), findsWidgets);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Joueur 1'), findsOneWidget);
    expect(find.text('Parties terminées'), findsOneWidget);
  });
}

void _entryTests() {
  testWidgets('Réglages > Joueurs opens the screen; no entry without catalog', (
    tester,
  ) async {
    final catalog = InMemoryPlayerCatalog();
    await catalog.add('Ana');
    final settings = AppSettings(InMemorySettingsStore());
    Future<void> pump(PlayerCatalog? c) => tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(settings: settings, catalog: c),
      ),
    );
    await pump(null);
    expect(find.byKey(const Key('players-entry')), findsNothing);

    await pump(catalog);
    await tester.tap(find.byKey(const Key('players-entry')));
    await tester.pumpAndSettle();
    expect(find.byType(PlayersScreen), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });
}
