import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'batch1_games_test.dart' show carol;
import 'batch2_games_test.dart' show visit;
import 'helpers.dart';

void main() {
  test('each number has the two numbers beside it on the board', () {
    expect(boardNeighbours(20), (5, 1));
    expect(boardNeighbours(3), (17, 19));
    expect(boardNeighbours(5), (12, 20));
  });

  group('Minigolf', () {
    MinigolfGame gameOf(Session s) => s.state.game! as MinigolfGame;
    Session start(List<Player> players, [int holes = 3]) =>
        newSession()..startGame(players, config: MinigolfConfig(holes: holes));

    test('the number gives the direction, the ring the length', () {
      expect(minigolfShot(Dart.single(20)), (0, 20));
      expect(minigolfShot(Dart.double(6)), (30, 0));
      expect(minigolfShot(Dart.treble(3)), (0, -10));
      expect(minigolfShot(Dart.single(1)), (6, 20));
      expect(minigolfShot(Dart.bull), isNull);
    });

    test('a ball that stops by the hole drops; the visit is then over', () {
      final session = start([alice, bob]);
      expect(gameOf(session).holeAt, (0, 50));
      session.throwDart(Dart.single(20));
      expect(gameOf(session).activeScore.position, (0, 20));
      session.throwDart(Dart.double(20));
      final score = gameOf(session).activeScore;
      expect(score.done, isTrue);
      expect(score.holeStrokes, 2);
      expect(gameOf(session).visitIsOver, isTrue);
      expect(session.throwDart(Dart.single(20)), isA<Rejected>());
    });

    test('the bull putts the ball in from 2 m or closer, not farther', () {
      final session = start([alice]);
      session.throwDart(Dart.bull);
      expect(gameOf(session).activeScore.done, isFalse);
      session
        ..throwDart(Dart.single(20))
        ..throwDart(Dart.treble(20));
      // At (0, 30), 2 m from the hole.
      session.endVisit();
      expect(gameOf(session).activeScore.holeStrokes, 3);
      session
        ..throwDart(Dart.outerBull)
        ..endVisit();
      expect(gameOf(session).hole, 2, reason: 'holed, next hole');
      expect(gameOf(session).activeScore.strokes, 4);
    });

    test('a visit ended early counts its darts left as strokes; after 3 '
        'visits the hole counts 10', () {
      final session = start([alice]);
      visit(session);
      visit(session, [Dart.miss]);
      expect(gameOf(session).activeScore.holeStrokes, 6);
      visit(session);
      expect(gameOf(session).hole, 2);
      expect(gameOf(session).activeScore.strokes, 10);
    });

    test('players take turns on a hole until all are done; the fewest '
        'strokes win', () {
      final session = start([alice, bob]);
      for (var hole = 0; hole < 3; hole++) {
        final target = minigolfHoles[hole];
        expect(gameOf(session).holeAt, target);
        // Three visits each without a stroke that tells: 10 each.
        visit(session);
        visit(session, [Dart.miss]);
        visit(session);
        visit(session);
        visit(session);
        visit(session);
      }
      expect(gameOf(session).isFinished, isTrue);
      expect(gameOf(session).scoreOf(alice).strokes, 30);
      expect(gameOf(session).winner, alice, reason: 'level: first to throw');
    });
  });

  group('Football', () {
    FootballGame gameOf(Session s) => s.state.game! as FootballGame;
    Session start([int rounds = 5]) =>
        newSession()
          ..startGame([alice, bob], config: FootballConfig(rounds: rounds));

    test('two sides only', () {
      expect(
        startProblem([alice, bob, carol], const FootballConfig()),
        StartProblem.tooManyPlayers,
      );
    });

    test('the top half pushes up, the bottom half down, 6 and 11 not at '
        'all; the ring says how far', () {
      final session = start();
      session.throwDart(Dart.treble(20));
      expect(gameOf(session).ball, 3);
      session.throwDart(Dart.double(3));
      expect(gameOf(session).ball, 1);
      session.throwDart(Dart.treble(6));
      expect(gameOf(session).ball, 1);
    });

    test('reaching a goal scores, and the ball goes back to the middle', () {
      final session = start();
      session
        ..throwDart(Dart.treble(20))
        ..throwDart(Dart.treble(5));
      expect(gameOf(session).scoreOf(alice).goals, 1);
      expect(gameOf(session).ball, 0);
    });

    test('the bull pushes toward the goal the thrower attacks', () {
      final session = start();
      visit(session);
      session.throwDart(Dart.bull);
      expect(gameOf(session).ball, -2);
      session.throwDart(Dart.outerBull);
      expect(gameOf(session).ball, -3);
    });

    test('a ball pushed into your own goal scores for the other side', () {
      final session = start();
      session
        ..throwDart(Dart.treble(3))
        ..throwDart(Dart.treble(19));
      expect(gameOf(session).scoreOf(bob).goals, 1);
      expect(gameOf(session).scoreOf(alice).ownGoals, 1);
    });

    test('after the rounds the most goals win; level, the next goal wins', () {
      final session = start();
      for (var i = 0; i < 5; i++) {
        visit(session);
        visit(session);
      }
      expect(gameOf(session).isFinished, isFalse);
      expect(gameOf(session).isGoldenGoal, isTrue);
      visit(session);
      session
        ..throwDart(Dart.treble(3))
        ..throwDart(Dart.treble(3));
      expect(gameOf(session).winner, bob);
    });
  });

  group('Warlord', () {
    WarlordGame gameOf(Session s) => s.state.game! as WarlordGame;
    Session start(List<int> homes, [int rounds = 10]) {
      final players = [alice, bob, carol].take(homes.length).toList();
      final session = newSession()
        ..startGame(players, config: WarlordConfig(rounds: rounds));
      for (final home in homes) {
        expect(session.assignNumber(home), isA<Accepted>());
      }
      return session;
    }

    test('everyone first picks a home number', () {
      final session = start([20, 12]);
      expect(gameOf(session).phase, WarlordPhase.playing);
      expect(gameOf(session).ownerOf(20), 0);
      expect(gameOf(session).ownerOf(12), 1);
    });

    test('any dart in a free number beside yours takes it; elsewhere '
        'nothing', () {
      final session = start([20, 12]);
      session
        ..throwDart(Dart.single(1))
        ..throwDart(Dart.treble(18))
        ..throwDart(Dart.single(6));
      expect(gameOf(session).territoriesOf(0), {20, 1, 18});
      expect(gameOf(session).ownerOf(6), isNull);
    });

    test('a double on your own number fortifies it; a treble on a fort '
        'beside you breaks it, a second takes the number', () {
      final session = start([20, 12]);
      visit(session, [Dart.double(20), Dart.single(5)]);
      expect(gameOf(session).forts, {20});
      session
        ..throwDart(Dart.treble(5))
        ..throwDart(Dart.treble(20));
      expect(gameOf(session).ownerOf(5), 1);
      expect(gameOf(session).forts, isEmpty);
      expect(gameOf(session).ownerOf(20), 0);
      session.throwDart(Dart.treble(20));
      expect(gameOf(session).ownerOf(20), 1);
      expect(gameOf(session).scoreOf(bob).conquests, 2);
    });

    test('a player left with no number is out; the last one in wins', () {
      final session = start([20, 5]);
      visit(session);
      session.throwDart(Dart.treble(20));
      expect(gameOf(session).winner, bob);
    });

    test('owning 11 numbers wins at once', () {
      final session = start([20, 3]);
      // Alice walks round from 20: 1, 18, 4, 13, 6, 10, 15, 2, 17... and
      // 5, 12 the other way.
      final path = [1, 18, 4, 13, 6, 10, 15, 2, 5, 12];
      for (var i = 0; i < path.length; i += 3) {
        visit(session, [for (final n in path.skip(i).take(3)) Dart.single(n)]);
        if (gameOf(session).isFinished) break;
        visit(session);
      }
      expect(gameOf(session).territoriesOf(0), hasLength(11));
      expect(gameOf(session).winner, alice);
    });

    test('after the last round the most numbers win', () {
      final session = start([20, 3]);
      visit(session, [Dart.single(1)]);
      for (var i = 0; i < 19; i++) {
        visit(session);
      }
      expect(gameOf(session).winner, alice);
    });
  });

  group('Petits chevaux', () {
    HorsesGame gameOf(Session s) => s.state.game! as HorsesGame;

    test('two dice a visit, 1 to 6, the same on every replay', () {
      for (var visitIndex = 0; visitIndex < 100; visitIndex++) {
        final dice = horsesDice(11, visitIndex);
        expect(dice, hasLength(2));
        for (final die in dice) {
          expect(die, inInclusiveRange(1, 6));
        }
      }
      expect(horsesDice(11, 4), horsesDice(11, 4));
    });

    test('a 6 brings a piece out; another die moves the leading piece; a '
        'piece past the last square is home', () {
      const starts = [0, 10];
      var (pieces, captured) = horsesMove(
        [
          [0, 0],
          [0, 0],
        ],
        starts,
        0,
        6,
      );
      expect(pieces[0], [1, 0]);
      (pieces, captured) = horsesMove(pieces, starts, 0, 4);
      expect(pieces[0], [5, 0]);
      (pieces, captured) = horsesMove(
        [
          [18, 3],
          [0, 0],
        ],
        starts,
        0,
        5,
      );
      expect(pieces[0], [horsesHome, 3]);
      (pieces, captured) = horsesMove(
        [
          [0, 0],
          [0, 0],
        ],
        starts,
        0,
        3,
      );
      expect(pieces[0], [0, 0], reason: 'nothing out, no 6: nothing');
      expect(captured, 0);
    });

    test('landing on another player sends that piece back', () {
      // Bob starts at square 10; his piece 2 squares on stands on square
      // 11, where Alice lands 12 squares on.
      final (pieces, captured) = horsesMove(
        [
          [8, 0],
          [2, 0],
        ],
        const [0, 10],
        0,
        4,
      );
      expect(pieces, [
        [12, 0],
        [0, 0],
      ]);
      expect(captured, 1);
    });

    test('a dart on a number shown on the dice plays it, once', () {
      var seed = 1;
      while (!horsesDice(seed, 0).contains(6)) {
        seed++;
      }
      final session = newSession()
        ..startGame([alice, bob], config: HorsesConfig(pieces: 2, seed: seed));
      final dice = gameOf(session).dice;
      final other = dice.firstWhere((d) => d != 6, orElse: () => 6);
      session.throwDart(Dart.double(6));
      expect(gameOf(session).activeScore.pieces, contains(1));
      if (other == 6) return;
      final missing = [1, 2, 3, 4, 5].firstWhere((n) => !dice.contains(n));
      session.throwDart(Dart.single(missing));
      expect(gameOf(session).activeScore.pieces, contains(1));
      session.throwDart(Dart.single(other));
      expect(gameOf(session).activeScore.pieces, contains(1 + other));
      expect(gameOf(session).visitIsOver, isTrue);
    });

    test('a game started without a draw gets one', () {
      final session = newSession()
        ..startGame([alice, bob], config: const HorsesConfig());
      expect(gameOf(session).config.seed, isNotNull);
    });

    test('two players at least, with 2 or 4 pieces each', () {
      expect(
        startProblem([alice], const HorsesConfig(seed: 1)),
        StartProblem.tooFewPlayers,
      );
      expect(const HorsesConfig(pieces: 3, seed: 1).isValid, isFalse);
    });
  });
}
