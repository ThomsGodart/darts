import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import 'score_list.dart';

/// The hole being played and everyone's strokes in a Golf game.
class GolfBoard extends StatelessWidget {
  const GolfBoard({super.key, required this.game});

  final GolfGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('golf-board'),
    title: context.l10n.boardHole(game.currentHole, game.config.holes),
    hint: game.dartsInVisit.isEmpty
        ? context.l10n.boardGolfHint
        : context.l10n.boardGolfStop(
            context.l10n.boardStrokes(game.strokesIfStopped),
          ),
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.strokes}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}
