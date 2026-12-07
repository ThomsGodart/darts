import 'dart:math';

import 'package:flutter/material.dart';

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
      title: target == null ? 'Nouvelle cible' : 'Cible $target',
      hint: target == null
          ? '${game.activePlayer.name} fixe la cible avec son total'
          : 'Faites $target ou plus, sinon une vie de moins',
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: score.player.name,
            value: score.isOut ? 'OUT' : '${score.lives}',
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
        ? 'Puissances de deux'
        : 'Tour : ${game.liveTotal}',
    hint:
        'Un tour compte s’il fait 1, 2, 4, 8, 16, 32, 64 ou 128, sans '
        'dépasser ce qui reste',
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
    title: 'Manche ${game.round} / ${game.config.rounds}',
    hint:
        'Bières · verre en cours. Chaque fléchette verse son score en ml, '
        'verre de $beerGlass ml',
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
    title: game.phase == CombatPhase.assigning ? 'Choix des numéros' : 'Combat',
    hint: game.phase == CombatPhase.assigning
        ? '${game.activePlayer.name} choisit son numéro'
        : 'Numéro adverse : −1, −2, −3 · le vôtre : +1, +2, +3',
    lines: [
      for (final (i, score) in game.scores.indexed)
        (
          name: score.hasNumber
              ? '${score.player.name} · ${score.number}'
              : score.player.name,
          value: score.isOut ? 'OUT' : '${score.lives}',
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
    title: 'Manche ${game.round} / ${game.config.rounds}',
    hint:
        'Cibles : ${game.spots.map((s) => s.notation).join(' · ')} '
        '(1, 2 et 3 dégâts)',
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

/// "4,2": tenths of a metre as metres, the French way.
String _metres(int dx, int dy) =>
    (sqrt(dx * dx + dy * dy) / 10).toStringAsFixed(1).replaceAll('.', ',');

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
      title: 'Trou ${game.hole} / ${game.config.holes}',
      hint: me.done
          ? '${me.player.name} : balle rentrée'
          : '${me.player.name} : trou à ${_metres(dx, dy)} m, visez le '
                '${minigolfAim(dx, dy)} · triple 1 m, simple 2 m, double 3 m',
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: score.done
                ? '${score.player.name} · rentrée'
                : '${score.player.name} · ${_metres(game.toHole(score).$1, game.toHole(score).$2)} m',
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
    final [up, down] = game.scores;
    final ball = game.ball;
    return ScoreList(
      key: const Key('football-board'),
      title: game.isGoldenGoal
          ? 'Prolongation : le prochain but gagne'
          : 'Manche ${game.round} / ${game.config.rounds}',
      hint: switch (ball) {
        0 => 'Ballon au centre',
        > 0 => 'Ballon à ${footballGoal - ball} du but de ${down.player.name}',
        _ => 'Ballon à ${footballGoal + ball} du but de ${up.player.name}',
      },
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: '${score.player.name} · attaque le ${i == 0 ? 20 : 3}',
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
    final me = game.activeIndex;
    String numbers(Iterable<int> sectors) => [
      for (final n in boardNumbers)
        if (sectors.contains(n)) game.forts.contains(n) ? '$n (fort)' : '$n',
    ].join(', ');
    final claimable = game.claimable(me);
    final attackable = game.attackable(me);
    return ScoreList(
      key: const Key('warlord-board'),
      title: game.phase == WarlordPhase.assigning
          ? 'Choix des départs'
          : 'Manche ${game.round} / ${game.config.rounds}',
      hint: game.phase == WarlordPhase.assigning
          ? '${game.activePlayer.name} choisit son numéro de départ'
          : [
              if (claimable.isNotEmpty) 'À prendre : ${claimable.join(', ')}',
              if (attackable.isNotEmpty)
                'À attaquer (triple) : ${numbers(attackable)}',
              'Double sur un des vôtres : fort',
            ].join(' · '),
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: game.territoriesOf(i).isEmpty
                ? score.player.name
                : '${score.player.name} · ${numbers(game.territoriesOf(i))}',
            value: game.isOut(i) ? 'OUT' : '${game.territoriesOf(i).length}',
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
    final left = game.diceLeft;
    return ScoreList(
      key: const Key('horses-board'),
      title: 'Dés : ${game.dice.join(' et ')}',
      hint: left.isEmpty
          ? 'Dés joués : fin de tour'
          : 'Touchez le ${left.toSet().join(' ou le ')} · le 6 sort un pion',
      lines: [
        for (final (i, score) in game.scores.indexed)
          (
            name: [
              score.player.name,
              for (final p in score.pieces)
                if (p >= 1 && p <= horsesTrack) 'case $p',
            ].join(' · '),
            value: '${score.home} / ${game.config.pieces}',
            isActive: i == game.activeIndex && !game.isFinished,
          ),
      ],
    );
  }
}
