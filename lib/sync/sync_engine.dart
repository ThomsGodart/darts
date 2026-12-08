import 'package:flutter/foundation.dart' show debugPrint;

import 'cloud.dart';

/// What this device changed since its last push.
class LocalChanges {
  const LocalChanges({
    this.players = const [],
    this.sessions = const [],
    this.deletedPlayers = const [],
    this.deletedSessions = const [],
    this.hidden = const [],
  });

  final List<CloudPlayer> players;
  final List<CloudSession> sessions;
  final List<String> deletedPlayers;
  final List<String> deletedSessions;

  /// The hidden flag of the friends' sessions changed here: the only
  /// thing of a friend's session that is ever pushed.
  final List<CloudShare> hidden;
}

/// The device's side of a sync.
abstract interface class SyncLocal {
  /// The rows changed since the last push that belong in account
  /// [accountId], marked as pushed: every player, but only the sessions
  /// played since this device signed in to it, or pulled from it. A
  /// change made meanwhile marks its row again.
  Future<LocalChanges> takeChanges(String accountId);

  /// Marks [changes] as not pushed again, after a push failed.
  Future<void> restoreChanges(LocalChanges changes);

  /// Forgets the deletions of [changes] and counts their sessions as the
  /// account's: the account was told.
  Future<void> forgetDeletions(LocalChanges changes);

  /// Takes the account's friends: each one's own player is a catalog
  /// player, marked as that friend's, with the name and avatar the friend
  /// gave it. Runs before [applyPlayers], so that a pulled row with a
  /// friend's id updates the friend row (docs/adr/0012).
  Future<void> applyFriends(List<CloudFriend> friends);

  /// Takes the players changed in the account. A player still changed
  /// here is kept as it is: it is pushed next. [ownPlayerId] is the
  /// account's own player, when known. Players are told apart by id only:
  /// two of the same name stay two (docs/adr/0012, amended 2026-12-08).
  Future<void> applyPlayers(List<CloudPlayer> players, {String? ownPlayerId});

  /// Takes the sessions changed in the account [accountId], but neither
  /// a session still changed here nor the open one. A session whose
  /// owner is not [accountId] (a friend's, or none) is stored read-only,
  /// whatever way it came, and always as the server has it.
  Future<void> applySessions(
    List<CloudSession> sessions, {
    required String accountId,
  });

  /// Takes the list of sessions shared with the account: a friend's
  /// session missing from it is dropped, and the hidden flag follows it
  /// unless it was changed here and not pushed yet.
  Future<void> applyShares(List<CloudShare> shares);

  Future<String?> readCursor(String accountId);

  Future<void> writeCursor(String accountId, String cursor);

  /// Removes the account's sessions, and every player: the device is
  /// signed out. Sessions played without the account stay.
  Future<void> clear();

  /// Marks every row as never pushed: the account is gone. Its sessions
  /// stay on the device only; its players would go to the next account.
  Future<void> markAllUnsynced();
}

/// Brings the device and the signed-in account to the same rows
/// (docs/adr/0008): pushes what changed here, then pulls what changed
/// there.
class SyncEngine {
  SyncEngine(this._local, this._cloud, {this.beforeSync});

  final SyncLocal _local;
  final CloudStore _cloud;

  /// Runs first: stores what was played, so that the push takes it.
  final Future<void> Function()? beforeSync;

  /// Throws when the account could not be reached; nothing is lost.
  /// [ownPlayerId] is the account's own player, when this device knows it.
  Future<void> run(String accountId, {String? ownPlayerId}) async {
    await beforeSync?.call();
    await _push(accountId);
    final cursor = await _local.readCursor(accountId);
    final changes = await _cloud.changesSince(cursor);
    final friends = await _cloud.friends();
    // Read before anything is applied: a failure leaves the device as it was.
    final shares = await _cloud.sharedSessions();
    await _local.applyFriends(friends);
    await _local.applyPlayers(changes.players, ownPlayerId: ownPlayerId);
    await _local.applySessions(changes.sessions, accountId: accountId);
    await _local.applyShares(shares);
    if (changes.cursor case final next?) {
      await _local.writeCursor(accountId, next);
    }
  }

  Future<void> _push(String accountId) async {
    final changes = await _local.takeChanges(accountId);
    try {
      if (changes.players.isNotEmpty) {
        await _cloud.pushPlayers(changes.players);
      }
      for (var i = 0; i < changes.sessions.length; i += _batch) {
        await _cloud.pushSessions(
          changes.sessions.skip(i).take(_batch).toList(),
        );
      }
      if (changes.deletedPlayers.isNotEmpty) {
        await _cloud.deletePlayers(changes.deletedPlayers);
      }
      if (changes.deletedSessions.isNotEmpty) {
        await _cloud.deleteSessions(changes.deletedSessions);
      }
      for (final share in changes.hidden) {
        try {
          await _cloud.setHidden(share.sessionId, share.hidden);
        } on CloudRefused {
          // No longer shared with this account: trying again would fail
          // for good, and the pull below drops or reads the session.
        }
      }
    } catch (_) {
      // Whatever the restore does, the push's own error is the one told.
      try {
        await _local.restoreChanges(changes);
      } catch (error) {
        debugPrint('Changes not restored: $error');
      }
      rethrow;
    }
    await _local.forgetDeletions(changes);
  }

  /// Sessions per request: a journal is a few kilobytes.
  static const _batch = 50;

  /// Binds [playerId] as the account's own player on the server, once its
  /// row reached it (docs/adr/0012).
  Future<void> claimOwnPlayer(String playerId) =>
      _cloud.claimOwnPlayer(playerId);

  Future<void> clear() => _local.clear();

  Future<void> markAllUnsynced() => _local.markAllUnsynced();
}
