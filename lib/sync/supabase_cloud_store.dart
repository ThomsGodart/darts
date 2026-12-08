import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'cloud.dart';

/// The signed-in account's rows in Supabase (`supabase/migrations`).
/// Row-level security keeps each request to the account's own rows.
class SupabaseCloudStore implements CloudStore {
  SupabaseCloudStore(this._client);

  /// PostgREST's answers for a table or function it does not know, and
  /// Postgres's own: the migration is missing. 42P10: no unique key on
  /// (owner_id, id) for the players' upsert, the friends migration's.
  static const _missing = {'PGRST205', 'PGRST202', '42P01', '42883', '42P10'};

  /// PostgREST's answer for a column it does not know: the friends
  /// migration (avatars) is missing.
  static const _missingColumn = 'PGRST204';

  /// How long one request may take: a request that never answers would
  /// otherwise keep the sync busy until the app restarts.
  static const requestTimeout = Duration(seconds: 20);

  /// Runs [request], a missing schema told as [CloudNotReady], a request
  /// that takes longer than [requestTimeout] as a [TimeoutException].
  static Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request().timeout(requestTimeout);
    } on PostgrestException catch (error) {
      if (_missing.contains(error.code) || error.code == _missingColumn) {
        throw CloudNotReady(error);
      }
      rethrow;
    }
  }

  /// [_call], for the friends gateway.
  static Future<T> guarded<T>(Future<T> Function() request) => _call(request);

  final SupabaseClient _client;

  /// The most rows one request returns (`max_rows` in the API settings).
  static const _page = 1000;

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) => _call(
    () => _client
        .from('players')
        .upsert(
          playerRows(players, _client.auth.currentUser?.id),
          onConflict: 'owner_id,id',
        ),
  );

  /// The rows of [players] to upsert. Every row carries the avatar and link
  /// columns, null when cleared: a key left out would keep the old value on
  /// the server, and the next pull would bring it back. A server before the
  /// friends migration refuses them, told as CloudNotReady.
  static List<Map<String, Object?>> playerRows(
    List<CloudPlayer> players,
    String? ownerId,
  ) => [
    for (final p in players)
      {
        'id': p.id,
        'owner_id': ?ownerId,
        'name': p.name,
        'archived': p.archived,
        'has_played': p.hasPlayed,
        'deleted_at': null,
        'avatar_icon': p.avatarIcon,
        'avatar_color': p.avatarColor,
        'linked_to': p.linkedTo,
      },
  ];

  @override
  Future<void> pushSessions(List<CloudSession> sessions) => _call(
    () => _client.from('sessions').upsert([
      for (final s in sessions)
        {
          'id': s.id,
          'created_at': s.createdAt.toUtc().toIso8601String(),
          'events': s.events,
          'deleted_at': null,
        },
    ], onConflict: 'id'),
  );

  @override
  Future<void> deletePlayers(List<String> ids) => _call(
    () => _client
        .from('players')
        .update({'deleted_at': _now()})
        .inFilter('id', ids),
  );

  @override
  Future<void> deleteSessions(List<String> ids) => _call(
    () => _client
        .from('sessions')
        .update({'deleted_at': _now(), 'events': <Object?>[]})
        .inFilter('id', ids),
  );

  @override
  Future<void> claimOwnPlayer(String playerId) => _call(
    () => _client.rpc<void>('claim_own_player', params: {'p_player': playerId}),
  );

  @override
  Future<List<CloudFriend>> friends() async {
    final rows = await _call(() => _client.rpc<List<dynamic>>('my_friends'));
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        CloudFriend(
          userId: row['user_id']! as String,
          playerId: row['player_id']! as String,
          name: row['name']! as String,
          avatarIcon: row['avatar_icon'] as String?,
          avatarColor: row['avatar_color'] as String?,
          since: DateTime.tryParse(row['since'] as String? ?? ''),
        ),
    ];
  }

  @override
  Future<List<CloudShare>> sharedSessions() async {
    final shares = <CloudShare>[];
    while (true) {
      final page = await _call(
        () => _client
            .from('session_shares')
            .select('session_id, hidden')
            .order('session_id')
            .range(shares.length, shares.length + _page - 1),
      );
      shares.addAll([
        for (final row in page)
          CloudShare(
            sessionId: row['session_id']! as String,
            hidden: row['hidden']! as bool,
          ),
      ]);
      if (page.length < _page) return shares;
    }
  }

  @override
  Future<void> setHidden(String sessionId, bool hidden) async {
    final taken = await _call(
      () => _client
          .from('session_shares')
          .update({'hidden': hidden})
          .eq('session_id', sessionId)
          .select(),
    );
    checkHiddenTaken(taken);
  }

  /// Row-level security answers an update of rows it hides with success and
  /// no row: that is a refusal.
  static void checkHiddenTaken(List<Object?> taken) {
    if (taken.isEmpty) throw const CloudRefused('no such share');
  }

  static String _now() => DateTime.now().toUtc().toIso8601String();

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    final from = pullFrom(cursor);
    final players = await _rowsSince('players', from);
    final sessions = await _rowsSince('sessions', from);
    final latest = [
      for (final row in [...players, ...sessions]) row['updated_at']! as String,
    ]..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));
    return CloudChanges(
      players: [
        for (final row in players)
          CloudPlayer(
            id: row['id']! as String,
            name: row['name']! as String,
            archived: row['archived']! as bool,
            hasPlayed: row['has_played']! as bool,
            avatarIcon: row['avatar_icon'] as String?,
            avatarColor: row['avatar_color'] as String?,
            linkedTo: row['linked_to'] as String?,
            deleted: row['deleted_at'] != null,
          ),
      ],
      sessions: [
        for (final row in sessions)
          CloudSession(
            id: row['id']! as String,
            createdAt: DateTime.parse(row['created_at']! as String),
            events: [
              for (final e in row['events']! as List)
                (e as Map).cast<String, Object?>(),
            ],
            deleted: row['deleted_at'] != null,
            ownerId: row['owner_id'] as String?,
          ),
      ],
      // From the latest change seen on: a row changed in the same instant
      // comes again, which is harmless.
      cursor: latest.lastOrNull ?? cursor,
    );
  }

  /// Where a pull starts: a minute before [cursor]. The server stamps a
  /// row when it writes it, and a write saved after rows already pulled
  /// can carry an earlier stamp than theirs; pulling a minute back takes
  /// it. Rows already held come back unchanged and are skipped.
  static String? pullFrom(String? cursor) => cursor == null
      ? null
      : DateTime.parse(cursor)
            .toUtc()
            .subtract(const Duration(minutes: 1))
            .toIso8601String();

  /// Every row of [table] changed from [cursor] on, oldest first.
  Future<List<Map<String, dynamic>>> _rowsSince(
    String table,
    String? cursor,
  ) async {
    final rows = <Map<String, dynamic>>[];
    var from = cursor;
    while (true) {
      var query = _client.from(table).select();
      if (from != null) query = query.gte('updated_at', from);
      final page = await _call(() => query.order('updated_at').limit(_page));
      rows.addAll(page);
      if (page.length < _page) return rows;
      final last = page.last['updated_at']! as String;
      // A full page within one instant would loop: stop there.
      if (last == from) return rows;
      from = last;
    }
  }
}
