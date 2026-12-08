import 'package:flutter/material.dart';

import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/game_labels.dart';
import '../l10n/l10n.dart';
import '../ui/game_stats.dart';
import '../ui/stats_table_view.dart';
import 'formatting.dart';

/// One ended session: everyone's average over it, then each game with its
/// winner.
/// Pops true once the session was deleted.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({
    super.key,
    required this.record,
    required this.onDelete,
    this.onHide,
  });

  final SessionRecord record;
  final Future<void> Function() onDelete;

  /// Hides a friend's session; says whether it did. A friend's session
  /// cannot be deleted from here.
  final Future<bool> Function()? onHide;

  Future<void> _hide(BuildContext context) async {
    if (await onHide!() && context.mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.historyDeleteTitle),
        content: Text(context.l10n.historyDetailDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await onDelete();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.historyDetailDeleteFailed)),
      );
      return;
    }
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = record.state;
    final l10n = context.l10n;
    final overall = sessionStats(state, l10n);
    return Scaffold(
      appBar: AppBar(
        title: Text(sessionDate(record.createdAt, l10n)),
        actions: [
          if (record.fromFriend)
            IconButton(
              key: const Key('session-hide'),
              tooltip: l10n.historyHide,
              icon: const Icon(Icons.visibility_off_outlined),
              onPressed: onHide == null ? null : () => _hide(context),
            )
          else
            IconButton(
              tooltip: l10n.historyDetailDeleteTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DartsSpace.lg),
        children: [
          if (record.fromFriend) ...[
            Text(
              friendOwnerLabel(record, l10n),
              key: const Key('session-owner'),
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: DartsSpace.md),
          ],
          // Only X01 and cricket have a stat that spans games.
          if (overall.headings.isNotEmpty) ...[
            Text(l10n.historySessionStats, style: textTheme.titleLarge),
            const SizedBox(height: DartsSpace.sm),
            StatsTableView(key: const Key('session-stats'), stats: overall),
            const SizedBox(height: DartsSpace.xl),
          ],
          for (final (i, game) in state.games.indexed) ...[
            if (i > 0) const SizedBox(height: DartsSpace.xl),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.historyGameTitle(
                      i + 1,
                      configLabel(game.config, l10n),
                    ),
                    style: textTheme.titleMedium,
                  ),
                ),
                if (hasTeam(game)) ...[
                  const SizedBox(width: DartsSpace.sm),
                  Icon(
                    Icons.groups_outlined,
                    size: 20,
                    semanticLabel: l10n.historyTeamGame,
                  ),
                ],
              ],
            ),
            Text(switch (game.winner) {
              _ when winnersOf(game).length > 1 => [
                l10n.gameTieShared(
                  winnersOf(game).map((w) => w.name).join(', '),
                ),
                ?gameLengthLabel(game, l10n),
              ].join(' · '),
              final winner? => [
                winner.isTeam
                    ? l10n.historyWinners(winner.name)
                    : l10n.historyWinner(winner.name),
                ?gameLengthLabel(game, l10n),
              ].join(' · '),
              null => l10n.historyUnfinished,
            }, style: textTheme.bodyMedium),
            const SizedBox(height: DartsSpace.xs),
            StatsTableView(stats: gameStats(game, l10n)),
          ],
        ],
      ),
    );
  }
}
