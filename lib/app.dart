import 'dart:async';

import 'package:flutter/material.dart';

import 'account/account_controller.dart';
import 'account/account_screen.dart';
import 'account/welcome_screen.dart';

import 'shell/main_shell.dart';
import 'l10n/l10n.dart';
import 'session/session.dart';
import 'session_launcher.dart';
import 'settings/app_settings.dart';
import 'share/share_transport.dart';
import 'theme/app_themes.dart';
import 'ui/avatar_book.dart';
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
    this.friendCode,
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

  /// A friend code the page address carried (the web app opened from a
  /// friend's link): once signed in, the Amis screen offers to add it.
  final String? friendCode;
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

  /// The avatars of the catalog's players, for the screens that only know a
  /// player by id; read again whenever the account does something (a sync
  /// may bring avatars).
  late final AvatarBook _avatars = AvatarBook(widget.catalog);

  @override
  void initState() {
    super.initState();
    _settings.load();
    unawaited(_avatars.load());
    widget.account?.addListener(_avatarsMayHaveChanged);
    _signedIn = widget.account?.user != null;
    _pendingFriendCode = widget.friendCode;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFriendCode());
    widget.account?.addListener(_accountChanged);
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

  bool _signedIn = false;
  String? _pendingFriendCode;

  /// Opens the Amis screen on the code of a friend's link, once signed in.
  void _openFriendCode() {
    final account = widget.account;
    final navigator = _navigator.currentState;
    final code = _pendingFriendCode;
    if (code == null ||
        account?.user == null ||
        account?.friends == null ||
        navigator == null ||
        !navigator.mounted) {
      return;
    }
    _pendingFriendCode = null;
    unawaited(openFriends(navigator.context, account!, code: code));
  }

  void _avatarsMayHaveChanged() => unawaited(_avatars.load());

  /// Signing out (or deleting the account) leads back to the welcome
  /// screen, over whatever screen it was done from.
  void _accountChanged() {
    final signedIn = widget.account?.user != null;
    if (_signedIn && !signedIn) {
      unawaited(_settings.setPlaysOffline(false));
      _navigator.currentState?.popUntil((route) => route.isFirst);
    }
    _signedIn = signedIn;
    if (signedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFriendCode());
    }
  }

  @override
  void dispose() {
    widget.account?.removeListener(_accountChanged);
    widget.account?.removeListener(_avatarsMayHaveChanged);
    _avatars.dispose();
    if (widget.fullscreen == null) _fullscreen.dispose();
    _settings.dispose();
    _launcher.dispose();
    unawaited(_recovery?.cancel());
    widget.account?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => _app(),
    );
  }

  Widget _app() {
    return MaterialApp(
      navigatorKey: _navigator,
      debugShowCheckedModeBanner: false,
      builder: (context, child) =>
          AvatarBookScope(book: _avatars, child: child!),
      onGenerateTitle: (context) => context.l10n.appTitle,
      // The setting overrides the phone's language; the system choice
      // leaves it to the resolution below.
      locale: switch (_settings.locale) {
        LocaleChoice.system => null,
        LocaleChoice.fr => const Locale('fr'),
        LocaleChoice.en => const Locale('en'),
      },
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (device, _) => resolveLocale(device),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: lightAppTheme,
      darkTheme: themeById(widget.themeId),
      themeMode: _settings.themeMode,
      home: ListenableBuilder(
        listenable: Listenable.merge([_settings, ?widget.account]),
        builder: (context, _) {
          final account = widget.account;
          account?.ownNameFallback = context.l10n.accountFallbackName;
          // Signed out, without having chosen to play offline: the welcome
          // screen. A build without accounts goes straight home.
          if (account != null && account.user == null) {
            if (!_settings.loaded) return const Scaffold();
            if (!_settings.playsOffline) {
              return WelcomeScreen(
                account: account,
                onPlayOffline: () => _settings.setPlaysOffline(true),
              );
            }
          }
          return MainShell(
            launcher: _launcher,
            settings: _settings,
            fullscreen: _fullscreen,
            account: account,
          );
        },
      ),
    );
  }
}
