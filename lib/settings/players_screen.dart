import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/player_avatar.dart';

/// The players of the catalog: tick some and remove them (a player who never
/// played is deleted, one who did is archived), and bring archived ones
/// back. The own player and the account friends have no box.
class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key, required this.catalog, this.ownPlayerId});

  final PlayerCatalog catalog;

  /// The player who is the person signed in; it cannot be removed.
  final String? ownPlayerId;

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  List<Player>? _active;
  List<Player> _archived = const [];
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await widget.catalog.active();
    final archived = await widget.catalog.archived();
    if (!mounted) return;
    setState(() {
      _active = active;
      _archived = archived;
      _selected.removeWhere((id) => !active.any((p) => p.id == id));
    });
  }

  Future<void> _remove() async {
    final l10n = context.l10n;
    final chosen = [
      for (final p in _active!)
        if (_selected.contains(p.id)) p,
    ];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.playersRemoveTitle(chosen.length)),
        content: Text(l10n.playersRemoveBody),
        actions: [
          TextButton(
            key: const Key('players-remove-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const Key('players-remove-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.playersRemove(chosen.length)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    for (final player in chosen) {
      await widget.catalog.remove(player);
    }
    _selected.clear();
    await _load();
  }

  Future<void> _restore(Player player) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await widget.catalog.restore(player);
    } on ArgumentError {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.playersRestoreTaken(player.name))),
      );
    }
    await _load();
  }

  Widget _row(Player player, AppLocalizations l10n) {
    final own = player.id == widget.ownPlayerId;
    if (own || player.isFriend) {
      return ListTile(
        key: Key('player-row-${player.id}'),
        leading: PlayerAvatar(player: player, size: 24),
        title: Text(player.name),
        subtitle: Text(own ? l10n.playersOwnHint : l10n.playersFriendHint),
      );
    }
    return CheckboxListTile(
      key: Key('player-row-${player.id}'),
      secondary: PlayerAvatar(player: player, size: 24),
      title: Text(player.name),
      value: _selected.contains(player.id),
      onChanged: (checked) => setState(() {
        if (checked ?? false) {
          _selected.add(player.id);
        } else {
          _selected.remove(player.id);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = _active;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPlayers)),
      body: active == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(DartsSpace.lg),
              children: [
                if (active.isEmpty)
                  Text(l10n.playersEmpty, key: const Key('players-empty')),
                for (final player in active) _row(player, l10n),
                if (_archived.isNotEmpty)
                  ExpansionTile(
                    key: const Key('players-archived'),
                    title: Text(l10n.playersArchivedTitle(_archived.length)),
                    children: [
                      for (final player in _archived)
                        ListTile(
                          key: Key('archived-row-${player.id}'),
                          leading: PlayerAvatar(player: player, size: 24),
                          title: Text(player.name),
                          trailing: TextButton(
                            key: Key('player-restore-${player.id}'),
                            onPressed: () => _restore(player),
                            child: Text(l10n.playersRestore),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
      bottomNavigationBar: _selected.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(DartsSpace.md),
                child: FilledButton(
                  key: const Key('players-remove'),
                  onPressed: _remove,
                  child: Text(l10n.playersRemove(_selected.length)),
                ),
              ),
            ),
    );
  }
}
