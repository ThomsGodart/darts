import 'package:supabase_flutter/supabase_flutter.dart';

import '../sync/cloud.dart';
import '../sync/supabase_cloud_store.dart';
import 'friends_gateway.dart';
import 'in_memory_friends_gateway.dart' show friendOutcomeOf;

/// The friends functions of the server (`supabase/migrations`), called as
/// the signed-in account. A function the server lacks is told as
/// [CloudNotReady].
class SupabaseFriendsGateway implements FriendsGateway {
  SupabaseFriendsGateway(this._client) : _store = SupabaseCloudStore(_client);

  final SupabaseClient _client;
  final SupabaseCloudStore _store;

  /// P0001: the server refuses (no own player bound yet), told as
  /// [CloudRefused].
  Future<T> _rpc<T>(String name, [Map<String, Object?>? params]) =>
      SupabaseCloudStore.guarded(() async {
        try {
          return await _client.rpc<T>(name, params: params);
        } on PostgrestException catch (error) {
          if (error.code == 'P0001') throw CloudRefused(error.message);
          rethrow;
        }
      });

  @override
  Future<String> myCode() => _rpc<String>('my_friend_code');

  @override
  Future<String> changeCode() => _rpc<String>('rotate_friend_code');

  @override
  Future<FriendRequestOutcome> request(String code) async =>
      friendOutcomeOf(await _rpc<String>('request_friend', {'p_code': code}));

  @override
  Future<List<FriendRequest>> requests() async {
    final rows = await _rpc<List<dynamic>>('my_friend_requests');
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        FriendRequest(
          fromUser: row['from_user']! as String,
          name: row['name']! as String,
          avatarIcon: row['avatar_icon'] as String?,
          avatarColor: row['avatar_color'] as String?,
        ),
    ];
  }

  @override
  Future<void> answer(String fromUser, {required bool accept}) => _rpc<void>(
    'answer_friend_request',
    {'p_from': fromUser, 'p_accept': accept},
  );

  @override
  Future<void> remove(String friendUserId) =>
      _rpc<void>('remove_friend', {'p_friend': friendUserId});

  @override
  Future<List<CloudFriend>> friends() => _store.friends();
}
