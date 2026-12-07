import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_controller.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';

/// A device side of the sync that only counts what it is asked.
class FakeSyncLocal implements SyncLocal {
  int pulls = 0;
  bool cleared = false;
  bool unsynced = false;

  @override
  Future<LocalChanges> takeChanges() async => const LocalChanges();

  @override
  Future<void> restoreChanges(LocalChanges changes) async {}

  @override
  Future<void> forgetDeletions(LocalChanges changes) async {}

  @override
  Future<void> applyPlayers(List<CloudPlayer> players) async => pulls++;

  @override
  Future<void> applySessions(List<CloudSession> sessions) async {}

  @override
  Future<String?> readCursor(String accountId) async => null;

  @override
  Future<void> writeCursor(String accountId, String cursor) async {}

  @override
  Future<void> clear() async => cleared = true;

  @override
  Future<void> markAllUnsynced() async => unsynced = true;
}

/// An account, its sync and what they touched.
class AccountRig {
  AccountRig({bool confirmsEmail = false, bool offersGoogle = true})
    : gateway = InMemoryAccountGateway(
        confirmsEmail: confirmsEmail,
        offersGoogle: offersGoogle,
      ) {
    controller = AccountController(
      gateway,
      SyncEngine(local, cloud),
      now: () => DateTime(2026, 12, 7, 18, 5),
    );
  }

  final InMemoryAccountGateway gateway;
  final local = FakeSyncLocal();
  final cloud = InMemoryCloudStore();
  late final AccountController controller;
}
