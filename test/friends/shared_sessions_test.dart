import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session/stats.dart' as stats;
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/storage/drift_sync_store.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// One device of one account: its database and its sync with the server.
class Phone {
  Phone(InMemoryServer server, this.account, this._name)
    : cloud = server.account(account),
      db = AppDatabase(NativeDatabase.memory()) {
    catalog = DriftPlayerCatalog(db);
    repository = DriftSessionRepository(db);
    store = DriftSyncStore(db);
    sync = SyncEngine(store, cloud, beforeSync: repository.flush);
  }

  final String account;
  final String _name;
  final InMemoryCloudStore cloud;
  final AppDatabase db;
  late final DriftPlayerCatalog catalog;
  late final DriftSessionRepository repository;
  late final DriftSyncStore store;
  late final SyncEngine sync;
  late Player own;

  /// Creates the own player, sends it and binds it, as signing in does.
  Future<void> signIn() async {
    own = await catalog.add(_name);
    await sync.run(account, ownPlayerId: own.id);
    await cloud.claimOwnPlayer(own.id);
  }

  /// A second device of the same account: it learns the own player by
  /// pulling it.
  Future<void> joinAccount(Phone first) async {
    own = first.own;
    await sync.run(account, ownPlayerId: own.id);
  }

  Future<void> run() => sync.run(account, ownPlayerId: own.id);

  Future<Player> friendNamed(String name) async => [
    for (final p in await catalog.active())
      if (p.name == name) p,
  ].single;

  /// Plays a session of [players]; ended unless [end] is false.
  Future<void> play(List<Player> players, {bool end = true}) async {
    final session = await repository.create();
    session.startGame(players);
    for (final _ in players) {
      session.submitVisitTotal(60);
    }
    if (end) session.endSession();
    await repository.flush();
  }

  Future<List<SessionRecord>> history() => repository.history();

  Future<List<StoredSession>> rows() => db.select(db.sessions).get();
}

void main() {
  late InMemoryServer server;
  late Phone ana;
  late Phone bob;

  Future<void> befriend() async {
    final code = await ana.cloud.myFriendCode();
    await bob.cloud.requestFriend(code);
    await ana.cloud.answerFriendRequest(
      (await ana.cloud.friendRequests()).single.fromUser,
      accept: true,
    );
    await ana.run();
    await bob.run();
  }

  /// Bob records a session with Ana, and sends it.
  Future<void> bobPlaysWithAna({bool end = true}) async {
    await bob.play([bob.own, await bob.friendNamed('Ana')], end: end);
    await bob.run();
  }

  setUp(() async {
    server = InMemoryServer();
    ana = Phone(server, 'ana', 'Ana');
    bob = Phone(server, 'bob', 'Bob');
    addTearDown(ana.db.close);
    addTearDown(bob.db.close);
    await ana.signIn();
    await bob.signIn();
  });

  group('a session a friend recorded', () {
    test('reaches the other player read-only, named after its owner', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();

      final record = (await ana.history()).single;
      expect(record.fromFriend, isTrue);
      expect(record.ownerAccount, 'bob');
      expect(record.ownerName, 'Bob');
      final row = (await ana.rows()).single;
      expect(row.fromFriend, isTrue);
      expect(row.inAccount, isTrue);
      expect(row.dirty, isFalse);
      // Bob's own history is untouched.
      expect((await bob.history()).single.fromFriend, isFalse);
    });

    test('counts in the stats of the player it names', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();

      final games = stats.playedGames(await ana.repository.played());
      expect(games, hasLength(1));
      // My own player id is the one in the friend's journal.
      expect([
        for (final p in games.single.game.players) p.id,
      ], contains(ana.own.id));
    });

    test('is never pushed back, nor resumed, nor deleted', () async {
      await befriend();
      await bobPlaysWithAna(end: false);
      await ana.run();

      expect(ana.cloud.sessions, isEmpty);
      final taken = await ana.store.takeChanges('ana');
      expect(taken.sessions, isEmpty);
      expect(taken.deletedSessions, isEmpty);
      // The open session of a friend is nothing to resume or to add to.
      expect(await ana.repository.resumable(), isNull);
      expect(await ana.repository.latest(), isNull);
      final id = (await ana.repository.played()).single.id;
      await expectLater(ana.repository.delete(id), throwsStateError);
      await ana.repository.deleteHistory();
      expect(await ana.rows(), hasLength(1));
      expect(await ana.db.select(ana.db.syncDeletions).get(), isEmpty);
    });

    test('does not hide the open session of the account', () async {
      await befriend();
      await ana.play([ana.own], end: false);
      await bobPlaysWithAna();
      await ana.run();

      final open = await ana.repository.resumable();
      expect(open, isNotNull);
      expect(open!.state.players.map((p) => p.id), [ana.own.id]);
      // A friend's session newer than the open one does not end it on pull.
      await bobPlaysWithAna();
      await ana.run();
      expect(await ana.repository.resumable(), isNotNull);
    });

    test('before the friendship, is not shared', () async {
      final local = await bob.catalog.add('Ana');
      await bob.play([bob.own, local]);
      await bob.run();
      await befriend();
      await ana.run();

      expect(await ana.history(), isEmpty);
    });

    test('is replaced by the owner\'s corrections, dropped on deletion, '
        'without telling the server', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();
      final before = (await ana.history()).single.state.games.single;

      final session = (await bob.repository.latest())!;
      session.rewrite(session.events.length - 1, const []);
      await bob.repository.flush();
      await bob.run();
      await ana.run();
      final after = (await ana.history()).single.state.games.single;
      expect(after.isFinished, before.isFinished);
      expect((await ana.rows()), hasLength(1));

      await bob.repository.delete((await bob.repository.played()).single.id);
      await bob.run();
      await ana.run();
      expect(await ana.rows(), isEmpty);
      expect(await ana.db.select(ana.db.syncDeletions).get(), isEmpty);
      expect(server.account('bob').sessions.values.single.deleted, isTrue);
    });

    test('is dropped when no longer in the shares', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();

      await ana.store.applyShares(const []);

      expect(await ana.rows(), isEmpty);
      expect(await ana.db.select(ana.db.sessionEvents).get(), isEmpty);
    });
  });

  group('whose a pulled session is', () {
    CloudSession remote(String? owner) => CloudSession(
      id: 'session-1',
      createdAt: DateTime(2026, 12, 1),
      events: const [],
      ownerId: owner,
    );

    test('mine only when I own it', () async {
      await ana.store.applySessions([remote('ana')], accountId: 'ana');
      var row = (await ana.rows()).single;
      expect(row.fromFriend, isFalse);
      expect(row.ownerAccount, isNull);
    });

    test('a friend\'s whatever way it came, or nobody\'s', () async {
      await ana.store.applySessions([remote('bob')], accountId: 'ana');
      var row = (await ana.rows()).single;
      expect(row.fromFriend, isTrue);
      expect(row.ownerAccount, 'bob');
      expect(row.dirty, isFalse);

      // Its owner deletes the account: still a friend's, with no owner.
      await ana.store.applySessions([remote(null)], accountId: 'ana');
      row = (await ana.rows()).single;
      expect(row.fromFriend, isTrue);
      expect(row.ownerAccount, isNull);
    });

    test('never changes side', () async {
      await ana.store.applySessions([remote('ana')], accountId: 'ana');
      await ana.store.applySessions([remote('bob')], accountId: 'ana');
      expect((await ana.rows()).single.fromFriend, isFalse);
    });
  });

  group('hiding', () {
    test('goes to the account\'s other devices, not to the friend', () async {
      await befriend();
      await bobPlaysWithAna();
      final ana2 = Phone(server, 'ana', 'Ana');
      addTearDown(ana2.db.close);
      await ana.run();
      await ana2.joinAccount(ana);
      expect(await ana2.history(), hasLength(1));

      final id = (await ana.history()).single.id;
      await ana.repository.setHidden(id, true);
      expect(await ana.history(), isEmpty);
      expect(await ana.repository.hiddenSessions(), hasLength(1));
      // Hidden sessions leave the stats too.
      expect(stats.playedGames(await ana.repository.played()), isEmpty);
      await ana.run();
      await ana2.run();

      expect(await ana2.history(), isEmpty);
      expect(await ana2.repository.hiddenSessions(), hasLength(1));
      expect(await bob.history(), hasLength(1));

      // Shown again, everywhere.
      await ana2.repository.setHidden(
        (await ana2.repository.hiddenSessions()).single.id,
        false,
      );
      await ana2.run();
      await ana.run();
      expect(await ana.history(), hasLength(1));
    });

    test('offline waits for the next sync', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();
      await ana.repository.setHidden((await ana.history()).single.id, true);

      ana.cloud.offline = true;
      await expectLater(ana.run(), throwsStateError);
      expect((await ana.rows()).single.dirty, isTrue);
      expect(await ana.repository.hiddenSessions(), hasLength(1));

      ana.cloud.offline = false;
      await ana.run();
      expect((await ana.rows()).single.dirty, isFalse);
      expect((await ana.cloud.sharedSessions()).single.hidden, isTrue);
      expect(await ana.history(), isEmpty);
    });

    test('a flag changed here and not pushed is kept at a pull', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();
      await ana.repository.setHidden((await ana.history()).single.id, true);

      await ana.store.applyShares(await ana.cloud.sharedSessions());

      expect(await ana.history(), isEmpty);
    });

    test('is refused for a session that is not a friend\'s', () async {
      await ana.play([ana.own]);
      await expectLater(
        ana.repository.setHidden((await ana.history()).single.id, true),
        throwsStateError,
      );
    });
  });

  group('when the friendship or the account ends', () {
    test('unfriending keeps the sessions already shared', () async {
      await befriend();
      await bobPlaysWithAna();
      await bob.cloud.removeFriend('ana');
      await ana.run();

      expect(await ana.history(), hasLength(1));
      // Later sessions are not shared.
      await bob.play([bob.own, await bob.friendNamed('Ana')]);
      await bob.run();
      await ana.run();
      expect(await ana.history(), hasLength(1));
    });

    test(
      'the owner deleting the account leaves it readable, ownerless',
      () async {
        await befriend();
        await bobPlaysWithAna();
        await ana.run();
        final ana2 = Phone(server, 'ana', 'Ana');
        addTearDown(ana2.db.close);

        await bob.cloud.deleteAccount();
        await ana.run();
        // A new device gets it too.
        await ana2.joinAccount(ana);

        for (final device in [ana, ana2]) {
          final record = (await device.history()).single;
          expect(record.fromFriend, isTrue);
          expect(record.ownerAccount, isNull);
          expect(record.ownerName, isNull);
          expect(record.state.games, hasLength(1));
        }
      },
    );

    test('signing out removes them, with the account\'s data', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();
      await ana.play([ana.own]);
      await ana.run();

      await ana.sync.clear();

      expect(await ana.rows(), isEmpty);
      expect(await ana.db.select(ana.db.sessionEvents).get(), isEmpty);
    });

    test('the account being gone removes them, not the own sessions', () async {
      await befriend();
      await bobPlaysWithAna();
      await ana.run();
      await ana.play([ana.own]);
      await ana.run();

      await ana.sync.markAllUnsynced();

      final rows = await ana.rows();
      expect(rows, hasLength(1));
      expect(rows.single.fromFriend, isFalse);
    });
  });
}
