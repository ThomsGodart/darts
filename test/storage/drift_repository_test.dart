import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/helpers.dart';
import '../session/repository_contract.dart';

void main() {
  repositoryContract('drift (in-memory SQLite)', () {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    return () => DriftSessionRepository(database);
  });

  test('a session this version cannot read is left out, not the whole '
      'history', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftSessionRepository(database);
    final mine = await repository.create();
    mine
      ..startGame([alice, bob])
      ..endSession();
    await repository.flush();

    // A friend's session with an event a newer app wrote.
    final id = await database
        .into(database.sessions)
        .insert(
          SessionsCompanion.insert(
            uid: const Value('theirs'),
            fromFriend: const Value(true),
          ),
        );
    await database
        .into(database.sessionEvents)
        .insert(
          SessionEventsCompanion.insert(
            sessionId: id,
            seq: 0,
            type: 'fromTheFuture',
            payload: '{}',
          ),
        );

    expect(await repository.played(), hasLength(1));
  });
}
