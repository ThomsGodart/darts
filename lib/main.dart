import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'account/account_controller.dart';
import 'app.dart';
import 'backend.dart';
import 'friends/friend_code.dart';
import 'crash_reporting.dart';
import 'storage/app_database.dart';
import 'storage/drift_player_catalog.dart';
import 'storage/drift_session_repository.dart';
import 'storage/drift_settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fire-and-forget: optional services must never delay startup.
  unawaited(initCrashReporting());
  final database = AppDatabase.onDevice();
  final repository = DriftSessionRepository(database);
  final catalog = DriftPlayerCatalog(database);
  // Restoring a signed-in account reads the device, not the network.
  final AccountController? account = await accountController(
    database,
    players: catalog,
    beforeSync: repository.flush,
  );
  runApp(
    DartsApp(
      repository: repository,
      catalog: catalog,
      settingsStore: DriftSettingsStore(database),
      shareTransport: shareTransport(),
      account: account,
      friendCode: kIsWeb ? friendCodeFromUri(Uri.base) : null,
    ),
  );
}
