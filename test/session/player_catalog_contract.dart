import 'dart:async';

import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens a catalog on storage that outlives it; opening a second one
/// simulates relaunching the app.
typedef OpenCatalog = PlayerCatalog Function();

/// Behaviour every [PlayerCatalog] must have, whatever its storage.
void playerCatalogContract(
  String name,
  FutureOr<OpenCatalog> Function() newStorage,
) {
  group('$name player catalog', () {
    late OpenCatalog open;

    setUp(() async => open = await newStorage());

    test('starts empty', () async {
      expect(await open().active(), isEmpty);
    });

    test('a player needs only a name, trimmed', () async {
      final catalog = open();
      final ana = await catalog.add('  Ana ');

      expect(ana.name, 'Ana');
      expect(await catalog.active(), [ana]);
    });

    test('players are listed by name and survive a relaunch', () async {
      final catalog = open();
      await catalog.add('zoé');
      await catalog.add('Bob');
      await catalog.add('ana');

      final names = [for (final p in await open().active()) p.name];
      expect(names, ['ana', 'Bob', 'zoé']);
    });

    test('restore brings an archived player back, with its id', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.markPlayed([ana]);
      await catalog.remove(ana);

      await catalog.restore(ana);

      expect([for (final p in await open().active()) p.id], [ana.id]);
      expect(await open().archived(), isEmpty);
    });

    test('restoring an active player is harmless', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.restore(ana);
      expect(await catalog.active(), [ana]);
    });

    test('ids are unique', () async {
      final catalog = open();
      final a = await catalog.add('A');
      final b = await catalog.add('B');
      expect(a.id, isNot(b.id));
    });

    test('names must be non-empty; a name may be shared', () async {
      final catalog = open();
      await catalog.add('Ana');

      expect(await catalog.nameProblem('   '), PlayerNameProblem.empty);
      expect(await catalog.nameProblem('ana'), isNull);
      await expectLater(catalog.add(''), throwsArgumentError);
      final twin = await catalog.add(' ANA ');
      expect(twin.name, 'ANA');
      expect(await catalog.active(), hasLength(2));
    });

    test('an archived player comes back even if its name is used', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.markPlayed([ana]);
      await catalog.remove(ana);
      await catalog.add('Ana');

      await catalog.restore(ana);
      expect(await catalog.active(), hasLength(2));
    });

    test('rename', () async {
      final catalog = open();
      final ana = await catalog.add('Anna');
      await catalog.add('Bob');

      await catalog.rename(ana, 'Ana');
      expect([for (final p in await open().active()) p.name], ['Ana', 'Bob']);
      await catalog.rename(ana, 'bob');
      expect([for (final p in await catalog.active()) p.name], ['bob', 'Bob']);
      await expectLater(catalog.rename(ana, ' '), throwsArgumentError);
    });

    test('renaming to the same name with another case is allowed', () async {
      final catalog = open();
      final ana = await catalog.add('ana');
      await catalog.rename(ana, 'Ana');
      expect((await catalog.active()).single.name, 'Ana');
    });

    test('a player who never played is deleted for good', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');

      await catalog.remove(ana);

      expect(await open().active(), isEmpty);
      expect(await open().archived(), isEmpty);
    });

    test('a player who played is archived, never deleted', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      final bob = await catalog.add('Bob');
      await catalog.markPlayed([ana]);

      await catalog.remove(ana);
      await catalog.remove(bob);

      expect(await open().active(), isEmpty);
      expect([for (final p in await open().archived()) p.name], ['Ana']);
    });

    test('an archived name can be used again', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.markPlayed([ana]);
      await catalog.remove(ana);

      expect(await catalog.nameProblem('Ana'), isNull);
      final newAna = await catalog.add('Ana');
      expect(newAna.id, isNot(ana.id));
    });

    test('removing a player twice is harmless', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.remove(ana);
      await catalog.remove(ana);
      expect(await catalog.active(), isEmpty);
    });

    test('a player has no avatar until one is set', () async {
      final ana = await open().add('Ana');
      expect([ana.avatarIcon, ana.avatarColor], [null, null]);
    });

    test('an avatar is kept, survives a rename and a relaunch', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.setAvatar(ana, icon: 'rocket', color: 'teal');
      await catalog.rename(ana, 'Anna');

      final reopened = (await open().active()).single;
      expect(
        [reopened.name, reopened.avatarIcon, reopened.avatarColor],
        ['Anna', 'rocket', 'teal'],
      );
    });

    test('an avatar goes back to the default with nulls', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      await catalog.setAvatar(ana, icon: 'dart', color: 'red');
      await catalog.setAvatar(ana);

      final player = (await catalog.active()).single;
      expect([player.avatarIcon, player.avatarColor], [null, null]);
    });

    test('an avatar id must be lowercase letters and underscores', () async {
      final catalog = open();
      final ana = await catalog.add('Ana');
      for (final bad in ['', 'Red', 'a-b', 'a b', 'x' * 33]) {
        expect(
          () => catalog.setAvatar(ana, icon: bad),
          throwsArgumentError,
          reason: bad,
        );
        expect(
          () => catalog.setAvatar(ana, color: bad),
          throwsArgumentError,
          reason: bad,
        );
      }
      await catalog.setAvatar(ana, icon: 'x' * 32, color: 'a_b');
    });
  });
}
