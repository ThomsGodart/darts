import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  _lastPlayed();

  test('a refused setup leaves the open session to be resumed', () async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    final launcher = SessionLauncher(InMemorySessionRepository(), catalog);
    final open = await launcher.newGame((
      players: [ana],
      config: const X01Config(),
    ));
    open.submitVisitTotal(60);

    await expectLater(
      launcher.newGame((players: [ana, ana], config: const X01Config())),
      throwsStateError,
    );

    final resumed = await launcher.resume();
    expect(resumed, isNotNull);
    expect(resumed!.state.isEnded, isFalse);
    expect(resumed.state.games, hasLength(1));
  });

  test('nothing was played yet: no last setup', () async {
    final launcher = SessionLauncher(
      InMemorySessionRepository(),
      InMemoryPlayerCatalog(),
    );
    expect(await launcher.lastSetup(), isNull);
  });

  test(
    'the last setup is the latest game, in the order it was thrown',
    () async {
      final catalog = InMemoryPlayerCatalog();
      final ana = await catalog.add('Ana');
      final bob = await catalog.add('Bob');
      final launcher = SessionLauncher(InMemorySessionRepository(), catalog);
      final session = await launcher.newGame((
        players: [ana],
        config: const X01Config(startScore: 301),
      ));
      session.submitVisitTotal(60);
      const cricket = CricketConfig(variant: CricketVariant.cutThroat);
      await launcher.newGame((players: [bob, ana], config: cricket));

      final last = await launcher.lastSetup();
      expect(last!.players, [bob, ana]);
      expect(last.config, cricket);
    },
  );
}

void _lastPlayed() {
  test(
    'last played: latest game of each person, teams opened, bots out',
    () async {
      final catalog = InMemoryPlayerCatalog();
      final ana = await catalog.add('Ana');
      final bob = await catalog.add('Bob');
      final cleo = await catalog.add('Cléo');
      final storage = InMemorySessionStorage();
      final launcher = SessionLauncher(
        InMemorySessionRepository(storage),
        catalog,
      );

      storage.now = () => DateTime(2026, 12, 1);
      await launcher.newGame((players: [ana, bob], config: const X01Config()));
      storage.now = () => DateTime(2026, 12, 5);
      await launcher.newGame((
        players: [
          ana,
          Player.team([bob, cleo]),
          Player.bot(50),
        ],
        config: const X01Config(),
      ));

      final last = await launcher.lastPlayedAt();
      expect(last[ana.id], DateTime(2026, 12, 5));
      expect(last[bob.id], DateTime(2026, 12, 5));
      expect(last[cleo.id], DateTime(2026, 12, 5));
      expect(last, hasLength(3));
    },
  );
}
