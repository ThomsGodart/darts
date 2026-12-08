import 'dart:async';

import 'package:flutter/widgets.dart';

import '../friends/friends_gateway.dart';
import '../session/session.dart';
import '../sync/cloud.dart';
import '../sync/sync_engine.dart';
import 'account.dart';

/// Where the sync of the signed-in account stands.
enum SyncStatus { idle, syncing, failed }

/// Signing out would lose changes the account has not received.
class UnsyncedChanges implements Exception {
  const UnsyncedChanges(this.cause);

  final Object cause;
}

/// The account the app is signed in to, and its sync (docs/adr/0008).
class AccountController extends ChangeNotifier {
  /// [players] is the device's catalog, where the account's own player
  /// lives; without it the account has none.
  AccountController(
    this._gateway,
    this._sync, {
    this._players,
    this.friends,
    this.syncTimeout = const Duration(seconds: 30),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _user = _gateway.user;
    _subscription = _gateway.changes.listen(_userChanged);
    _lifecycle = AppLifecycleListener(onPause: _syncInBackground);
    if (_user != null) _syncInBackground();
  }

  final AccountGateway _gateway;
  final SyncEngine _sync;
  final PlayerCatalog? _players;
  final DateTime Function() _now;

  /// The friend codes and requests of the account; without it there is no
  /// Amis screen.
  final FriendsGateway? friends;

  /// How long a sync may take before it counts as failed: a request
  /// that never answers must not keep the account screen waiting. The run
  /// itself is not cut: no other starts until it ends.
  final Duration syncTimeout;
  late final StreamSubscription<AccountUser?> _subscription;
  late final AppLifecycleListener _lifecycle;
  AccountUser? _user;
  Future<void>? _running;
  bool _leaving = false;

  AccountUser? get user => _user;

  bool get offersGoogle => _gateway.offersGoogle;

  /// Fires when a password reset link was opened in this app.
  Stream<void> get passwordRecovery => _gateway.passwordRecovery;

  SyncStatus status = SyncStatus.idle;

  /// Whether the last sync failed because the server lacks the accounts'
  /// tables: its migration was not applied.
  bool serverNotReady = false;

  /// What the own player is called when the account gives no name and no
  /// email; the app sets it to the word of the language in use.
  String ownNameFallback = 'Me';

  Player? _ownPlayer;

  /// The own player this account has had bound on the server, in this run:
  /// the claim is made once.
  String? _claimedPlayerId;

  bool _claimRefused = false;

  /// Whether the server refused to bind the own player to this account
  /// (it is bound to another, or not this account's): permanent, so not
  /// asked again until the next sign-in.
  bool get ownPlayerClaimRefused => _claimRefused;

  /// The player who is the person signed in: listed first and picked by
  /// default. Null when signed out, and until this device has it.
  Player? get ownPlayer => _ownPlayer;

  /// What to call the person: their own player's name, else the name the
  /// account came with, else the email before the @; null when none is
  /// known.
  String? get displayName => _ownPlayer?.name ?? _user?.suggestedName;

  /// When the last sync ended well, in this run of the app.
  DateTime? lastSynced;

  void _userChanged(AccountUser? user) {
    final signedIn = _user == null && user != null;
    _user = user;
    if (user == null) {
      _ownPlayer = null;
      _claimedPlayerId = null;
      _claimRefused = false;
    }
    notifyListeners();
    // The first sync of a device uploads what it played without account.
    if (signedIn && !_leaving) _syncInBackground();
  }

  void _syncInBackground() {
    if (_user == null || _leaving) return;
    unawaited(sync().catchError((Object _) {}));
  }

  /// Pushes what changed here and pulls what changed in the account;
  /// throws when the account could not be reached.
  Future<void> sync() {
    final user = _user;
    if (user == null) return Future.value();
    final running = _running ??= _runSync(user.id)
        .whenComplete(() => _running = null);
    return running.timeout(
      syncTimeout,
      onTimeout: () {
        status = SyncStatus.failed;
        notifyListeners();
        throw TimeoutException('Sync took too long', syncTimeout);
      },
    );
  }

  Future<void> _runSync(String accountId) async {
    status = SyncStatus.syncing;
    notifyListeners();
    var reached = false;
    try {
      await _sync.run(accountId, ownPlayerId: _user?.playerId);
      reached = true;
      status = SyncStatus.idle;
      serverNotReady = false;
      lastSynced = _now();
    } catch (error) {
      debugPrint('Sync failed: $error');
      status = SyncStatus.failed;
      serverNotReady = error is CloudNotReady;
      rethrow;
    } finally {
      // After the pull: the account's player may have just arrived.
      await _ensureOwnPlayer(reached: reached);
      notifyListeners();
    }
  }

  /// Finds the account's own player on this device, or makes it: a
  /// player already named as the account becomes it, a friend never. While
  /// the account is out of reach, a player it names that this device lacks
  /// is waited for rather than made twice. Once the own player is known
  /// and its row can have reached the server, binds it there.
  Future<void> _ensureOwnPlayer({required bool reached}) async {
    final players = _players;
    final user = _user;
    if (players == null || user == null || _leaving) return;
    try {
      final active = await players.active();
      if (user.playerId case final id?) {
        final found = active.where((p) => p.id == id).firstOrNull;
        if (found != null || !reached) {
          _ownPlayer = found;
          if (found != null && reached) await _claimOwnPlayer(found);
          return;
        }
      }
      final name = user.suggestedName ?? ownNameFallback;
      final own =
          active
              .where(
                (p) =>
                    !p.isFriend && p.name.toLowerCase() == name.toLowerCase(),
              )
              .firstOrNull ??
          await players.add(await _freeName(players, name));
      _ownPlayer = own;
      if (user.playerId != own.id) await _gateway.setPlayerId(own.id);
    } catch (error) {
      // Tried again at the next sync.
      debugPrint('Own player not set: $error');
    }
  }

  /// Binds [own] as the account's own player on the server (docs/adr/
  /// 0012), once. Its row went up with this sync's push, unless the player
  /// is new; a server without the function is tried again at the next
  /// sync, a refusal is permanent ([ownPlayerClaimRefused]).
  Future<void> _claimOwnPlayer(Player own) async {
    if (_claimedPlayerId == own.id || _claimRefused) return;
    try {
      await _sync.claimOwnPlayer(own.id);
      _claimedPlayerId = own.id;
    } on CloudRefused catch (error) {
      debugPrint('Own player refused: $error');
      _claimRefused = true;
    } catch (error) {
      debugPrint('Own player not claimed: $error');
    }
  }

  /// [name], or [name] followed by the first number that makes it free.
  static Future<String> _freeName(PlayerCatalog players, String name) async {
    var candidate = name;
    for (var n = 2; await players.nameProblem(candidate) != null; n++) {
      candidate = '$name $n';
    }
    return candidate;
  }

  /// Renames the own player; says why not when the name cannot be used.
  /// Gives the own player the avatar of icon id [icon] and colour id
  /// [color].
  Future<void> setOwnAvatar(String icon, String color) async {
    final players = _players;
    final own = _ownPlayer;
    if (players == null || own == null) return;
    await players.setAvatar(own, icon: icon, color: color);
    _ownPlayer = (await players.active()).firstWhere((p) => p.id == own.id);
    notifyListeners();
    _syncInBackground();
  }

  Future<PlayerNameProblem?> renameOwnPlayer(String name) async {
    final players = _players;
    final own = _ownPlayer;
    if (players == null || own == null) return null;
    final problem = await players.nameProblem(name, renaming: own);
    if (problem != null) return problem;
    await players.rename(own, name.trim());
    _ownPlayer = (await players.active()).firstWhere((p) => p.id == own.id);
    notifyListeners();
    _syncInBackground();
    return null;
  }

  Future<void> signIn(String email, String password) =>
      _gateway.signIn(email, password);

  Future<SignUpOutcome> signUp(String email, String password) =>
      _gateway.signUp(email, password);

  Future<void> signInWithGoogle() => _gateway.signInWithGoogle();

  Future<void> sendPasswordReset(String email) =>
      _gateway.sendPasswordReset(email);

  Future<void> setPassword(String password) => _gateway.setPassword(password);

  /// Pushes what is left, signs out, and empties the device. Throws
  /// [UnsyncedChanges] when the push fails, unless [losingChanges].
  Future<void> signOut({bool losingChanges = false}) async {
    if (!losingChanges) {
      try {
        await sync();
      } catch (error) {
        throw UnsyncedChanges(error);
      }
    }
    _leaving = true;
    try {
      await _settled();
      // The device first: a failure leaves the account signed in, and the
      // next account never receives this one's data.
      await _sync.clear();
      await _gateway.signOut();
      status = SyncStatus.idle;
      lastSynced = null;
    } finally {
      _leaving = false;
      notifyListeners();
    }
  }

  /// Waits for the running sync to end, as long as a sync may take.
  Future<void> _settled() async {
    try {
      await _running?.timeout(syncTimeout);
    } catch (_) {
      // Failed or still going: the caller leaves anyway.
    }
  }

  /// Deletes the account and its rows on the server; the device keeps its
  /// copy, as if it had never been signed in.
  Future<void> deleteAccount() async {
    _leaving = true;
    try {
      await _settled();
      // First, so that a crash in between never leaves the sessions
      // counted as an account's: the next account would receive them. If
      // the deletion then fails, the next sync takes them back.
      await _sync.markAllUnsynced();
      await _gateway.deleteAccount();
      status = SyncStatus.idle;
      lastSynced = null;
    } finally {
      _leaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    _lifecycle.dispose();
    super.dispose();
  }
}
