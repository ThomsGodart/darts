import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import 'score_list.dart';

/// The target to reach and everyone's lives in a Hit and Beat game.
class HitAndBeatBoard extends StatelessWidget {
  const HitAndBeatBoard({super.key, required this.game});

  final HitAndBeatGame game;

  @override
  Widget build(BuildContext context) {
    final target = game.target;
    return ScoreList(
      key: const Key('hit-and-beat-board'),
      title: target == null
          ? context.l10n.boardNewTarget
          : context.l10n.boardTarget('$target'),
      hint: target == null
          ? context.l10n.boardHitAndBeatSet(game.activePlayer.name)
          : context.l10n.boardHitAndBeatHint(target),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: score.player.name,
            value: score.isOut ? context.l10n.gameOut : '${score.lives}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}

/// What everyone has left in a Powers of Two game.
class PowersOfTwoBoard extends StatelessWidget {
  const PowersOfTwoBoard({super.key, required this.game});

  final PowersOfTwoGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('powers-of-two-board'),
    title: game.dartsInVisit.isEmpty
        ? context.l10n.kindPowersOfTwo
        : context.l10n.boardPowersTurn(game.liveTotal),
    hint: context.l10n.boardPowersHint,
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.remaining}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}

/// The round and everyone's beers and glass in a Beer tap game.
class BeerTapBoard extends StatelessWidget {
  const BeerTapBoard({super.key, required this.game});

  final BeerTapGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('beer-tap-board'),
    title: context.l10n.boardRound(game.round, game.config.rounds),
    hint: context.l10n.boardBeerTapHint(beerGlass),
    lines: [
      // Darts pour at once: the glasses are already up to date.
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.beers} · ${score.glass} ml',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}

/// Everyone's number and lives in a Combat game.
class CombatBoard extends StatelessWidget {
  const CombatBoard({super.key, required this.game});

  final CombatGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('combat-board'),
    title: game.phase == CombatPhase.assigning
        ? context.l10n.boardCombatAssign
        : context.l10n.kindCombat,
    hint: game.phase == CombatPhase.assigning
        ? context.l10n.boardCombatPick(game.activePlayer.name)
        : context.l10n.boardCombatHint,
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.hasNumber
              ? '${score.player.name} · ${score.number}'
              : score.player.name,
          value: score.isOut ? context.l10n.gameOut : '${score.lives}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}

/// This round's three spots and everyone's damage in a Radar game.
class RadarBoard extends StatelessWidget {
  const RadarBoard({super.key, required this.game});

  final RadarGame game;

  @override
  Widget build(BuildContext context) => ScoreList(
    key: const Key('radar-board'),
    title: context.l10n.boardRound(game.round, game.config.rounds),
    hint: context.l10n.boardRadarHint(
      game.spots.map((s) => s.notation).join(' · '),
    ),
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.player.name,
          value: '${score.damage}',
          isActive: i == game.activeIndex && !game.isFinished,
        ),
    ],
  );
}

/// "4,2" or "4.2": tenths of a metre as metres, the way the language
/// writes decimals.
String _metres(int dx, int dy, AppLocalizations l10n) =>
    NumberFormat('0.0', l10n.localeName).format(sqrt(dx * dx + dy * dy) / 10);

/// The hole, how far each ball lies from it and the number to aim at in a
/// Minigolf game.
class MinigolfBoard extends StatelessWidget {
  const MinigolfBoard({super.key, required this.game});

  final MinigolfGame game;

  @override
  Widget build(BuildContext context) {
    final me = game.activeScore;
    final (dx, dy) = game.toHole(me);
    return ScoreList(
      key: const Key('minigolf-board'),
      title: context.l10n.boardHole(game.hole, game.config.holes),
      hint: me.done
          ? context.l10n.boardMinigolfIn(me.player.name)
          : context.l10n.boardMinigolfAim(
              me.player.name,
              _metres(dx, dy, context.l10n),
              minigolfAim(dx, dy),
            ),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: score.done
                ? context.l10n.boardMinigolfPlayerIn(score.player.name)
                : context.l10n.boardMinigolfPlayerDistance(
                    score.player.name,
                    _metres(
                      game.toHole(score).$1,
                      game.toHole(score).$2,
                      context.l10n,
                    ),
                  ),
            value: '${score.strokes + score.holeStrokes}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}

/// The score and where the ball is in a Football game.
class FootballBoard extends StatelessWidget {
  const FootballBoard({super.key, required this.game});

  final FootballGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final [up, down] = game.scores;
    final ball = game.ball;
    return ScoreList(
      key: const Key('football-board'),
      title: game.isGoldenGoal
          ? l10n.boardFootballGolden
          : l10n.boardRound(game.round, game.config.rounds),
      hint: switch (ball) {
        0 => l10n.boardFootballCenter,
        > 0 => l10n.boardFootballBall(footballGoal - ball, down.player.name),
        _ => l10n.boardFootballBall(footballGoal + ball, up.player.name),
      },
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: l10n.boardFootballAttack(score.player.name, i == 0 ? 20 : 3),
            value: '${score.goals}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}

/// Who holds which numbers, and what the active player can take, in a
/// Warlord game.
class WarlordBoard extends StatelessWidget {
  const WarlordBoard({super.key, required this.game});

  final WarlordGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final me = game.activeIndex;
    String numbers(Iterable<int> sectors) => [
      for (final n in boardNumbers)
        if (sectors.contains(n))
          game.forts.contains(n) ? l10n.boardWarlordFort(n) : '$n',
    ].join(', ');
    final claimable = game.claimable(me);
    final attackable = game.attackable(me);
    return ScoreList(
      key: const Key('warlord-board'),
      title: game.phase == WarlordPhase.assigning
          ? l10n.boardWarlordAssign
          : l10n.boardRound(game.round, game.config.rounds),
      hint: game.phase == WarlordPhase.assigning
          ? l10n.boardWarlordPick(game.activePlayer.name)
          : [
              if (claimable.isNotEmpty)
                l10n.boardWarlordClaim(claimable.join(', ')),
              if (attackable.isNotEmpty)
                l10n.boardWarlordAttack(numbers(attackable)),
              l10n.boardWarlordFortHint,
            ].join(' · '),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: game.territoriesOf(i).isEmpty
                ? score.player.name
                : '${score.player.name} · ${numbers(game.territoriesOf(i))}',
            value: game.isOut(i)
                ? l10n.gameOut
                : '${game.territoriesOf(i).length}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}

/// The dice and where everyone's pieces are in a Petits chevaux game.
class HorsesBoard extends StatelessWidget {
  const HorsesBoard({super.key, required this.game});

  final HorsesGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = game.diceLeft;
    final distinct = left.toSet().toList();
    return ScoreList(
      key: const Key('horses-board'),
      title: l10n.boardHorsesDice(game.dice[0], game.dice[1]),
      hint: left.isEmpty
          ? l10n.boardHorsesDone
          : distinct.length == 1
          ? l10n.boardHorsesTouchOne(distinct[0])
          : l10n.boardHorsesTouchTwo(distinct[0], distinct[1]),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: [
              score.player.name,
              for (final p in score.pieces)
                if (p >= 1 && p <= horsesTrack) l10n.boardHorsesSquare(p),
            ].join(' · '),
            value: '${score.home} / ${game.config.pieces}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}
