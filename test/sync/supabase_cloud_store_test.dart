import 'dart:async';

import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/supabase_cloud_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every pushed player row carries avatar and link, null when cleared, '
      'so that clearing them reaches the server', () {
    final rows = SupabaseCloudStore.playerRows(const [
      CloudPlayer(id: 'a', name: 'Ana'),
      CloudPlayer(id: 'b', name: 'Bob', avatarIcon: 'bull', linkedTo: 'f'),
    ], 'owner');

    for (final row in rows) {
      expect(
        row.keys,
        containsAll(['avatar_icon', 'avatar_color', 'linked_to']),
      );
    }
    expect(rows[0]['avatar_icon'], isNull);
    expect(rows[0]['linked_to'], isNull);
    expect(rows[1]['avatar_icon'], 'bull');
    expect(rows[1]['linked_to'], 'f');
    expect(rows[0].keys, rows[1].keys);
  });

  test('a hidden flag no row took is a refusal, not a success', () {
    expect(
      () => SupabaseCloudStore.checkHiddenTaken(const []),
      throwsA(isA<CloudRefused>()),
    );
    SupabaseCloudStore.checkHiddenTaken(const [<String, dynamic>{}]);
  });

  test('a pull starts a minute before its cursor, to take a write saved '
      'after rows stamped later', () {
    expect(SupabaseCloudStore.pullFrom(null), isNull);
    expect(
      DateTime.parse(
        SupabaseCloudStore.pullFrom('2026-12-07T18:05:00.123456+00:00')!,
      ),
      DateTime.utc(2026, 12, 7, 18, 4, 0, 123, 456),
    );
  });

  testWidgets('a request that never answers fails after the timeout', (
    tester,
  ) async {
    Object? failure;
    SupabaseCloudStore.guarded(
      () => Completer<void>().future,
    ).catchError((Object error) => failure = error);
    await tester.pump(SupabaseCloudStore.requestTimeout);
    await tester.pump(const Duration(seconds: 1));
    expect(failure, isA<TimeoutException>());
  });
}
