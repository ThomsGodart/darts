import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import 'input_pane.dart';
import 'score_list.dart';

/// "7", or "Bull" for the bull's sector.
String _numberLabel(int sector, AppLocalizations l10n) =>
    sector == Dart.bullSector ? l10n.boardBull : '$sector';

/// Each player's next number in an Around the Clock game.
class AroundTheClockBoard extends StatelessWidget {
  const AroundTheClockBoard({super.key, required this.game});

  final AroundTheClockGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('around-the-clock-board'),
    title: game.isFinished
        ? context.l10n.boardAroundDone
        : context.l10n.boardTarget(
            _numberLabel(game.activeTarget, context.l10n),
          ),
    hint: context.l10n.boardAroundHint,
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.hits} / ${game.config.targets}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}

/// The one key of Around the Clock: the active player's number.
List<DartKey> aroundTheClockKeys(
  AroundTheClockGame game,
  AppLocalizations l10n,
) => [
  (
    _numberLabel(game.activeTarget, l10n),
    game.activeTarget == Dart.bullSector
        ? Dart.outerBull
        : Dart.single(game.activeTarget),
  ),
];

/// The one key of Bob's 27: the double of the round.
List<DartKey> bobs27Keys(Bobs27Game game) => [
  (game.currentTarget.notation, game.currentTarget),
];

/// The double of the round and everyone's score in a Bob's 27 game.
class Bobs27Board extends StatelessWidget {
  const Bobs27Board({super.key, required this.game});

  final Bobs27Game game;

  @override
  Widget build(BuildContext context) {
    final target = game.currentTarget;
    return ScoreList(
      key: const Key('bobs-27-board'),
      title: context.l10n.boardTarget(target.notation),
      hint: context.l10n.boardBobsHint(target.score),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: score.player.name,
            value: score.isOut
                ? '${context.l10n.gameOut}  ${score.points}'
                : '${score.points}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}

/// The round and everyone's total in a Count-Up game.
class CountUpBoard extends StatelessWidget {
  const CountUpBoard({super.key, required this.game});

  final CountUpGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('count-up-board'),
    title: context.l10n.boardRound(game.round, game.config.rounds),
    lines: [
      for (final (i, score) in game.scores.indexed)
        if (i == game.activeIndex && !game.isFinished)
          (
            name: score.player.name,
            value: '${game.activeLivePoints}',
            isActive: true,
          )
        else
          (name: score.player.name, value: '${score.points}', isActive: false),
    ],
  );
}

/// The inning and everyone's runs in a Baseball game.
class BaseballBoard extends StatelessWidget {
  const BaseballBoard({super.key, required this.game});

  final BaseballGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('baseball-board'),
    title: game.inning > baseballInnings
        ? context.l10n.boardInningExtra(game.inning)
        : context.l10n.boardInning(game.inning, baseballInnings),
    hint: context.l10n.boardBaseballHint(game.inning),
    lines: [
      // Runs are counted dart by dart: the score is already up to date.
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.runs}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}
