import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account/account_controller.dart';
import 'account/supabase_account_gateway.dart';
import 'friends/supabase_friends_gateway.dart';
import 'session/session.dart';
import 'share/share_transport.dart';
import 'share/supabase_share_transport.dart';
import 'storage/app_database.dart';
import 'storage/drift_sync_store.dart';
import 'sync/supabase_cloud_store.dart';
import 'sync/sync_engine.dart';

/// The Supabase project sessions are shared through, and accounts kept
/// in. Both values are public by design: the key only opens what the
/// project leaves open to anyone, here its Realtime broadcast; an account
/// reaches only its own rows (row-level security). Another project is passed with
/// `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`;
/// an empty value builds an app that cannot share.
const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://xpfqsrouluglhkdihmft.supabase.co',
);
const supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: 'sb_publishable_3uJHivSjBOhLnw7iMk2_Gw_sct_29hN',
);

/// What sessions are shared over, or null in a build without a backend.
///
/// Making it does not touch the network: the app is local-first, and
/// only connects once a session is shared or joined.
/// How long startup waits for accounts before going on without them.
/// Back from Google on the web, startup also trades the code in the
/// address for a session over the network, which a slow connection takes
/// longer than 3 seconds to do: without the wait, the app would open
/// signed out of the account it was just signed in to.
Duration accountsStartTimeout({required bool web, required Uri page}) =>
    web && page.queryParameters.containsKey('code')
    ? const Duration(seconds: 30)
    : const Duration(seconds: 3);

ShareTransport? shareTransport({
  String url = supabaseUrl,
  String publishableKey = supabasePublishableKey,
}) => url.isEmpty || publishableKey.isEmpty
    ? null
    : SupabaseShareTransport(url, publishableKey);

/// Accounts and their sync over [database] (docs/adr/0008), or null in a
/// build without a backend, or when Supabase could not start: the app then
/// runs without accounts until its next launch.
Future<AccountController?> accountController(
  AppDatabase database, {
  PlayerCatalog? players,
  Future<void> Function()? beforeSync,
}) async {
  if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) return null;
  try {
    final supabase = await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    ).timeout(accountsStartTimeout(web: kIsWeb, page: Uri.base));
    final client = supabase.client;
    return AccountController(
      SupabaseAccountGateway(client),
      SyncEngine(
        DriftSyncStore(database),
        SupabaseCloudStore(client),
        beforeSync: beforeSync,
      ),
      players: players,
      friends: SupabaseFriendsGateway(client),
    );
  } catch (error) {
    debugPrint('Accounts unavailable: $error');
    return null;
  }
}
