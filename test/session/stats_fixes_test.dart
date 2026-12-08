import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cricket_test.dart' show cricketOf, standard, t20, visit;
import 'helpers.dart';

void golfGame(Session session, List<Player> players, {int holes = 9}) {
  session.startGame(players, config: GolfConfig(holes: holes));
  for (var i = 0; i < holes * players.length; i++) {
    session.endVisit();
  }
}

void main() {
  group('E1: Cricket MPR is the same on the stats and the game', () {
    test('a mark on a number everyone closed does not count', () {
      final session = newSession()..startGame([alice, bob], config: standard);
      visit(session, [t20]);
      visit(session, [t20]);
      visit(session, [t20]);

      final stats = statsFor<CricketStats>(alice, [
        session,
      ], kind: GameKind.cricket);
      expect(stats.marksPerRound, 1.5);
      expect(stats.marksPerRound, cricketOf(session).marksPerRound(alice));
    });
  });

  group('E2: formats are never mixed', () {
    test('9 and 18 holes of Golf have their own averages', () {
      final session = newSession();
      golfGame(session, [alice]);
      golfGame(session, [alice], holes: 18);
      final games = gamesOf([session]);

      GameStats of(String? format) => statsOf(
        games,
        StatsQuery(kind: GameKind.golf, format: format),
      ).single;
      expect((of('9') as ScoreStats).averageScore, 45);
      expect((of('18') as ScoreStats).averageScore, 90);
      expect((of(null) as ScoreStats).averageScore, 67.5);
      expect(gameFormat(const GolfConfig(holes: 18)), '18');
      expect(gameFormat(const X01Config()), isNull);
    });
  });

  group('E3: a tie is a shared win', () {
    test('both sides of an equal Golf game win it', () {
      final session = newSession();
      golfGame(session, [alice, bob]);
      expect(winnersOf(session.state.game!), hasLength(2));

      for (final p in [alice, bob]) {
        final stats = statsFor<ScoreStats>(p, [session], kind: GameKind.golf);
        expect((stats.gamesPlayed, stats.gamesWon), (1, 1));
      }
    });

    test('a better score alone wins', () {
      final session = newSession()
        ..startGame([alice, bob], config: const GolfConfig());
      for (var hole = 1; hole <= 9; hole++) {
        session
          ..throwDart(Dart.double(hole))
          ..endVisit()
          ..endVisit();
      }
      expect(winnersOf(session.state.game!), [alice]);
    });

    test('an unfinished game has no winner', () {
      final session = newSession()
        ..startGame([alice, bob], config: const GolfConfig());
      expect(winnersOf(session.state.game!), isEmpty);
    });
  });

  group('E4: darts of a bust', () {
    const config = X01Config(startScore: 101);

    test('dart by dart: the darts thrown; by total: three', () {
      // 101: 60 then a treble 20 that busts on 41.
      final byDart = newSession()..startGame([alice, bob], config: config);
      byDart.submitVisitTotal(60);
      byDart.submitVisitTotal(0);
      byDart
        ..throwDart(Dart.treble(20))
        ..endVisit();
      expect(byDart.state.x01!.scoreOf(alice).dartsThrown, 4);

      final byTotal = newSession()..startGame([alice, bob], config: config);
      byTotal.submitVisitTotal(60);
      byTotal.submitVisitTotal(0);
      byTotal.submitVisitTotal(60);
      expect(byTotal.state.x01!.scoreOf(alice).dartsThrown, 6);
    });
  });

  group('friends sessions', () {
    List<PlayedGame> played(List<SessionRecord> records) =>
        playedGames(records);

    SessionRecord record(Session session, int day, {bool fromFriend = false}) =>
        SessionRecord(
          id: '$day${fromFriend ? 'f' : ''}',
          createdAt: DateTime(2026, 1, day),
          state: session.state,
          fromFriend: fromFriend,
        );

    test('my game in a friend session counts, under my name', () {
      final mine = newSession();
      golfGame(mine, [alice, bob]);
      final theirs = newSession();
      golfGame(theirs, [
        const Player(id: 'ana', name: 'Ana'),
        const Player(id: 'bob', name: 'Bobby'),
      ]);
      final games = played([
        record(theirs, 20, fromFriend: true),
        record(mine, 10),
      ]);

      final stats = statsOf(games, const StatsQuery(kind: GameKind.golf));
      final b = stats.firstWhere((s) => s.player.id == 'bob');
      expect(b.gamesPlayed, 2);
      expect(b.player.name, 'Bob');
    });

    test(
      'the kept copy of a shared game and the friend session count once',
      () {
        final copy = newSession();
        golfGame(copy, [alice, bob]);
        final original = newSession();
        golfGame(original, [alice, bob]);
        final games = played([
          record(original, 10, fromFriend: true),
          record(copy, 10),
        ]);

        expect(games, hasLength(1));
        expect(games.single.fromFriend, isTrue);
      },
    );

    test('an own session of the same shape as one shared, but with other '
        'scores, is not taken for its copy', () {
      Session x01(int score) => newSession()
        ..startGame([alice, bob])
        ..submitVisitTotal(score)
        ..submitVisitTotal(score);
      final games = played([
        record(x01(60), 10, fromFriend: true),
        record(x01(60), 10),
        record(x01(100), 10),
      ]);

      // The friend's, and my own that is not its copy.
      expect(games, hasLength(2));
      expect(games.where((g) => g.fromFriend), hasLength(1));
    });
  });
}
