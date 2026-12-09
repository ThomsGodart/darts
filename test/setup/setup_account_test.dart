import 'package:darts_points_counter/account/account_controller.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/setup/setup_controller.dart';
import 'package:darts_points_counter/setup/setup_screen.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../app_test_harness.dart';

/// A device side whose pulled friends become friend players of [players],
/// as the real store does.
class _FriendsLocal extends FakeSyncLocal {
  _FriendsLocal(this.players);

  final InMemoryPlayerCatalog players;

  @override
  Future<void> applyFriends(List<CloudFriend> friends) async {
    for (final friend in friends) {
      final known = (await players.active()).where(
        (p) => p.id == friend.playerId,
      );
      if (known.isEmpty) {
        final added = await players.add(friend.name);
        players.setFriend(added, friend: true);
      }
    }
  }
}

void main() {
  late InMemoryServer server;
  late InMemoryPlayerStorage storage;
  late InMemoryPlayerCatalog catalog;
  late AccountRig rig;

  /// Ana signed in, her own player bound on the server; Bob has a code.
  Future<String> signedInAna(WidgetTester tester) async {
    server = InMemoryServer();
    storage = InMemoryPlayerStorage();
    catalog = InMemoryPlayerCatalog(storage);
    rig = AccountRig(
      playerStorage: storage,
      cloud: server.account('user-ana@example.com'),
      local: _FriendsLocal(catalog),
    );
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await tester.pump();
    final own = rig.controller.ownPlayer!;
    await rig.cloud.pushPlayers([CloudPlayer(id: own.id, name: own.name)]);
    await rig.cloud.claimOwnPlayer(own.id);
    final bob = server.account('user-bob');
    await bob.pushPlayers([const CloudPlayer(id: 'bob-player', name: 'Bob')]);
    await bob.claimOwnPlayer('bob-player');
    return bob.myFriendCode();
  }

  Future<void> open(WidgetTester tester, {AccountController? account}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final setup = SetupController(catalog, ownPlayerId: account?.ownPlayer?.id);
    addTearDown(setup.dispose);
    await tester.pumpWidget(
      screenApp(SetupScreen(controller: setup, account: account)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('friends and the own player show an account badge, local '
      'players none', (tester) async {
    await signedInAna(tester);
    final friend = await catalog.add('Fred');
    catalog.setFriend(friend, friend: true);
    final local = await catalog.add('Zoé');
    await open(tester, account: rig.controller);

    final own = rig.controller.ownPlayer!;
    expect(find.byKey(Key('account-badge-${own.id}')), findsOneWidget);
    expect(find.byKey(Key('account-badge-${friend.id}')), findsOneWidget);
    expect(find.byKey(Key('account-badge-${local.id}')), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'A un compte',
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('Ajouter un ami: hidden without an account, or signed out', (
    tester,
  ) async {
    await signedInAna(tester);
    await open(tester);
    expect(find.byKey(const Key('setup-add-friend')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await open(tester, account: AccountRig().controller);
    expect(find.byKey(const Key('setup-add-friend')), findsNothing);
  });

  testWidgets('Ajouter un ami: hidden while the account cannot be reached', (
    tester,
  ) async {
    await signedInAna(tester);
    rig.cloud.offline = true;
    await expectLater(rig.controller.sync(), throwsA(anything));
    await open(tester, account: rig.controller);
    expect(find.byKey(const Key('setup-add-friend')), findsNothing);
  });

  Future<void> sendCode(WidgetTester tester, String code) async {
    await tester.tap(find.byKey(const Key('setup-add-friend')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('friend-code-field')), code);
    await tester.tap(find.byKey(const Key('friend-code-send')));
    await tester.pumpAndSettle();
  }

  testWidgets('Ajouter un ami: a request is sent from the player pick', (
    tester,
  ) async {
    final bobCode = await signedInAna(tester);
    await open(tester, account: rig.controller);

    await sendCode(tester, bobCode);

    expect(find.text('Demande envoyée'), findsOneWidget);
    expect(find.widgetWithText(CheckboxListTile, 'Bob'), findsNothing);
  });

  testWidgets('Ajouter un ami: when the friend asked first, the list '
      'refreshes with the new friend', (tester) async {
    final bobCode = await signedInAna(tester);
    final bob = server.account('user-bob');
    await bob.requestFriend(await rig.cloud.myFriendCode());
    await open(tester, account: rig.controller);
    expect(find.text('Bob'), findsNothing);

    await sendCode(tester, bobCode);

    expect(find.text('Vous êtes maintenant amis.'), findsOneWidget);
    expect(find.widgetWithText(CheckboxListTile, 'Bob'), findsOneWidget);
    final bobPlayer = (await catalog.active()).firstWhere(
      (p) => p.name == 'Bob',
    );
    expect(find.byKey(Key('account-badge-${bobPlayer.id}')), findsOneWidget);
  });
}
