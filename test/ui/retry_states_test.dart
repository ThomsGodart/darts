import 'package:darts_points_counter/history/history_screen.dart';
import 'package:darts_points_counter/session_launcher.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/stats/stats_screen.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/settings/players_screen.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

/// Fails reads of the open session or of the lists, as set.
class _FlakyRepository extends InMemorySessionRepository {
  _FlakyRepository(super.storage, {this.latestFails = 0});

  int latestFails;

  /// Every list of sessions fails while this is set.
  var listsFail = false;

  @override
  Future<Session?> latest() async {
    if (latestFails-- > 0) throw StateError('disk unavailable');
    return super.latest();
  }

  @override
  Future<List<SessionRecord>> played() async {
    if (listsFail) throw StateError('disk unavailable');
    return super.played();
  }
}

/// A catalog whose next write of each kind fails once.
class _FlakyCatalog extends InMemoryPlayerCatalog {
  _FlakyCatalog() : super();

  var failNext = false;

  void _maybeFail() {
    if (failNext) {
      failNext = false;
      throw StateError('disk full');
    }
  }

  @override
  Future<void> remove(Player player) async {
    _maybeFail();
    return super.remove(player);
  }

  @override
  Future<void> restore(Player player) async {
    _maybeFail();
    return super.restore(player);
  }

  @override
  Future<void> link(Player player, Player friend) async {
    _maybeFail();
    return super.link(player, friend);
  }
}

void main() {
  testWidgets('Home: Réessayer reads the open session again', (tester) async {
    final storage = await AppStorage.withTwoPlayers();
    await pumpApp(
      tester,
      storage,
      repository: _FlakyRepository(storage.sessions, latestFails: 1),
    );
    expect(find.byKey(const Key('home-resume-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-resume-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-resume-error')), findsNothing);
  });

  testWidgets('History: Réessayer reads the sessions again', (tester) async {
    final repository = _FlakyRepository(null)..listsFail = true;
    await tester.pumpWidget(
      screenApp(
        HistoryScreen(
          launcher: SessionLauncher(repository, InMemoryPlayerCatalog()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-load-error')), findsOneWidget);
    repository.listsFail = false;

    await tester.tap(find.byKey(const Key('history-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history-load-error')), findsNothing);
    expect(find.text('Aucune session pour l’instant'), findsOneWidget);
  });

  testWidgets('Stats: Réessayer reads the games again', (tester) async {
    final repository = _FlakyRepository(null)..listsFail = true;
    await tester.pumpWidget(
      screenApp(
        StatsScreen(
          launcher: SessionLauncher(repository, InMemoryPlayerCatalog()),
          settings: AppSettings(InMemorySettingsStore()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stats-load-error')), findsOneWidget);
    repository.listsFail = false;

    await tester.tap(find.byKey(const Key('stats-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stats-load-error')), findsNothing);
    expect(find.text('Aucune partie jouée pour l’instant'), findsOneWidget);
  });

  group('Players: a failing write says so and reads the list again', () {
    Future<void> pump(WidgetTester tester, PlayerCatalog catalog) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlayersScreen(catalog: catalog),
        ),
      );
      await tester.pumpAndSettle();
    }

    const failed = 'Action impossible. Réessayez.';

    testWidgets('remove', (tester) async {
      final catalog = _FlakyCatalog();
      final ana = await catalog.add('Ana');
      await pump(tester, catalog);
      await tester.tap(find.byKey(Key('player-row-${ana.id}')));
      await tester.pump();
      catalog.failNext = true;
      await tester.tap(find.byKey(const Key('players-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('players-remove-confirm')));
      await tester.pumpAndSettle();

      expect(find.text(failed), findsOneWidget);
      expect(find.byKey(Key('player-row-${ana.id}')), findsOneWidget);
    });

    testWidgets('restore', (tester) async {
      final catalog = _FlakyCatalog();
      final ana = await catalog.add('Ana');
      await catalog.markPlayed([ana]);
      await catalog.remove(ana);
      await pump(tester, catalog);
      await tester.tap(find.byKey(const Key('players-archived')));
      await tester.pumpAndSettle();
      catalog.failNext = true;
      await tester.tap(find.byKey(Key('player-restore-${ana.id}')));
      await tester.pumpAndSettle();

      expect(find.text(failed), findsOneWidget);
      expect(await catalog.archived(), [ana]);
    });

    testWidgets('link', (tester) async {
      final catalog = _FlakyCatalog();
      final fred = await catalog.add('Fred');
      final bobby = await catalog.add('Bobby');
      catalog.setFriend(fred, friend: true);
      await pump(tester, catalog);
      await tester.tap(find.byKey(Key('player-menu-${bobby.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('player-link-${bobby.id}')));
      await tester.pumpAndSettle();
      catalog.failNext = true;
      await tester.tap(find.byKey(Key('link-friend-${fred.id}')));
      await tester.pumpAndSettle();

      expect(find.text(failed), findsOneWidget);
      expect(await catalog.archived(), isEmpty);
      expect(find.byKey(Key('player-row-${bobby.id}')), findsOneWidget);
    });
  });
}
