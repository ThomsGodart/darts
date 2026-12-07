import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:darts_points_counter/storage/drift_session_repository.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<void> markAllClean() async {
    await db
        .update(db.sessions)
        .write(const SessionsCompanion(dirty: Value(false)));
    await db
        .update(db.players)
        .write(const PlayersCompanion(dirty: Value(false)));
  }

  test('a new session has its own uid and waits to be pushed', () async {
    final repository = DriftSessionRepository(db);
    await repository.create();
    await repository.create();
    final rows = await db.select(db.sessions).get();
    expect(rows.map((r) => r.uid).toSet(), hasLength(2));
    expect(rows.every((r) => r.dirty), isTrue);
  });

  test('a played visit marks its session as changed', () async {
    final repository = DriftSessionRepository(db);
    final session = await repository.create();
    await repository.flush();
    await markAllClean();

    session.startGame([alice, bob]);
    await repository.flush();
    expect((await db.select(db.sessions).getSingle()).dirty, isTrue);

    session.submitVisitTotal(60);
    await repository.flush();
    await markAllClean();
    session.undo();
    await repository.flush();
    expect((await db.select(db.sessions).getSingle()).dirty, isTrue);
  });

  test('a deleted session is remembered until an account is told', () async {
    final repository = DriftSessionRepository(db);
    final session = await repository.create();
    session.startGame([alice, bob]);
    session.endSession();
    await repository.flush();
    final uid = (await db.select(db.sessions).getSingle()).uid;

    await repository.delete((await repository.played()).single.id);

    final deletion = await db.select(db.syncDeletions).getSingle();
    expect((deletion.uid, deletion.kind), (uid, 'session'));
  });

  test('renaming, archiving and playing mark a player as changed', () async {
    final catalog = DriftPlayerCatalog(db);
    final ana = await catalog.add('Ana');
    await markAllClean();
    await catalog.rename(ana, 'Anna');
    expect((await db.select(db.players).getSingle()).dirty, isTrue);

    await markAllClean();
    await catalog.markPlayed([ana]);
    expect((await db.select(db.players).getSingle()).dirty, isTrue);

    await markAllClean();
    await catalog.remove(ana);
    final row = await db.select(db.players).getSingle();
    expect((row.archived, row.dirty), (true, true));
  });

  test('a player removed before playing is remembered as deleted', () async {
    final catalog = DriftPlayerCatalog(db);
    final ana = await catalog.add('Ana');
    await catalog.remove(ana);
    final deletion = await db.select(db.syncDeletions).getSingle();
    expect((deletion.uid, deletion.kind), (ana.id, 'player'));
  });
}
