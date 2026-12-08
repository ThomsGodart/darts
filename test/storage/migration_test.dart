import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/storage/drift_settings_store.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/helpers.dart';

void main() {
  test(
    'a v1 database (before players) upgrades and keeps its sessions',
    () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            // Schema as shipped with ticket 07.
            raw.execute('''
            CREATE TABLE soirees (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
            CREATE TABLE soiree_events (
              soiree_id INTEGER NOT NULL REFERENCES soirees (id),
              seq INTEGER NOT NULL,
              type TEXT NOT NULL,
              payload TEXT NOT NULL,
              recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              PRIMARY KEY (soiree_id, seq)
            );
            INSERT INTO soirees (id) VALUES (1);
            INSERT INTO soiree_events (soiree_id, seq, type, payload) VALUES
              (1, 0, 'game_started', '{"players":[{"id":"alice","name":"Alice"},{"id":"bob","name":"Bob"}],"startScore":501,"outRule":"double"}'),
              (1, 1, 'visit_total_submitted', '{"score":60,"darts":3}');
          ''');
            raw.userVersion = 1;
          },
        ),
      );
      addTearDown(database.close);

      final resumed = await DriftSessionRepository(database).resumable();
      expect(resumed!.state.x01!.scoreOf(alice).remaining, 441);

      final catalog = DriftPlayerCatalog(database);
      await catalog.add('Ana');
      expect([for (final p in await catalog.active()) p.name], ['Ana']);
    },
  );

  test(
    'a v2 database (French table names) upgrades to sessions, events kept',
    () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            // Schema as shipped with ticket 08.
            raw.execute('''
            CREATE TABLE soirees (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
            CREATE TABLE soiree_events (
              soiree_id INTEGER NOT NULL REFERENCES soirees (id),
              seq INTEGER NOT NULL,
              type TEXT NOT NULL,
              payload TEXT NOT NULL,
              recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              PRIMARY KEY (soiree_id, seq)
            );
            CREATE TABLE players (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
              has_played INTEGER NOT NULL DEFAULT 0 CHECK (has_played IN (0, 1))
            );
            INSERT INTO players (id, name, has_played) VALUES (1, 'Ana', 1);
            INSERT INTO soirees (id) VALUES (1);
            INSERT INTO soiree_events (soiree_id, seq, type, payload) VALUES
              (1, 0, 'game_started', '{"players":[{"id":"1","name":"Ana"}],"startScore":40,"outRule":"double"}'),
              (1, 1, 'visit_total_submitted', '{"score":40,"darts":1}'),
              (1, 2, 'soiree_ended', '{}');
          ''');
            raw.userVersion = 2;
          },
        ),
      );
      addTearDown(database.close);

      final history = await DriftSessionRepository(database).history();
      expect(history.single.state.isEnded, isTrue);
      expect(history.single.state.x01!.winner!.name, 'Ana');

      final players = await DriftPlayerCatalog(database).active();
      expect([for (final p in players) p.name], ['Ana']);
    },
  );

  test('a v3 database (before settings) upgrades and can keep them', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // Schema as shipped in 1.0.0.
          raw.execute('''
            CREATE TABLE sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
            CREATE TABLE session_events (
              session_id INTEGER NOT NULL REFERENCES sessions (id),
              seq INTEGER NOT NULL,
              type TEXT NOT NULL,
              payload TEXT NOT NULL,
              recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              PRIMARY KEY (session_id, seq)
            );
            CREATE TABLE players (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
              has_played INTEGER NOT NULL DEFAULT 0 CHECK (has_played IN (0, 1))
            );
            INSERT INTO players (id, name, has_played) VALUES (1, 'Ana', 1);
          ''');
          raw.userVersion = 3;
        },
      ),
    );
    addTearDown(database.close);

    final store = DriftSettingsStore(database);
    expect(await store.readBool('portraitLock'), isNull);
    await store.writeBool('portraitLock', value: true);
    expect(await store.readBool('portraitLock'), isTrue);

    final players = await DriftPlayerCatalog(database).active();
    expect([for (final p in players) p.name], ['Ana']);
  });

  test(
    'a v4 database gets universal ids: players keep their games and stats',
    () async {
      final database = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            // Schema as shipped with 1.0.0 and settings.
            raw.execute('''
            CREATE TABLE sessions (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER))
            );
            CREATE TABLE session_events (
              session_id INTEGER NOT NULL REFERENCES sessions (id),
              seq INTEGER NOT NULL,
              type TEXT NOT NULL,
              payload TEXT NOT NULL,
              recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
              PRIMARY KEY (session_id, seq)
            );
            CREATE TABLE players (
              id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
              has_played INTEGER NOT NULL DEFAULT 0 CHECK (has_played IN (0, 1))
            );
            CREATE TABLE settings (
              "key" TEXT NOT NULL PRIMARY KEY,
              value TEXT NOT NULL
            );
            INSERT INTO players (id, name, has_played) VALUES (1, 'Ana', 1), (2, 'Bob', 1);
            INSERT INTO sessions (id) VALUES (1);
            INSERT INTO session_events (session_id, seq, type, payload) VALUES
              (1, 0, 'game_started', '{"players":[{"id":"1","name":"Ana"},{"id":"team:1+2","name":"Ana & Bob","members":[{"id":"1","name":"Ana"},{"id":"2","name":"Bob"}]},{"id":"bot:60","name":"Bot 60","botAverage":60}],"startScore":501,"outRule":"double"}'),
              (1, 1, 'visit_total_submitted', '{"score":60,"darts":3}');
          ''');
            raw.userVersion = 4;
          },
        ),
      );
      addTearDown(database.close);

      final catalog = await DriftPlayerCatalog(database).active();
      final ana = catalog.firstWhere((p) => p.name == 'Ana');
      final bob = catalog.firstWhere((p) => p.name == 'Bob');
      expect(ana.id, matches(_uuid));
      expect(bob.id, matches(_uuid));

      final resumed = await DriftSessionRepository(database).resumable();
      final players = resumed!.state.game!.players;
      expect(players[0].id, ana.id);
      expect([for (final m in players[1].members) m.id], [ana.id, bob.id]);
      expect(players[1].id, 'team:${ana.id}+${bob.id}');
      expect(players[2].id, 'bot:60');
      expect(resumed.state.x01!.scoreOf(players[0]).remaining, 441);

      final session = await database.select(database.sessions).getSingle();
      expect(session.uid, matches(_uuid));
      expect(session.dirty, isTrue, reason: 'not uploaded to any account');
    },
  );

  test('a v5 database marks the sessions an account already holds', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // Schema as shipped with accounts.
          raw.execute('''
          CREATE TABLE sessions (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            uid TEXT NULL,
            dirty INTEGER NOT NULL DEFAULT 1 CHECK (dirty IN (0, 1))
          );
          CREATE TABLE session_events (
            session_id INTEGER NOT NULL REFERENCES sessions (id),
            seq INTEGER NOT NULL,
            type TEXT NOT NULL,
            payload TEXT NOT NULL,
            recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            PRIMARY KEY (session_id, seq)
          );
          CREATE TABLE players (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
            has_played INTEGER NOT NULL DEFAULT 0 CHECK (has_played IN (0, 1)),
            uid TEXT NULL,
            dirty INTEGER NOT NULL DEFAULT 1 CHECK (dirty IN (0, 1))
          );
          CREATE TABLE settings ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
          CREATE TABLE sync_deletions (uid TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL);
          INSERT INTO sessions (id, uid, dirty) VALUES (1, 'pushed', 0), (2, 'not-pushed', 1);
          INSERT INTO settings ("key", value) VALUES ('sync.cursor.user-1', '7');
        ''');
          raw.userVersion = 5;
        },
      ),
    );
    addTearDown(database.close);

    final sessions = {
      for (final s in await database.select(database.sessions).get())
        s.uid: s.inAccount,
    };
    expect(sessions, {'pushed': true, 'not-pushed': false});
  });

  test('a v6 database gets the v1.6 columns and keeps its rows', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          // Schema as shipped with accounts and in_account.
          raw.execute('''
          CREATE TABLE sessions (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            uid TEXT NULL,
            dirty INTEGER NOT NULL DEFAULT 1 CHECK (dirty IN (0, 1)),
            in_account INTEGER NOT NULL DEFAULT 0 CHECK (in_account IN (0, 1))
          );
          CREATE TABLE session_events (
            session_id INTEGER NOT NULL REFERENCES sessions (id),
            seq INTEGER NOT NULL,
            type TEXT NOT NULL,
            payload TEXT NOT NULL,
            recorded_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)),
            PRIMARY KEY (session_id, seq)
          );
          CREATE TABLE players (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            archived INTEGER NOT NULL DEFAULT 0 CHECK (archived IN (0, 1)),
            has_played INTEGER NOT NULL DEFAULT 0 CHECK (has_played IN (0, 1)),
            uid TEXT NULL,
            dirty INTEGER NOT NULL DEFAULT 1 CHECK (dirty IN (0, 1))
          );
          CREATE TABLE settings ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
          CREATE TABLE sync_deletions (uid TEXT NOT NULL PRIMARY KEY, kind TEXT NOT NULL);
          INSERT INTO players (id, name, has_played, uid, dirty) VALUES (1, 'Ana', 1, 'ana-uid', 0);
          INSERT INTO sessions (id, uid, dirty, in_account) VALUES (1, 'pushed', 0, 1);
        ''');
          raw.userVersion = 6;
        },
      ),
    );
    addTearDown(database.close);
    await expectV7Columns(database);

    final ana = (await DriftPlayerCatalog(database).active()).single;
    expect([ana.id, ana.name], ['ana-uid', 'Ana']);
    final session = await database.select(database.sessions).getSingle();
    expect(
      [session.uid, session.dirty, session.inAccount],
      ['pushed', false, true],
    );
  });
}

/// Every v1.6 column exists, and the rows already there get the defaults.
Future<void> expectV7Columns(AppDatabase db) async {
  Future<Set<String>> columns(String table) async => {
    for (final row
        in await db.customSelect("PRAGMA table_info('$table')").get())
      row.read<String>('name'),
  };
  expect(
    await columns('players'),
    containsAll(['avatar_icon', 'avatar_color', 'friend_account', 'linked_to']),
  );
  expect(
    await columns('sessions'),
    containsAll(['from_friend', 'owner_account', 'hidden']),
  );
  for (final p in await db.select(db.players).get()) {
    expect([
      p.avatarIcon,
      p.avatarColor,
      p.friendAccount,
      p.linkedTo,
    ], everyElement(isNull));
  }
  for (final s in await db.select(db.sessions).get()) {
    expect([s.fromFriend, s.hidden], [false, false]);
    expect(s.ownerAccount, isNull);
  }
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);
