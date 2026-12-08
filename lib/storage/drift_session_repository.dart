import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../session/event_codec.dart';
import '../session/player_ids.dart';
import '../session/session.dart';
import 'app_database.dart';
import 'uuid.dart';

/// Keeps sessions in the app's SQLite database.
class DriftSessionRepository implements SessionRepository {
  DriftSessionRepository(this._db);

  final AppDatabase _db;

  /// Writes run one after the other, in the order commands were accepted.
  Future<void> _writes = Future.value();

  /// The first write that failed. Once set, nothing more is written: a
  /// journal with a hole would replay into a different game.
  Object? _failure;

  void Function()? _onFailure;

  @override
  Object? get persistFailure => _failure;

  @override
  void watchPersistFailure(void Function() onFailure) => _onFailure = onFailure;

  /// By creation time: a session pulled from an account may be older than
  /// those created here, whatever its row id.
  static final _newestFirst = <OrderClauseGenerator<$SessionsTable>>[
    (s) => OrderingTerm.desc(s.createdAt),
    (s) => OrderingTerm.desc(s.id),
  ];

  @override
  Future<Session> create() async {
    await _writes;
    final id = await _db
        .into(_db.sessions)
        .insert(SessionsCompanion.insert(uid: Value(newUuid())));
    return Session(_DriftJournal(id, const [], _enqueue, _db));
  }

  @override
  Future<Session?> latest() async {
    await _writes;
    // A friend's session is never the one to resume or to add to.
    final session =
        await (_db.select(_db.sessions)
              ..where((s) => s.fromFriend.equals(false))
              ..orderBy(_newestFirst)
              ..limit(1))
            .getSingleOrNull();
    if (session == null) return null;
    final events = await _eventsOf(session.id);
    return Session(_DriftJournal(session.id, events, _enqueue, _db));
  }

  @override
  Future<List<SessionRecord>> played() => _records(hidden: false);

  @override
  Future<List<SessionRecord>> hiddenSessions() => _records(hidden: true);

  Future<List<SessionRecord>> _records({required bool hidden}) async {
    await _writes;
    final sessions =
        await (_db.select(_db.sessions)
              ..where((s) => s.hidden.equals(hidden))
              ..orderBy(_newestFirst))
            .get();
    final friends = {
      for (final p in await (_db.select(
        _db.players,
      )..where((p) => p.friendAccount.isNotNull())).get())
        p.friendAccount!: p.name,
    };
    // A friend gone from the list: the recorder is the player their
    // account was, named as the journal names them.
    final former = {
      for (final s in await (_db.select(
        _db.settings,
      )..where((s) => s.key.like('$friendPlayerKeyPrefix%'))).get())
        s.key.substring(friendPlayerKeyPrefix.length): s.value,
    };
    // "Lier à un ami": an archived player's games show under the friend;
    // the stored journals are not touched (docs/adr/0012).
    final linked = {
      for (final p in await (_db.select(
        _db.players,
      )..where((p) => p.archived.equals(true) & p.linkedTo.isNotNull())).get())
        p.uid!: p.linkedTo!,
    };
    // One query for every journal, grouped here, rather than one per session.
    final rowsBySession = <int, List<StoredEvent>>{};
    final rows =
        await (_db.select(_db.sessionEvents)..orderBy([
              (e) => OrderingTerm.asc(e.sessionId),
              (e) => OrderingTerm.asc(e.seq),
            ]))
            .get();
    for (final row in rows) {
      (rowsBySession[row.sessionId] ??= []).add(row);
    }
    final records = <SessionRecord>[];
    for (final session in sessions) {
      final stored = rowsBySession[session.id] ?? const <StoredEvent>[];
      final SessionState state;
      try {
        // An event this version does not know (a friend's newer app) costs
        // that session, not the whole history.
        state = Session(
          InMemoryJournal.of([
            for (final row in stored)
              linked.isEmpty
                  ? _decode(row)
                  : withPlayerIds(_decode(row), linked),
          ]),
        ).state;
      } catch (error) {
        debugPrint('Session ${session.id} skipped: $error');
        continue;
      }
      if (state.game == null) continue;
      records.add(
        SessionRecord(
          id: '${session.id}',
          createdAt: session.createdAt,
          state: state,
          gameStartedAt: [
            for (final row in stored)
              if (row.type == EventTypes.gameStarted) row.recordedAt,
          ],
          fromFriend: session.fromFriend,
          ownerAccount: session.ownerAccount,
          ownerName:
              friends[session.ownerAccount] ??
              state.players
                  .where((p) => p.id == former[session.ownerAccount])
                  .firstOrNull
                  ?.name,
        ),
      );
    }
    return records;
  }

  @override
  Future<void> delete(String id) async {
    await _writes;
    final sessionId =
        int.tryParse(id) ??
        (throw ArgumentError.value(id, 'id', 'no such session'));
    await _db.transaction(() async {
      await (_db.delete(
        _db.sessionEvents,
      )..where((e) => e.sessionId.equals(sessionId))).go();
      final session = await (_db.select(
        _db.sessions,
      )..where((s) => s.id.equals(sessionId))).getSingleOrNull();
      if (session == null) {
        throw ArgumentError.value(id, 'id', 'no such session');
      }
      // Read-only, and not ours to delete on the server: nothing was
      // removed yet (the transaction rolls back).
      if (session.fromFriend) {
        throw StateError(
          'session $id is a friend'
          's: hide it instead',
        );
      }
      await (_db.delete(
        _db.sessions,
      )..where((s) => s.id.equals(sessionId))).go();
      // An account this device is signed in to is told at its next sync.
      await _db
          .into(_db.syncDeletions)
          .insertOnConflictUpdate(
            SyncDeletionsCompanion.insert(uid: session.uid!, kind: 'session'),
          );
    });
  }

  @override
  Future<void> setHidden(String id, bool hidden) async {
    await _writes;
    final changed =
        await (_db.update(_db.sessions)..where(
              (s) => s.id.equals(int.parse(id)) & s.fromFriend.equals(true),
            ))
            .write(
              SessionsCompanion(
                hidden: Value(hidden),
                dirty: const Value(true),
              ),
            );
    if (changed == 0) {
      throw StateError("session $id is not a friend's");
    }
  }

  Future<List<SessionEvent>> _eventsOf(int sessionId) async {
    final rows =
        await (_db.select(_db.sessionEvents)
              ..where((e) => e.sessionId.equals(sessionId))
              ..orderBy([(e) => OrderingTerm.asc(e.seq)]))
            .get();
    return [for (final row in rows) _decode(row)];
  }

  SessionEvent _decode(StoredEvent row) =>
      decodeEvent(row.type, jsonDecode(row.payload) as Map<String, Object?>);

  /// Completes once every write has run; throws if one of them failed.
  @override
  Future<void> flush() async {
    await _writes;
    if (_failure case final failure?) throw failure;
  }

  void _enqueue(Future<void> Function() write) {
    _writes = _writes.then((_) async {
      if (_failure != null) return;
      try {
        await write();
      } catch (error) {
        // The game goes on from memory; what is stored stays a consistent
        // prefix of it. The UI must warn: resume will miss later visits.
        _failure = error;
        debugPrint('Stopped storing session events: $error');
        _onFailure?.call();
      }
    });
  }
}

/// A session's journal: read from memory, written through to the database.
class _DriftJournal implements SessionJournal {
  _DriftJournal(
    this._sessionId,
    List<SessionEvent> events,
    this._enqueue,
    this._db,
  ) : _events = [...events];

  final int _sessionId;
  final List<SessionEvent> _events;
  final void Function(Future<void> Function()) _enqueue;
  final AppDatabase _db;

  @override
  List<SessionEvent> get events => List.unmodifiable(_events);

  @override
  void append(SessionEvent event) {
    final seq = _events.length;
    _events.add(event);
    final encoded = encodeEvent(event);
    _enqueue(
      () => _db.transaction(() async {
        await _db
            .into(_db.sessionEvents)
            .insert(
              SessionEventsCompanion.insert(
                sessionId: _sessionId,
                seq: seq,
                type: encoded.type,
                payload: jsonEncode(encoded.payload),
              ),
            );
        await _markDirty();
      }),
    );
  }

  /// The journal changed since an account last got it.
  Future<void> _markDirty() =>
      (_db.update(_db.sessions)..where((s) => s.id.equals(_sessionId))).write(
        const SessionsCompanion(dirty: Value(true)),
      );

  @override
  void removeLast() {
    _events.removeLast();
    final seq = _events.length;
    _enqueue(
      () => _db.transaction(() async {
        await (_db.delete(
              _db.sessionEvents,
            )..where((e) => e.sessionId.equals(_sessionId) & e.seq.equals(seq)))
            .go();
        await _markDirty();
      }),
    );
  }
}
