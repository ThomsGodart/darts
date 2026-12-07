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
