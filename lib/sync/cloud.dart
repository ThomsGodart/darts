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
    this.linkedTo,
  });

  final String id;
  final String name;
  final bool archived;
  final bool hasPlayed;
  final bool deleted;

  /// Ids of the avatar's icon and colour; null: the default.
  final String? avatarIcon;
  final String? avatarColor;

  /// "Lier à un ami": the id of the friend player whose games these old
  /// ones are shown under; null for any other player (docs/adr/0012).
  final String? linkedTo;
}

/// A session as an account keeps it: its whole journal.
class CloudSession {
  const CloudSession({
    required this.id,
    required this.createdAt,
    required this.events,
    this.deleted = false,
    this.ownerId,
  });

  final String id;
  final DateTime createdAt;

  /// The account that recorded it, as a pull tells: the signed-in account
  /// for its own sessions, a friend's for a shared one, null for a session
  /// whose owner deleted their account. Ignored when pushing.
  final String? ownerId;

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

/// One of the caller's friends, as the server tells (`my_friends()`).
class CloudFriend {
  const CloudFriend({
    required this.userId,
    required this.playerId,
    required this.name,
    this.avatarIcon,
    this.avatarColor,
    this.since,
  });

  /// The friend's account id.
  final String userId;

  /// The friend's own player id: the id every journal names them by.
  final String playerId;
  final String name;
  final String? avatarIcon;
  final String? avatarColor;
  final DateTime? since;
}

/// A session shared with the caller, and whether the caller hid it.
class CloudShare {
  const CloudShare({required this.sessionId, required this.hidden});

  final String sessionId;
  final bool hidden;
}

/// The server refused a request: a row that is not the caller's, a player
/// that cannot be claimed.
class CloudRefused implements Exception {
  const CloudRefused(this.reason);

  final String reason;

  @override
  String toString() => 'CloudRefused($reason)';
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

  /// Binds [playerId], a player row of the account that reached the
  /// server, as the account's own player: once, for good (docs/adr/0012).
  /// Throws [CloudRefused] when it is not the account's, or the account
  /// has another one.
  Future<void> claimOwnPlayer(String playerId);

  /// The account's friends, with their own player's name and avatar.
  Future<List<CloudFriend>> friends();

  /// Every session shared with the account, with its hidden flag.
  Future<List<CloudShare>> sharedSessions();

  /// Hides or shows a shared session in the account's history and stats;
  /// a session not shared with the account is ignored.
  Future<void> setHidden(String sessionId, bool hidden);
}
