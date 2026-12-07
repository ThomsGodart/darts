import 'dart:math';

import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const miss = Dart.miss;

void visit(Session session, [List<Dart> darts = const []]) {
  final visits = session.state.game!.visitsPlayed;
  for (final dart in darts) {
    if (session.state.game!.isFinished) return;
    expect(session.throwDart(dart), isA<Accepted>(), reason: '$dart');
  }
  final game = session.state.game!;
  if (!game.isFinished && game.visitsPlayed == visits) session.endVisit();
}

void main() {
  group('Radar', () {
    RadarGame gameOf(Session s) => s.state.game! as RadarGame;

    test('each round shows a single, a double and a treble on three '
        'different numbers, the same for everyone', () {
      for (var seed = 1; seed < 50; seed++) {
        for (var round = 1; round <= 15; round++) {
          final spots = radarSpots(seed, round);
          expect([for (final s in spots) s.multiplier], [1, 2, 3]);
          expect({for (final s in spots) s.sector}, hasLength(3));
          for (final s in spots) {
            expect(s.sector, inInclusiveRange(1, 20));
          }
        }
      }
      expect(radarSpots(5, 1), radarSpots(5, 1), reason: 'replays exactly');
    });

    test('a dart in a spot does 1, 2 or 3 damage; elsewhere nothing', () {
      final session = newSession()
        ..startGame([
          alice,
          bob,
        ], config: const RadarConfig(rounds: 5, seed: 9));
      final spots = gameOf(session).spots;
      visit(session, [spots[0], spots[2], Dart.single(spots[1].sector)]);
      final score = gameOf(session).scoreOf(alice);
      expect(score.damage, 4);
      expect(score.spotsHit, 2);
      expect(gameOf(session).spots, spots, reason: 'Bob gets the same round');
    });

    test('the spots move with each round', () {
      final session = newSession()
        ..startGame([alice], config: const RadarConfig(rounds: 5, seed: 3));
      final first = gameOf(session).spots;
      visit(session);
      expect(gameOf(session).round, 2);
      expect(gameOf(session).spots, isNot(first));
    });

    test('after the last round, the most damage wins', () {
      final session = newSession()
        ..startGame([
          alice,
          bob,
        ], config: const RadarConfig(rounds: 5, seed: 4));
      for (var i = 0; i < 5; i++) {
        visit(session);
        visit(session, [gameOf(session).spots[2]]);
      }
      expect(gameOf(session).winner, bob);
      expect(gameOf(session).scoreOf(bob).damage, 15);
    });

    test('a game started without a draw gets one, kept in the journal; a '
        'rematch draws again', () {
      final journal = InMemoryJournal();
      final session = Session(journal, random: Random(1))
        ..startGame([alice], config: const RadarConfig(rounds: 5));
      final seed = (gameOf(session).config).seed;
      expect(seed, isNotNull);
      expect((Session(journal).state.game! as RadarGame).config.seed, seed);

      for (var i = 0; i < 5; i++) {
        visit(session);
      }
      session.rematch();
      expect(gameOf(session).config.seed, isNot(seed));
    });

    test('only the offered rounds are valid', () {
      expect(const RadarConfig(rounds: 15, seed: 1).isValid, isTrue);
      expect(const RadarConfig(rounds: 8, seed: 1).isValid, isFalse);
    });
  });

  group('Random game', () {
    test('picks a game the players can play, as a single game', () {
      final random = Random(2);
      final kinds = <GameKind>{};
      for (var i = 0; i < 300; i++) {
        final config = randomGameConfig(random, [alice]);
        expect(startProblem([alice], config), isNull, reason: '$config');
        kinds.add(config.kind);
        if (config is X01Config) expect(config.isMatch, isFalse);
      }
      expect(kinds, isNot(contains(GameKind.killer)), reason: 'needs 2');
      expect(kinds, contains(GameKind.radar));
      expect(kinds.length, greaterThan(8));
    });

    test('with a virtual opponent, only games it can play', () {
      final random = Random(3);
      final players = [alice, Player.bot(50)];
      for (var i = 0; i < 100; i++) {
        final config = randomGameConfig(random, players);
        expect(config.takesTotals, isTrue);
        expect(startProblem(players, config), isNull);
      }
    });
  });
}
