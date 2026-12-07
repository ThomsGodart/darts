import 'package:darts_points_counter/account/account_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signing in syncs at once: the device uploads what it played', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'secret-123');
    await rig.controller.signIn('ana@example.com', 'secret-123');
    await pumpEventQueue();

    expect(rig.controller.user!.email, 'ana@example.com');
    expect(rig.local.pulls, 1);
    expect(rig.controller.status, SyncStatus.idle);
    expect(rig.controller.lastSynced, DateTime(2026, 12, 7, 18, 5));
  });

  test('a failed sync is told, and signing out then asks first', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'secret-123');
    rig.cloud.offline = true;
    await rig.controller.signIn('ana@example.com', 'secret-123');
    await pumpEventQueue();
    expect(rig.controller.status, SyncStatus.failed);

    await expectLater(
      rig.controller.signOut(),
      throwsA(isA<UnsyncedChanges>()),
    );
    expect(rig.controller.user, isNotNull);
    expect(rig.local.cleared, isFalse);

    await rig.controller.signOut(losingChanges: true);
    expect(rig.controller.user, isNull);
    expect(rig.local.cleared, isTrue);
  });

  test('signing out syncs, then empties the device', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'secret-123');
    await rig.controller.signIn('ana@example.com', 'secret-123');
    await pumpEventQueue();

    await rig.controller.signOut();
    expect(rig.local.pulls, 2);
    expect(rig.local.cleared, isTrue);
    expect(rig.controller.user, isNull);
  });

  test('deleting the account keeps the device data, to upload again', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'secret-123');
    await rig.controller.signIn('ana@example.com', 'secret-123');
    await pumpEventQueue();

    await rig.controller.deleteAccount();
    expect(rig.gateway.exists('ana@example.com'), isFalse);
    expect(rig.local.unsynced, isTrue);
    expect(rig.local.cleared, isFalse);
    expect(rig.controller.user, isNull);
  });

  test('signed out, there is nothing to sync', () async {
    final rig = AccountRig();
    await rig.controller.sync();
    expect(rig.local.pulls, 0);
  });
}
