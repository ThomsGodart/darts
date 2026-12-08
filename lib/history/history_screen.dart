import 'package:flutter/material.dart';

import '../account/account_controller.dart';
import '../account/account_menu.dart';
import '../l10n/l10n.dart';
import '../session/session.dart';
import '../session_launcher.dart';
import '../settings/app_settings.dart';
import 'formatting.dart';
import 'session_detail_screen.dart';

/// Ended sessions, newest first.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.launcher,
    this.account,
    this.settings,
    this.refresh,
  });

  final SessionLauncher launcher;

  /// The account menu is in the top bar when both are given.
  final AccountController? account;
  final AppSettings? settings;

  /// Reads the sessions again when it fires.
  final Listenable? refresh;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<SessionRecord>> _history = widget.launcher.history();

  @override
  void initState() {
    super.initState();
    widget.refresh?.addListener(_reload);
  }

  @override
  void dispose() {
    widget.refresh?.removeListener(_reload);
    super.dispose();
  }

  Future<void> _open(SessionRecord record) async {
    final deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SessionDetailScreen(
          record: record,
          onDelete: () => widget.launcher.deleteSession(record),
        ),
      ),
    );
    if (deleted != true || !mounted) return;
    _reload();
  }

  void _reload() {
    final history = widget.launcher.history();
    setState(() {
      _history = history;
    });
  }

  /// A long press on a session: deletes it, once the players confirm.
  Future<void> _delete(SessionRecord record) {
    final l10n = context.l10n;
    return _confirmThenDelete(
      title: l10n.historyDeleteTitle,
      content: l10n.historyDeleteBody(
        sessionDate(record.createdAt, l10n),
        l10n.historyGamesCount(record.state.games.length),
      ),
      confirm: l10n.commonDelete,
      delete: () => widget.launcher.deleteSession(record),
    );
  }

  Future<void> _deleteAll(int sessions) => _confirmThenDelete(
    title: context.l10n.historyClearTitle,
    content: context.l10n.historyClearBody(sessions),
    confirm: context.l10n.historyClearAll,
    delete: widget.launcher.deleteHistory,
  );

  Future<void> _confirmThenDelete({
    required String title,
    required String content,
    required String confirm,
    required Future<void> Function() delete,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await delete();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.historyDeleteFailed)));
    }
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _history,
      builder: (context, snapshot) => Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.historyTitle),
          actions: [
            if (widget.account case final account? when widget.settings != null)
              AccountMenuButton(
                account: account,
                settings: widget.settings!,
                catalog: widget.launcher.catalog,
              ),
            if (snapshot.data case final history? when history.isNotEmpty)
              PopupMenuButton<void>(
                key: const Key('history-menu'),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: () => _deleteAll(history.length),
                    child: Text(context.l10n.historyClearAll),
                  ),
                ],
              ),
          ],
        ),
        body: Builder(
          builder: (context) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  context.l10n.historyLoadError,
                  key: Key('history-load-error'),
                  textAlign: TextAlign.center,
                ),
              );
            }
            final history = snapshot.data;
            if (history == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (history.isEmpty) {
              return Center(child: Text(context.l10n.historyEmpty));
            }
            return ListView(
              children: [
                for (final record in history)
                  ListTile(
                    // A session with a team game says so.
                    leading: record.state.games.any(hasTeam)
                        ? Icon(
                            Icons.groups_outlined,
                            semanticLabel: context.l10n.historyTeamGames,
                          )
                        : null,
                    title: Text(sessionDate(record.createdAt, context.l10n)),
                    subtitle: Text(
                      [
                        record.state.players.map((p) => p.name).join(', '),
                        context.l10n.historyGamesCount(
                          record.state.games.length,
                        ),
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(record),
                    onLongPress: () => _delete(record),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
