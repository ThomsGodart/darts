import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/storage/app_database.dart';
import 'package:darts_points_counter/storage/drift_player_catalog.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../session/player_catalog_contract.dart';

void main() {
  playerCatalogContract('drift (in-memory SQLite)', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    return () => DriftPlayerCatalog(database);
  });

  group('rows that vanished or were linked', () {
    late AppDatabase db;
    late DriftPlayerCatalog catalog;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      catalog = DriftPlayerCatalog(db);
    });

    test('a change to a player gone from the catalog is told', () async {
      final ana = await catalog.add('Ana');
      await db.delete(db.players).go();
      await expectLater(
        catalog.setAvatar(ana, icon: 'dart', color: 'red'),
        throwsStateError,
      );
      await expectLater(catalog.rename(ana, 'Anna'), throwsStateError);
      await expectLater(catalog.restore(ana), throwsStateError);
    });

    test('restoring a player linked to a friend unlinks it', () async {
      final ana = await catalog.add('Ana');
      await db
          .into(db.players)
          .insert(
            PlayersCompanion.insert(
              name: 'Fred',
              uid: const Value('friend-1'),
              friendAccount: const Value('user-fred'),
            ),
          );
      await catalog.link(
        ana,
        const Player(id: 'friend-1', name: 'Fred', isFriend: true),
      );
      await catalog.restore(ana);

      final row = await (db.select(
        db.players,
      )..where((p) => p.uid.equals(ana.id))).getSingle();
      expect(row.archived, isFalse);
      expect(row.linkedTo, isNull);
    });
  });
}
