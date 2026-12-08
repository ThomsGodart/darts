import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/game_config.dart' show GameKind;
import '../theme/darts_space.dart';
import '../ui/game_labels.dart' show kindLabel;
import 'app_settings.dart';

/// Every game with a box: the ticked ones are offered by the setup. The
/// last one ticked cannot be unticked.
class VisibleGamesScreen extends StatelessWidget {
  const VisibleGamesScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsVisibleGames)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final onlyOne = settings.visibleGames.length == 1;
          return ListView(
            padding: const EdgeInsets.all(DartsSpace.lg),
            children: [
              Text(
                l10n.settingsVisibleGamesHint,
                key: const Key('visible-games-hint'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              for (final kind in GameKind.values)
                CheckboxListTile(
                  key: Key('visible-game-${kind.name}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(kindLabel(kind, l10n)),
                  value: settings.isGameVisible(kind),
                  onChanged: onlyOne && settings.isGameVisible(kind)
                      ? null
                      : (value) =>
                            settings.setGameVisible(kind, visible: value!),
                ),
            ],
          );
        },
      ),
    );
  }
}
