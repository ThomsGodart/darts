import 'package:darts_points_counter/sync/supabase_cloud_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
