import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../session/event_codec.dart';
import '../session/player_ids.dart';
import 'uuid.dart';

part 'app_database.g.dart';

@DataClassName('StoredSession')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// The session's id on every device of an account. Every row has one;
  /// the column is nullable only so that migration 5 could add it.
  TextColumn get uid => text().nullable()();

  /// Changed since it was last pushed to an account.
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  /// Held by the signed-in account: pushed to it, or pulled from it. A
  /// session played before signing in stays on the device only.
  BoolColumn get inAccount => boolean().withDefault(const Constant(false))();

  /// Recorded by a friend: read-only, never pushed from here (docs/adr/0012).
  BoolColumn get fromFriend => boolean().withDefault(const Constant(false))();

  /// The friend's account that recorded it; null for my own sessions.
  TextColumn get ownerAccount => text().nullable()();

  /// A friend's session I hid from my history and stats.
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
}

/// The journal of each session: one row per event, in order.
@DataClassName('StoredEvent')
class SessionEvents extends Table {
  IntColumn get sessionId => integer().references(Sessions, #id)();

  /// Position of the event in its session's journal, from 0.
  IntColumn get seq => integer()();
  TextColumn get type => text()();

  /// The event's fields as JSON.
  TextColumn get payload => text()();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {sessionId, seq};
}

/// The player catalog.
@DataClassName('StoredPlayer')
class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  BoolColumn get hasPlayed => boolean().withDefault(const Constant(false))();

  /// The player's id in journals and on every device of an account. Every
  /// row has one; nullable only so that migration 5 could add it.
  TextColumn get uid => text().nullable()();

  /// Changed since it was last pushed to an account.
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  /// Ids of the avatar's icon and colour (docs/adr/0013); null: the default
  /// drawn from [uid].
  TextColumn get avatarIcon => text().nullable()();
  TextColumn get avatarColor => text().nullable()();

  /// The friend's account when this player is a friend; never typed in.
  TextColumn get friendAccount => text().nullable()();

  /// The friend this archived player's old games are shown under.
  TextColumn get linkedTo => text().nullable()();
}

/// Prefix of the settings that keep, per former friend's account, the id of
/// that friend's own player: `friend.player.<account>` is the player whose
/// name still labels the sessions that account recorded.
const friendPlayerKeyPrefix = 'friend.player.';

/// The app's settings, one row per key.
@DataClassName('StoredSetting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Sessions and players deleted here, until an account is told.
@DataClassName('StoredDeletion')
class SyncDeletions extends Table {
  TextColumn get uid => text()();

  /// `session` or `player`.
  TextColumn get kind => text()();

  @override
  Set<Column<Object>> get primaryKey => {uid};
}

@DriftDatabase(
  tables: [Sessions, SessionEvents, Players, Settings, SyncDeletions],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The app's database file on the device.
  factory AppDatabase.onDevice() => AppDatabase(
    driftDatabase(
      name: 'darts',
      // In a browser, SQLite is a WebAssembly module run by a worker: both
      // files sit in `web/`, at the versions of the sqlite3 and drift
      // packages (see the README).
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createUidIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(players);
      if (from < 3) {
        // The domain was renamed from "soirée" to "session".
        await customStatement('ALTER TABLE soirees RENAME TO sessions');
        await customStatement(
          'ALTER TABLE soiree_events RENAME TO session_events',
        );
        await customStatement(
          'ALTER TABLE session_events RENAME COLUMN soiree_id TO session_id',
        );
        await customStatement(
          "UPDATE session_events SET type = 'session_ended' "
          "WHERE type = 'soiree_ended'",
        );
      }
      if (from < 4) await m.createTable(settings);
      if (from < 5) {
        // Universal ids, for accounts (docs/adr/0008).
        await m.addColumn(sessions, sessions.uid);
        await m.addColumn(sessions, sessions.dirty);
        // Migration 6's column, here already: reading sessions below
        // reads every column of the current schema.
        await m.addColumn(sessions, sessions.inAccount);
        // Migration 7's columns, here already, for the same reason.
        await _addFriendSessionColumns(m);
        if (from >= 2) {
          await m.addColumn(players, players.uid);
          await m.addColumn(players, players.dirty);
          await _addAvatarColumns(m);
        }
        await m.createTable(syncDeletions);
        await _giveUniversalIds();
        await _createUidIndexes();
      }
      if (from < 6) {
        // Only the games played while signed in belong to the account.
        if (from == 5) await m.addColumn(sessions, sessions.inAccount);
        // A device that has synced holds sessions the account has too.
        await customStatement(
          'UPDATE sessions SET in_account = 1 WHERE dirty = 0 AND EXISTS '
          "(SELECT 1 FROM settings WHERE key LIKE 'sync.cursor.%')",
        );
      }
      if (from >= 5 && from < 7) {
        // Avatars, friends, friends' sessions. An older base got them in
        // the blocks above.
        await _addFriendSessionColumns(m);
        await _addAvatarColumns(m);
      }
    },
  );

  Future<void> _addFriendSessionColumns(Migrator m) async {
    await m.addColumn(sessions, sessions.fromFriend);
    await m.addColumn(sessions, sessions.ownerAccount);
    await m.addColumn(sessions, sessions.hidden);
  }

  Future<void> _addAvatarColumns(Migrator m) async {
    await m.addColumn(players, players.avatarIcon);
    await m.addColumn(players, players.avatarColor);
    await m.addColumn(players, players.friendAccount);
    await m.addColumn(players, players.linkedTo);
  }

  Future<void> _createUidIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS sessions_uid ON sessions (uid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS players_uid ON players (uid)',
    );
  }

  /// Gives every session and player a UUID, and names each player in the
  /// journals by theirs: the same player then has the same id on every
  /// device of an account.
  Future<void> _giveUniversalIds() async {
    for (final session in await select(sessions).get()) {
      await (update(sessions)..where((s) => s.id.equals(session.id))).write(
        SessionsCompanion(uid: Value(newUuid())),
      );
    }
    final ids = <String, String>{};
    for (final player in await select(players).get()) {
      final uid = newUuid();
      ids['${player.id}'] = uid;
      await (update(players)..where((p) => p.id.equals(player.id))).write(
        PlayersCompanion(uid: Value(uid)),
      );
    }
    await rewritePlayerIds(ids);
  }

  /// Renames the players keyed in [ids] in every stored journal; returns
  /// the ids of the sessions whose journal changed.
  Future<Set<int>> rewritePlayerIds(Map<String, String> ids) async {
    final changed = <int>{};
    if (ids.isEmpty) return changed;
    final starts = await (select(
      sessionEvents,
    )..where((e) => e.type.equals(EventTypes.gameStarted))).get();
    for (final row in starts) {
      final event = decodeEvent(
        row.type,
        jsonDecode(row.payload) as Map<String, Object?>,
      );
      final payload = jsonEncode(
        encodeEvent(withPlayerIds(event, ids)).payload,
      );
      if (payload == jsonEncode(encodeEvent(event).payload)) continue;
      changed.add(row.sessionId);
      await (update(sessionEvents)..where(
            (e) => e.sessionId.equals(row.sessionId) & e.seq.equals(row.seq),
          ))
          .write(SessionEventsCompanion(payload: Value(payload)));
    }
    return changed;
  }
}
