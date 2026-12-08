import 'dart:math';

import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

Future<SetupController> setupWith(List<String> names) async {
  final catalog = InMemoryPlayerCatalog();
  for (final name in names) {
    await catalog.add(name);
  }
  final setup = SetupController(catalog);
  await setup.load();
  return setup;
}

Player named(SetupController setup, String name) =>
    setup.players.firstWhere((p) => p.name == name);

void main() {
  test('existing players are listed, none picked, 501 double-out', () async {
    final setup = await setupWith(['Bob', 'Ana']);

    expect([for (final p in setup.players) p.name], ['Ana', 'Bob']);
    expect(setup.picked, isEmpty);
    expect(setup.config, const X01Config());
    expect(setup.canStart, isFalse);
  });

  test('players are picked in tap order and can be reordered', () async {
    final setup = await setupWith(['Ana', 'Bob', 'Chloé']);
    setup
      ..toggle(named(setup, 'Chloé'))
      ..toggle(named(setup, 'Ana'))
      ..toggle(named(setup, 'Bob'));
    expect([for (final p in setup.picked) p.name], ['Chloé', 'Ana', 'Bob']);

    setup.reorder(2, 0);
    expect([for (final p in setup.picked) p.name], ['Bob', 'Chloé', 'Ana']);

    setup.toggle(named(setup, 'Chloé'));
    expect([for (final p in setup.picked) p.name], ['Bob', 'Ana']);
    expect(setup.canStart, isTrue);
  });

  test('at most $maxPlayers players can be picked', () async {
    final setup = await setupWith([for (var i = 1; i <= 9; i++) 'P$i']);
    for (final player in setup.players) {
      setup.toggle(player);
    }
    expect(setup.picked, hasLength(maxPlayers));
    expect(setup.canPick(setup.players.last), isFalse);
  });

  test('a player added inline is picked straight away', () async {
    final setup = await setupWith(['Ana']);
    expect(await setup.addPlayer(' Bob '), isNull);

    expect([for (final p in setup.players) p.name], ['Ana', 'Bob']);
    expect([for (final p in setup.picked) p.name], ['Bob']);
  });

  test('an empty name is reported and nothing is added; a repeated one is '
      'allowed', () async {
    final setup = await setupWith(['Ana']);
    expect(await setup.addPlayer(' '), PlayerNameProblem.empty);
    expect(setup.players, hasLength(1));
    expect(await setup.addPlayer('ana'), isNull);
    expect(setup.players, hasLength(2));
  });

  test('renaming a picked player keeps them picked', () async {
    final setup = await setupWith(['Anna']);
    setup.toggle(named(setup, 'Anna'));

    expect(await setup.renamePlayer(named(setup, 'Anna'), 'Ana'), isNull);
    expect([for (final p in setup.picked) p.name], ['Ana']);
  });

  test('removing a player unpicks them', () async {
    final setup = await setupWith(['Ana', 'Bob']);
    setup.toggle(named(setup, 'Ana'));

    await setup.removePlayer(named(setup, 'Ana'));
    expect([for (final p in setup.players) p.name], ['Bob']);
    expect(setup.picked, isEmpty);
  });

  test('301 and straight-out can be chosen', () async {
    final setup = await setupWith(['Ana']);
    setup.config = const X01Config(startScore: 301, outRule: OutRule.straight);
    expect(
      setup.config,
      const X01Config(startScore: 301, outRule: OutRule.straight),
    );
  });

  test(
    'the result carries the picked players in order and the config',
    () async {
      final setup = await setupWith(['Ana', 'Bob']);
      setup
        ..toggle(named(setup, 'Bob'))
        ..toggle(named(setup, 'Ana'))
        ..config = const X01Config(startScore: 301);

      final result = setup.result;
      expect([for (final p in result.players) p.name], ['Bob', 'Ana']);
      expect((result.config as X01Config).startScore, 301);
    },
  );

  test('a player whose game was refused is not marked as played', () async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    final launcher = SessionLauncher(InMemorySessionRepository(), catalog);

    await expectLater(
      launcher.newGame((players: [ana, ana], config: const X01Config())),
      throwsStateError,
    );

    await catalog.remove(ana);
    expect(await catalog.archived(), isEmpty, reason: 'deleted, not archived');
  });

  test('a new session ends the one left open', () async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    final storage = InMemorySessionStorage();
    final launcher = SessionLauncher(
      InMemorySessionRepository(storage),
      catalog,
    );
    final first = await launcher.newGame((
      players: [ana],
      config: const X01Config(),
    ));
    first.submitVisitTotal(60);

    await launcher.newGame((players: [ana], config: const X01Config()));

    final firstAgain = Session(storage.journals.first);
    expect(firstAgain.state.isEnded, isTrue);
  });

  test('a prefilled setup takes renamed players from the catalog', () async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Anna');
    await catalog.rename(ana, 'Ana');
    final setup = SetupController(
      catalog,
      from: (players: [ana], config: const X01Config()),
    );
    await setup.load();
    expect(setup.picked.single.name, 'Ana');
  });

  test('each game keeps its rules while another is picked', () async {
    final setup = await setupWith(['Ana']);
    setup.config = const KillerConfig(lives: 5);
    expect(setup.kind, GameKind.killer);
    expect(setup.canStart, isFalse, reason: 'Killer needs three players');

    setup.kind = GameKind.x01;
    expect(setup.config, const X01Config());
    setup.kind = GameKind.killer;
    expect(setup.config, const KillerConfig(lives: 5));
  });

  test('a prefilled setup drops players no longer in the catalog', () async {
    final catalog = InMemoryPlayerCatalog();
    final ana = await catalog.add('Ana');
    final bob = await catalog.add('Bob');
    await catalog.remove(bob);
    final setup = SetupController(
      catalog,
      from: (players: [bob, ana], config: const X01Config()),
    );
    await setup.load();

    expect(setup.picked, [ana]);
  });

  test('Aléatoire picks a game the picked players can start', () async {
    final setup = await setupWith(['Ana']);
    expect(setup.canPickRandom, isFalse);
    setup.toggle(named(setup, 'Ana'));
    final random = Random(5);
    for (var i = 0; i < 50; i++) {
      setup.pickRandom(random);
      expect(setup.canStart, isTrue, reason: '${setup.config}');
      expect(setup.kind, setup.config.kind);
    }
  });

  test('the account\'s own player comes first and starts picked', () async {
    final catalog = InMemoryPlayerCatalog();
    await catalog.add('Bob');
    final me = await catalog.add('Ana');
    final setup = SetupController(catalog, ownPlayerId: me.id);
    await setup.load();

    expect([for (final p in setup.players) p.name], ['Ana', 'Bob']);
    expect(setup.picked, [me]);
    expect(setup.isOwn(me), isTrue);
  });

  test('a new session from the last game adds the own player first', () async {
    final catalog = InMemoryPlayerCatalog();
    final bob = await catalog.add('Bob');
    final me = await catalog.add('Ana');
    final setup = SetupController(
      catalog,
      from: (players: [bob], config: const X01Config()),
      ownPlayerId: me.id,
    );
    await setup.load();
    expect(setup.picked, [me, bob]);
  });

  test('who can pick a game: nobody, then anyone', () async {
    final setup = await setupWith(['Ana', 'Bob']);
    expect(setup.playersProblem, SetupProblem.tooFewSides);

    setup.toggle(named(setup, 'Ana'));
    expect(setup.playersProblem, isNull);
  });

  test('problemFor says why one game cannot be played by the sides', () async {
    final setup = await setupWith(['Ana', 'Bob']);
    setup
      ..toggle(named(setup, 'Ana'))
      ..toggle(named(setup, 'Bob'));

    expect(setup.problemFor(GameKind.x01), isNull);
    expect(setup.problemFor(GameKind.killer), SetupProblem.tooFewSides);
    expect(setup.problemFor(GameKind.football), isNull);
    // The game picked is the one `problem` talks about.
    setup.kind = GameKind.killer;
    expect(setup.problem, SetupProblem.tooFewSides);
    setup.toggle(Player.bot(50));
    expect(setup.problemFor(GameKind.cricket), SetupProblem.botCannotPlay);
  });
}
