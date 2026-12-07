import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

const alice = Player(id: 'alice', name: 'Alice');
const bob = Player(id: 'bob', name: 'Bob');

Session newSession() => Session(InMemoryJournal());

/// Submits [scores] in order and fails the test on the first rejection.
void play(Session session, List<int> scores) {
  for (final score in scores) {
    final result = session.submitVisitTotal(score);
    expect(result, isA<Accepted>(), reason: 'visit $score was rejected');
  }
}

/// Submits a visit that brings the remaining score to 0 in [darts] darts.
void checkOut(Session session, int score, {int darts = 3}) {
  final result = session.submitVisitTotal(score, dartsAtCheckout: darts);
  expect(result, isA<Accepted>(), reason: 'checkout $score was rejected');
}

/// What a player sees on the scoreboard; used to assert nothing changed.
List<Object?> scoreboardOf(Session session) {
  final game = session.state.game;
  if (game == null) return [];
  return [
    game.config,
    ...switch (game) {
      X01Game(:final scores) => [
        for (final s in scores)
          (s.player, s.remaining, s.lastVisit, s.threeDartAverage),
      ],
      CricketGame(:final scores) => [
        for (final s in scores)
          (s.player, {...s.marks}.toString(), s.points, s.visitsPlayed),
      ],
      ShanghaiGame(:final scores, :final numberIndex) => [
        numberIndex,
        for (final s in scores) (s.player, s.points),
      ],
      KillerGame(:final scores, :final phase) => [
        phase,
        for (final s in scores)
          (s.player, s.number, s.lives, s.isKiller, s.killerProgress),
      ],
      HalveItGame(:final scores, :final targetIndex) => [
        targetIndex,
        for (final s in scores) (s.player, s.points, s.wasHalved),
      ],
      GolfGame(:final scores, :final holeIndex) => [
        holeIndex,
        for (final s in scores) (s.player, s.holeStrokes.toString()),
      ],
      AroundTheClockGame(:final scores) => [
        for (final s in scores) (s.player, s.hits),
      ],
      HitAndBeatGame(:final scores, :final target) => [
        target,
        for (final s in scores) (s.player, s.lives, s.bestVisit),
      ],
      PowersOfTwoGame(:final scores) => [
        for (final s in scores) (s.player, s.remaining),
      ],
      BeerTapGame(:final scores, :final roundIndex) => [
        roundIndex,
        for (final s in scores) (s.player, s.beers, s.glass, s.spilled),
      ],
      MinigolfGame(:final scores, :final holeIndex) => [
        holeIndex,
        for (final s in scores)
          (s.player, s.position, s.holeStrokes, s.strokes),
      ],
      FootballGame(:final scores, :final ball, :final roundIndex) => [
        ball,
        roundIndex,
        for (final s in scores) (s.player, s.goals),
      ],
      WarlordGame(:final owners, :final forts, :final phase) => [
        phase,
        owners,
        forts,
      ],
      HorsesGame(:final scores, :final diceUsed) => [
        diceUsed,
        for (final s in scores) (s.player, s.pieces),
      ],
      RadarGame(:final scores, :final roundIndex) => [
        roundIndex,
        for (final s in scores) (s.player, s.damage, s.spotsHit),
      ],
      CombatGame(:final scores, :final phase) => [
        phase,
        for (final s in scores) (s.player, s.number, s.lives),
      ],
      Bobs27Game(:final scores, :final targetIndex) => [
        targetIndex,
        for (final s in scores) (s.player, s.points),
      ],
      CountUpGame(:final scores, :final roundIndex) => [
        roundIndex,
        for (final s in scores) (s.player, s.points),
      ],
      BaseballGame(:final scores, :final inningIndex) => [
        inningIndex,
        for (final s in scores) (s.player, s.runs),
      ],
    },
    game.activePlayer,
    game.dartsInVisit,
    game.winner,
  ];
}

/// The current game as an X01 game, for tests that only play X01.
extension X01Access on SessionState {
  X01Game? get x01 => game as X01Game?;
}

/// The games of [sessions] as the stats take them, all started at [at].
List<PlayedGame> gamesOf(List<Session> sessions, {DateTime? at}) => [
  for (final session in sessions)
    for (final (i, game) in session.state.games.indexed)
      PlayedGame(
        game: game,
        startedAt: at ?? DateTime(2026),
        matchWinner: game.isFinished
            ? matchOf(session.state.games.sublist(0, i + 1))?.winner
            : null,
      ),
];

/// [player]'s stats over the games of [kind] in [sessions].
T statsFor<T extends GameStats>(
  Player player,
  List<Session> sessions, {
  GameKind kind = GameKind.x01,
  Participation participation = Participation.any,
}) => statsOf(
  gamesOf(sessions),
  StatsQuery(kind: kind, participation: participation),
).firstWhere((s) => s.player.id == player.id) as T;
