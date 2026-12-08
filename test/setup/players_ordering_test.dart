import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/setup/setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

final _now = DateTime(2026, 12, 8, 12);

/// 40 players "Joueur 01".."Joueur 40"; 3 played recently (the 30th, 12th
/// and 25th, the 12th the most recently), one long ago.
Future<(SetupController, InMemoryPlayerCatalog)> _forty({
  String? own,
  Map<String, DateTime>? lastPlayed,
  GameSetup? from,
}) async {
  final catalog = InMemoryPlayerCatalog();
  for (var i = 1; i <= 40; i++) {
    await catalog.add('Joueur ${i.toString().padLeft(2, '0')}');
  }
  final all = await catalog.active();
  Player p(int n) =>
      all.firstWhere((x) => x.name == 'Joueur ${n.toString().padLeft(2, '0')}');
  final setup = SetupController(
    catalog,
    from: from,
    ownPlayerId: own == null ? null : p(int.parse(own)).id,
    pickOwnPlayer: false,
    lastPlayed:
        lastPlayed ??
        {
          p(30).id: _now.subtract(const Duration(days: 20)),
          p(12).id: _now.subtract(const Duration(days: 1)),
          p(25).id: _now.subtract(const Duration(days: 5)),
          p(3).id: _now.subtract(const Duration(days: 31)),
        },
    clock: () => _now,
  );
  await setup.load();
  return (setup, catalog);
}

List<String> _names(Iterable<Player> players) => [
  for (final p in players) p.name,
];

void main() {
  test('recent: played in the last 30 days, newest first', () async {
    final (setup, _) = await _forty();
    expect(_names(setup.recent), ['Joueur 12', 'Joueur 25', 'Joueur 30']);
    expect(setup.others, hasLength(37));
    expect(setup.friends, isEmpty);
  });

  test('own player is in its own place, not repeated', () async {
    final (setup, _) = await _forty(own: '12');
    expect(setup.own?.name, 'Joueur 12');
    expect(_names(setup.recent), ['Joueur 25', 'Joueur 30']);
    expect(setup.others, hasLength(37));
  });

  test('friends are the catalog players with a friend account', () async {
    final (_, catalog) = await _forty();
    final all = await catalog.active();
    catalog.setFriend(all[4], friend: true);
    final setup = SetupController(
      catalog,
      lastPlayed: {all[4].id: _now, all[7].id: _now},
      clock: () => _now,
    );
    await setup.load();
    expect(_names(setup.friends), ['Joueur 05']);
    // A friend is listed once, as a friend.
    expect(_names(setup.recent), ['Joueur 08']);
    expect(setup.others, hasLength(38));
  });

  test('search ignores case and accents', () async {
    final catalog = InMemoryPlayerCatalog();
    for (final name in ['Éloïse', 'Elodie', 'Bob']) {
      await catalog.add(name);
    }
    final setup = SetupController(catalog);
    await setup.load();
    expect(_names(setup.othersMatching('eLo')), ['Elodie', 'Éloïse']);
    expect(_names(setup.othersMatching('  ')), hasLength(3));
    expect(setup.othersMatching('zzz'), isEmpty);
  });

  test('search is offered from 8 players', () async {
    final catalog = InMemoryPlayerCatalog();
    for (var i = 1; i <= 7; i++) {
      await catalog.add('P$i');
    }
    final setup = SetupController(catalog);
    await setup.load();
    expect(setup.searchable, isFalse);
    await setup.addPlayer('P8');
    expect(setup.searchable, isTrue);
  });

  Future<void> pump(WidgetTester tester, SetupController setup) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    addTearDown(setup.dispose);
    await tester.pumpWidget(screenApp(SetupScreen(controller: setup)));
    await tester.pumpAndSettle();
  }

  testWidgets('40 players: own and recent shown, the rest folded', (
    tester,
  ) async {
    final (setup, _) = await _forty(own: '07');
    await pump(tester, setup);

    expect(find.text('Joueur 07 (vous)'), findsOneWidget);
    expect(find.text('Récents'), findsOneWidget);
    expect(find.text('Joueur 12'), findsOneWidget);
    expect(find.text('Joueur 25'), findsOneWidget);
    expect(find.text('Amis'), findsNothing);
    expect(find.text('Autres joueurs (36)'), findsOneWidget);
    expect(find.text('Joueur 01'), findsNothing);
    expect(find.byKey(const Key('players-search')), findsNothing);
  });

  testWidgets('search finds a folded player', (tester) async {
    final (setup, _) = await _forty(own: '07');
    await pump(tester, setup);

    await tester.tap(find.text('Autres joueurs (36)'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('players-search')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('players-search')),
      'joueur 38',
    );
    await tester.pumpAndSettle();

    expect(find.text('Joueur 38'), findsOneWidget);
    expect(find.text('Joueur 01'), findsNothing);
  });

  testWidgets('a picked folded player stays visible when folded', (
    tester,
  ) async {
    final (setup, _) = await _forty(own: '07');
    await pump(tester, setup);
    await tester.tap(find.text('Autres joueurs (36)'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('players-search')),
      'joueur 38',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Joueur 38'));
    await tester.pumpAndSettle();
    expect(setup.picked.map((p) => p.name), contains('Joueur 38'));

    // Fold it again.
    await tester.tap(find.text('Autres joueurs (36)'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Joueur 38'), findsOneWidget);
    expect(find.text('Joueur 39'), findsNothing);
  });

  testWidgets('players picked beforehand are visible on open', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    final all = [
      for (var i = 1; i <= 40; i++)
        await catalog.add('Joueur ${i.toString().padLeft(2, '0')}'),
    ];
    final setup = SetupController(
      catalog,
      from: (players: [all[20], all[21]], config: const X01Config()),
      lastPlayed: {all[0].id: _now},
      clock: () => _now,
    );
    await setup.load();
    await pump(tester, setup);

    expect(find.widgetWithText(CheckboxListTile, 'Joueur 21'), findsOneWidget);
    expect(find.widgetWithText(CheckboxListTile, 'Joueur 22'), findsOneWidget);
    expect(find.text('Joueur 30'), findsNothing);
  });

  testWidgets('no section header when a section is empty', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    for (final name in ['Ana', 'Bob', 'Chloé']) {
      await catalog.add(name);
    }
    final setup = SetupController(catalog);
    await setup.load();
    await pump(tester, setup);

    expect(find.text('Amis'), findsNothing);
    expect(find.text('Récents'), findsNothing);
    expect(find.textContaining('Autres joueurs'), findsNothing);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Chloé'), findsOneWidget);
  });

  testWidgets('friends have their own section', (tester) async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    await catalog.add('Bob');
    catalog.setFriend(ana, friend: true);
    final setup = SetupController(catalog);
    await setup.load();
    await pump(tester, setup);

    expect(find.text('Amis'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });
}
