import 'package:flutter/material.dart';

import '../account/account_controller.dart';
import '../account/account_menu.dart';
import '../l10n/l10n.dart';
import '../session/session.dart';
import '../session_launcher.dart';
import '../settings/app_settings.dart';
import '../theme/darts_space.dart';
import 'formatting.dart';
import 'hide_session.dart';
import 'session_detail_screen.dart';

/// What the history lists, and what it keeps out of sight.
typedef _Sessions = ({List<SessionRecord> shown, List<SessionRecord> hidden});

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
  late Future<_Sessions> _history = _read();

  /// What the list shows, and the friends' sessions hidden from it.
  Future<_Sessions> _read() async => (
    shown: await widget.launcher.history(),
    hidden: await widget.launcher.hiddenSessions(),
  );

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
          onHide: () => _hide(record),
        ),
      ),
    );
    if (deleted != true || !mounted) return;
    _reload();
  }

  void _reload() {
    if (!mounted) return;
    final history = _read();
    setState(() {
      _history = history;
    });
  }

  Future<bool> _hide(SessionRecord record) =>
      hideWithUndo(context, widget.launcher, record, _reload);

  /// The hidden sessions, each with Afficher.
  Future<void> _showHidden(List<SessionRecord> hidden) async {
    final l10n = context.l10n;
    final record = await showDialog<SessionRecord>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.historyHiddenSessions(hidden.length)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final record in hidden)
                ListTile(
                  key: Key('history-hidden-${record.id}'),
                  title: Text(sessionDate(record.createdAt, l10n)),
                  subtitle: Text(sessionSubtitle(record, l10n)),
                  trailing: TextButton(
                    onPressed: () => Navigator.of(context).pop(record),
                    child: Text(l10n.historyShow),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (record == null || !mounted) return;
    try {
      await widget.launcher.setSessionHidden(record, false);
    } catch (error) {
      debugPrint('History: session not shown again: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.historyHideFailed)));
      }
    }
    _reload();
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
    return FutureBuilder<_Sessions>(
      future: _history,
      builder: (context, snapshot) => Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.historyTitle),
          actions: [
            // Only my own sessions can be erased: a friend's is hidden.
            if (snapshot.data case final data?
                when data.shown.any((r) => !r.fromFriend))
              PopupMenuButton<void>(
                key: const Key('history-menu'),
                tooltip: context.l10n.historyMenuTooltip,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: () => _deleteAll(
                      data.shown.where((r) => !r.fromFriend).length,
                    ),
                    child: Text(context.l10n.historyClearAll),
                  ),
                ],
              ),
            // Always the last action (the account is at the right edge).
            if (widget.account case final account? when widget.settings != null)
              AccountMenuButton(
                account: account,
                settings: widget.settings!,
                catalog: widget.launcher.catalog,
              ),
          ],
        ),
        body: Builder(
          builder: (context) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.historyLoadError,
                      key: const Key('history-load-error'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: DartsSpace.itemGap),
                    TextButton(
                      key: const Key('history-retry'),
                      onPressed: _reload,
                      child: Text(context.l10n.accountSyncRetry),
                    ),
                  ],
                ),
              );
            }
            final data = snapshot.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final history = data.shown;
            if (history.isEmpty && data.hidden.isEmpty) {
              return Center(child: Text(context.l10n.historyEmpty));
            }
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: DartsSpace.sm),
              children: [
                for (final record in history)
                  ListTile(
                    key: Key('history-${record.id}'),
                    // A friend's session, or one with a team game, says so.
                    leading: record.fromFriend
                        ? Icon(
                            Icons.people_outline,
                            semanticLabel: friendOwnerLabel(
                              record,
                              context.l10n,
                            ),
                          )
                        : record.state.games.any(hasTeam)
                        ? Icon(
                            Icons.groups_outlined,
                            semanticLabel: context.l10n.historyTeamGames,
                          )
                        : null,
                    title: Text(sessionDate(record.createdAt, context.l10n)),
                    subtitle: Text(sessionSubtitle(record, context.l10n)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(record),
                    // Read-only: a friend's session is hidden, never deleted.
                    onLongPress: () =>
                        record.fromFriend ? _hide(record) : _delete(record),
                  ),
                if (data.hidden.isNotEmpty) ...[
                  const SizedBox(height: DartsSpace.sectionAbove),
                  ListTile(
                    key: const Key('history-hidden-entry'),
                    leading: const Icon(Icons.visibility_off_outlined),
                    title: Text(
                      context.l10n.historyHiddenSessions(data.hidden.length),
                    ),
                    onTap: () => _showHidden(data.hidden),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
