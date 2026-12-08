import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_controller.dart';
import 'package:darts_points_counter/friends/in_memory_friends_gateway.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';

/// A device side of the sync that only counts what it is asked.
class FakeSyncLocal implements SyncLocal {
  int pulls = 0;

  /// The own player id each pull was told, in order.
  final ownPlayerIds = <String?>[];
  bool cleared = false;
  bool unsynced = false;

  /// Makes [clear] fail.
  bool clearFails = false;

  @override
  Future<LocalChanges> takeChanges(String accountId) async =>
      const LocalChanges();

  @override
  Future<void> restoreChanges(LocalChanges changes) async {}

  @override
  Future<void> forgetDeletions(LocalChanges changes) async {}

  @override
  Future<void> applyFriends(List<CloudFriend> friends) async {}

  @override
  Future<void> applyPlayers(
    List<CloudPlayer> players, {
    String? ownPlayerId,
  }) async {
    pulls++;
    ownPlayerIds.add(ownPlayerId);
  }

  @override
  Future<void> applySessions(
    List<CloudSession> sessions, {
    required String accountId,
  }) async {}

  @override
  Future<void> applyShares(List<CloudShare> shares) async {}

  @override
  Future<String?> readCursor(String accountId) async => null;

  @override
  Future<void> writeCursor(String accountId, String cursor) async {}

  @override
  Future<void> clear() async {
    if (clearFails) throw StateError('disk full');
    cleared = true;
  }

  @override
  Future<void> markAllUnsynced() async => unsynced = true;
}

/// An account, its sync and what they touched.
class AccountRig {
  /// [playerStorage] holds the device's players: the app's, when it
  /// runs on the same storage.
  AccountRig({
    bool confirmsEmail = false,
    bool offersGoogle = true,
    InMemoryPlayerStorage? playerStorage,
    InMemoryCloudStore? cloud,
    Duration? syncTimeout,
  }) : cloud = cloud ?? InMemoryCloudStore(),
       gateway = InMemoryAccountGateway(
         confirmsEmail: confirmsEmail,
         offersGoogle: offersGoogle,
       ),
       players = InMemoryPlayerCatalog(playerStorage) {
    controller = AccountController(
      gateway,
      SyncEngine(local, this.cloud),
      players: players,
      friends: InMemoryFriendsGateway(this.cloud),
      now: () => DateTime(2026, 12, 7, 18, 5),
      syncTimeout: syncTimeout ?? const Duration(seconds: 30),
    );
  }

  final InMemoryAccountGateway gateway;
  final InMemoryPlayerCatalog players;
  final local = FakeSyncLocal();
  final InMemoryCloudStore cloud;
  late final AccountController controller;
}
