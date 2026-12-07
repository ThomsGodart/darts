import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'account/account_controller.dart';
import 'account/account_screen.dart';

import 'home/home_screen.dart';
import 'session/session.dart';
import 'session_launcher.dart';
import 'settings/app_settings.dart';
import 'share/share_transport.dart';
import 'theme/app_themes.dart';
import 'ui/app_fullscreen.dart';

class DartsApp extends StatefulWidget {
  const DartsApp({
    super.key,
    required this.repository,
    required this.catalog,
    this.settingsStore,
    this.shareTransport,
    this.fullscreen,
    this.account,
    this.themeId = defaultThemeId,
  });

  /// Where sessions are kept: the device database, or memory in tests.
  final SessionRepository repository;

  /// The players known to the app.
  final PlayerCatalog catalog;

  /// Where settings are kept; in memory when not given.
  final SettingsStore? settingsStore;

  /// What sessions are shared over with other devices; without it the
  /// app does not offer to share or join one.
  final ShareTransport? shareTransport;

  /// In-app fullscreen control; the platform default when not given.
  final AppFullscreen? fullscreen;

  /// The account the app may sign in to; none when not given.
  final AccountController? account;
  final String themeId;

  @override
  State<DartsApp> createState() => _DartsAppState();
}

class _DartsAppState extends State<DartsApp> {
  /// One launcher for the life of the app: the repository reports storage
  /// failures to a single watcher.
  late final SessionLauncher _launcher = SessionLauncher(
    widget.repository,
    widget.catalog,
    shareTransport: widget.shareTransport,
  );

  late final AppSettings _settings = AppSettings(
    widget.settingsStore ?? InMemorySettingsStore(),
  );

  late final AppFullscreen _fullscreen = widget.fullscreen ?? AppFullscreen();

  @override
  void initState() {
    super.initState();
    _settings.load();
    _recovery = widget.account?.passwordRecovery.listen((_) {
      final navigator = _navigator.currentState;
      if (navigator != null && navigator.mounted) {
        unawaited(showNewPasswordDialog(navigator.context, widget.account!));
      }
    });
  }

  /// Where the dialog asking for a new password opens, over any screen.
  final _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<void>? _recovery;

  @override
  void dispose() {
    if (widget.fullscreen == null) _fullscreen.dispose();
    _settings.dispose();
    _launcher.dispose();
    unawaited(_recovery?.cancel());
    widget.account?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigator,
      title: 'Darts',
      debugShowCheckedModeBanner: false,
      // The UI is in French: so are the framework's own labels and menus.
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: themeById(widget.themeId),
      home: HomeScreen(
        launcher: _launcher,
        settings: _settings,
        fullscreen: _fullscreen,
        account: widget.account,
      ),
    );
  }
}
