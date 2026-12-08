import 'package:darts_points_counter/session/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../app_test_harness.dart';

/// Stores an ended session where Joueur 1 beats Joueur 2 at 40 double-out.
Future<void> playedSession(AppStorage storage) async {
  final players = await InMemoryPlayerCatalog(storage.players).active();
  final session = await InMemorySessionRepository(storage.sessions).create();
  session
    ..startGame(players, config: const X01Config(startScore: 40))
    ..submitVisitTotal(40, dartsAtCheckout: 1)
    ..endSession();
}

/// A session left open after one game was started.
Future<void> openSession(AppStorage storage) async {
  final players = await InMemoryPlayerCatalog(storage.players).active();
  final session = await InMemorySessionRepository(storage.sessions).create();
  session.startGame(players, config: const X01Config(startScore: 501));
}

Finder get _bar => find.byKey(const Key('main-navigation'));

void main() {
  testWidgets('the bar offers Jouer, Historique and Stats', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());

    expect(_bar, findsOneWidget);
    for (final label in ['Jouer', 'Historique', 'Stats']) {
      expect(
        find.descendant(of: _bar, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('each destination keeps its state when another is shown', (
    tester,
  ) async {
    final storage = await AppStorage.withTwoPlayers();
    await playedSession(storage);
    await pumpApp(tester, storage);

    // Stats: leave Joueur 2 out, then visit the other tabs.
    await tester.tap(find.descendant(of: _bar, matching: find.text('Stats')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stats-players')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 2'));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.text('Joueur 2'), findsNothing);

    await tester.tap(
      find.descendant(of: _bar, matching: find.text('Historique')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Joueur 1, Joueur 2 · 1 partie'), findsOneWidget);
    await tester.tap(find.descendant(of: _bar, matching: find.text('Stats')));
    await tester.pumpAndSettle();
    expect(find.text('Joueur 1'), findsOneWidget);
    expect(find.text('Joueur 2'), findsNothing);
  });

  testWidgets('the bar is hidden on the game screen', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester);

    expect(_bar, findsNothing);
  });

  testWidgets('back from Stats leads to Jouer, back from Jouer leaves', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await tester.tap(find.descendant(of: _bar, matching: find.text('Stats')));
    await tester.pumpAndSettle();
    expect(find.text('Statistiques'), findsOneWidget);

    // The first back stays in the app: the shell shows Jouer.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-new-session')), findsOneWidget);
    expect(_bar, findsOneWidget);

    // On Jouer, back is left to the system, which closes the app.
    expect(await tester.binding.handlePopRoute(), isFalse);
  });

  testWidgets('Historique shows what was played after a game ends', (
    tester,
  ) async {
    final storage = await AppStorage.withTwoPlayers();
    await pumpApp(tester, storage);
    await tester.tap(
      find.descendant(of: _bar, matching: find.text('Historique')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aucune session pour l’instant'), findsOneWidget);

    await playedSession(storage);
    await tester.tap(find.descendant(of: _bar, matching: find.text('Jouer')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: _bar, matching: find.text('Historique')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Joueur 1, Joueur 2 · 1 partie'), findsOneWidget);
  });

  group('the avatar menu', () {
    for (final tab in ['Jouer', 'Historique', 'Stats']) {
      testWidgets('is in the top bar of $tab', (tester) async {
        final storage = AppStorage();
        final rig = AccountRig(playerStorage: storage.players);
        rig.gateway.register('ana@example.com', 'secret-123');
        await rig.controller.signIn('ana@example.com', 'secret-123');
        await pumpApp(tester, storage, account: rig.controller);

        await tester.tap(find.descendant(of: _bar, matching: find.text(tab)));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('account-menu')), findsOneWidget);
      });

      testWidgets('is the last action of the top bar of $tab', (tester) async {
        final storage = await AppStorage.withTwoPlayers();
        await playedSession(storage);
        final rig = AccountRig(playerStorage: storage.players);
        rig.gateway.register('ana@example.com', 'secret-123');
        await rig.controller.signIn('ana@example.com', 'secret-123');
        await pumpApp(tester, storage, account: rig.controller);

        await tester.tap(find.descendant(of: _bar, matching: find.text(tab)));
        await tester.pumpAndSettle();
        final account = tester.getCenter(find.byKey(const Key('account-menu')));
        final others = find.descendant(
          of: find.byType(AppBar),
          matching: find.byWidgetPredicate(
            (w) => w is IconButton || w is PopupMenuButton,
          ),
        );
        for (final other in others.evaluate()) {
          final center = tester.getCenter(
            find.byElementPredicate((e) => e == other),
          );
          expect(center.dx, lessThanOrEqualTo(account.dx), reason: '$other');
        }
      });
    }
  });

  group('Jouer', () {
    testWidgets('offers the open session, and resumes it', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      await openSession(storage);
      await pumpApp(tester, storage);

      expect(find.byKey(const Key('home-resume-card')), findsOneWidget);
      expect(find.text('Session en cours'), findsOneWidget);
      expect(find.text('Joueur 1, Joueur 2 · 1 partie'), findsOneWidget);
      expect(find.byKey(const Key('home-first-launch')), findsNothing);

      await tester.tap(find.text('Reprendre'));
      await tester.pumpAndSettle();
      expect(find.text('501'), findsWidgets);
      expect(_bar, findsNothing);
    });

    testWidgets('lists the last three sessions and opens one', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      for (var i = 0; i < 4; i++) {
        await playedSession(storage);
      }
      await pumpApp(tester, storage);

      expect(find.text('Dernières sessions'), findsOneWidget);
      final rows = find.byWidgetPredicate(
        (w) => w.key.toString().startsWith("[<'home-recent-"),
      );
      expect(rows, findsNWidgets(3));
      expect(find.byKey(const Key('home-resume-card')), findsNothing);

      await tester.tap(rows.first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('session-stats')), findsOneWidget);
      expect(_bar, findsNothing);
    });
  });
}
