import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account.dart';

/// Google's OAuth client of type "Web application": the audience of the
/// ID tokens the phones send, set in Supabase's Google provider too.
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

/// Google's OAuth client of type "iOS".
const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

/// Where links from account emails open: the web app, which handles a
/// confirmation or a password reset.
const accountLinksUrl = String.fromEnvironment(
  'ACCOUNT_LINKS_URL',
  defaultValue: 'https://thomsgodart.github.io/darts/',
);

/// Accounts on Supabase Auth.
class SupabaseAccountGateway implements AccountGateway {
  SupabaseAccountGateway(this._client) {
    _subscription = _auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        _recovery.add(null);
      }
      _changes.add(_userOf(state.session?.user));
    }, onError: (Object error) => debugPrint('Auth state error: $error'));
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _subscription;
  final _changes = StreamController<AccountUser?>.broadcast();
  final _recovery = StreamController<void>.broadcast();
  Future<void>? _googleReady;

  GoTrueClient get _auth => _client.auth;

  static bool get _isPhone =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static AccountUser? _userOf(User? user) =>
      user == null ? null : AccountUser(id: user.id, email: user.email);

  @override
  AccountUser? get user => _userOf(_auth.currentUser);

  @override
  Stream<AccountUser?> get changes => _changes.stream;

  @override
  Stream<void> get passwordRecovery => _recovery.stream;

  /// Where links from Supabase (email confirmation, password reset,
  /// Google on the web) lead back to: on the web, the page the app runs
  /// on, without the query a previous link left there; elsewhere, the
  /// site that opens the app. Without it Supabase falls back to the
  /// project's Site URL. Either must be among its Redirect URLs.
  static String get _linksUrl =>
      kIsWeb ? '${Uri.base.origin}${Uri.base.path}' : accountLinksUrl;

  @override
  bool get offersGoogle => kIsWeb || (_isPhone && googleWebClientId.isNotEmpty);

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithPassword(email: email.trim(), password: password),
  );

  @override
  Future<SignUpOutcome> signUp(String email, String password) =>
      _guard(() async {
        final response = await _auth.signUp(
          email: email.trim(),
          password: password,
          emailRedirectTo: _linksUrl,
        );
        return response.session == null
            ? SignUpOutcome.confirmEmail
            : SignUpOutcome.signedIn;
      });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    if (kIsWeb) {
      // The page leaves for Google and comes back signed in.
      await _auth.signInWithOAuth(OAuthProvider.google, redirectTo: _linksUrl);
      return;
    }
    final google = GoogleSignIn.instance;
    await (_googleReady ??= google.initialize(
      clientId: googleIosClientId.isEmpty ? null : googleIosClientId,
      serverClientId: googleWebClientId,
    ));
    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        throw AccountException(AccountProblem.cancelled, error);
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AccountException(AccountProblem.unknown, 'no ID token');
    }
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  });

  @override
  Future<void> sendPasswordReset(String email) => _guard(
    () => _auth.resetPasswordForEmail(email.trim(), redirectTo: _linksUrl),
  );

  @override
  Future<void> setPassword(String password) =>
      _guard(() => _auth.updateUser(UserAttributes(password: password)));

  @override
  Future<void> signOut() => _guard(() async {
    if (_isPhone && _googleReady != null) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    await _client.rpc<void>('delete_my_account');
    await _auth.signOut();
  });

  /// Runs [request], its failures told as [AccountException].
  static Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AccountException {
      rethrow;
    } on AuthRetryableFetchException catch (error) {
      throw AccountException(AccountProblem.network, error);
    } on AuthException catch (error) {
      throw AccountException(_problemOf(error), error);
    } on PostgrestException catch (error) {
      throw AccountException(AccountProblem.unknown, error);
    } catch (error) {
      debugPrint('Account request failed: $error');
      throw AccountException(AccountProblem.network, error);
    }
  }

  static AccountProblem _problemOf(AuthException error) => switch (error.code) {
    'invalid_credentials' => AccountProblem.wrongCredentials,
    'email_not_confirmed' => AccountProblem.emailNotConfirmed,
    'user_already_exists' || 'email_exists' => AccountProblem.emailTaken,
    'weak_password' => AccountProblem.weakPassword,
    'email_address_invalid' ||
    'validation_failed' => AccountProblem.invalidEmail,
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' => AccountProblem.tooManyEmails,
    _ => AccountProblem.unknown,
  };

  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_changes.close());
    unawaited(_recovery.close());
  }
}
