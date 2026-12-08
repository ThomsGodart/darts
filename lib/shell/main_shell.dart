import 'package:flutter/material.dart';

import '../account/account_controller.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../l10n/l10n.dart';
import '../session_launcher.dart';
import '../settings/app_settings.dart';
import '../stats/stats_screen.dart';
import '../ui/app_fullscreen.dart';
import 'data_refresh.dart';

/// The three destinations (Jouer, Historique, Stats) under a bottom bar.
/// Each keeps its state while another is shown. A game, or anything else
/// pushed on the navigator, covers the shell and so hides the bar.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.launcher,
    required this.settings,
    required this.fullscreen,
    this.account,
  });

  final SessionLauncher launcher;
  final AppSettings settings;
  final AppFullscreen fullscreen;
  final AccountController? account;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _refresh = DataRefresh();
  int _index = 0;

  @override
  void dispose() {
    _refresh.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    _refresh.bump();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Back from Historique or Stats leads to Jouer; from Jouer the route
    // pops, which leaves the app.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              launcher: widget.launcher,
              settings: widget.settings,
              fullscreen: widget.fullscreen,
              account: widget.account,
              refresh: _refresh,
            ),
            HistoryScreen(
              launcher: widget.launcher,
              account: widget.account,
              settings: widget.settings,
              refresh: _refresh,
            ),
            StatsScreen(
              launcher: widget.launcher,
              settings: widget.settings,
              account: widget.account,
              refresh: _refresh,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          key: const Key('main-navigation'),
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.sports_esports_outlined),
              selectedIcon: const Icon(Icons.sports_esports),
              label: l10n.navPlay,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart),
              label: l10n.navStats,
            ),
          ],
        ),
      ),
    );
  }
}
