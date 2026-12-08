/// A player as an account keeps it.
class CloudPlayer {
  const CloudPlayer({
    required this.id,
    required this.name,
    this.archived = false,
    this.hasPlayed = false,
    this.deleted = false,
    this.avatarIcon,
    this.avatarColor,
  });

  final String id;
  final String name;
  final bool archived;
  final bool hasPlayed;
  final bool deleted;

  /// Ids of the avatar's icon and colour; null: the default.
  final String? avatarIcon;
  final String? avatarColor;
}

/// A session as an account keeps it: its whole journal.
class CloudSession {
  const CloudSession({
    required this.id,
    required this.createdAt,
    required this.events,
    this.deleted = false,
  });

  final String id;
  final DateTime createdAt;

  /// Each event as `{type, payload, recordedAt}`, in order.
  final List<Map<String, Object?>> events;
  final bool deleted;
}

/// What changed in an account since a cursor.
class CloudChanges {
  const CloudChanges({
    this.players = const [],
    this.sessions = const [],
    this.cursor,
  });

  final List<CloudPlayer> players;
  final List<CloudSession> sessions;

  /// Where the next pull starts; null when nothing was returned.
  final String? cursor;
}

/// The server answers, but lacks what accounts need: its database
/// migration was not applied (`supabase db push`).
class CloudNotReady implements Exception {
  const CloudNotReady(this.cause);

  final Object cause;

  @override
  String toString() => 'CloudNotReady($cause)';
}

/// The signed-in account's rows on the server.
abstract interface class CloudStore {
  Future<void> pushPlayers(List<CloudPlayer> players);

  Future<void> pushSessions(List<CloudSession> sessions);

  /// Marks these rows deleted, for the account's other devices; a row
  /// the server never had is ignored.
  Future<void> deletePlayers(List<String> ids);

  Future<void> deleteSessions(List<String> ids);

  /// Rows changed from [cursor] on, every row when null. A row may come
  /// again in the next pull.
  Future<CloudChanges> changesSince(String? cursor);
}

/// One account's rows in memory, for tests: what the server would hold.
class InMemoryCloudStore implements CloudStore {
  final players = <String, CloudPlayer>{};
  final sessions = <String, CloudSession>{};
  final _changedAt = <String, int>{};
  int _clock = 0;

  /// Makes every request fail, like a lost network.
  bool offline = false;

  /// Makes every request fail as a server without the accounts' tables.
  bool notReady = false;

  void _check() {
    if (offline) throw StateError('offline');
    if (notReady) throw const CloudNotReady('no tables');
  }

  void _touch(String id) => _changedAt[id] = ++_clock;

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) async {
    _check();
    for (final p in players) {
      this.players[p.id] = p;
      _touch(p.id);
    }
  }

  @override
  Future<void> pushSessions(List<CloudSession> sessions) async {
    _check();
    for (final s in sessions) {
      this.sessions[s.id] = s;
      _touch(s.id);
    }
  }

  @override
  Future<void> deletePlayers(List<String> ids) async {
    _check();
    for (final id in ids) {
      final p = players[id];
      if (p == null) continue;
      players[id] = CloudPlayer(id: id, name: p.name, deleted: true);
      _touch(id);
    }
  }

  @override
  Future<void> deleteSessions(List<String> ids) async {
    _check();
    for (final id in ids) {
      final s = sessions[id];
      if (s == null) continue;
      sessions[id] = CloudSession(
        id: id,
        createdAt: s.createdAt,
        events: const [],
        deleted: true,
      );
      _touch(id);
    }
  }

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    _check();
    final from = cursor == null ? 0 : int.parse(cursor);
    bool changed(String id) => _changedAt[id]! >= from;
    return CloudChanges(
      players: [
        for (final p in players.values)
          if (changed(p.id)) p,
      ],
      sessions: [
        for (final s in sessions.values)
          if (changed(s.id)) s,
      ],
      cursor: '${_clock + 1}',
    );
  }
}
