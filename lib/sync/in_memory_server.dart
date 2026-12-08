import 'dart:math';

import 'cloud.dart';

/// A request waiting for the caller: what the requester shows by asking.
typedef FriendRequestRow = ({
  String fromUser,
  String name,
  String? avatarIcon,
  String? avatarColor,
});

/// The server in memory, for tests: what Supabase would hold for several
/// accounts, with the rules of `supabase/migrations/*_friends.sql` (see
/// RLS-POLICIES.md). [account] gives one account's view of it, as a
/// [CloudStore]; the friends' calls (codes, requests) are on the view too,
/// named like the server's functions.
class InMemoryServer {
  InMemoryServer({DateTime Function()? now, int seed = 1})
    : _now = now ?? DateTime.now,
      _random = Random(seed);

  final DateTime Function() _now;
  final Random _random;
  final _views = <String, InMemoryCloudStore>{};

  // Rows, by owning account. Sessions with no owner (their owner deleted
  // the account) are kept apart.
  final _players = <String, Map<String, CloudPlayer>>{};
  final _sessions = <String, Map<String, CloudSession>>{};
  final _ownerless = <String, CloudSession>{};
  final _changedAt = <String, int>{};
  int _clock = 0;

  // Friends.
  final _profiles = <String, String>{};
  final _codes = <String, String>{};
  final _requests = <(String, String)>{};
  final _friendships = <(String, String)>{};
  final _attempts = <String, List<DateTime>>{};

  /// Session id, then each account it is shared with, then hidden.
  final _shares = <String, Map<String, bool>>{};

  /// Wrong codes allowed in an hour (`request_friend`).
  static const wrongCodesPerHour = 10;

  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// [id]'s view: a [CloudStore] signed in as that account.
  InMemoryCloudStore account(String id) =>
      _views.putIfAbsent(id, () => InMemoryCloudStore(this, id));

  Map<String, CloudPlayer> _playersOf(String account) =>
      _players.putIfAbsent(account, () => {});

  Map<String, CloudSession> _sessionsOf(String account) =>
      _sessions.putIfAbsent(account, () => {});

  void _touch(String key) => _changedAt[key] = ++_clock;

  static String _playerKey(String account, String id) => 'p/$account/$id';

  static String _sessionKey(String id) => 's/$id';

  static (String, String) _pair(String a, String b) =>
      a.compareTo(b) < 0 ? (a, b) : (b, a);

  /// What [_ownerOf] answers for a session that does not exist (null
  /// means a session without owner).
  static const missing = '\u0000';

  /// The account that owns session [id]; null when it has none.
  String? _ownerOf(String id) {
    for (final entry in _sessions.entries) {
      if (entry.value.containsKey(id)) return entry.key;
    }
    return _ownerless.containsKey(id) ? null : missing;
  }

  CloudSession? _sessionById(String id) {
    for (final sessions in _sessions.values) {
      if (sessions[id] case final s?) return s;
    }
    return _ownerless[id];
  }

  // --- Rows ------------------------------------------------------------

  void _pushPlayers(String me, List<CloudPlayer> players) {
    for (final p in players) {
      _playersOf(me)[p.id] = p;
      _touch(_playerKey(me, p.id));
    }
  }

  void _pushSessions(String me, List<CloudSession> sessions) {
    for (final s in sessions) {
      // Row-level security: a session of another account, or one without
      // owner, cannot be written.
      final owner = _ownerOf(s.id);
      if (owner != missing && owner != me) {
        throw const CloudRefused('row-level security');
      }
    }
    for (final s in sessions) {
      final own = CloudSession(
        id: s.id,
        createdAt: s.createdAt,
        events: s.events,
        deleted: s.deleted,
      );
      _sessionsOf(me)[s.id] = own;
      _touch(_sessionKey(s.id));
      _share(me, own);
    }
  }

  void _deletePlayers(String me, List<String> ids) {
    for (final id in ids) {
      final p = _playersOf(me)[id];
      if (p == null) continue;
      _playersOf(me)[id] = CloudPlayer(id: id, name: p.name, deleted: true);
      _touch(_playerKey(me, id));
    }
  }

  void _deleteSessions(String me, List<String> ids) {
    for (final id in ids) {
      final s = _sessionsOf(me)[id];
      if (s == null) continue;
      _sessionsOf(me)[id] = CloudSession(
        id: id,
        createdAt: s.createdAt,
        events: const [],
        deleted: true,
      );
      _touch(_sessionKey(id));
    }
  }

  CloudChanges _changesSince(String me, String? cursor) {
    final from = cursor == null ? 0 : int.parse(cursor);
    bool changed(String key) => (_changedAt[key] ?? 0) >= from;
    CloudSession stamped(CloudSession s, String? owner) => CloudSession(
      id: s.id,
      createdAt: s.createdAt,
      events: s.events,
      deleted: s.deleted,
      ownerId: owner,
    );
    final sessions = <CloudSession>[
      for (final s in _sessionsOf(me).values)
        if (changed(_sessionKey(s.id))) stamped(s, me),
      // What RLS adds: the sessions shared with this account.
      for (final MapEntry(key: id, value: readers) in _shares.entries)
        if (readers.containsKey(me) && changed(_sessionKey(id)))
          if (_sessionById(id) case final s?) stamped(s, _ownerOf(id)),
    ];
    return CloudChanges(
      players: [
        for (final p in _playersOf(me).values)
          if (changed(_playerKey(me, p.id))) p,
      ],
      sessions: sessions,
      cursor: '${_clock + 1}',
    );
  }

  // --- Sharing (the trigger `share_session`) ---------------------------

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// The people named in a journal: each game's players, a team's members
  /// instead of the team, only ids that are UUIDs (not `bot:` or `team:`).
  static Set<String> journalPlayerIds(List<Map<String, Object?>> events) {
    final ids = <String>{};
    for (final event in events) {
      if (event['type'] != 'game_started') continue;
      final players = (event['payload'] as Map?)?['players'];
      if (players is! List) continue;
      for (final player in players.whereType<Map<Object?, Object?>>()) {
        final members = player['members'];
        final people = members is List && members.isNotEmpty
            ? members.whereType<Map<Object?, Object?>>()
            : [player];
        for (final person in people) {
          final id = person['id'];
          if (id is String && _uuid.hasMatch(id)) ids.add(id.toLowerCase());
        }
      }
    }
    return ids;
  }

  void _share(String owner, CloudSession session) {
    // A deleted session keeps its shares: friends pull the tombstone.
    if (session.deleted) return;
    final named = journalPlayerIds(session.events);
    final readers = _shares.putIfAbsent(session.id, () => {});
    // Someone taken out of every game loses the session.
    readers.removeWhere((user, _) {
      final player = _profiles[user]?.toLowerCase();
      return player == null || !named.contains(player);
    });
    for (final MapEntry(key: user, value: player) in _profiles.entries) {
      if (user != owner &&
          named.contains(player.toLowerCase()) &&
          _friendships.contains(_pair(owner, user))) {
        readers.putIfAbsent(user, () => false);
      }
    }
    if (readers.isEmpty) _shares.remove(session.id);
  }

  // --- Own player, friends ---------------------------------------------

  void _claimOwnPlayer(String me, String playerId) {
    if (_profiles[me] == playerId) return;
    if (_profiles.containsKey(me)) {
      throw const CloudRefused('own player already bound');
    }
    final row = _playersOf(me)[playerId];
    if (row == null || row.deleted || _profiles.containsValue(playerId)) {
      throw const CloudRefused('not your player');
    }
    _profiles[me] = playerId;
  }

  List<CloudFriend> _friends(String me) => [
    for (final (low, high) in _friendships)
      if (low == me || high == me) ?_friendOf(low == me ? high : low),
  ];

  CloudFriend? _friendOf(String user) {
    final playerId = _profiles[user];
    final row = playerId == null ? null : _playersOf(user)[playerId];
    if (row == null) return null;
    return CloudFriend(
      userId: user,
      playerId: playerId!,
      name: row.name,
      avatarIcon: row.avatarIcon,
      avatarColor: row.avatarColor,
    );
  }

  String _newCode() {
    while (true) {
      final code = [for (var i = 0; i < 8; i++) _alphabet[_random.nextInt(32)]]
          .join();
      if (!_codes.containsValue(code)) return code;
    }
  }

  String _rotateFriendCode(String me) {
    if (!_profiles.containsKey(me)) throw const CloudRefused('no own player');
    return _codes[me] = _newCode();
  }

  String _myFriendCode(String me) => _codes[me] ?? _rotateFriendCode(me);

  /// Mirrors `request_friend`: a status, never who owns a code.
  String _requestFriend(String me, String code) {
    if (!_profiles.containsKey(me)) return 'no_own_player';
    final now = _now();
    final attempts = _attempts.putIfAbsent(me, () => [])
      ..removeWhere((at) => at.isBefore(now.subtract(const Duration(days: 1))));
    final recent = attempts.where(
      (at) => at.isAfter(now.subtract(const Duration(hours: 1))),
    );
    if (recent.length >= wrongCodesPerHour) return 'rate_limited';
    var wanted = code.replaceAll(RegExp('[^0-9A-Za-z]'), '').toUpperCase();
    if (wanted.length == 12 && wanted.startsWith('DART')) {
      wanted = wanted.substring(4);
    }
    wanted = wanted.replaceAll('O', '0').replaceAll(RegExp('[IL]'), '1');
    final target = _codes.entries
        .where((e) => e.value == wanted)
        .map((e) => e.key)
        .firstOrNull;
    if (target == null) {
      attempts.add(now);
      return 'unknown';
    }
    if (target == me) return 'own';
    if (_friendships.contains(_pair(me, target))) return 'already_friends';
    if (_requests.remove((target, me))) {
      _friendships.add(_pair(me, target));
      return 'friends';
    }
    _requests.add((me, target));
    return 'sent';
  }

  List<FriendRequestRow> _friendRequests(String me) => [
    for (final (from, to) in _requests)
      if (to == me)
        if (_friendOf(from) case final f?)
          (
            fromUser: from,
            name: f.name,
            avatarIcon: f.avatarIcon,
            avatarColor: f.avatarColor,
          ),
  ];

  void _answerFriendRequest(String me, String from, bool accept) {
    if (_requests.remove((from, me)) && accept) {
      _friendships.add(_pair(me, from));
    }
  }

  void _removeFriend(String me, String friend) =>
      _friendships.remove(_pair(me, friend));

  List<CloudShare> _sharedSessions(String me) => [
    for (final MapEntry(key: id, value: readers) in _shares.entries)
      if (readers[me] case final hidden?)
        CloudShare(sessionId: id, hidden: hidden),
  ];

  void _setHidden(String me, String sessionId, bool hidden) {
    final readers = _shares[sessionId];
    if (readers != null && readers.containsKey(me)) readers[me] = hidden;
  }

  /// Mirrors `delete_my_account`: sessions nobody else reads, and
  /// tombstones, go; the ones shared with friends stay, ownerless and
  /// readable through their shares; the rest of the account goes.
  void _deleteAccount(String me) {
    final own = _sessionsOf(me);
    for (final s in own.values.toList()) {
      if (s.deleted || !_shares.containsKey(s.id)) {
        own.remove(s.id);
        _shares.remove(s.id);
      } else {
        own.remove(s.id);
        _ownerless[s.id] = s;
        _touch(_sessionKey(s.id));
      }
    }
    _players.remove(me);
    _sessions.remove(me);
    _profiles.remove(me);
    _codes.remove(me);
    _attempts.remove(me);
    _requests.removeWhere((r) => r.$1 == me || r.$2 == me);
    _friendships.removeWhere((f) => f.$1 == me || f.$2 == me);
    // This account's own shares go; an ownerless session no one reads
    // any more is deleted.
    for (final id in _shares.keys.toList()) {
      final readers = _shares[id]!;
      if (readers.remove(me) == null) continue;
      if (readers.isEmpty) {
        _shares.remove(id);
        _ownerless.remove(id);
      }
    }
  }
}

/// One account's view of an [InMemoryServer]: what that account's token
/// reaches. Alone, it is the single-account server older tests use.
class InMemoryCloudStore implements CloudStore {
  InMemoryCloudStore([InMemoryServer? server, this.accountId = 'account'])
    : _server = server ?? InMemoryServer();

  final InMemoryServer _server;

  /// The account this view is signed in as.
  final String accountId;

  /// Makes every request fail, like a lost network.
  bool offline = false;

  /// Makes every request fail as a server without the accounts' tables.
  bool notReady = false;

  /// Makes [sharedSessions] fail, as a read cut short.
  bool failShares = false;

  /// How many times [claimOwnPlayer] was called.
  int claimCalls = 0;

  /// The account's own players and sessions, by id (not the friends'
  /// sessions it can read).
  Map<String, CloudPlayer> get players => _server._playersOf(accountId);

  Map<String, CloudSession> get sessions => _server._sessionsOf(accountId);

  /// The own player the server bound to this account, if any.
  String? get boundPlayerId => _server._profiles[accountId];

  void _check() {
    if (offline) throw StateError('offline');
    if (notReady) throw const CloudNotReady('no tables');
  }

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) async {
    _check();
    _server._pushPlayers(accountId, players);
  }

  @override
  Future<void> pushSessions(List<CloudSession> sessions) async {
    _check();
    _server._pushSessions(accountId, sessions);
  }

  @override
  Future<void> deletePlayers(List<String> ids) async {
    _check();
    _server._deletePlayers(accountId, ids);
  }

  @override
  Future<void> deleteSessions(List<String> ids) async {
    _check();
    _server._deleteSessions(accountId, ids);
  }

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    _check();
    return _server._changesSince(accountId, cursor);
  }

  @override
  Future<void> claimOwnPlayer(String playerId) async {
    _check();
    claimCalls++;
    _server._claimOwnPlayer(accountId, playerId);
  }

  @override
  Future<List<CloudFriend>> friends() async {
    _check();
    return _server._friends(accountId);
  }

  @override
  Future<List<CloudShare>> sharedSessions() async {
    _check();
    if (failShares) throw StateError('share list cut short');
    return _server._sharedSessions(accountId);
  }

  @override
  Future<void> setHidden(String sessionId, bool hidden) async {
    _check();
    _server._setHidden(accountId, sessionId, hidden);
  }

  // The server's friends functions, for the tests that play with codes.

  /// `my_friend_code()`: the account's code, drawn the first time.
  Future<String> myFriendCode() async {
    _check();
    return _server._myFriendCode(accountId);
  }

  /// `rotate_friend_code()`: "Changer de code"; the old one stops working.
  Future<String> rotateFriendCode() async {
    _check();
    return _server._rotateFriendCode(accountId);
  }

  /// `request_friend(code)`: `sent`, `friends`, `already_friends`, `own`,
  /// `unknown`, `rate_limited` or `no_own_player`.
  Future<String> requestFriend(String code) async {
    _check();
    return _server._requestFriend(accountId, code);
  }

  /// `my_friend_requests()`.
  Future<List<FriendRequestRow>> friendRequests() async {
    _check();
    return _server._friendRequests(accountId);
  }

  /// `answer_friend_request(from, accept)`.
  Future<void> answerFriendRequest(
    String fromUser, {
    required bool accept,
  }) async {
    _check();
    _server._answerFriendRequest(accountId, fromUser, accept);
  }

  /// `remove_friend(friend)`: the shares stay, new sessions are not shared.
  Future<void> removeFriend(String friendUserId) async {
    _check();
    _server._removeFriend(accountId, friendUserId);
  }

  /// `delete_my_account()`.
  Future<void> deleteAccount() async {
    _check();
    _server._deleteAccount(accountId);
  }
}
