import 'dart:async';

import 'package:flutter/widgets.dart';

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
  AccountController(this._gateway, this._sync, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _user = _gateway.user;
    _subscription = _gateway.changes.listen(_userChanged);
    _lifecycle = AppLifecycleListener(onPause: _syncInBackground);
    if (_user != null) _syncInBackground();
  }

  final AccountGateway _gateway;
  final SyncEngine _sync;
  final DateTime Function() _now;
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

  /// When the last sync ended well, in this run of the app.
  DateTime? lastSynced;

  void _userChanged(AccountUser? user) {
    final signedIn = _user == null && user != null;
    _user = user;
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
    return _running ??= _runSync(user.id).whenComplete(() => _running = null);
  }

  Future<void> _runSync(String accountId) async {
    status = SyncStatus.syncing;
    notifyListeners();
    try {
      await _sync.run(accountId);
      status = SyncStatus.idle;
      lastSynced = _now();
    } catch (error) {
      debugPrint('Sync failed: $error');
      status = SyncStatus.failed;
      rethrow;
    } finally {
      notifyListeners();
    }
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
      await _running?.catchError((Object _) {});
      await _gateway.signOut();
      await _sync.clear();
      status = SyncStatus.idle;
      lastSynced = null;
    } finally {
      _leaving = false;
      notifyListeners();
    }
  }

  /// Deletes the account and its rows on the server; the device keeps its
  /// copy, as if it had never been signed in.
  Future<void> deleteAccount() async {
    _leaving = true;
    try {
      await _running?.catchError((Object _) {});
      await _gateway.deleteAccount();
      await _sync.markAllUnsynced();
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
