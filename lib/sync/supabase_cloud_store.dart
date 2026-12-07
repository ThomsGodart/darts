import 'package:supabase_flutter/supabase_flutter.dart';

import 'cloud.dart';

/// The signed-in account's rows in Supabase (`supabase/migrations`).
/// Row-level security keeps each request to the account's own rows.
class SupabaseCloudStore implements CloudStore {
  SupabaseCloudStore(this._client);

  final SupabaseClient _client;

  /// The most rows one request returns (`max_rows` in the API settings).
  static const _page = 1000;

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) =>
      _client.from('players').upsert([
        for (final p in players)
          {
            'id': p.id,
            'name': p.name,
            'archived': p.archived,
            'has_played': p.hasPlayed,
            'deleted_at': null,
          },
      ], onConflict: 'id');

  @override
  Future<void> pushSessions(List<CloudSession> sessions) =>
      _client.from('sessions').upsert([
        for (final s in sessions)
          {
            'id': s.id,
            'created_at': s.createdAt.toUtc().toIso8601String(),
            'events': s.events,
            'deleted_at': null,
          },
      ], onConflict: 'id');

  @override
  Future<void> deletePlayers(List<String> ids) => _client
      .from('players')
      .update({'deleted_at': _now()})
      .inFilter('id', ids);

  @override
  Future<void> deleteSessions(List<String> ids) => _client
      .from('sessions')
      .update({'deleted_at': _now(), 'events': <Object?>[]})
      .inFilter('id', ids);

  static String _now() => DateTime.now().toUtc().toIso8601String();

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    final players = await _rowsSince('players', cursor);
    final sessions = await _rowsSince('sessions', cursor);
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
      final page = await query.order('updated_at').limit(_page);
      rows.addAll(page);
      if (page.length < _page) return rows;
      final last = page.last['updated_at']! as String;
      // A full page within one instant would loop: stop there.
      if (last == from) return rows;
      from = last;
    }
  }
}
