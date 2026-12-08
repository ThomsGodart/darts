import 'package:drift/drift.dart';

import '../session/player_catalog_rules.dart';
import '../session/session.dart';
import 'app_database.dart';
import 'uuid.dart';

/// Keeps the player catalog in the app's SQLite database.
class DriftPlayerCatalog implements PlayerCatalog {
  DriftPlayerCatalog(this._db);

  final AppDatabase _db;

  Future<List<CatalogEntry>> _entries() async => [
    for (final row in await _db.select(_db.players).get())
      CatalogEntry(
        Player(
          id: row.uid!,
          name: row.name,
          avatarIcon: row.avatarIcon,
          avatarColor: row.avatarColor,
          isFriend: row.friendAccount != null,
        ),
        archived: row.archived,
        hasPlayed: row.hasPlayed,
      ),
  ];

  /// Writes [row] to the row of [player]; only players of this catalog have
  /// one, and a missing one is an error, not a change that went nowhere.
  Future<void> _update(Player player, PlayersCompanion row) async {
    final changed = await (_db.update(
      _db.players,
    )..where((p) => p.uid.equals(player.id))).write(row);
    if (changed == 0) throw StateError('no player ${player.id} in the catalog');
  }

  @override
  Future<List<Player>> active() async =>
      playersByName(await _entries(), archived: false);

  @override
  Future<List<Player>> archived() async =>
      playersByName(await _entries(), archived: true);

  @override
  Future<PlayerNameProblem?> nameProblem(
    String name, {
    Player? renaming,
  }) async => nameProblemAmong(await _entries(), name, renaming: renaming);

  // Check and write in one transaction: drift runs transactions one at a
  // time, so two quick taps cannot both pass the name check.
  @override
  Future<Player> add(String name) => _db.transaction(() async {
    final checked = checkedPlayerName(await _entries(), name);
    final uid = newUuid();
    await _db
        .into(_db.players)
        .insert(PlayersCompanion.insert(name: checked, uid: Value(uid)));
    return Player(id: uid, name: checked);
  });

  @override
  Future<void> rename(Player player, String name) => _db.transaction(() async {
    final checked = checkedPlayerName(await _entries(), name, renaming: player);
    await _update(
      player,
      PlayersCompanion(name: Value(checked), dirty: const Value(true)),
    );
  });

  @override
  Future<void> remove(Player player) => _db.transaction(() async {
    final row = await (_db.select(
      _db.players,
    )..where((p) => p.uid.equals(player.id))).getSingleOrNull();
    if (row == null) return;
    if (row.hasPlayed) {
      await _update(
        player,
        const PlayersCompanion(archived: Value(true), dirty: Value(true)),
      );
    } else {
      await (_db.delete(_db.players)..where((p) => p.id.equals(row.id))).go();
      await _db
          .into(_db.syncDeletions)
          .insertOnConflictUpdate(
            SyncDeletionsCompanion.insert(uid: player.id, kind: 'player'),
          );
    }
  });

  @override
  Future<void> restore(Player player) => _db.transaction(() async {
    final entries = await _entries();
    final entry = entries.where((e) => e.player.id == player.id).firstOrNull;
    if (entry == null) {
      throw StateError('no player ${player.id} in the catalog');
    }
    if (!entry.archived) return;
    checkedPlayerName(entries, entry.player.name);
    // Back among the players, no longer shown under a friend.
    await _update(
      player,
      const PlayersCompanion(
        archived: Value(false),
        linkedTo: Value(null),
        dirty: Value(true),
      ),
    );
  });

  @override
  Future<void> link(Player player, Player friend) => _db.transaction(() async {
    final rows = {
      for (final row in await _db.select(_db.players).get()) row.uid: row,
    };
    final local = rows[player.id];
    if (local == null ||
        local.friendAccount != null ||
        rows[friend.id]?.friendAccount == null) {
      throw ArgumentError.value(player.id, 'player', 'cannot be linked');
    }
    await _update(
      player,
      PlayersCompanion(
        archived: const Value(true),
        linkedTo: Value(friend.id),
        dirty: const Value(true),
      ),
    );
  });

  @override
  Future<void> setAvatar(Player player, {String? icon, String? color}) async {
    checkAvatarIds(icon, color);
    await _update(
      player,
      PlayersCompanion(
        avatarIcon: Value(icon),
        avatarColor: Value(color),
        dirty: const Value(true),
      ),
    );
  }

  @override
  Future<void> markPlayed(Iterable<Player> players) async {
    final ids = [for (final p in players) p.id];
    await (_db.update(
      _db.players,
    )..where((p) => p.uid.isIn(ids) & p.hasPlayed.equals(false))).write(
      const PlayersCompanion(hasPlayed: Value(true), dirty: Value(true)),
    );
  }
}
