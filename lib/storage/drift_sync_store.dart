import 'dart:convert';

import 'package:drift/drift.dart';

import '../session/event_codec.dart';
import '../sync/cloud.dart';
import '../sync/sync_engine.dart';
import 'app_database.dart';

/// The device database's side of a sync with an account.
class DriftSyncStore implements SyncLocal {
  DriftSyncStore(this._db);

  final AppDatabase _db;

  static String _cursorKey(String accountId) => 'sync.cursor.$accountId';

  @override
  Future<LocalChanges> takeChanges() => _db.transaction(() async {
    final players = await (_db.select(
      _db.players,
    )..where((p) => p.dirty.equals(true))).get();
    final sessions = await (_db.select(
      _db.sessions,
    )..where((s) => s.dirty.equals(true))).get();
    final deletions = await _db.select(_db.syncDeletions).get();
    await _db
        .update(_db.players)
        .write(const PlayersCompanion(dirty: Value(false)));
    await _db
        .update(_db.sessions)
        .write(const SessionsCompanion(dirty: Value(false)));
    return LocalChanges(
      players: [for (final p in players) _cloudPlayer(p)],
      sessions: [
        for (final s in sessions)
          CloudSession(
            id: s.uid!,
            createdAt: s.createdAt,
            events: await _eventsOf(s.id),
          ),
      ],
      deletedPlayers: [
        for (final d in deletions)
          if (d.kind == 'player') d.uid,
      ],
      deletedSessions: [
        for (final d in deletions)
          if (d.kind == 'session') d.uid,
      ],
    );
  });

  @override
  Future<void> restoreChanges(LocalChanges changes) async {
    await (_db.update(_db.players)
          ..where((p) => p.uid.isIn([for (final p in changes.players) p.id])))
        .write(const PlayersCompanion(dirty: Value(true)));
    await (_db.update(_db.sessions)
          ..where((s) => s.uid.isIn([for (final s in changes.sessions) s.id])))
        .write(const SessionsCompanion(dirty: Value(true)));
  }

  @override
  Future<void> forgetDeletions(LocalChanges changes) =>
      (_db.delete(_db.syncDeletions)..where(
            (d) => d.uid.isIn([
              ...changes.deletedPlayers,
              ...changes.deletedSessions,
            ]),
          ))
          .go();

  @override
  Future<void> applyPlayers(List<CloudPlayer> players) =>
      _db.transaction(() async {
        for (final remote in players) {
          await _applyPlayer(remote);
        }
      });

  Future<void> _applyPlayer(CloudPlayer remote) async {
    final local = await (_db.select(
      _db.players,
    )..where((p) => p.uid.equals(remote.id))).getSingleOrNull();
    if (local != null) {
      if (local.dirty) return;
      if (remote.deleted) {
        await (_db.delete(
          _db.players,
        )..where((p) => p.id.equals(local.id))).go();
      } else {
        await (_db.update(
          _db.players,
        )..where((p) => p.id.equals(local.id))).write(_companionOf(remote));
      }
      return;
    }
    if (remote.deleted) return;
    var hasPlayed = remote.hasPlayed;
    var dirty = false;
    if (!remote.archived) {
      // The same person added on two devices before they synced becomes
      // one player. Every device keeps the smaller id, so they agree; the
      // device holding the other one merges it when it pulls this one.
      final twin = await _activeNamed(remote.name);
      if (twin != null && twin.uid!.compareTo(remote.id) < 0) return;
      if (twin != null) {
        final changed = await _db.rewritePlayerIds({twin.uid!: remote.id});
        await (_db.update(_db.sessions)..where((s) => s.id.isIn(changed)))
            .write(const SessionsCompanion(dirty: Value(true)));
        await (_db.delete(
          _db.players,
        )..where((p) => p.id.equals(twin.id))).go();
        await _db
            .into(_db.syncDeletions)
            .insertOnConflictUpdate(
              SyncDeletionsCompanion.insert(uid: twin.uid!, kind: 'player'),
            );
        dirty = twin.hasPlayed && !remote.hasPlayed;
        hasPlayed = hasPlayed || twin.hasPlayed;
      }
    }
    await _db
        .into(_db.players)
        .insert(
          _companionOf(remote).copyWith(
            uid: Value(remote.id),
            hasPlayed: Value(hasPlayed),
            dirty: Value(dirty),
          ),
        );
  }

  Future<StoredPlayer?> _activeNamed(String name) async {
    final wanted = name.trim().toLowerCase();
    final active = await (_db.select(
      _db.players,
    )..where((p) => p.archived.equals(false))).get();
    return active.where((p) => p.name.toLowerCase() == wanted).firstOrNull;
  }

  static PlayersCompanion _companionOf(CloudPlayer remote) => PlayersCompanion(
    name: Value(remote.name),
    archived: Value(remote.archived),
    hasPlayed: Value(remote.hasPlayed),
    dirty: const Value(false),
  );

  @override
  Future<void> applySessions(List<CloudSession> sessions) =>
      _db.transaction(() async {
        final open = await _openSessionId();
        for (final remote in sessions) {
          final local = await (_db.select(
            _db.sessions,
          )..where((s) => s.uid.equals(remote.id))).getSingleOrNull();
          if (local == null) {
            if (remote.deleted) continue;
            final id = await _db
                .into(_db.sessions)
                .insert(
                  SessionsCompanion.insert(
                    uid: Value(remote.id),
                    createdAt: Value(remote.createdAt),
                    dirty: const Value(false),
                  ),
                );
            await _writeEvents(id, remote.events);
            continue;
          }
          if (local.dirty || local.id == open) continue;
          if (remote.deleted) {
            await _deleteEvents(local.id);
            await (_db.delete(
              _db.sessions,
            )..where((s) => s.id.equals(local.id))).go();
          } else if (jsonEncode(await _eventsOf(local.id)) !=
              jsonEncode(remote.events)) {
            await _deleteEvents(local.id);
            await _writeEvents(local.id, remote.events);
          }
        }
      });

  /// The session the app resumes: the latest, when not ended.
  Future<int?> _openSessionId() async {
    final latest =
        await (_db.select(_db.sessions)
              ..orderBy([
                (s) => OrderingTerm.desc(s.createdAt),
                (s) => OrderingTerm.desc(s.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (latest == null) return null;
    final ended =
        await (_db.select(_db.sessionEvents)..where(
              (e) =>
                  e.sessionId.equals(latest.id) &
                  e.type.equals(EventTypes.sessionEnded),
            ))
            .get();
    return ended.isEmpty ? latest.id : null;
  }

  Future<List<Map<String, Object?>>> _eventsOf(int sessionId) async => [
    for (final row
        in await (_db.select(_db.sessionEvents)
              ..where((e) => e.sessionId.equals(sessionId))
              ..orderBy([(e) => OrderingTerm.asc(e.seq)]))
            .get())
      {
        'type': row.type,
        'payload': jsonDecode(row.payload),
        'recordedAt': row.recordedAt.toUtc().toIso8601String(),
      },
  ];

  Future<void> _writeEvents(int sessionId, List<Map<String, Object?>> events) =>
      _db.batch((batch) {
        batch.insertAll(_db.sessionEvents, [
          for (final (seq, event) in events.indexed)
            SessionEventsCompanion.insert(
              sessionId: sessionId,
              seq: seq,
              type: event['type']! as String,
              payload: jsonEncode(event['payload']),
              recordedAt: Value(
                DateTime.parse(event['recordedAt']! as String).toLocal(),
              ),
            ),
        ]);
      });

  Future<void> _deleteEvents(int sessionId) => (_db.delete(
    _db.sessionEvents,
  )..where((e) => e.sessionId.equals(sessionId))).go();

  static CloudPlayer _cloudPlayer(StoredPlayer p) => CloudPlayer(
    id: p.uid!,
    name: p.name,
    archived: p.archived,
    hasPlayed: p.hasPlayed,
  );

  @override
  Future<String?> readCursor(String accountId) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(_cursorKey(accountId)))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> writeCursor(String accountId, String cursor) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _cursorKey(accountId), value: cursor),
      );

  @override
  Future<void> clear() => _db.transaction(() async {
    await _db.delete(_db.sessionEvents).go();
    await _db.delete(_db.sessions).go();
    await _db.delete(_db.players).go();
    await _db.delete(_db.syncDeletions).go();
    await (_db.delete(
      _db.settings,
    )..where((s) => s.key.like('sync.cursor.%'))).go();
  });

  @override
  Future<void> markAllUnsynced() => _db.transaction(() async {
    await _db
        .update(_db.players)
        .write(const PlayersCompanion(dirty: Value(true)));
    await _db
        .update(_db.sessions)
        .write(const SessionsCompanion(dirty: Value(true)));
    await _db.delete(_db.syncDeletions).go();
    await (_db.delete(
      _db.settings,
    )..where((s) => s.key.like('sync.cursor.%'))).go();
  });
}
