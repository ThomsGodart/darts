import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:flutter_test/flutter_test.dart';

/// The server checks of RLS-POLICIES.md, played on the in-memory server
/// the other tests use for Ana and Bob.
const ana = 'user-ana';
const bob = 'user-bob';
const cat = 'user-cat';
const anaPlayer = 'aaaaaaaa-0000-4000-8000-00000000000a';
const bobPlayer = 'bbbbbbbb-0000-4000-8000-00000000000b';
const catPlayer = 'cccccccc-0000-4000-8000-00000000000c';

Map<String, Object?> gameStarted(List<Map<String, Object?>> players) => {
  'type': 'game_started',
  'payload': {'players': players},
  'recordedAt': '2026-12-08T10:00:00.000Z',
};

Map<String, Object?> person(String id, [String name = 'x']) => {
  'id': id,
  'name': name,
};

CloudSession session(String id, List<Map<String, Object?>> players) =>
    CloudSession(
      id: id,
      createdAt: DateTime.utc(2026, 12, 8, 10),
      events: [gameStarted(players)],
    );

void main() {
  var now = DateTime.utc(2026, 12, 8, 10);
  late InMemoryServer server;
  late InMemoryCloudStore a;
  late InMemoryCloudStore b;
  late InMemoryCloudStore c;

  /// Gives [store] its own player on the server, claimed.
  Future<void> join(
    InMemoryCloudStore store,
    String player,
    String name,
  ) async {
    await store.pushPlayers([CloudPlayer(id: player, name: name)]);
    await store.claimOwnPlayer(player);
  }

  Future<void> befriend() async {
    await a.requestFriend(await b.myFriendCode());
    await b.answerFriendRequest(ana, accept: true);
  }

  Future<List<String>> readable(InMemoryCloudStore store) async => [
    for (final s in (await store.changesSince(null)).sessions) s.id,
  ];

  setUp(() async {
    now = DateTime.utc(2026, 12, 8, 10);
    server = InMemoryServer(now: () => now);
    a = server.account(ana);
    b = server.account(bob);
    c = server.account(cat);
    await join(a, anaPlayer, 'Ana');
    await join(b, bobPlayer, 'Bob');
    await join(c, catPlayer, 'Cat');
  });

  group('rows', () {
    test('an account reads and writes its own rows only', () async {
      await a.pushSessions([
        session('s1', [person(anaPlayer)]),
      ]);
      expect(await readable(a), ['s1']);
      expect(await readable(b), isEmpty);
      expect((await b.changesSince(null)).players.map((p) => p.name), ['Bob']);
    });

    test('two accounts may hold a player with the same id', () async {
      await a.pushPlayers([const CloudPlayer(id: bobPlayer, name: 'Bobby')]);
      expect(a.players[bobPlayer]!.name, 'Bobby');
      expect(b.players[bobPlayer]!.name, 'Bob');
    });

    test('another account cannot write a session it does not own', () async {
      await a.pushSessions([
        session('s1', [person(anaPlayer)]),
      ]);
      await expectLater(
        b.pushSessions([session('s1', const [])]),
        throwsA(isA<CloudRefused>()),
      );
      await expectLater(
        c.pushSessions([session('s1', const [])]),
        throwsA(isA<CloudRefused>()),
      );
      expect(a.sessions['s1']!.events, isNotEmpty);
    });

    test('a pull says who recorded each session', () async {
      await befriend();
      await a.pushSessions([
        session('s1', [person(anaPlayer), person(bobPlayer)]),
      ]);
      await b.pushSessions([
        session('s2', [person(bobPlayer)]),
      ]);
      final owners = {
        for (final s in (await b.changesSince(null)).sessions) s.id: s.ownerId,
      };
      expect(owners, {'s1': ana, 's2': bob});
    });
  });

  group('own player', () {
    test('is claimed once, for a player the account has', () async {
      expect(a.boundPlayerId, anaPlayer);
      await a.claimOwnPlayer(anaPlayer);
      await expectLater(
        a.claimOwnPlayer(bobPlayer),
        throwsA(isA<CloudRefused>()),
      );
      expect(a.boundPlayerId, anaPlayer);
    });

    test('cannot be a player id another account bound, nor a row the '
        'account lacks', () async {
      final dan = server.account('user-dan');
      await dan.pushPlayers([const CloudPlayer(id: bobPlayer, name: 'Fake')]);
      await expectLater(
        dan.claimOwnPlayer(bobPlayer),
        throwsA(isA<CloudRefused>()),
      );
      await expectLater(
        dan.claimOwnPlayer('dddddddd-0000-4000-8000-00000000000d'),
        throwsA(isA<CloudRefused>()),
      );
      expect(dan.boundPlayerId, isNull);
    });

    test('a deleted player row cannot be claimed', () async {
      final dan = server.account('user-dan');
      await dan.pushPlayers([
        const CloudPlayer(
          id: 'dddddddd-0000-4000-8000-00000000000d',
          name: 'D',
        ),
      ]);
      await dan.deletePlayers(['dddddddd-0000-4000-8000-00000000000d']);
      await expectLater(
        dan.claimOwnPlayer('dddddddd-0000-4000-8000-00000000000d'),
        throwsA(isA<CloudRefused>()),
      );
    });
  });

  group('friend codes', () {
    test('a code is permanent, 8 Crockford characters', () async {
      final code = await a.myFriendCode();
      expect(code, matches(RegExp(r'^[0-9A-HJKMNP-TV-Z]{8}$')));
      expect(await a.myFriendCode(), code);
    });

    test('a request needs an own player', () async {
      final dan = server.account('user-dan');
      expect(await dan.requestFriend('ABCDEFGH'), 'no_own_player');
      await expectLater(dan.myFriendCode(), throwsA(isA<CloudRefused>()));
    });

    test('a wrong code and a replaced one both say unknown, and a right '
        'one says only that a request was sent', () async {
      final code = await a.myFriendCode();
      expect(await b.requestFriend('ZZZZZZZZ'), 'unknown');
      final fresh = await a.rotateFriendCode();
      expect(fresh, isNot(code));
      expect(await b.requestFriend(code), 'unknown');
      expect(await b.requestFriend(fresh), 'sent');
    });

    test('entry is forgiving: case, dashes, prefix, O I L', () async {
      final code = await a.myFriendCode();
      final shown = 'dart-${code.substring(0, 4)}-${code.substring(4)}'
          .toLowerCase()
          .replaceAll('0', 'o')
          .replaceAll('1', 'l');
      expect(await b.requestFriend(shown), 'sent');
      expect(await b.requestFriend('DART${code.toLowerCase()}'), 'sent');
    });

    test('your own code is told apart', () async {
      expect(await a.requestFriend(await a.myFriendCode()), 'own');
    });

    test('ten wrong codes in an hour block the requests, the right one '
        'too, until the hour has passed', () async {
      final code = await a.myFriendCode();
      for (var i = 0; i < InMemoryServer.wrongCodesPerHour; i++) {
        expect(await c.requestFriend('ZZZZZZZ$i'), 'unknown');
      }
      expect(await c.requestFriend(code), 'rate_limited');
      expect(await c.requestFriend('ZZZZZZZZ'), 'rate_limited');
      now = now.add(const Duration(hours: 1, minutes: 1));
      expect(await c.requestFriend(code), 'sent');
    });

    test('a request shows its sender\'s name, and both asking makes '
        'friends', () async {
      final codeA = await a.myFriendCode();
      expect(await b.requestFriend(codeA), 'sent');
      final waiting = await a.friendRequests();
      expect([for (final r in waiting) (r.fromUser, r.name)], [(bob, 'Bob')]);
      expect(await c.friendRequests(), isEmpty);

      expect(await a.requestFriend(await b.myFriendCode()), 'friends');
      expect(await a.friendRequests(), isEmpty);
      expect((await a.friends()).single.playerId, bobPlayer);
      expect(await b.requestFriend(codeA), 'already_friends');
    });

    test('only the person asked can answer', () async {
      await b.requestFriend(await a.myFriendCode());
      await c.answerFriendRequest(bob, accept: true);
      expect(await a.friends(), isEmpty);
      await a.answerFriendRequest(bob, accept: false);
      expect(await a.friends(), isEmpty);
      expect(await a.friendRequests(), isEmpty);
    });

    test('friends are listed with their own player\'s name, avatar and id; '
        'removing ends it for both', () async {
      await b.pushPlayers([
        const CloudPlayer(
          id: bobPlayer,
          name: 'Bobby',
          avatarIcon: 'rocket',
          avatarColor: 'red',
        ),
      ]);
      await befriend();
      final friend = (await a.friends()).single;
      expect(
        (friend.userId, friend.playerId, friend.name, friend.avatarIcon),
        (bob, bobPlayer, 'Bobby', 'rocket'),
      );
      expect((await b.friends()).single.playerId, anaPlayer);
      expect(await c.friends(), isEmpty);
      await b.removeFriend(ana);
      expect(await a.friends(), isEmpty);
    });
  });

  group('sessions shared with friends', () {
    test('a friend reads the sessions he played in, not the others, and a '
        'stranger none', () async {
      await befriend();
      await a.pushSessions([
        session('with-bob', [person(anaPlayer), person(bobPlayer)]),
        session('alone', [person(anaPlayer)]),
        session('with-cat', [person(anaPlayer), person(catPlayer)]),
      ]);
      expect(await readable(b), ['with-bob']);
      expect(await readable(c), isEmpty);
      expect(
        [for (final s in await b.sharedSessions()) s.sessionId],
        ['with-bob'],
      );
    });

    test('a team counts for each member; virtual opponents and teams are '
        'skipped', () async {
      await befriend();
      await a.pushSessions([
        session('team', [
          {
            ...person('team:x+y'),
            'members': [person(anaPlayer), person(bobPlayer)],
          },
          person('bot:150'),
        ]),
      ]);
      expect(await readable(b), ['team']);
    });

    test('nothing is shared before the friendship, even by a later '
        'friendship', () async {
      await a.pushSessions([
        session('early', [person(anaPlayer), person(bobPlayer)]),
      ]);
      await befriend();
      expect(await readable(b), isEmpty);
      // Written again once friends: shared.
      await a.pushSessions([a.sessions['early']!]);
      expect(await readable(b), ['early']);
    });

    test('a friend cannot change or delete it, and hides only his own '
        'share', () async {
      await befriend();
      await a.pushSessions([
        session('s1', [person(anaPlayer), person(bobPlayer)]),
      ]);
      await expectLater(
        b.pushSessions([session('s1', const [])]),
        throwsA(isA<CloudRefused>()),
      );
      await b.deleteSessions(['s1']);
      expect(a.sessions['s1']!.deleted, isFalse);

      await b.setHidden('s1', true);
      expect((await b.sharedSessions()).single.hidden, isTrue);
      await c.setHidden('s1', true);
      await a.setHidden('s1', true);
      expect((await b.sharedSessions()).single.hidden, isTrue);
      expect(await c.sharedSessions(), isEmpty);
      expect(await a.sharedSessions(), isEmpty);
    });

    test('the owner\'s corrections reach the friend; one that takes him '
        'out of every game takes the session from him', () async {
      await befriend();
      await a.pushSessions([
        session('s1', [person(anaPlayer), person(bobPlayer)]),
      ]);
      final cursor = (await b.changesSince(null)).cursor;
      await a.pushSessions([
        session('s1', [
          person(anaPlayer),
          person(bobPlayer),
          person(catPlayer),
        ]),
      ]);
      final changed = (await b.changesSince(cursor)).sessions.single;
      expect(changed.events.single['payload'], isNotNull);

      await a.pushSessions([
        session('s1', [person(anaPlayer)]),
      ]);
      expect(await readable(b), isEmpty);
      expect(await b.sharedSessions(), isEmpty);
    });

    test('a deleted session reaches the friend as a tombstone', () async {
      await befriend();
      await a.pushSessions([
        session('s1', [person(anaPlayer), person(bobPlayer)]),
      ]);
      final cursor = (await b.changesSince(null)).cursor;
      await a.deleteSessions(['s1']);
      final gone = (await b.changesSince(cursor)).sessions.single;
      expect(gone.deleted, isTrue);
      expect(gone.events, isEmpty);
      expect((await b.sharedSessions()).single.sessionId, 's1');
    });

    test('unfriending keeps what was shared, including later corrections, '
        'and shares nothing new', () async {
      await befriend();
      await a.pushSessions([
        session('old', [person(anaPlayer), person(bobPlayer)]),
      ]);
      await a.removeFriend(bob);
      await a.pushSessions([
        session('new', [person(anaPlayer), person(bobPlayer)]),
        session('old', [
          person(anaPlayer),
          person(bobPlayer),
          person(anaPlayer),
        ]),
      ]);
      expect(await readable(b), ['old']);
      expect((await b.changesSince(null)).sessions.single.events, hasLength(1));
    });

    test('a friend cannot read sessions by claiming a player id: the '
        'server decides who is who', () async {
      // Cat tries to be Ana's friend's player: her claim is refused, and
      // Ana's sessions with Cat's own id stay unshared (no friendship).
      await a.pushSessions([
        session('s1', [person(anaPlayer), person(catPlayer)]),
      ]);
      await expectLater(
        c.claimOwnPlayer(anaPlayer),
        throwsA(isA<CloudRefused>()),
      );
      expect(await readable(c), isEmpty);
    });
  });

  group('deleting an account', () {
    Future<void> setUpSessions() async {
      await befriend();
      await a.pushSessions([
        session('shared', [person(anaPlayer), person(bobPlayer)]),
        session('alone', [person(anaPlayer)]),
        session('tombstone', [person(anaPlayer), person(bobPlayer)]),
      ]);
      await a.deleteSessions(['tombstone']);
    }

    test('sessions shared with friends stay, ownerless and read-only; the '
        'others, the tombstones and the account\'s rows go', () async {
      await setUpSessions();
      await a.deleteAccount();

      final seen = (await b.changesSince(null)).sessions;
      expect([for (final s in seen) (s.id, s.ownerId)], [('shared', null)]);
      expect(await b.friends(), isEmpty);
      expect(await b.friendRequests(), isEmpty);
      expect(a.players, isEmpty);
      expect(a.boundPlayerId, isNull);
      await expectLater(
        b.pushSessions([session('shared', const [])]),
        throwsA(isA<CloudRefused>()),
      );
      await b.deleteSessions(['shared']);
      expect((await b.changesSince(null)).sessions.single.deleted, isFalse);
    });

    test('the friend gets the session again on a new device: it is a '
        'pull from nothing', () async {
      await setUpSessions();
      await a.deleteAccount();
      final cursor = (await b.changesSince(null)).cursor;
      expect((await b.changesSince(null)).sessions, hasLength(1));
      expect((await b.changesSince(cursor)).sessions, isEmpty);
    });

    test('an owner\'s deletion reaches a device that pulled before: the '
        'row comes again with no owner', () async {
      await setUpSessions();
      final cursor = (await b.changesSince(null)).cursor;
      await a.deleteAccount();
      final again = (await b.changesSince(cursor)).sessions.single;
      expect((again.id, again.ownerId), ('shared', null));
    });

    test('the last friend to delete his account deletes the session', () async {
      await setUpSessions();
      await a.deleteAccount();
      await b.deleteAccount();
      expect(await c.sharedSessions(), isEmpty);
      final dan = server.account('user-dan');
      expect((await dan.changesSince(null)).sessions, isEmpty);
    });

    test('a friend\'s deletion leaves the owner\'s sessions alone', () async {
      await setUpSessions();
      await b.deleteAccount();
      expect(a.sessions.keys, containsAll(['shared', 'alone']));
      expect(await a.friends(), isEmpty);
    });

    test('nobody can take an ownerless session by writing to its id', () async {
      await setUpSessions();
      await a.deleteAccount();
      await expectLater(
        c.pushSessions([session('shared', const [])]),
        throwsA(isA<CloudRefused>()),
      );
    });
  });
}
