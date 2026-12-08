import '../sync/cloud.dart';

/// What `request_friend` answers: a status, never who owns the code.
enum FriendRequestOutcome {
  /// The owner was asked.
  sent,

  /// The owner had asked first: now friends.
  friends,
  alreadyFriends,

  /// The caller's own code.
  own,

  /// Wrong, or replaced by a new one: the same answer.
  unknown,

  /// Ten wrong codes in an hour.
  rateLimited,

  /// The caller's own player is not bound on the server yet.
  noOwnPlayer,
}

/// A request waiting for the caller: what the requester shows by asking.
class FriendRequest {
  const FriendRequest({
    required this.fromUser,
    required this.name,
    this.avatarIcon,
    this.avatarColor,
  });

  final String fromUser;
  final String name;
  final String? avatarIcon;
  final String? avatarColor;
}

/// The friend codes and requests of the signed-in account (docs/adr/0012),
/// by the server's functions. Every call throws [CloudNotReady] when the
/// server lacks the friends migration, and another error when it cannot be
/// reached.
abstract interface class FriendsGateway {
  /// The account's 8-character code, drawn the first time.
  Future<String> myCode();

  /// "Changer de code": a new code; the old one stops working at once.
  Future<String> changeCode();

  Future<FriendRequestOutcome> request(String code);

  Future<List<FriendRequest>> requests();

  Future<void> answer(String fromUser, {required bool accept});

  /// "Retirer": ends the friendship. Sessions already shared stay on both
  /// sides; later ones are not shared.
  Future<void> remove(String friendUserId);

  /// The account's friends, with their own player's name and avatar.
  Future<List<CloudFriend>> friends();
}
