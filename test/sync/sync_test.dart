import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/storage/drift_sync_store.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';
import 'package:drift/drift.dart' show TableUpdateQuery, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/helpers.dart';

const account = 'user-1';

/// One phone: its database, and a sync with [cloud].
class Device {
  Device(CloudStore cloud, {DateTime Function()? now})
    : db = AppDatabase(NativeDatabase.memory()) {
    repository = DriftSessionRepository(db);
    catalog = DriftPlayerCatalog(db);
    sync = SyncEngine(
      DriftSyncStore(db, now: now),
      cloud,
      beforeSync: repository.flush,
    );
  }

  final AppDatabase db;
  late final DriftSessionRepository repository;
  late final DriftPlayerCatalog catalog;
  late final SyncEngine sync;

  /// [own] is the account's own player, when this device knows it.
  Future<void> run({String? own}) => sync.run(account, ownPlayerId: own);

  /// Plays and ends a session where [players] each score [score] once.
  Future<void> play(List<Player> players, {int score = 60}) async {
    final session = await repository.create();
    session.startGame(players);
    for (final _ in players) {
      session.submitVisitTotal(score);
    }
    session.endSession();
    await repository.flush();
  }

  Future<List<String>> names() async => [
    for (final p in await catalog.active()) p.name,
  ];

  /// Makes every session stored so far a day old: played long before
  /// signing in.
  Future<void> age() => db
      .update(db.sessions)
      .write(
        SessionsCompanion(
          createdAt: Value(DateTime.now().subtract(const Duration(days: 1))),
        ),
      );

  /// Who played each session in the history, by id, newest first.
  Future<List<List<String>>> history() async => [
    for (final r in await repository.history())
      [for (final p in r.state.game!.players) p.id],
  ];
}

void main() {
  late InMemoryServer server;
  late InMemoryCloudStore cloud;
  late Device phone;
  late Device tablet;

  setUp(() async {
    server = InMemoryServer();
    cloud = InMemoryCloudStore(server, account);
    phone = Device(cloud);
    tablet = Device(cloud);
    addTearDown(phone.db.close);
    addTearDown(tablet.db.close);
    // Both signed in before anything is played.
    await phone.run();
    await tablet.run();
  });

  test('games played before signing in stay on the device; games played '
      'since go to the account', () async {
    final device = Device(cloud);
    addTearDown(device.db.close);
    final ana = await device.catalog.add('Ana');
    await device.play([ana]);
    await device.age();
    await device.run();
    expect(cloud.sessions, isEmpty);
    expect(cloud.players, hasLength(1), reason: 'the account owns players');

    await device.play([ana]);
    await device.run();
    expect(cloud.sessions, hasLength(1));
  });

  test('signing out keeps the games played without the account', () async {
    final device = Device(cloud);
    addTearDown(device.db.close);
    final ana = await device.catalog.add('Ana');
    await device.play([ana]);
    await device.age();
    await device.run();
    await device.play([ana]);
    await device.run();

    await device.sync.clear();
    expect(await device.history(), hasLength(1));
    expect(await device.names(), isEmpty);
  });

  test(
    'a first sync uploads what the device played; another one gets it',
    () async {
      final ana = await phone.catalog.add('Ana');
      final bob = await phone.catalog.add('Bob');
      await phone.catalog.markPlayed([ana, bob]);
      await phone.play([ana, bob]);

      await phone.run();
      await tablet.run();

      expect(await tablet.names(), ['Ana', 'Bob']);
      expect(await tablet.history(), [
        [ana.id, bob.id],
      ]);
      final state = (await tablet.repository.history()).single.state;
      expect(state.x01!.scoreOf(ana).remaining, 441);
    },
  );

  test('what changes on one device after a sync reaches the other', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.run();
    await tablet.run();

    await tablet.catalog.rename(ana, 'Anna');
    await tablet.play([Player(id: ana.id, name: 'Anna')]);
    await tablet.run();
    await phone.run();

    expect(await phone.names(), ['Anna']);
    expect(await phone.history(), hasLength(1));
  });

  test('an avatar set on one device reaches the other', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.run();
    await tablet.run();

    await tablet.catalog.setAvatar(ana, icon: 'rocket', color: 'teal');
    await tablet.run();
    expect(cloud.players[ana.id]!.avatarIcon, 'rocket');
    await phone.run();

    final onPhone = (await phone.catalog.active()).single;
    expect([onPhone.avatarIcon, onPhone.avatarColor], ['rocket', 'teal']);

    await tablet.catalog.setAvatar(ana);
    await tablet.run();
    await phone.run();
    final reset = (await phone.catalog.active()).single;
    expect([reset.avatarIcon, reset.avatarColor], [null, null]);
  });

  test('setting an avatar marks the player to push', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.run();
    Future<bool> dirty() async =>
        (await phone.db.select(phone.db.players).getSingle()).dirty;
    expect(await dirty(), isFalse);

    await phone.catalog.setAvatar(ana, icon: 'dart', color: 'red');
    expect(await dirty(), isTrue);
  });

  test('a session deleted on one device leaves the other', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    await phone.run();
    await tablet.run();
    expect(await tablet.history(), hasLength(1));

    final record = (await phone.repository.history()).single;
    await phone.repository.delete(record.id);
    await phone.run();
    await tablet.run();

    expect(await tablet.history(), isEmpty);
    expect(cloud.sessions.values.single.deleted, isTrue);
  });

  test('archiving and restoring a player reach the other device', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.catalog.markPlayed([ana]);
    await phone.play([ana]);
    await phone.run();
    await tablet.run();

    await phone.catalog.remove(ana);
    await phone.run();
    expect(cloud.players[ana.id]!.archived, isTrue);
    await tablet.run();
    expect(await tablet.names(), isEmpty);
    expect(await tablet.catalog.archived(), [ana]);
    expect(await tablet.history(), hasLength(1));

    await tablet.catalog.restore(ana);
    await tablet.run();
    await phone.run();
    expect(await phone.names(), ['Ana']);
    expect(await phone.catalog.archived(), isEmpty);
  });

  test('a player removed before playing leaves the other device', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.run();
    await tablet.run();

    await phone.catalog.remove(ana);
    await phone.run();
    await tablet.run();

    expect(await tablet.names(), isEmpty);
  });

  test('offline, nothing is lost: the next sync pushes it', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    cloud.offline = true;
    await expectLater(phone.run(), throwsA(anything));

    cloud.offline = false;
    await phone.run();
    await tablet.run();
    expect(await tablet.history(), hasLength(1));
    expect(await tablet.names(), ['Ana']);
  });

  test('the same name added on two devices becomes one player', () async {
    final onPhone = await phone.catalog.add('Thomas');
    await phone.play([onPhone], score: 60);
    final onTablet = await tablet.catalog.add('thomas');
    await tablet.play([onTablet], score: 100);

    await phone.run();
    await tablet.run();
    await phone.run();
    await tablet.run();
    // The device that merged pushes the journals it renamed.
    await phone.run();
    await tablet.run();

    final kept = [onPhone.id, onTablet.id]..sort();
    for (final device in [phone, tablet]) {
      final players = await device.catalog.active();
      expect([for (final p in players) p.id], [kept.first]);
      expect(await device.history(), [
        [kept.first],
        [kept.first],
      ]);
    }
  });

  test('a session changed here is not overwritten by a pull', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    await phone.run();
    await tablet.run();

    final id = cloud.sessions.keys.single;
    cloud.sessions[id] = CloudSession(
      id: id,
      createdAt: cloud.sessions[id]!.createdAt,
      events: const [],
    );
    await tablet.repository.delete(
      (await tablet.repository.history()).single.id,
    );
    // Deleting is a local change: the tablet pushes it, the pull does not
    // bring the session back.
    await tablet.run();
    expect(await tablet.history(), isEmpty);
  });

  test('the session open on a device is not replaced by a pull', () async {
    final ana = await phone.catalog.add('Ana');
    final session = await phone.repository.create();
    session.startGame([ana]);
    await phone.run();

    final id = cloud.sessions.keys.single;
    cloud.sessions[id] = CloudSession(
      id: id,
      createdAt: cloud.sessions[id]!.createdAt,
      events: const [],
    );
    await cloud.pushSessions([cloud.sessions[id]!]);
    await phone.run();

    final resumed = await phone.repository.resumable();
    expect(resumed!.state.game, isNotNull);
  });

  test('a failed push does not mark the session as the account\'s, and a '
      'good one does', () async {
    final device = Device(cloud);
    addTearDown(device.db.close);
    await device.run();
    final ana = await device.catalog.add('Ana');
    await device.play([ana]);
    Future<StoredSession> row() =>
        device.db.select(device.db.sessions).getSingle();

    cloud.offline = true;
    await expectLater(device.run(), throwsStateError);
    expect((await row()).inAccount, isFalse);
    expect((await row()).dirty, isTrue);

    cloud.offline = false;
    await device.run();
    expect((await row()).inAccount, isTrue);
  });

  test('signing out empties the device of the account\'s games', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    await phone.run();

    await phone.sync.clear();
    expect(await phone.names(), isEmpty);
    expect(await phone.history(), isEmpty);
  });

  test('a deleted account\'s games stay on the device and do not go to the '
      'next account; its players do', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    await phone.run();

    await phone.sync.markAllUnsynced();
    final later = DriftSyncStore(
      phone.db,
      now: () => DateTime.now().add(const Duration(hours: 1)),
    );
    final changes = await later.takeChanges('user-2');
    expect(changes.players, hasLength(1));
    expect(changes.sessions, isEmpty);
  });

  group('the own player keeps its id', () {
    // Smaller and larger than any random id.
    const smallest = '00000000-0000-4000-8000-000000000000';
    const largest = 'ffffffff-ffff-4fff-8fff-ffffffffffff';

    Future<List<String>> ids(Device device) async => [
      for (final p in await device.catalog.active()) p.id,
    ];

    test('a player of the same name with a smaller id does not replace '
        'it', () async {
      final device = Device(cloud);
      addTearDown(device.db.close);
      await device.run();
      final own = await device.catalog.add('Ana');
      await cloud.pushPlayers([const CloudPlayer(id: smallest, name: 'ana')]);

      await device.run(own: own.id);
      expect(await ids(device), [own.id]);
    });

    test('the other one, whatever its id, merges into it, and its games '
        'follow', () async {
      final device = Device(cloud);
      addTearDown(device.db.close);
      await device.run();
      final other = await device.catalog.add('Ana');
      await device.play([other]);
      await cloud.pushPlayers([const CloudPlayer(id: largest, name: 'Ana')]);

      await device.run(own: largest);
      expect(await ids(device), [largest]);
      expect(await device.history(), [
        [largest],
      ]);
    });

    test('without an own player, the smaller id is still kept', () async {
      final device = Device(cloud);
      addTearDown(device.db.close);
      await device.run();
      final mine = await device.catalog.add('Ana');
      await cloud.pushPlayers([const CloudPlayer(id: smallest, name: 'Ana')]);

      await device.run();
      expect(await ids(device), [smallest]);
      expect(mine.id, isNot(smallest));
    });

    test('a friend row is never merged, into or away', () async {
      final device = Device(cloud);
      addTearDown(device.db.close);
      await device.run();
      // A real friendship: a friend gone from the server's list is released.
      const bobPlayer = '22222222-2222-4222-8222-222222222222';
      final me = await device.catalog.add('Moi');
      await device.run();
      await cloud.claimOwnPlayer(me.id);
      final bob = server.account('user-bob');
      await bob.pushPlayers([const CloudPlayer(id: bobPlayer, name: 'Bob')]);
      await bob.claimOwnPlayer(bobPlayer);
      await bob.requestFriend(await cloud.myFriendCode());
      await cloud.answerFriendRequest('user-bob', accept: true);
      await cloud.pushPlayers([const CloudPlayer(id: smallest, name: 'Bob')]);

      await device.run();
      expect(await ids(device), containsAll([bobPlayer, smallest]));
    });
  });

  test('a journal the server sends back with its keys reordered, as '
      'Postgres JSONB does, is not rewritten', () async {
    final jsonb = _JsonbCloud(cloud);
    final device = Device(jsonb);
    addTearDown(device.db.close);
    await device.run();
    final ana = await device.catalog.add('Ana');
    await device.play([ana]);
    await device.play([ana]);

    // The sync pulls back what it has just pushed.
    var writes = 0;
    final watching = device.db
        .tableUpdates(TableUpdateQuery.onTable(device.db.sessionEvents))
        .listen((_) => writes++);
    await device.run();
    await pumpEventQueue();
    await watching.cancel();
    expect(writes, 0);
  });
}

/// The server as Postgres keeps a journal: JSONB, whose objects come back
/// with their keys in its own order.
class _JsonbCloud implements CloudStore {
  _JsonbCloud(this._inner);

  final CloudStore _inner;

  static Object? _reordered(Object? value) => switch (value) {
    final Map<String, Object?> map => {
      for (final key in map.keys.toList().reversed) key: _reordered(map[key]),
    },
    final List<Object?> list => [for (final item in list) _reordered(item)],
    _ => value,
  };

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    final changes = await _inner.changesSince(cursor);
    return CloudChanges(
      players: changes.players,
      sessions: [
        for (final s in changes.sessions)
          CloudSession(
            id: s.id,
            createdAt: s.createdAt,
            deleted: s.deleted,
            ownerId: s.ownerId,
            events: [
              for (final e in s.events) _reordered(e)! as Map<String, Object?>,
            ],
          ),
      ],
      cursor: changes.cursor,
    );
  }

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) =>
      _inner.pushPlayers(players);

  @override
  Future<void> pushSessions(List<CloudSession> sessions) =>
      _inner.pushSessions(sessions);

  @override
  Future<void> deletePlayers(List<String> ids) => _inner.deletePlayers(ids);

  @override
  Future<void> deleteSessions(List<String> ids) => _inner.deleteSessions(ids);

  @override
  Future<void> claimOwnPlayer(String playerId) =>
      _inner.claimOwnPlayer(playerId);

  @override
  Future<List<CloudFriend>> friends() => _inner.friends();

  @override
  Future<List<CloudShare>> sharedSessions() => _inner.sharedSessions();

  @override
  Future<void> setHidden(String sessionId, bool hidden) =>
      _inner.setHidden(sessionId, hidden);
}
