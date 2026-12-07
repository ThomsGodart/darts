import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/storage/drift_sync_store.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/helpers.dart';

const account = 'user-1';

/// One phone: its database, and a sync with [cloud].
class Device {
  Device(CloudStore cloud) : db = AppDatabase(NativeDatabase.memory()) {
    repository = DriftSessionRepository(db);
    catalog = DriftPlayerCatalog(db);
    sync = SyncEngine(DriftSyncStore(db), cloud, beforeSync: repository.flush);
  }

  final AppDatabase db;
  late final DriftSessionRepository repository;
  late final DriftPlayerCatalog catalog;
  late final SyncEngine sync;

  Future<void> run() => sync.run(account);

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

  /// Who played each session in the history, by id, newest first.
  Future<List<List<String>>> history() async => [
    for (final r in await repository.history())
      [for (final p in r.state.game!.players) p.id],
  ];
}

void main() {
  late InMemoryCloudStore cloud;
  late Device phone;
  late Device tablet;

  setUp(() {
    cloud = InMemoryCloudStore();
    phone = Device(cloud);
    tablet = Device(cloud);
    addTearDown(phone.db.close);
    addTearDown(tablet.db.close);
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

  test('signing out empties the device; a deleted account leaves its data '
      'to be uploaded again', () async {
    final ana = await phone.catalog.add('Ana');
    await phone.play([ana]);
    await phone.run();

    await phone.sync.markAllUnsynced();
    final changes = await DriftSyncStore(phone.db).takeChanges();
    expect(changes.players, hasLength(1));
    expect(changes.sessions, hasLength(1));

    await phone.sync.clear();
    expect(await phone.names(), isEmpty);
    expect(await phone.history(), isEmpty);
  });
}
