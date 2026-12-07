import 'dart:async';

/// Who is signed in.
class AccountUser {
  const AccountUser({required this.id, this.email});

  final String id;
  final String? email;
}

/// Why an account request failed.
enum AccountProblem {
  wrongCredentials,
  emailNotConfirmed,
  emailTaken,
  weakPassword,
  invalidEmail,
  tooManyEmails,
  network,

  /// The person closed the Google window: nothing to say.
  cancelled,
  unknown,
}

class AccountException implements Exception {
  const AccountException(this.problem, [this.cause]);

  final AccountProblem problem;
  final Object? cause;

  @override
  String toString() => 'AccountException(${problem.name}, $cause)';
}

/// What creating an account leads to.
enum SignUpOutcome {
  signedIn,

  /// The address must be confirmed from the email first.
  confirmEmail,
}

/// Signs people in to an account (docs/adr/0008). Every request throws
/// [AccountException] when it fails.
abstract interface class AccountGateway {
  /// Who is signed in now, if anyone.
  AccountUser? get user;

  /// Who is signed in, each time it changes.
  Stream<AccountUser?> get changes;

  /// Fires when a password reset link was opened in this app: it asks
  /// for the new password ([setPassword]).
  Stream<void> get passwordRecovery;

  /// Whether this build can sign in with Google.
  bool get offersGoogle;

  Future<void> signIn(String email, String password);

  Future<SignUpOutcome> signUp(String email, String password);

  Future<void> signInWithGoogle();

  /// Emails a link to choose a new password. Says nothing about whether
  /// an account exists for [email].
  Future<void> sendPasswordReset(String email);

  Future<void> setPassword(String password);

  Future<void> signOut();

  /// Deletes the account and everything it keeps on the server.
  Future<void> deleteAccount();
}

/// Accounts kept in memory, for tests.
class InMemoryAccountGateway implements AccountGateway {
  InMemoryAccountGateway({
    this.offersGoogle = true,
    this.confirmsEmail = false,
  });

  @override
  final bool offersGoogle;

  /// Whether a new account waits for its email to be confirmed.
  final bool confirmsEmail;

  final _passwords = <String, String>{};
  final _unconfirmed = <String>{};
  final _changes = StreamController<AccountUser?>.broadcast();
  final _recovery = StreamController<void>.broadcast();
  final List<String> resetsSent = [];
  AccountUser? _user;
  AccountProblem? _nextProblem;
  int _ids = 0;

  /// Makes the next request fail with [problem].
  void failNext(AccountProblem problem) => _nextProblem = problem;

  /// Adds an account, confirmed.
  void register(String email, String password) => _passwords[email] = password;

  /// As if a confirmation link for [email] was opened.
  void confirm(String email) => _unconfirmed.remove(email);

  /// As if a password reset link was opened in the app.
  void openRecoveryLink() => _recovery.add(null);

  bool exists(String email) => _passwords.containsKey(email);

  @override
  AccountUser? get user => _user;

  @override
  Stream<AccountUser?> get changes => _changes.stream;

  @override
  Stream<void> get passwordRecovery => _recovery.stream;

  void _check() {
    final problem = _nextProblem;
    _nextProblem = null;
    if (problem != null) throw AccountException(problem);
  }

  void _become(AccountUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    if (_passwords[email] != password) {
      throw const AccountException(AccountProblem.wrongCredentials);
    }
    if (_unconfirmed.contains(email)) {
      throw const AccountException(AccountProblem.emailNotConfirmed);
    }
    _become(AccountUser(id: 'user-$email', email: email));
  }

  @override
  Future<SignUpOutcome> signUp(String email, String password) async {
    _check();
    if (_passwords.containsKey(email)) {
      throw const AccountException(AccountProblem.emailTaken);
    }
    if (password.length < 8) {
      throw const AccountException(AccountProblem.weakPassword);
    }
    _passwords[email] = password;
    if (confirmsEmail) {
      _unconfirmed.add(email);
      return SignUpOutcome.confirmEmail;
    }
    _become(AccountUser(id: 'user-$email', email: email));
    return SignUpOutcome.signedIn;
  }

  @override
  Future<void> signInWithGoogle() async {
    _check();
    _become(AccountUser(id: 'google-${_ids++}', email: 'google@example.com'));
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _check();
    resetsSent.add(email);
  }

  @override
  Future<void> setPassword(String password) async {
    _check();
    if (password.length < 8) {
      throw const AccountException(AccountProblem.weakPassword);
    }
    if (_user?.email case final email?) _passwords[email] = password;
  }

  @override
  Future<void> signOut() async {
    _check();
    _become(null);
  }

  @override
  Future<void> deleteAccount() async {
    _check();
    if (_user?.email case final email?) _passwords.remove(email);
    _become(null);
  }
}
