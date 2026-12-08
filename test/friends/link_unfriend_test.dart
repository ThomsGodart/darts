import 'package:darts_points_counter/friends/in_memory_friends_gateway.dart';
import 'package:darts_points_counter/history/formatting.dart';
import 'package:darts_points_counter/l10n/app_localizations_en.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session/stats.dart' as stats;
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/storage/drift_sync_store.dart';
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
    sync = SyncEngine(DriftSyncStore(db), cloud, beforeSync: repository.flush);
  }

  final String account;
  final String _name;
  final InMemoryCloudStore cloud;
  final AppDatabase db;
  late final DriftPlayerCatalog catalog;
  late final DriftSessionRepository repository;
  late final SyncEngine sync;
  late Player own;

  Future<void> signIn() async {
    own = await catalog.add(_name);
    await sync.run(account, ownPlayerId: own.id);
    await cloud.claimOwnPlayer(own.id);
  }

  Future<void> joinAccount(Phone first) async {
    own = first.own;
    await sync.run(account, ownPlayerId: own.id);
  }

  Future<void> run() => sync.run(account, ownPlayerId: own.id);

  Future<Player?> named(String name) async => [
    for (final p in await catalog.active())
      if (p.name == name) p,
  ].firstOrNull;

  Future<void> play(List<Player> players) async {
    final session = await repository.create();
    session.startGame(players);
    for (final _ in players) {
      session.submitVisitTotal(60);
    }
    session.endSession();
    await repository.flush();
  }

  Future<StoredPlayer> row(String uid) =>
      (db.select(db.players)..where((p) => p.uid.equals(uid))).getSingle();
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

  setUp(() async {
    server = InMemoryServer();
    ana = Phone(server, 'ana', 'Ana');
    bob = Phone(server, 'bob', 'Bob');
    addTearDown(ana.db.close);
    addTearDown(bob.db.close);
    await ana.signIn();
    await bob.signIn();
  });

  group('Lier à un ami', () {
    test('archives the local player, syncs the link, and shares only the '
        'games played after it', () async {
      final old = await ana.catalog.add('Bobby');
      await ana.play([ana.own, old]);
      await befriend();
      final friend = (await ana.named('Bob'))!;

      await ana.catalog.link(old, friend);
      await ana.run();

      final row = await ana.row(old.id);
      expect(row.archived, isTrue);
      expect(row.linkedTo, friend.id);
      expect(ana.cloud.players[old.id]!.linkedTo, friend.id);
      // The old game is not shared; a new one with the friend is.
      await bob.run();
      expect(await bob.repository.played(), isEmpty);
      await ana.play([ana.own, friend]);
      await ana.run();
      await bob.run();
      expect(await bob.repository.played(), hasLength(1));
      expect(await ana.repository.played(), hasLength(2));
      expect((await bob.repository.played()).single.fromFriend, isTrue);
      expect(await bob.cloud.sharedSessions(), hasLength(1));
    });

    test('shows the old games under the friend on this account only, '
        'journals untouched', () async {
      final old = await ana.catalog.add('Bobby');
      await ana.play([ana.own, old]);
      await befriend();
      final friend = (await ana.named('Bob'))!;
      expect(
        stats
            .playedGames(await ana.repository.played())
            .expand((g) => g.game.players)
            .map((p) => p.id),
        contains(old.id),
      );

      await ana.catalog.link(old, friend);

      final ids = stats
          .playedGames(await ana.repository.played())
          .expand((g) => g.game.players)
          .map((p) => p.id);
      expect(ids, contains(friend.id));
      expect(ids, isNot(contains(old.id)));
      // The stored journal still names the old player.
      final stored = await ana.db.select(ana.db.sessionEvents).get();
      expect(stored.any((e) => e.payload.contains(old.id)), isTrue);
      expect(stored.any((e) => e.payload.contains(friend.id)), isFalse);
    });

    test('reaches the account\'s other devices', () async {
      final old = await ana.catalog.add('Bobby');
      await ana.play([ana.own, old]);
      await befriend();
      await ana.catalog.link(old, (await ana.named('Bob'))!);
      await ana.run();
      final ana2 = Phone(server, 'ana', 'Ana');
      addTearDown(ana2.db.close);
      await ana2.joinAccount(ana);

      expect((await ana2.row(old.id)).linkedTo, bob.own.id);
      expect((await ana2.row(old.id)).archived, isTrue);
    });

    test('is for a local player and a friend only', () async {
      final local = await ana.catalog.add('Bobby');
      final other = await ana.catalog.add('Carl');
      await befriend();
      final friend = (await ana.named('Bob'))!;

      expect(() => ana.catalog.link(local, other), throwsArgumentError);
      expect(() => ana.catalog.link(friend, friend), throwsArgumentError);
    });
  });

  group('Retirer un ami', () {
    test('the friend becomes a local player; the shared sessions stay and '
        'read "Partie de Bob"', () async {
      await befriend();
      await bob.play([bob.own, (await bob.named('Ana'))!]);
      await bob.run();
      await ana.run();

      await InMemoryFriendsGateway(ana.cloud).remove('bob');
      await ana.run();
      await bob.run();

      final bobRow = await ana.row(bob.own.id);
      expect(bobRow.friendAccount, isNull);
      expect(bobRow.archived, isFalse);
      expect(bobRow.name, 'Bob');
      expect((await ana.named('Bob'))!.isFriend, isFalse);
      expect((await bob.named('Ana'))!.isFriend, isFalse);
      // Kept on both sides, the label still names the recorder.
      final record = (await ana.repository.played()).single;
      expect(record.fromFriend, isTrue);
      expect(record.ownerName, 'Bob');
      expect(friendOwnerLabel(record, AppLocalizationsEn()), 'Bob’s session');
      // New games with the former friend are not shared.
      await bob.play([bob.own, (await bob.named('Ana'))!]);
      await bob.run();
      await ana.run();
      expect(await ana.repository.played(), hasLength(1));
    });

    test('a name now taken gets the first free suffix', () async {
      await ana.catalog.add('Bob');
      await befriend();

      await InMemoryFriendsGateway(ana.cloud).remove('bob');
      await ana.run();

      final row = await ana.row(bob.own.id);
      expect(row.name, 'Bob 2');
      expect(row.dirty, isTrue);
    });

    test('befriending again links the same row back', () async {
      await befriend();
      await InMemoryFriendsGateway(ana.cloud).remove('bob');
      await ana.run();
      await bob.cloud.requestFriend(await ana.cloud.myFriendCode());
      await ana.cloud.answerFriendRequest('bob', accept: true);
      await ana.run();

      final row = await ana.row(bob.own.id);
      expect(row.friendAccount, 'bob');
      expect(await ana.db.select(ana.db.players).get(), hasLength(2));
    });
  });

  group('the account of a friend deleted', () {
    test('the friend sees "Compte supprimé" on a new device too, and the '
        'games still count', () async {
      await befriend();
      await bob.play([bob.own, (await bob.named('Ana'))!]);
      await bob.run();
      await ana.run();

      await bob.cloud.deleteAccount();
      await ana.run();
      final ana2 = Phone(server, 'ana', 'Ana');
      addTearDown(ana2.db.close);
      await ana2.joinAccount(ana);

      for (final device in [ana, ana2]) {
        final record = (await device.repository.played()).single;
        expect(
          friendOwnerLabel(record, AppLocalizationsEn()),
          'Deleted account',
        );
        expect(stats.playedGames([record]), hasLength(1));
      }
      // The friend row is a local player now.
      expect((await ana.named('Bob'))!.isFriend, isFalse);
    });
  });

  group('the share list', () {
    test('a read that fails drops nothing', () async {
      await befriend();
      await bob.play([bob.own, (await bob.named('Ana'))!]);
      await bob.run();
      await ana.run();

      ana.cloud.failShares = true;
      await expectLater(ana.run(), throwsStateError);

      expect(await ana.db.select(ana.db.sessions).get(), hasLength(1));
      ana.cloud.failShares = false;
      await ana.run();
      expect(await ana.db.select(ana.db.sessions).get(), hasLength(1));
    });
  });
}
