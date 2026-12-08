import 'package:supabase_flutter/supabase_flutter.dart';

import 'cloud.dart';

/// The signed-in account's rows in Supabase (`supabase/migrations`).
/// Row-level security keeps each request to the account's own rows.
class SupabaseCloudStore implements CloudStore {
  SupabaseCloudStore(this._client);

  /// PostgREST's answers for a table or function it does not know, and
  /// Postgres's own: the migration is missing.
  static const _missing = {'PGRST205', 'PGRST202', '42P01', '42883'};

  /// PostgREST's answer for a column it does not know: the friends
  /// migration (avatars) is missing.
  static const _missingColumn = 'PGRST204';

  /// Runs [request], a missing schema told as [CloudNotReady].
  static Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on PostgrestException catch (error) {
      if (_missing.contains(error.code) || error.code == _missingColumn) {
        throw CloudNotReady(error);
      }
      rethrow;
    }
  }

  final SupabaseClient _client;

  /// The most rows one request returns (`max_rows` in the API settings).
  static const _page = 1000;

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) => _call(
    () => _client.from('players').upsert([
      for (final p in players)
        {
          'id': p.id,
          'name': p.name,
          'archived': p.archived,
          'has_played': p.hasPlayed,
          'deleted_at': null,
          // Only sent once one is chosen: a server before the friends
          // migration has no such columns and refuses the request, told
          // as CloudNotReady.
          if (_anyAvatar(players)) 'avatar_icon': p.avatarIcon,
          if (_anyAvatar(players)) 'avatar_color': p.avatarColor,
        },
    ], onConflict: 'id'),
  );

  static bool _anyAvatar(List<CloudPlayer> players) =>
      players.any((p) => p.avatarIcon != null || p.avatarColor != null);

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
