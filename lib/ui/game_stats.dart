import '../l10n/l10n.dart';
import '../session/session.dart';
import 'average_label.dart';

/// A stats table as shown after a game and in the history: column
/// headings, then each player's values, already formatted.
typedef StatsTable = ({
  List<String> headings,
  List<(Player, List<String>)> rows,
});

/// What [game] says about each of its players.
StatsTable gameStats(Game game, AppLocalizations l10n) => switch (game) {
  X01Game(:final scores) => (
    headings: [l10n.gameStatAverage, l10n.gameStatMax],
    rows: [
      for (final score in scores)
        (
          score.player,
          [
            averageLabel(score.threeDartAverage, l10n),
            '${score.visits.fold(0, (best, v) => v.points > best ? v.points : best)}',
          ],
        ),
    ],
  ),
  CricketGame(:final scores) => (
    headings: [l10n.gameStatPoints, l10n.gameStatMpr],
    rows: [
      for (final score in scores)
        (
          score.player,
          ['${score.points}', mprLabel(game.marksPerRound(score.player), l10n)],
        ),
    ],
  ),
  ShanghaiGame(:final scores) => (
    headings: [l10n.gameStatPoints],
    rows: [
      for (final score in scores) (score.player, ['${score.points}']),
    ],
  ),
  KillerGame(:final scores) => (
    headings: [l10n.gameStatNumber, l10n.gameStatLives],
    rows: [
      for (final score in scores)
        (
          score.player,
          ['${score.number ?? '–'}', killerLivesLabel(score, l10n)],
        ),
    ],
  ),
  HalveItGame(:final scores) => (
    headings: [l10n.gameStatPoints],
    rows: [
      for (final score in scores) (score.player, ['${score.points}']),
    ],
  ),
  GolfGame(:final scores) => (
    headings: [l10n.gameStatStrokes],
    rows: [
      for (final score in scores) (score.player, ['${score.strokes}']),
    ],
  ),
  AroundTheClockGame(:final scores) => (
    headings: [l10n.gameStatTargets],
    rows: [
      for (final score in scores) (score.player, ['${score.hits}']),
    ],
  ),
  Bobs27Game(:final scores) => (
    headings: [l10n.gameStatPoints],
    rows: [
      for (final score in scores) (score.player, ['${score.points}']),
    ],
  ),
  CountUpGame(:final scores) => (
    headings: [l10n.gameStatPoints],
    rows: [
      for (final score in scores) (score.player, ['${score.points}']),
    ],
  ),
  BaseballGame(:final scores) => (
    headings: [l10n.gameStatRuns],
    rows: [
      for (final score in scores) (score.player, ['${score.runs}']),
    ],
  ),
  HitAndBeatGame(:final scores) => (
    headings: [l10n.gameStatLives, l10n.gameStatMax, l10n.gameStatMissed],
    rows: [
      for (final score in scores)
        (
          score.player,
          [
            score.isOut ? l10n.gameOut : '${score.lives}',
            '${score.bestVisit}',
            '${score.targetsMissed}',
          ],
        ),
    ],
  ),
  PowersOfTwoGame(:final scores) => (
    headings: [l10n.gameStatRemaining, l10n.gameStatCountedVisits],
    rows: [
      for (final score in scores)
        (score.player, ['${score.remaining}', '${score.countedVisits}']),
    ],
  ),
  BeerTapGame(:final scores) => (
    headings: [l10n.gameStatBeers, l10n.gameStatGlass, l10n.gameStatSpilled],
    rows: [
      for (final score in scores)
        (
          score.player,
          ['${score.beers}', '${score.glass} ml', '${score.spilled} ml'],
        ),
    ],
  ),
  CombatGame(:final scores) => (
    headings: [
      l10n.gameStatNumber,
      l10n.gameStatLives,
      l10n.gameStatDamage,
      l10n.gameStatHealed,
    ],
    rows: [
      for (final score in scores)
        (
          score.player,
          [
            '${score.number ?? '–'}',
            score.isOut ? l10n.gameOut : '${score.lives}',
            '${score.damageDealt}',
            '${score.healed}',
          ],
        ),
    ],
  ),
  MinigolfGame(:final scores) => (
    headings: [l10n.gameStatStrokes, l10n.gameStatHolesSunk],
    rows: [
      for (final score in scores)
        (score.player, ['${score.strokes}', '${score.holesSunk}']),
    ],
  ),
  FootballGame(:final scores) => (
    headings: [l10n.gameStatGoals, l10n.gameStatOwnGoals],
    rows: [
      for (final score in scores)
        (score.player, ['${score.goals}', '${score.ownGoals}']),
    ],
  ),
  WarlordGame(:final scores) => (
    headings: [
      l10n.gameStatTerritories,
      l10n.gameStatForts,
      l10n.gameStatConquests,
    ],
    rows: [
      for (final (i, score) in scores.indexed)
        (
          score.player,
          [
            game.isOut(i) ? l10n.gameOut : '${game.territoriesOf(i).length}',
            '${game.territoriesOf(i).intersection(game.forts).length}',
            '${score.conquests}',
          ],
        ),
    ],
  ),
  HorsesGame(:final scores) => (
    headings: [l10n.gameStatHome, l10n.gameStatCaptures],
    rows: [
      for (final score in scores)
        (
          score.player,
          ['${score.home} / ${game.config.pieces}', '${score.captures}'],
        ),
    ],
  ),
  RadarGame(:final scores) => (
    headings: [l10n.gameStatDamage, l10n.gameStatTargets],
    rows: [
      for (final score in scores)
        (score.player, ['${score.damage}', '${score.spotsHit}']),
    ],
  ),
};

/// "3", or "OUT" once the player has no life left.
String killerLivesLabel(KillerScore score, AppLocalizations l10n) =>
    score.isOut ? l10n.gameOut : '${score.lives ?? 0}';

/// What the whole session says about each of its players: one column per
/// stat of a game type played in it, "–" for who did not play that type.
StatsTable sessionStats(SessionState session, AppLocalizations l10n) {
  final x01 = session.games.any((g) => g is X01Game);
  final cricket = session.games.any((g) => g is CricketGame);
  return (
    headings: [if (x01) l10n.gameStatAverage, if (cricket) l10n.gameStatMpr],
    rows: [
      for (final player in session.players)
        (
          player,
          [
            if (x01) averageLabel(session.averageOf(player), l10n),
            if (cricket) mprLabel(session.marksPerRoundOf(player), l10n),
          ],
        ),
    ],
  );
}

/// The stats of the game just finished and, from the second game of the
/// session on, the same players' session stat for that kind of game. A
/// stat of another game played in the session has no business here: an
/// X01 leg shows no MPR.
StatsTable gameOverStats(SessionState session, AppLocalizations l10n) {
  final current = session.game!;
  final game = gameStats(current, l10n);
  if (session.games.length < 2) return game;
  final (String heading, String Function(Player) valueOf)? overall =
      switch (current) {
        X01Game() => (
          l10n.gameStatSessionAverage,
          (player) => averageLabel(session.averageOf(player), l10n),
        ),
        CricketGame() => (
          l10n.gameStatSessionMpr,
          (player) => mprLabel(session.marksPerRoundOf(player), l10n),
        ),
        _ => null,
      };
  if (overall == null) return game;
  return (
    headings: [...game.headings, overall.$1],
    rows: [
      for (final (player, values) in game.rows)
        (player, [...values, overall.$2(player)]),
    ],
  );
}

/// How long a finished game took, in what its players count: "5 volées ·
/// 13 fléchettes" for the winner of an X01, "12 rounds" of Cricket, "8
/// manches" of a game by rounds. Null while the game is unfinished, and
/// for the games where players drop out along the way.
String? gameLengthLabel(Game game, AppLocalizations l10n) {
  final winner = game.winner;
  if (winner == null) return null;
  return switch (game) {
    X01Game() => [
      l10n.gameLengthVisits(game.scoreOf(winner).visitsPlayed),
      l10n.gameLengthDarts(game.scoreOf(winner).dartsThrown),
    ].join(' · '),
    CricketGame() => l10n.gameLengthRounds(game.round),
    KillerGame() || HitAndBeatGame() || CombatGame() || WarlordGame() => null,
    MinigolfGame() => l10n.setupHoles(game.config.holes),
    _ => l10n.setupRounds((game.visitsPlayed / game.players.length).ceil()),
  };
}
