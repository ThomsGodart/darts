import 'package:darts_points_counter/session/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

/// A repository holding friends' sessions next to the in-memory ones.
class _FriendRepository extends InMemorySessionRepository {
  _FriendRepository(super.storage, this.friends);

  final List<SessionRecord> friends;
  final hidden = <String>{};
  final deleted = <String>[];

  @override
  Future<List<SessionRecord>> played() async => [
    ...friends.where((r) => !hidden.contains(r.id)),
    ...await super.played(),
  ];

  @override
  Future<List<SessionRecord>> hiddenSessions() async => [
    ...friends.where((r) => hidden.contains(r.id)),
  ];

  @override
  Future<void> setHidden(String id, bool hide) async {
    hide ? hidden.add(id) : hidden.remove(id);
  }

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    return super.delete(id);
  }
}

SessionRecord _friendSession(
  String id, {
  String? ownerName,
  String? ownerAccount,
}) {
  const players = [Player(id: 'a', name: 'Ana'), Player(id: 'b', name: 'Bob')];
  final session = Session(InMemoryJournal())
    ..startGame(players, config: const X01Config(startScore: 40))
    ..submitVisitTotal(40, dartsAtCheckout: 1)
    ..endSession();
  return SessionRecord(
    id: id,
    createdAt: DateTime(2026, 12, 1, 20),
    state: session.state,
    fromFriend: true,
    ownerAccount: ownerAccount,
    ownerName: ownerName,
  );
}

Future<_FriendRepository> _pump(
  WidgetTester tester,
  List<SessionRecord> friends, {
  String locale = 'fr',
}) async {
  final storage = await AppStorage.withTwoPlayers();
  final repository = _FriendRepository(storage.sessions, friends);
  await pumpApp(tester, storage, repository: repository, locale: locale);
  await tester.tap(find.text(locale == 'fr' ? 'Historique' : 'History'));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('a friend\'s session says whose it is', (tester) async {
    await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
      _friendSession('f2'),
      _friendSession('f3', ownerAccount: 'gone-from-catalog'),
    ]);

    expect(find.textContaining('Partie de Bob'), findsOneWidget);
    expect(find.textContaining('Compte supprimé'), findsOneWidget);
    expect(find.textContaining('Partie d’un ami'), findsOneWidget);
  });

  testWidgets('in English', (tester) async {
    await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
      _friendSession('f2'),
    ], locale: 'en');

    expect(find.textContaining('Bob’s session'), findsOneWidget);
    expect(find.textContaining('Deleted account'), findsOneWidget);
  });

  testWidgets('its detail offers Masquer and no delete', (tester) async {
    final repository = await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
    ]);

    await tester.tap(find.byKey(const Key('history-f1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('session-owner')), findsOneWidget);
    expect(find.byTooltip('Supprimer la session'), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    await tester.tap(find.byKey(const Key('session-hide')));
    await tester.pumpAndSettle();

    expect(repository.hidden, {'f1'});
    expect(repository.deleted, isEmpty);
    expect(find.byKey(const Key('history-f1')), findsNothing);
    expect(find.text('Session masquée.'), findsOneWidget);
  });

  testWidgets('a long press hides it, never deletes it; Annuler takes it '
      'back', (tester) async {
    final repository = await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
    ]);

    await tester.longPress(find.byKey(const Key('history-f1')));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette session ?'), findsNothing);
    expect(repository.hidden, {'f1'});
    expect(find.byKey(const Key('history-f1')), findsNothing);

    await tester.tap(find.byKey(const Key('history-hide-undo')));
    await tester.pumpAndSettle();

    expect(repository.hidden, isEmpty);
    expect(find.byKey(const Key('history-f1')), findsOneWidget);
    expect(repository.deleted, isEmpty);
  });

  testWidgets('hidden sessions are listed at the bottom, to show again', (
    tester,
  ) async {
    final repository = await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
    ]);
    expect(find.byKey(const Key('history-hidden-entry')), findsNothing);
    await tester.longPress(find.byKey(const Key('history-f1')));
    await tester.pumpAndSettle();

    expect(find.text('Sessions masquées (1)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('history-hidden-entry')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Afficher'));
    await tester.pumpAndSettle();

    expect(repository.hidden, isEmpty);
    expect(find.byKey(const Key('history-f1')), findsOneWidget);
    expect(find.byKey(const Key('history-hidden-entry')), findsNothing);
  });

  testWidgets('Tout effacer leaves a friend\'s session', (tester) async {
    final repository = await _pump(tester, [
      _friendSession('f1', ownerName: 'Bob', ownerAccount: 'bob'),
    ]);
    // Nothing of mine to erase: no menu.
    expect(find.byKey(const Key('history-menu')), findsNothing);
    expect(repository.deleted, isEmpty);
  });
}
