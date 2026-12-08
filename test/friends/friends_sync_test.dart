import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_sync_store.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// One account on one phone: its database and its sync with the server.
class Phone {
  Phone(InMemoryServer server, this.account, String name)
    : cloud = server.account(account),
      db = AppDatabase(NativeDatabase.memory()) {
    catalog = DriftPlayerCatalog(db);
    sync = SyncEngine(DriftSyncStore(db), cloud);
    _name = name;
  }

  final String account;
  final InMemoryCloudStore cloud;
  final AppDatabase db;
  late final DriftPlayerCatalog catalog;
  late final SyncEngine sync;
  late final String _name;
  late Player own;

  /// Creates the own player, sends it and binds it, as signing in does.
  Future<void> signIn() async {
    own = await catalog.add(_name);
    await catalog.setAvatar(own, icon: 'dart', color: 'blue');
    await sync.run(account, ownPlayerId: own.id);
    await cloud.claimOwnPlayer(own.id);
  }

  Future<Player?> friendNamed(String name) async => [
    for (final p in await catalog.active())
      if (p.name == name) p,
  ].firstOrNull;
}

void main() {
  late InMemoryServer server;
  late Phone ana;
  late Phone bob;

  setUp(() async {
    server = InMemoryServer();
    ana = Phone(server, 'ana', 'Ana');
    bob = Phone(server, 'bob', 'Bob');
    addTearDown(ana.db.close);
    addTearDown(bob.db.close);
    await ana.signIn();
    await bob.signIn();
  });

  test('an accepted friend reaches both catalogs with the friend\'s own '
      'player id, name and avatar', () async {
    final code = await ana.cloud.myFriendCode();
    expect(await bob.cloud.requestFriend(code), 'sent');
    final request = (await ana.cloud.friendRequests()).single;
    await ana.cloud.answerFriendRequest(request.fromUser, accept: true);

    await ana.sync.run('ana', ownPlayerId: ana.own.id);
    await bob.sync.run('bob', ownPlayerId: bob.own.id);

    final bobForAna = await ana.friendNamed('Bob');
    expect(bobForAna!.id, bob.own.id);
    expect(bobForAna.isFriend, isTrue);
    expect(bobForAna.avatarIcon, 'dart');
    expect(bobForAna.avatarColor, 'blue');
    final anaForBob = await bob.friendNamed('Ana');
    expect(anaForBob!.id, ana.own.id);
    expect(anaForBob.isFriend, isTrue);
    // The own players are not friends.
    expect((await ana.friendNamed('Ana'))!.isFriend, isFalse);
  });

  test('a friend row never replaces the own player on the server', () async {
    final code = await ana.cloud.myFriendCode();
    await bob.cloud.requestFriend(code);
    await ana.cloud.answerFriendRequest(
      (await ana.cloud.friendRequests()).single.fromUser,
      accept: true,
    );
    await ana.sync.run('ana', ownPlayerId: ana.own.id);
    // A later change of the friend row (archived) is pushed under Ana.
    final bobForAna = (await ana.friendNamed('Bob'))!;
    await ana.catalog.markPlayed([bobForAna]);
    await ana.catalog.remove(bobForAna);
    await ana.sync.run('ana', ownPlayerId: ana.own.id);
    await bob.sync.run('bob', ownPlayerId: bob.own.id);

    expect(bob.cloud.players[bob.own.id]!.archived, isFalse);
    expect(ana.cloud.players[bob.own.id]!.archived, isTrue);
    expect(bob.cloud.boundPlayerId, bob.own.id);
  });

  test('a friend renamed by the friend is renamed at the next sync', () async {
    final code = await ana.cloud.myFriendCode();
    await bob.cloud.requestFriend(code);
    await ana.cloud.answerFriendRequest(
      (await ana.cloud.friendRequests()).single.fromUser,
      accept: true,
    );
    await ana.sync.run('ana', ownPlayerId: ana.own.id);
    await bob.catalog.rename(bob.own, 'Robert');
    await bob.sync.run('bob', ownPlayerId: bob.own.id);
    await ana.sync.run('ana', ownPlayerId: ana.own.id);

    expect(await ana.friendNamed('Robert'), isNotNull);
    expect(await ana.friendNamed('Bob'), isNull);
  });

  test('a friend who shares a name with a local player stays apart', () async {
    final local = await ana.catalog.add('Bob');
    final code = await ana.cloud.myFriendCode();
    await bob.cloud.requestFriend(code);
    await ana.cloud.answerFriendRequest(
      (await ana.cloud.friendRequests()).single.fromUser,
      accept: true,
    );
    await ana.sync.run('ana', ownPlayerId: ana.own.id);

    final bobs = [
      for (final p in await ana.catalog.active())
        if (p.name == 'Bob') p,
    ];
    expect(bobs.map((p) => p.id), containsAll([local.id, bob.own.id]));
    expect(bobs.where((p) => p.isFriend).single.id, bob.own.id);
  });
}
