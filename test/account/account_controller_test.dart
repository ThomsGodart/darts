import 'dart:async';

import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_controller.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new password needs 8 characters, lower, upper, digit, symbol', () {
    expect(isStrongPassword('Secret-123'), isTrue);
    expect(isStrongPassword('Sec-12a'), isFalse);
    expect(isStrongPassword('secret-123'), isFalse);
    expect(isStrongPassword('SECRET-123'), isFalse);
    expect(isStrongPassword('Secret-abc'), isFalse);
    expect(isStrongPassword('Secret1234'), isFalse);
  });

  test('signing in syncs at once: the device uploads what it played', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpEventQueue();

    expect(rig.controller.user!.email, 'ana@example.com');
    expect(rig.local.pulls, 1);
    expect(rig.controller.status, SyncStatus.idle);
    expect(rig.controller.lastSynced, DateTime(2026, 12, 7, 18, 5));
  });

  test('a failed sync is told, and signing out then asks first', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    rig.cloud.offline = true;
    await rig.controller.signIn('ana@example.com', 'Secret-123');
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
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpEventQueue();

    await rig.controller.signOut();
    expect(rig.local.pulls, 2);
    expect(rig.local.cleared, isTrue);
    expect(rig.controller.user, isNull);
  });

  test('deleting the account keeps the device data, to upload again', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpEventQueue();

    await rig.controller.deleteAccount();
    expect(rig.gateway.exists('ana@example.com'), isFalse);
    expect(rig.local.unsynced, isTrue);
    expect(rig.local.cleared, isFalse);
    expect(rig.controller.user, isNull);
  });

  test('the device stops counting its sessions as the account\'s before '
      'the account is deleted', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpEventQueue();

    rig.gateway.failNext(AccountProblem.network);
    await expectLater(rig.controller.deleteAccount(), throwsA(anything));
    expect(rig.local.unsynced, isTrue);
    expect(rig.gateway.exists('ana@example.com'), isTrue);
  });

  test('a sync that outlives its timeout is told as failed, and no second '
      'one starts until it ends', () async {
    final cloud = _SlowCloud();
    final rig = AccountRig(
      cloud: cloud,
      syncTimeout: const Duration(milliseconds: 20),
    );
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await expectLater(rig.controller.sync(), throwsA(isA<TimeoutException>()));
    expect(rig.controller.status, SyncStatus.failed);

    await expectLater(rig.controller.sync(), throwsA(isA<TimeoutException>()));
    expect(cloud.pulls, 1);

    cloud.gate.complete();
    await pumpEventQueue();
    expect(rig.controller.status, SyncStatus.idle);
    await rig.controller.sync();
    expect(cloud.pulls, 2);
  });

  test(
    'if the device cannot be emptied, the account stays signed in',
    () async {
      final rig = AccountRig();
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();

      rig.local.clearFails = true;
      await expectLater(rig.controller.signOut(), throwsStateError);
      expect(rig.controller.user, isNotNull);

      rig.local.clearFails = false;
      await rig.controller.signOut();
      expect(rig.controller.user, isNull);
      expect(rig.local.cleared, isTrue);
    },
  );

  test('signed out, there is nothing to sync', () async {
    final rig = AccountRig();
    await rig.controller.sync();
    expect(rig.local.pulls, 0);
  });

  group('own player', () {
    Future<AccountRig> signedIn({String email = 'ana@example.com'}) async {
      final rig = AccountRig();
      rig.gateway.register(email, 'Secret-123');
      await rig.controller.signIn(email, 'Secret-123');
      await pumpEventQueue();
      return rig;
    }

    test('signing in gives the account its own player, named after the '
        'email, and records it on the account', () async {
      final rig = await signedIn();
      final own = rig.controller.ownPlayer!;
      expect(own.name, 'ana');
      expect(rig.controller.user!.playerId, own.id);
      expect([for (final p in await rig.players.active()) p.id], [own.id]);
    });

    test('a player of this device with that name becomes it', () async {
      final rig = AccountRig();
      final mine = await rig.players.add('Ana');
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();
      expect(rig.controller.ownPlayer!.id, mine.id);
      expect(await rig.players.active(), hasLength(1));
    });

    test('the account keeps its player from one sign-in to the next', () async {
      final rig = await signedIn();
      final own = rig.controller.ownPlayer!;
      await rig.controller.signOut();
      expect(rig.controller.ownPlayer, isNull);
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();
      expect(rig.controller.ownPlayer!.id, own.id);
    });

    test('Google gives its name to the player', () async {
      final rig = AccountRig();
      rig.gateway.googleName = 'Thomas G.';
      await rig.controller.signInWithGoogle();
      await pumpEventQueue();
      expect(rig.controller.ownPlayer!.name, 'Thomas G.');
    });

    test('the own player can be renamed, even to a name another has', () async {
      final rig = await signedIn();
      await rig.players.add('Bob');
      expect(await rig.controller.renameOwnPlayer('Annie'), isNull);
      expect(rig.controller.ownPlayer!.name, 'Annie');
      expect(await rig.controller.renameOwnPlayer('bob'), isNull);
      expect(rig.controller.ownPlayer!.name, 'bob');
      expect(
        await rig.controller.renameOwnPlayer(' '),
        PlayerNameProblem.empty,
      );
    });

    test('a player the account names but this device lacks yet is not '
        'made twice while the sync fails', () async {
      // A device whose catalog is empty, the account out of reach.
      final rig = AccountRig()..cloud.offline = true;
      rig.gateway
        ..register('ana@example.com', 'Secret-123')
        ..linkPlayer('user-ana@example.com', 'p-from-another-device');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();
      expect(rig.controller.ownPlayer, isNull);
      expect(await rig.players.active(), isEmpty);

      // Once reached, a player still missing is made again.
      rig.cloud.offline = false;
      await rig.controller.sync();
      await pumpEventQueue();
      expect(rig.controller.ownPlayer, isNotNull);
      expect(rig.controller.user!.playerId, rig.controller.ownPlayer!.id);
    });
  });

  group('own player on the server', () {
    Future<AccountRig> signedIn() async {
      final rig = AccountRig();
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();
      return rig;
    }

    /// What the device's push does: the own player's row reaches the
    /// account.
    Future<void> push(AccountRig rig) => rig.cloud.pushPlayers([
      CloudPlayer(
        id: rig.controller.ownPlayer!.id,
        name: rig.controller.ownPlayer!.name,
      ),
    ]);

    test('a player made by this sync is not claimed before its row '
        'reached the server', () async {
      final rig = await signedIn();
      expect(rig.cloud.claimCalls, 0);
      expect(rig.cloud.boundPlayerId, isNull);
    });

    test(
      'the sync that follows claims it, and no later one claims again',
      () async {
        final rig = await signedIn();
        await push(rig);
        await rig.controller.sync();
        expect(rig.cloud.claimCalls, 1);
        expect(rig.cloud.boundPlayerId, rig.controller.ownPlayer!.id);

        await rig.controller.sync();
        await rig.controller.sync();
        expect(rig.cloud.claimCalls, 1);
      },
    );

    test('a refused claim does not fail the sync, is told, and is not tried '
        'again until the next sign-in', () async {
      final rig = await signedIn();
      expect(rig.controller.ownPlayerClaimRefused, isFalse);
      await rig.controller.sync();
      expect(rig.controller.status, SyncStatus.idle);
      expect(rig.cloud.claimCalls, 1);
      expect(rig.cloud.boundPlayerId, isNull);
      expect(rig.controller.ownPlayerClaimRefused, isTrue);

      await push(rig);
      await rig.controller.sync();
      expect(rig.cloud.claimCalls, 1);

      await rig.controller.signOut();
      expect(rig.controller.ownPlayerClaimRefused, isFalse);
    });

    test('a claim that fails otherwise is tried again', () async {
      final cloud = _FlakyClaimCloud();
      final rig = AccountRig(cloud: cloud);
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();
      await push(rig);

      await rig.controller.sync();
      expect(rig.controller.ownPlayerClaimRefused, isFalse);
      expect(cloud.boundPlayerId, isNull);

      cloud.fails = false;
      await rig.controller.sync();
      expect(cloud.boundPlayerId, rig.controller.ownPlayer!.id);
    });

    test('tells each pull which player is its own', () async {
      final rig = await signedIn();
      await rig.controller.sync();
      expect(rig.local.ownPlayerIds.last, rig.controller.ownPlayer!.id);
    });

    test('two players named like the account: none is adopted, a new own '
        'player is made', () async {
      final rig = AccountRig();
      final first = await rig.players.add('ana');
      final second = await rig.players.add('Ana');
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();

      expect(rig.controller.ownPlayer!.id, isNot(first.id));
      expect(rig.controller.ownPlayer!.id, isNot(second.id));
      expect(await rig.players.active(), hasLength(3));
    });

    test('a friend called like the account is not adopted as its own '
        'player', () async {
      final rig = AccountRig();
      final friend = await rig.players.add('ana');
      rig.players.setFriend(friend, friend: true);
      rig.gateway.register('ana@example.com', 'Secret-123');
      await rig.controller.signIn('ana@example.com', 'Secret-123');
      await pumpEventQueue();

      expect(rig.controller.ownPlayer!.id, isNot(friend.id));
      expect(await rig.players.active(), hasLength(2));
    });
  });

  test('a server without the accounts\' tables is told apart', () async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    rig.cloud.notReady = true;
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpEventQueue();
    expect(rig.controller.status, SyncStatus.failed);
    expect(rig.controller.serverNotReady, isTrue);
  });
}

/// A server whose pull waits for [gate].
class _SlowCloud extends InMemoryCloudStore {
  final gate = Completer<void>();
  int pulls = 0;

  @override
  Future<CloudChanges> changesSince(String? cursor) async {
    pulls++;
    await gate.future;
    return super.changesSince(cursor);
  }
}

/// A server whose claim fails with a network error while [fails].
class _FlakyClaimCloud extends InMemoryCloudStore {
  bool fails = true;

  @override
  Future<void> claimOwnPlayer(String playerId) async {
    if (fails) throw StateError('network');
    return super.claimOwnPlayer(playerId);
  }
}
