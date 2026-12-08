import 'dart:convert';

import 'package:drift/drift.dart';

import '../session/event_codec.dart';
import '../sync/cloud.dart';
import '../sync/sync_engine.dart';
import 'app_database.dart';

/// The device database's side of a sync with an account.
class DriftSyncStore implements SyncLocal {
  /// [now] tells when this device signs in to an account; the clock when
  /// not given.
  DriftSyncStore(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static String _cursorKey(String accountId) => 'sync.cursor.$accountId';

  static String _sinceKey(String accountId) => 'sync.since.$accountId';

  /// When this device signed in to [accountId], to the second (as
  /// sessions keep their start): set by its first sync.
  Future<DateTime> _since(String accountId) async {
    final key = _sinceKey(accountId);
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    if (row != null) return DateTime.parse(row.value);
    final now = _now();
    final since = now.subtract(
      Duration(milliseconds: now.millisecond, microseconds: now.microsecond),
    );
    await _db
        .into(_db.settings)
        .insert(
          SettingsCompanion.insert(key: key, value: since.toIso8601String()),
        );
    return since;
  }

  /// Sessions that belong to an account signed in at [since].
  Expression<bool> _ofAccount($SessionsTable s, DateTime since) =>
      s.inAccount.equals(true) | s.createdAt.isBiggerOrEqualValue(since);

  @override
  Future<LocalChanges> takeChanges(
    String accountId,
  ) => _db.transaction(() async {
    final since = await _since(accountId);
    final players = await (_db.select(
      _db.players,
    )..where((p) => p.dirty.equals(true))).get();
    // A friend's session is never pushed: its dirty flag only says
    // that its hidden flag was not.
    final sessions =
        await (_db.select(_db.sessions)..where(
              (s) =>
                  s.dirty.equals(true) &
                  s.fromFriend.equals(false) &
                  _ofAccount(s, since),
            ))
            .get();
    final hidden = await (_db.select(
      _db.sessions,
    )..where((s) => s.dirty.equals(true) & s.fromFriend.equals(true))).get();
    final deletions = await _db.select(_db.syncDeletions).get();
    await _db
        .update(_db.players)
        .write(const PlayersCompanion(dirty: Value(false)));
    await (_db.update(_db.sessions)
          ..where((s) => s.id.isIn([for (final s in sessions) s.id])))
        .write(const SessionsCompanion(dirty: Value(false)));
    await (_db.update(_db.sessions)
          ..where((s) => s.id.isIn([for (final s in hidden) s.id])))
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
      hidden: [
        for (final s in hidden) CloudShare(sessionId: s.uid!, hidden: s.hidden),
      ],
    );
  });

  @override
  Future<void> restoreChanges(LocalChanges changes) => _db.transaction(
    () async {
      await (_db.update(_db.players)
            ..where((p) => p.uid.isIn([for (final p in changes.players) p.id])))
          .write(const PlayersCompanion(dirty: Value(true)));
      await (_db.update(_db.sessions)..where(
            (s) => s.uid.isIn([
              for (final s in changes.sessions) s.id,
              for (final s in changes.hidden) s.sessionId,
            ]),
          ))
          .write(const SessionsCompanion(dirty: Value(true)));
    },
  );

  // The pushed sessions only count as the account's once it has them: a
  // push that failed leaves them as they were.
  @override
  Future<void> forgetDeletions(LocalChanges changes) =>
      _db.transaction(() async {
        await (_db.update(_db.sessions)..where(
              (s) => s.uid.isIn([for (final s in changes.sessions) s.id]),
            ))
            .write(const SessionsCompanion(inAccount: Value(true)));
        await (_db.delete(_db.syncDeletions)..where(
              (d) => d.uid.isIn([
                ...changes.deletedPlayers,
                ...changes.deletedSessions,
              ]),
            ))
            .go();
      });

  @override
  Future<void> applyFriends(List<CloudFriend> friends) =>
      _db.transaction(() async {
        for (final friend in friends) {
          final row = PlayersCompanion(
            name: Value(friend.name),
            avatarIcon: Value(friend.avatarIcon),
            avatarColor: Value(friend.avatarColor),
            friendAccount: Value(friend.userId),
          );
          final changed = await (_db.update(
            _db.players,
          )..where((p) => p.uid.equals(friend.playerId))).write(row);
          // Not pushed: the friend's own account holds that row; a change
          // made here (archiving) is pushed under this account.
          if (changed == 0) {
            await _db
                .into(_db.players)
                .insert(
                  row.copyWith(
                    uid: Value(friend.playerId),
                    dirty: const Value(false),
                  ),
                );
          }
        }
        await _releaseFormerFriends({for (final f in friends) f.userId});
      });

  /// A friend gone from the server's list (unfriended, or the account
  /// deleted) becomes a local player again, keeping its id, so history
  /// keeps its name; under a name now taken, it gets the first free suffix.
  Future<void> _releaseFormerFriends(Set<String> kept) async {
    final gone = await (_db.select(
      _db.players,
    )..where((p) => p.friendAccount.isNotNull())).get();
    for (final row in gone) {
      if (kept.contains(row.friendAccount)) continue;
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: '$friendPlayerKeyPrefix${row.friendAccount}',
              value: row.uid!,
            ),
          );
      var name = row.name;
      if (!row.archived) {
        for (var n = 2; await _activeNamed(name) != null; n++) {
          name = '${row.name} $n';
        }
      }
      await (_db.update(_db.players)..where((p) => p.id.equals(row.id))).write(
        PlayersCompanion(
          friendAccount: const Value(null),
          name: Value(name),
          dirty: Value(row.dirty || name != row.name),
        ),
      );
    }
  }

  @override
  Future<void> applyPlayers(List<CloudPlayer> players, {String? ownPlayerId}) =>
      _db.transaction(() async {
        for (final remote in players) {
          await _applyPlayer(remote, ownPlayerId);
        }
      });

  Future<void> _applyPlayer(CloudPlayer remote, String? ownPlayerId) async {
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
      // The account's own player keeps its id whatever the order (docs/adr/
      // 0012): the other one merges into it, on every device alike.
      final twin = await _activeNamed(remote.name);
      final keepTwin =
          twin != null &&
          (twin.uid == ownPlayerId ||
              (remote.id != ownPlayerId && twin.uid!.compareTo(remote.id) < 0));
      if (keepTwin) return;
      if (twin != null) {
        final changed = await _db.rewritePlayerIds({twin.uid!: remote.id});
        await (_db.update(_db.sessions)
              ..where((s) => s.id.isIn(changed) & s.fromFriend.equals(false)))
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

  /// The active local player called [name]; a friend's row is never one:
  /// it is not ours to merge.
  Future<StoredPlayer?> _activeNamed(String name) async {
    final wanted = name.trim().toLowerCase();
    final active = await (_db.select(
      _db.players,
    )..where((p) => p.archived.equals(false) & p.friendAccount.isNull())).get();
    return active.where((p) => p.name.toLowerCase() == wanted).firstOrNull;
  }

  static PlayersCompanion _companionOf(CloudPlayer remote) => PlayersCompanion(
    name: Value(remote.name),
    archived: Value(remote.archived),
    hasPlayed: Value(remote.hasPlayed),
    avatarIcon: Value(remote.avatarIcon),
    avatarColor: Value(remote.avatarColor),
    linkedTo: Value(remote.linkedTo),
    dirty: const Value(false),
  );

  // One transaction per session, not one for the whole pull: the first
  // pull of an account brings its whole history, and the app's own reads
  // (starting a session) must not wait behind it. A pull cut short is
  // taken again: the cursor only moves once it is through.
  @override
  Future<void> applySessions(
    List<CloudSession> sessions, {
    required String accountId,
  }) async {
    final open = await _openSessionId();
    for (final remote in sessions) {
      await _db.transaction(() => _applySession(remote, open, accountId));
    }
  }

  Future<void> _applySession(
    CloudSession remote,
    int? open,
    String accountId,
  ) async {
    // Whoever recorded it, not where it came from, decides: a session
    // that is not this account's (null: its owner is gone) is read-only.
    final friend = remote.ownerId != accountId;
    final owner = friend ? remote.ownerId : null;
    final local = await (_db.select(
      _db.sessions,
    )..where((s) => s.uid.equals(remote.id))).getSingleOrNull();
    if (local == null) {
      if (remote.deleted) return;
      final id = await _db
          .into(_db.sessions)
          .insert(
            SessionsCompanion.insert(
              uid: Value(remote.id),
              createdAt: Value(remote.createdAt),
              dirty: const Value(false),
              inAccount: const Value(true),
              fromFriend: Value(friend),
              ownerAccount: Value(owner),
            ),
          );
      await _writeEvents(id, remote.events);
      return;
    }
    // A row never changes side: an own session is not overwritten by a
    // friend's, nor the reverse.
    if (local.fromFriend != friend) return;
    if (friend) {
      // Only its hidden flag is local: the journal is the server's, dirty
      // or not. An owner who deleted the account leaves it ownerless.
      await (_db.update(
        _db.sessions,
      )..where((s) => s.id.equals(local.id))).write(
        SessionsCompanion(
          ownerAccount: Value(owner),
          inAccount: const Value(true),
        ),
      );
      if (remote.deleted) {
        await _dropSession(local.id);
      } else if (_canonical(await _eventsOf(local.id)) !=
          _canonical(remote.events)) {
        await _deleteEvents(local.id);
        await _writeEvents(local.id, remote.events);
      }
      return;
    }
    if (!local.inAccount) {
      await (_db.update(_db.sessions)..where((s) => s.id.equals(local.id)))
          .write(const SessionsCompanion(inAccount: Value(true)));
    }
    if (local.dirty || local.id == open) return;
    if (remote.deleted) {
      await _deleteEvents(local.id);
      await (_db.delete(
        _db.sessions,
      )..where((s) => s.id.equals(local.id))).go();
    } else if (_canonical(await _eventsOf(local.id)) !=
        _canonical(remote.events)) {
      await _deleteEvents(local.id);
      await _writeEvents(local.id, remote.events);
    }
  }

  /// [value] as JSON with every object's keys sorted: the server keeps
  /// journals as JSONB, which gives keys back in its own order, so the
  /// same journal must read the same whatever the order of its keys.
  static String _canonical(Object? value) => jsonEncode(_sorted(value));

  static Object? _sorted(Object? value) => switch (value) {
    final Map<Object?, Object?> map => {
      for (final key in map.keys.map((k) => k! as String).toList()..sort())
        key: _sorted(map[key]),
    },
    final List<Object?> list => [for (final item in list) _sorted(item)],
    _ => value,
  };

  /// The session the app resumes: the latest of mine, when not ended.
  Future<int?> _openSessionId() async {
    final latest =
        await (_db.select(_db.sessions)
              ..where((s) => s.fromFriend.equals(false))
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

  /// Takes the share list: a friend's session no longer in it goes (the
  /// owner took us out of the game, or it was deleted for good); one still
  /// there takes its hidden flag, unless that was changed here meanwhile.
  @override
  Future<void> applyShares(List<CloudShare> shares) =>
      _db.transaction(() async {
        final hidden = {for (final s in shares) s.sessionId: s.hidden};
        final friends = await (_db.select(
          _db.sessions,
        )..where((s) => s.fromFriend.equals(true))).get();
        for (final local in friends) {
          final flag = hidden[local.uid];
          if (flag == null) {
            await _dropSession(local.id);
          } else if (!local.dirty && local.hidden != flag) {
            await (_db.update(_db.sessions)
                  ..where((s) => s.id.equals(local.id)))
                .write(SessionsCompanion(hidden: Value(flag)));
          }
        }
      });

  /// Removes a session without telling the account: only for a friend's,
  /// which is not ours to delete on the server.
  Future<void> _dropSession(int id) async {
    await _deleteEvents(id);
    await (_db.delete(_db.sessions)..where((s) => s.id.equals(id))).go();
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
    avatarIcon: p.avatarIcon,
    avatarColor: p.avatarColor,
    linkedTo: p.linkedTo,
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
    final signIns = await (_db.select(
      _db.settings,
    )..where((s) => s.key.like('sync.since.%'))).get();
    final accountSessions = <int>{};
    for (final since in [
      for (final row in signIns) DateTime.parse(row.value),
      // No sign-in recorded: only what the account holds.
      if (signIns.isEmpty) null,
    ]) {
      final rows =
          await (_db.select(_db.sessions)..where(
                (s) => since == null
                    ? s.inAccount.equals(true)
                    : _ofAccount(s, since),
              ))
              .get();
      accountSessions.addAll([for (final r in rows) r.id]);
    }
    await (_db.delete(
      _db.sessionEvents,
    )..where((e) => e.sessionId.isIn(accountSessions))).go();
    await (_db.delete(
      _db.sessions,
    )..where((s) => s.id.isIn(accountSessions))).go();
    await _db.delete(_db.players).go();
    await _db.delete(_db.syncDeletions).go();
    await _forgetAccounts();
  });

  /// Forgets every account's cursor and sign-in time.
  Future<void> _forgetAccounts() =>
      (_db.delete(_db.settings)..where(
            (s) => s.key.like('sync.cursor.%') | s.key.like('sync.since.%'),
          ))
          .go();

  @override
  Future<void> markAllUnsynced() => _db.transaction(() async {
    // A friend's sessions are the friend's data and our share of it is
    // gone with the account (docs/adr/0012).
    final friends = await (_db.select(
      _db.sessions,
    )..where((s) => s.fromFriend.equals(true))).get();
    for (final friend in friends) {
      await _dropSession(friend.id);
    }
    await _db
        .update(_db.players)
        .write(const PlayersCompanion(dirty: Value(true)));
    await _db
        .update(_db.sessions)
        .write(
          const SessionsCompanion(dirty: Value(true), inAccount: Value(false)),
        );
    await _db.delete(_db.syncDeletions).go();
    await _forgetAccounts();
  });
}
