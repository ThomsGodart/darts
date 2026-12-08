import '../sync/cloud.dart';
import '../sync/in_memory_server.dart';
import 'friends_gateway.dart';

/// [FriendsGateway] over one account's view of an [InMemoryServer], for
/// tests.
class InMemoryFriendsGateway implements FriendsGateway {
  InMemoryFriendsGateway(this._view);

  final InMemoryCloudStore _view;

  @override
  Future<String> myCode() => _view.myFriendCode();

  @override
  Future<String> changeCode() => _view.rotateFriendCode();

  @override
  Future<FriendRequestOutcome> request(String code) async =>
      friendOutcomeOf(await _view.requestFriend(code));

  @override
  Future<List<FriendRequest>> requests() async => [
    for (final r in await _view.friendRequests())
      FriendRequest(
        fromUser: r.fromUser,
        name: r.name,
        avatarIcon: r.avatarIcon,
        avatarColor: r.avatarColor,
      ),
  ];

  @override
  Future<void> answer(String fromUser, {required bool accept}) =>
      _view.answerFriendRequest(fromUser, accept: accept);

  @override
  Future<void> remove(String friendUserId) => _view.removeFriend(friendUserId);

  @override
  Future<List<CloudFriend>> friends() => _view.friends();
}

/// The outcome the server's status [name] stands for; a status this app
/// does not know is told as an unknown code.
FriendRequestOutcome friendOutcomeOf(String name) => switch (name) {
  'sent' => FriendRequestOutcome.sent,
  'friends' => FriendRequestOutcome.friends,
  'already_friends' => FriendRequestOutcome.alreadyFriends,
  'own' => FriendRequestOutcome.own,
  'rate_limited' => FriendRequestOutcome.rateLimited,
  'no_own_player' => FriendRequestOutcome.noOwnPlayer,
  _ => FriendRequestOutcome.unknown,
};
