import 'dart:math';

import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const miss = Dart.miss;
const carol = Player(id: 'carol', name: 'Carol');

/// One visit: [darts], then the turn is passed.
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
  group('Hit and Beat', () {
    HitAndBeatGame gameOf(Session s) => s.state.game! as HitAndBeatGame;

    test('the first visit sets the target; reaching it sets the next one', () {
      final session = newSession()
        ..startGame([alice, bob], config: const HitAndBeatConfig());
      expect(gameOf(session).target, isNull);
      play(session, [45]);
      expect(gameOf(session).target, 45);
      play(session, [45]);
      expect(gameOf(session).target, 45, reason: 'reaching it is enough');
      play(session, [60]);
      expect(gameOf(session).target, 60);
      expect(gameOf(session).scoreOf(alice).lives, 3);
      expect(gameOf(session).scoreOf(bob).lives, 3);
    });

    test('missing the target costs a life; the next player sets a new one', () {
      final session = newSession()
        ..startGame([alice, bob], config: const HitAndBeatConfig());
      play(session, [100, 40]);
      expect(gameOf(session).scoreOf(bob).lives, 2);
      expect(gameOf(session).target, isNull);
      expect(gameOf(session).activePlayer, alice);
      play(session, [20]);
      expect(gameOf(session).target, 20);
    });

    test('a player without lives is out; the last one standing wins', () {
      final session = newSession()
        ..startGame([alice, bob, carol], config: const HitAndBeatConfig());
      // Alice sets 180 three times; Bob fails each, Carol then sets low.
      for (var i = 0; i < 3; i++) {
        play(session, [180, 0]);
        if (i < 2) play(session, [5]);
      }
      final game = gameOf(session);
      expect(game.scoreOf(bob).isOut, isTrue);
      expect(game.activePlayer, isNot(bob));
      // Carol sets, Alice fails until out.
      while (!gameOf(session).isFinished) {
        final now = gameOf(session);
        play(session, [now.target == null ? 100 : 0]);
      }
      expect(gameOf(session).winner, isNotNull);
      expect(gameOf(session).winner, isNot(bob));
    });

    test('a visit entered dart by dart counts its total', () {
      final session = newSession()
        ..startGame([alice, bob], config: const HitAndBeatConfig());
      visit(session, [const Dart.treble(20), const Dart.single(20), miss]);
      expect(gameOf(session).target, 80);
    });

    test('lives come from the setup, and two players are needed', () {
      expect(const HitAndBeatConfig(lives: 5).isValid, isTrue);
      expect(const HitAndBeatConfig(lives: 4).isValid, isFalse);
      expect(const HitAndBeatConfig().minPlayers, 2);
    });
  });

  group('Powers of Two', () {
    PowersOfTwoGame gameOf(Session s) => s.state.game! as PowersOfTwoGame;

    test('powers of two come off the target; others score nothing', () {
      final session = newSession()
        ..startGame([alice, bob], config: const PowersOfTwoConfig(start: 127));
      play(session, [64, 60]);
      expect(gameOf(session).scoreOf(alice).remaining, 63);
      expect(gameOf(session).scoreOf(bob).remaining, 127);
      expect(gameOf(session).scoreOf(alice).countedVisits, 1);
    });

    test('a power of two above what is left scores nothing', () {
      final session = newSession()
        ..startGame([alice], config: const PowersOfTwoConfig(start: 63));
      play(session, [64]);
      expect(gameOf(session).scoreOf(alice).remaining, 63);
    });

    test('bringing the target exactly to zero wins', () {
      final session = newSession()
        ..startGame([alice, bob], config: const PowersOfTwoConfig(start: 63));
      play(session, [32, 0, 16, 0, 8, 0, 4, 0, 2, 0, 1]);
      expect(gameOf(session).winner, alice);
    });

    test('darts entered one by one count as their total', () {
      final session = newSession()
        ..startGame([alice, bob], config: const PowersOfTwoConfig(start: 63));
      visit(session, [const Dart.double(8), const Dart.single(16), miss]);
      expect(gameOf(session).scoreOf(alice).remaining, 31);
    });

    test('only the offered targets are valid', () {
      for (final start in [63, 127, 255, 511]) {
        expect(PowersOfTwoConfig(start: start).isValid, isTrue);
      }
      expect(const PowersOfTwoConfig(start: 100).isValid, isFalse);
    });
  });

  group('Beer tap', () {
    BeerTapGame gameOf(Session s) => s.state.game! as BeerTapGame;

    test('each dart pours its score in ml; 500 ml pulls a beer', () {
      final session = newSession()
        ..startGame([alice], config: const BeerTapConfig(rounds: 5));
      for (var i = 0; i < 2; i++) {
        visit(session, [
          const Dart.treble(20),
          const Dart.treble(20),
          const Dart.treble(20),
        ]);
      }
      // 360 ml.
      expect(gameOf(session).scoreOf(alice).glass, 360);
      visit(session, [
        const Dart.treble(20),
        const Dart.treble(20),
        const Dart.treble(20),
      ]);
      // 360 + 60 + 60 = 480, then 60: 540, a beer, 40 spilled.
      final score = gameOf(session).scoreOf(alice);
      expect(score.beers, 1);
      expect(score.glass, 0);
      expect(score.spilled, 40);
    });

    test('an exact 500 spills nothing', () {
      final session = newSession()
        ..startGame([alice], config: const BeerTapConfig(rounds: 10));
      for (var i = 0; i < 8; i++) {
        visit(session, [const Dart.treble(20)]);
      }
      // 8 × 60 = 480.
      visit(session, [const Dart.single(20)]);
      final score = gameOf(session).scoreOf(alice);
      expect((score.beers, score.spilled, score.glass), (1, 0, 0));
    });

    test('after the last round the most beers win, then the fullest glass', () {
      final session = newSession()
        ..startGame([alice, bob], config: const BeerTapConfig(rounds: 5));
      for (var i = 0; i < 5; i++) {
        visit(session, [const Dart.single(20)]);
        visit(session, [const Dart.single(19)]);
      }
      expect(gameOf(session).winner, alice);
    });

    test('totals cannot be entered: each dart matters', () {
      expect(const BeerTapConfig().takesTotals, isFalse);
      expect(const BeerTapConfig(rounds: 7).isValid, isFalse);
    });
  });

  group('Combat', () {
    CombatGame gameOf(Session s) => s.state.game! as CombatGame;

    Session started({int lives = 5}) {
      final session = newSession()
        ..startGame([alice, bob, carol], config: CombatConfig(lives: lives));
      for (final n in [20, 19, 18]) {
        expect(session.assignNumber(n), isA<Accepted>());
      }
      return session;
    }

    test('everyone claims a number first, then the fight starts', () {
      final session = started();
      final game = gameOf(session);
      expect(game.phase, CombatPhase.playing);
      expect(game.scoreOf(alice).number, 20);
      expect(game.activePlayer, alice);
    });

    test('a hit on an opponent\'s number takes 1, 2 or 3 lives', () {
      final session = started();
      visit(session, [
        const Dart.single(19),
        const Dart.treble(18),
        const Dart.single(5),
      ]);
      final game = gameOf(session);
      expect(game.scoreOf(bob).lives, 4);
      expect(game.scoreOf(carol).lives, 2);
      expect(game.scoreOf(alice).damageDealt, 4);
    });

    test('a hit on your own number heals, up to the starting lives', () {
      final session = started();
      visit(session, [const Dart.treble(20)]);
      expect(gameOf(session).scoreOf(alice).lives, 5);
      visit(session, [const Dart.double(20)]);
      expect(gameOf(session).scoreOf(alice).lives, 3);
      visit(session);
      visit(session, [const Dart.single(20)]);
      expect(gameOf(session).scoreOf(alice).lives, 4);
    });

    test(
      'a player down to zero is out; the last one standing wins at once',
      () {
        final session = started(lives: 5);
        visit(session, [
          const Dart.treble(19),
          const Dart.double(19),
          const Dart.treble(18),
        ]);
        expect(gameOf(session).scoreOf(bob).isOut, isTrue);
        expect(gameOf(session).activePlayer, carol, reason: 'Bob is skipped');
        visit(session);
        visit(session, [const Dart.double(18)]);
        expect(gameOf(session).winner, alice);
      },
    );

    test('lives come from the setup, and two players are needed', () {
      expect(const CombatConfig(lives: 10).isValid, isTrue);
      expect(const CombatConfig(lives: 3).isValid, isFalse);
      expect(const CombatConfig().minPlayers, 2);
    });
  });

  test('a virtual opponent in Powers of Two enters possible totals, and '
      'sometimes the power of two it aims at', () {
    final random = Random(7);
    var counted = 0;
    for (var i = 0; i < 200; i++) {
      final total = botPowersOfTwoVisit(60, 100, random);
      expect(isPossibleVisitTotal(total), isTrue, reason: '$total');
      if (PowersOfTwoGame.counts(total, 100)) {
        expect(total, 64);
        counted++;
      }
    }
    expect(counted, greaterThan(20));
  });
}
