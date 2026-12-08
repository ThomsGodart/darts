import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:darts_points_counter/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';

/// Takes one changed player and one hidden flag; restoring them fails.
class _Local extends FakeSyncLocal {
  bool restoreFails = false;
  int restored = 0;

  @override
  Future<LocalChanges> takeChanges(String accountId) async =>
      const LocalChanges(
        players: [CloudPlayer(id: 'p', name: 'Ana')],
        hidden: [CloudShare(sessionId: 's', hidden: true)],
      );

  @override
  Future<void> restoreChanges(LocalChanges changes) async {
    restored++;
    if (restoreFails) throw StateError('disk full');
  }
}

class _Cloud extends InMemoryCloudStore {
  Object? pushFails;
  Object? hiddenFails;

  @override
  Future<void> pushPlayers(List<CloudPlayer> players) async {
    if (pushFails case final error?) throw error;
    return super.pushPlayers(players);
  }

  @override
  Future<void> setHidden(String sessionId, bool hidden) async {
    if (hiddenFails case final error?) throw error;
    return super.setHidden(sessionId, hidden);
  }
}

void main() {
  test('a failed restore does not hide why the push failed', () async {
    final local = _Local()..restoreFails = true;
    final cloud = _Cloud()..pushFails = const CloudNotReady('no tables');
    await expectLater(
      SyncEngine(local, cloud).run('a'),
      throwsA(isA<CloudNotReady>()),
    );
    expect(local.restored, 1);
  });

  test('a hidden flag the server refuses does not stop the sync', () async {
    final local = _Local();
    final cloud = _Cloud()..hiddenFails = const CloudRefused('no such share');
    await SyncEngine(local, cloud).run('a');
    expect(local.pulls, 1);
    expect(local.restored, 0);
  });

  test('a hidden flag that failed otherwise is restored', () async {
    final local = _Local();
    final cloud = _Cloud()..hiddenFails = StateError('offline');
    await expectLater(SyncEngine(local, cloud).run('a'), throwsStateError);
    expect(local.restored, 1);
  });
}
