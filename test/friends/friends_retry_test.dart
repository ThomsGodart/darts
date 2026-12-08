import 'package:darts_points_counter/friends/friends_gateway.dart';
import 'package:darts_points_counter/friends/friends_screen.dart';
import 'package:darts_points_counter/friends/in_memory_friends_gateway.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'friends_screen_test.dart' show accounts;

/// A gateway that fails as told, then answers like [_inner].
class _FlakyGateway implements FriendsGateway {
  _FlakyGateway(this._inner);

  final FriendsGateway _inner;

  /// Thrown by the next call of any kind, once.
  Object? failOnce;

  /// Thrown by every call of any kind.
  Object? failAlways;

  T _guard<T>(T Function() call) {
    if (failAlways case final error?) throw error;
    if (failOnce case final error?) {
      failOnce = null;
      throw error;
    }
    return call();
  }

  @override
  Future<String> myCode() async => _guard(_inner.myCode);

  @override
  Future<String> changeCode() async => _guard(_inner.changeCode);

  @override
  Future<FriendRequestOutcome> request(String code) async =>
      _guard(() => _inner.request(code));

  @override
  Future<List<FriendRequest>> requests() async => _guard(_inner.requests);

  @override
  Future<void> answer(String fromUser, {required bool accept}) async =>
      _guard(() => _inner.answer(fromUser, accept: accept));

  @override
  Future<void> remove(String friendUserId) async =>
      _guard(() => _inner.remove(friendUserId));

  @override
  Future<List<CloudFriend>> friends() async => _guard(_inner.friends);
}

Future<void> pump(
  WidgetTester tester,
  FriendsGateway gateway, {
  Future<void> Function()? onFriendsChanged,
  bool Function()? claimRefused,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    screenApp(
      FriendsScreen(
        friends: gateway,
        onFriendsChanged: onFriendsChanged ?? () async {},
        claimRefused: claimRefused,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool addEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.byKey(const Key('friends-add')))
        .onPressed !=
    null;

const _connection = 'Connexion impossible. Vérifiez le réseau, puis réessayez.';

void main() {
  testWidgets('a failed load can be retried: Réessayer enables the actions', (
    tester,
  ) async {
    final (ana, _) = await accounts();
    final gateway = _FlakyGateway(InMemoryFriendsGateway(ana))
      ..failOnce = StateError('no network');
    await pump(tester, gateway);

    expect(find.text(_connection), findsOneWidget);
    expect(addEnabled(tester), isFalse);

    await tester.tap(find.byKey(const Key('friends-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('friends-problem')), findsNothing);
    expect(find.byKey(const Key('friends-retry')), findsNothing);
    expect(addEnabled(tester), isTrue);
  });

  testWidgets('an accept that fails once says so and leaves the actions on', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    await bob.requestFriend(await ana.myFriendCode());
    final gateway = _FlakyGateway(InMemoryFriendsGateway(ana));
    await pump(tester, gateway);
    gateway.failOnce = StateError('no network');

    await tester.tap(find.byKey(const Key('friend-accept-bob')));
    await tester.pumpAndSettle();

    expect(find.text(_connection), findsOneWidget);
    expect(find.byKey(const Key('friends-problem')), findsNothing);
    expect(find.byKey(const Key('friend-accept-bob')), findsOneWidget);
    expect(addEnabled(tester), isTrue);

    await tester.tap(find.byKey(const Key('friend-accept-bob')));
    await tester.pumpAndSettle();
    expect(find.text('Vos amis'), findsOneWidget);
  });

  testWidgets('a failed sync after an accept tells it will be retried', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    await bob.requestFriend(await ana.myFriendCode());
    await pump(
      tester,
      InMemoryFriendsGateway(ana),
      onFriendsChanged: () async => throw StateError('sync down'),
    );

    await tester.tap(find.byKey(const Key('friend-accept-bob')));
    await tester.pumpAndSettle();

    expect(
      find.text('La synchronisation a échoué ; elle sera retentée.'),
      findsWidgets,
    );
  });

  testWidgets('a refused claim is told, with no pointless Réessayer', (
    tester,
  ) async {
    final (ana, _) = await accounts();
    final gateway = _FlakyGateway(InMemoryFriendsGateway(ana))
      ..failAlways = const CloudRefused('not your player');
    await pump(tester, gateway, claimRefused: () => true);

    expect(
      find.text(
        'Votre joueur n’a pas pu être lié à votre compte. '
        'Déconnectez-vous puis reconnectez-vous pour réessayer.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('friends-retry')), findsNothing);
  });

  testWidgets('a friend row has a menu named after the friend', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    await bob.requestFriend(await ana.myFriendCode());
    await ana.answerFriendRequest('bob', accept: true);
    await pump(tester, InMemoryFriendsGateway(ana));

    expect(find.byTooltip('Plus d’actions pour Bob'), findsOneWidget);
  });

  group('the add dialog', () {
    Future<void> send(WidgetTester tester, _FlakyGateway gateway) async {
      await pump(tester, gateway);
      await tester.tap(find.byKey(const Key('friends-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('friend-code-field')),
        'DART-0000-0000',
      );
    }

    testWidgets('does not call a refusal "offline"', (tester) async {
      final (ana, _) = await accounts();
      final gateway = _FlakyGateway(InMemoryFriendsGateway(ana));
      await send(tester, gateway);
      gateway.failOnce = const CloudRefused('no own player');
      await tester.tap(find.byKey(const Key('friend-code-send')));
      await tester.pumpAndSettle();

      expect(
        find.text('Votre profil n’est pas encore prêt. Synchronisez, puis '
            'réessayez.'),
        findsOneWidget,
      );
    });

    testWidgets('says a network failure with the neutral text', (
      tester,
    ) async {
      final (ana, _) = await accounts();
      final gateway = _FlakyGateway(InMemoryFriendsGateway(ana));
      await send(tester, gateway);
      gateway.failOnce = StateError('no network');
      await tester.tap(find.byKey(const Key('friend-code-send')));
      await tester.pumpAndSettle();

      expect(find.text(_connection), findsOneWidget);
    });
  });
}
