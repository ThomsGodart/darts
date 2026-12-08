import 'package:flutter/material.dart';

import '../account/account_controller.dart';
import '../account/account_menu.dart';
import '../game/game_screen.dart';
import '../history/formatting.dart';
import '../history/hide_session.dart';
import '../history/session_detail_screen.dart';
import '../l10n/l10n.dart';
import '../settings/app_settings.dart';
import '../settings/settings_screen.dart';
import '../shell/data_refresh.dart';
import '../share/session_share.dart';
import '../share/share_dialogs.dart';
import '../session/session.dart';
import '../setup/setup_screen.dart';
import '../session_controller.dart';
import '../session_launcher.dart';
import '../theme/darts_space.dart';
import '../ui/app_fullscreen.dart';
import '../ui/fullscreen_button.dart';
import '../ui/persist_failure_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.launcher,
    required this.settings,
    required this.fullscreen,
    required this.refresh,
    this.account,
  });

  /// Fires when what the screen lists may have changed; it fires it too
  /// after a game was played here.
  final DataRefresh refresh;

  final SessionLauncher launcher;
  final AppSettings settings;
  final AppFullscreen fullscreen;

  /// The account the app may sign in to; null in a build without one.
  final AccountController? account;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _recentCount = 3;

  /// The session left open: mid-game, or between two games; null if none.
  late Future<SessionState?> _openSession;

  /// The latest ended sessions, newest first.
  late Future<List<SessionRecord>> _recent;

  /// Set while the setup of a next game is open: blocks a second one.
  bool _changingSetup = false;

  /// Stores what was played before the OS may kill the backgrounded app.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _openSession = widget.launcher.openState();
    _recent = widget.launcher.history().then(
      (all) => all.take(_recentCount).toList(),
    );
    widget.refresh.addListener(_load);
    _lifecycle = AppLifecycleListener(onPause: _flush, onDetach: _flush);
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _flush() async {
    try {
      await widget.launcher.flush();
    } catch (_) {
      // [SessionLauncher] already notified watchers; the banner shows.
    }
  }

  /// Shows the setup screen; null if the user backed out.
  Future<GameSetup?> _askSetup({
    GameSetup? from,
    SetupStep step = SetupStep.players,
    bool newSession = false,
  }) async {
    // Without the history nobody is recent: the list is still usable.
    final lastPlayed = await widget.launcher.lastPlayedAt().catchError(
      (Object _) => <String, DateTime>{},
    );
    if (!mounted) return null;
    final setupController = widget.launcher.newSetup(
      from: from,
      ownPlayerId: widget.account?.ownPlayer?.id,
      pickOwnPlayer: newSession,
      settings: widget.settings,
      lastPlayed: lastPlayed,
    );
    final setup = await Navigator.of(context).push<GameSetup>(
      MaterialPageRoute(
        builder: (_) => SetupScreen(
          controller: setupController,
          initialStep: step,
          account: widget.account,
        ),
      ),
    );
    setupController.dispose();
    return setup;
  }

  Future<void> _newGame() async {
    if (await widget.launcher.canResume()) {
      if (!mounted || !await _confirmAbandon()) return;
    }
    if (!mounted) return;
    // Same players, same game as last time: one tap to play again.
    final last = await widget.launcher.lastSetup();
    if (!mounted) return;
    final setup = await _askSetup(from: last, newSession: true);
    if (setup == null || !mounted) return;
    final controller = await widget.launcher.newGame(setup);
    if (!mounted) return controller.dispose();
    await _open(controller);
  }

  Future<void> _resume() async {
    final controller = await widget.launcher.resume();
    if (controller == null) return;
    if (!mounted) return controller.dispose();
    await _open(controller);
  }

  Future<bool> _confirmAbandon() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.homeAbandonTitle),
        content: Text(context.l10n.homeAbandonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.homeAbandonConfirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          account: widget.account,
          catalog: widget.launcher.catalog,
        ),
      ),
    );
    _checkResume();
  }

  /// Signing out empties the device: there may be nothing to resume.
  void _checkResume() {
    if (mounted) widget.refresh.bump();
  }

  /// Reads the open session and the latest ones again.
  void _load() {
    final open = widget.launcher.openState();
    final recent = widget.launcher.history().then(
      (all) => all.take(_recentCount).toList(),
    );
    setState(() {
      _openSession = open;
      _recent = recent;
    });
  }

  Future<void> _openRecent(SessionRecord record) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SessionDetailScreen(
          record: record,
          onDelete: () => widget.launcher.deleteSession(record),
          onHide: () =>
              hideWithUndo(context, widget.launcher, record, _checkResume),
        ),
      ),
    );
    if (deleted == true) _checkResume();
  }

  /// The setup screen for the next game of [controller]'s session: from the
  /// game step with the same players in the same order, or, with [from]
  /// (a game cancelled), from the players. Says whether a game was
  /// started.
  Future<bool> _changeSetup(
    SessionController controller, {
    GameSetup? from,
  }) async {
    if (_changingSetup) return false;
    _changingSetup = true;
    try {
      final setup = await _askSetup(
        from: from ?? controller.nextSetup,
        step: from == null ? SetupStep.game : SetupStep.players,
      );
      if (setup == null || !mounted) return false;
      await widget.launcher.nextGame(controller, setup);
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.homeStartGameFailed)),
        );
      }
      return false;
    } finally {
      _changingSetup = false;
    }
  }

  /// Joins a session another device shares: it is played here too, and
  /// kept there.
  Future<void> _join() async {
    final share = await showJoinDialog(context, widget.launcher.join);
    if (share == null) return;
    if (mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GameScreen(
            controller: share.controller,
            share: share,
            portraitLock: widget.settings.portraitLock,
            settings: widget.settings,
            fullscreen: widget.fullscreen,
          ),
        ),
      );
    }
    if (mounted) await _offerToKeep(share);
    widget.launcher.closeShare(share);
  }

  /// Once a joined session is left: offers to keep a copy of it here,
  /// with its people told apart.
  Future<void> _offerToKeep(SessionShare share) async {
    final launcher = widget.launcher;
    try {
      final proposal = await launcher.proposeKeeping(share);
      if (proposal == null || !mounted) return;
      final who = await showKeepDialog(context, proposal);
      if (who == null) return;
      await launcher.keep(share, who);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.homeKeepFailed)));
    }
    _checkResume();
  }

  Future<void> _open(SessionController controller) async {
    final share = widget.launcher.shareOf(controller);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: controller,
          launcher: widget.launcher,
          share: share,
          portraitLock: widget.settings.portraitLock,
          settings: widget.settings,
          fullscreen: widget.fullscreen,
          onChangeSetup: () => _changeSetup(controller),
          onCancelGame: (cancelled) =>
              _changeSetup(controller, from: cancelled),
        ),
      ),
    );
    if (share != null) widget.launcher.closeShare(share);
    controller.dispose();
    _checkResume();
  }

  @override
  Widget build(BuildContext context) {
    final launcher = widget.launcher;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appTitle),
        actions: [
          FullscreenButton(fullscreen: widget.fullscreen),
          if (widget.account case final account?)
            AccountMenuButton(
              account: account,
              settings: widget.settings,
              catalog: widget.launcher.catalog,
              onSettingsClosed: _checkResume,
            )
          else
            IconButton(
              key: const Key('settings-button'),
              tooltip: context.l10n.homeSettingsTooltip,
              icon: const Icon(Icons.settings_outlined),
              onPressed: _openSettings,
            ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: launcher,
          builder: (context, _) => Column(
            children: [
              if (launcher.persistFailure != null) const PersistFailureBanner(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(DartsSpace.lg),
                  children: [
                    if (widget.account case final account?)
                      _Greeting(account: account),
                    _ResumeCard(
                      open: _openSession,
                      onResume: _resume,
                      onRetry: _checkResume,
                    ),
                    FilledButton.icon(
                      key: const Key('home-new-session'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          DartsSpace.primaryActionHeight,
                        ),
                      ),
                      onPressed: _newGame,
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.homeNewSession),
                    ),
                    if (launcher.canShare) ...[
                      const SizedBox(height: DartsSpace.itemGap),
                      TextButton.icon(
                        onPressed: _join,
                        icon: const Icon(Icons.cast_connected),
                        label: Text(context.l10n.homeJoin),
                      ),
                    ],
                    const SizedBox(height: DartsSpace.sectionAbove),
                    _LastSessions(
                      recent: _recent,
                      open: _openSession,
                      onOpen: _openRecent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card of the session left open: loading, failing, or its players
/// and a button to resume it. Nothing when none is open.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({
    required this.open,
    required this.onResume,
    required this.onRetry,
  });

  final Future<SessionState?> open;
  final VoidCallback onResume;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return FutureBuilder(
      future: open,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // A skeleton of the card, so the page does not jump.
          return Padding(
            padding: const EdgeInsets.only(bottom: DartsSpace.md),
            child: Container(
              key: const Key('home-resume-loading'),
              height: DartsSpace.skeletonHeight,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(DartsSpace.cardRadius),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(bottom: DartsSpace.md),
            child: Column(
              children: [
                Text(
                  l10n.homeResumeCheckFailed,
                  key: const Key('home-resume-error'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                TextButton(
                  key: const Key('home-resume-retry'),
                  onPressed: onRetry,
                  child: Text(l10n.accountSyncRetry),
                ),
              ],
            ),
          );
        }
        final state = snapshot.data;
        if (state == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: DartsSpace.lg),
          child: Card(
            key: const Key('home-resume-card'),
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(DartsSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeResumeCardTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: DartsSpace.sm),
                  Text(
                    [
                      state.players.map((p) => p.name).join(', '),
                      l10n.historyGamesCount(state.games.length),
                    ].join(' · '),
                    style: theme.textTheme.bodyMedium,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: onResume,
                      child: Text(l10n.homeResume),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Dernières sessions": up to three, newest first; before anything was
/// played, one line saying where games will show up.
class _LastSessions extends StatelessWidget {
  const _LastSessions({
    required this.recent,
    required this.open,
    required this.onOpen,
  });

  final Future<List<SessionRecord>> recent;

  /// An open session already shows on the page: nothing to announce.
  final Future<SessionState?> open;
  final void Function(SessionRecord record) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return FutureBuilder(
      future: recent,
      builder: (context, snapshot) {
        // A failing history is reported by its own tab.
        final sessions = snapshot.data;
        if (sessions == null) return const SizedBox.shrink();
        if (sessions.isEmpty) {
          return FutureBuilder(
            future: open,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done ||
                  snapshot.hasError ||
                  snapshot.data != null) {
                return const SizedBox.shrink();
              }
              return Text(
                l10n.homeFirstLaunch,
                key: const Key('home-first-launch'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            },
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeLastSessions, style: theme.textTheme.titleMedium),
            const SizedBox(height: DartsSpace.sectionBelow),
            for (final record in sessions)
              ListTile(
                key: Key('home-recent-${record.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(sessionDate(record.createdAt, l10n)),
                subtitle: Text(sessionSubtitle(record, l10n)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(record),
              ),
          ],
        );
      },
    );
  }
}

/// "Bonjour {name}" once signed in.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.account});

  final AccountController account;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) {
      final name = account.user == null ? null : account.displayName;
      if (name == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(
          top: DartsSpace.sm,
          bottom: DartsSpace.lg,
        ),
        child: Text(
          context.l10n.homeGreeting(name),
          key: const Key('home-greeting'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      );
    },
  );
}
