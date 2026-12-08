import '../l10n/l10n.dart';
import '../session/session.dart';
import '../ui/average_label.dart';

/// A line of the stats table: what it counts, then its value for each
/// player, in the players' order.
typedef StatLine = (String label, List<String> values);

String _count(int? value) => value == null ? '–' : '$value';

/// "3 (60 %)", or "0" before the first finished game.
String _wins(GameStats stats, AppLocalizations l10n) => switch (stats.winRate) {
  null => '${stats.gamesWon}',
  final rate =>
    '${stats.gamesWon} (${l10n.statsPercent((100 * rate).round())})',
};

/// The lines of the table for [stats], everyone's stats over one kind of
/// game: every stat that says something of that game.
List<StatLine> statLines(List<GameStats> stats, AppLocalizations l10n) {
  List<String> each<T extends GameStats>(String Function(T) valueOf) => [
    for (final s in stats) valueOf(s as T),
  ];
  final shared = <StatLine>[
    (l10n.statsGamesPlayed, each<GameStats>((s) => '${s.gamesPlayed}')),
    (l10n.statsWins, each<GameStats>((s) => _wins(s, l10n))),
  ];
  return switch (stats.firstOrNull) {
    null => const [],
    X01Stats() => [
      ...shared,
      (l10n.statsAverage, each<X01Stats>((s) => averageLabel(s.average, l10n))),
      (
        l10n.statsFirstNine,
        each<X01Stats>((s) => averageLabel(s.firstNineAverage, l10n)),
      ),
      (l10n.statsBestVisit, each<X01Stats>((s) => _count(s.bestVisit))),
      ('60+', each<X01Stats>((s) => '${s.sixtyPlus}')),
      ('100+', each<X01Stats>((s) => '${s.tons}')),
      ('140+', each<X01Stats>((s) => '${s.ton40s}')),
      ('180', each<X01Stats>((s) => '${s.ton80s}')),
      (
        l10n.statsCheckout,
        each<X01Stats>(
          (s) => switch (s.checkoutRate) {
            null => '–',
            final rate =>
              '${l10n.statsPercent((100 * rate).round())} '
                  '(${s.checkouts}/${s.dartsAtDouble})',
          },
        ),
      ),
      (l10n.statsBestCheckout, each<X01Stats>((s) => _count(s.bestCheckout))),
      (
        l10n.statsShortestLeg,
        each<X01Stats>(
          (s) => switch (s.fewestDartsToWin) {
            null => '–',
            final darts => l10n.statsDartsValue(darts),
          },
        ),
      ),
      (
        l10n.statsDartsPerLeg,
        each<X01Stats>((s) => averageLabel(s.dartsPerLegWon, l10n)),
      ),
      (l10n.statsDartsThrown, each<X01Stats>((s) => '${s.dartsThrown}')),
      // Only once someone played a match of several legs to its end.
      if (stats.any((s) => (s as X01Stats).matchesPlayed > 0)) ...[
        (l10n.statsMatchesPlayed, each<X01Stats>((s) => '${s.matchesPlayed}')),
        (l10n.statsMatchesWon, each<X01Stats>((s) => '${s.matchesWon}')),
      ],
    ],
    CricketStats() => [
      ...shared,
      (
        l10n.gameStatMpr,
        each<CricketStats>((s) => mprLabel(s.marksPerRound, l10n)),
      ),
      (
        l10n.statsBestRound,
        each<CricketStats>(
          (s) => switch (s.bestRound) {
            null => '–',
            final marks => l10n.statsMarksValue(marks),
          },
        ),
      ),
      (l10n.statsFiveMarks, each<CricketStats>((s) => '${s.fiveMarkRounds}')),
      (l10n.statsSevenMarks, each<CricketStats>((s) => '${s.sevenMarkRounds}')),
      (l10n.statsNineMarks, each<CricketStats>((s) => '${s.nineMarkRounds}')),
      (
        l10n.statsRoundsPerGame,
        each<CricketStats>((s) => averageLabel(s.roundsPerGame, l10n)),
      ),
      (
        l10n.statsShortestGame,
        each<CricketStats>(
          (s) => switch (s.fewestRoundsToWin) {
            null => '–',
            final rounds => l10n.gameLengthRounds(rounds),
          },
        ),
      ),
      (
        l10n.statsPointsPerGame,
        each<CricketStats>((s) => averageLabel(s.pointsPerGame, l10n)),
      ),
      (l10n.statsBulls, each<CricketStats>((s) => '${s.bulls}')),
      (l10n.statsRoundsPlayed, each<CricketStats>((s) => '${s.roundsPlayed}')),
    ],
    ScoreStats() => [
      ...shared,
      // Killer and Around the Clock end on no score.
      if (stats.any((s) => (s as ScoreStats).averageScore != null)) ...[
        (
          l10n.statsAverageScore,
          each<ScoreStats>((s) => averageLabel(s.averageScore, l10n)),
        ),
        (l10n.statsBestScore, each<ScoreStats>((s) => _count(s.bestScore))),
      ],
    ],
  };
}
