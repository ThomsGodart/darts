import 'package:darts_points_counter/friends/friend_code.dart';
import 'package:darts_points_counter/friends/friends_screen.dart';
import 'package:darts_points_counter/friends/in_memory_friends_gateway.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:darts_points_counter/sync/in_memory_server.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app_test_harness.dart';

const _anaPlayer = '11111111-1111-4111-8111-111111111111';
const _bobPlayer = '22222222-2222-4222-8222-222222222222';

/// Two accounts on one server, each with its own player bound.
Future<(InMemoryCloudStore, InMemoryCloudStore)> accounts() async {
  final server = InMemoryServer();
  final ana = server.account('ana');
  final bob = server.account('bob');
  await ana.pushPlayers([
    const CloudPlayer(id: _anaPlayer, name: 'Ana', avatarIcon: 'dart'),
  ]);
  await bob.pushPlayers([
    const CloudPlayer(id: _bobPlayer, name: 'Bob', avatarColor: 'blue'),
  ]);
  await ana.claimOwnPlayer(_anaPlayer);
  await bob.claimOwnPlayer(_bobPlayer);
  return (ana, bob);
}

Future<void> pumpFriends(
  WidgetTester tester,
  InMemoryCloudStore view, {
  String? initialCode,
  String locale = 'fr',
  List<String>? synced,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    screenApp(
      FriendsScreen(
        key: UniqueKey(),
        friends: InMemoryFriendsGateway(view),
        onFriendsChanged: () async => synced?.add('sync'),
        initialCode: initialCode,
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> addFriend(WidgetTester tester, String code) async {
  await tester.tap(find.byKey(const Key('friends-add')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('friend-code-field')), code);
  await tester.tap(find.byKey(const Key('friend-code-send')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the code as DART-XXXX-XXXX, and says there is no '
      'friend yet', (tester) async {
    final (ana, _) = await accounts();
    final code = await ana.myFriendCode();
    await pumpFriends(tester, ana);

    expect(find.text('Votre code : ${formatFriendCode(code)}'), findsOneWidget);
    expect(
      find.text('Partagez votre code pour jouer avec vos amis'),
      findsOneWidget,
    );
  });

  testWidgets('Bob enters Ana\'s code, Ana accepts, both see each other', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    final code = await ana.myFriendCode();

    await pumpFriends(tester, bob);
    await addFriend(tester, code);
    expect(find.text('Demande envoyée'), findsOneWidget);
    // Nothing of Ana is shown to Bob before she accepts.
    expect(find.text('Ana'), findsNothing);

    final synced = <String>[];
    await pumpFriends(tester, ana, synced: synced);
    expect(find.text('Demandes (1)'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    await tester.tap(find.byKey(Key('friend-accept-bob')));
    await tester.pumpAndSettle();
    expect(find.text('Demandes (1)'), findsNothing);
    expect(find.text('Vos amis'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(synced, isNotEmpty);

    await pumpFriends(tester, bob);
    expect(find.text('Vos amis'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('a refused request leaves no friend', (tester) async {
    final (ana, bob) = await accounts();
    await bob.requestFriend(await ana.myFriendCode());
    await pumpFriends(tester, ana);

    await tester.tap(find.text('Refuser'));
    await tester.pumpAndSettle();

    expect(find.text('Demandes (1)'), findsNothing);
    expect(find.text('Vos amis'), findsNothing);
    expect(await ana.friends(), isEmpty);
  });

  testWidgets('a wrong code says "Code inconnu", never whose it is', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    await ana.myFriendCode();
    await pumpFriends(tester, bob);

    await addFriend(tester, 'DART-0000-0000');

    expect(find.text('Code inconnu'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);
  });

  testWidgets('after ten wrong codes the hour is blocked, even for the right '
      'one', (tester) async {
    final (ana, bob) = await accounts();
    final code = await ana.myFriendCode();
    await pumpFriends(tester, bob);

    await addFriend(tester, 'DART-0000-0000');
    // The dialog stays open on a wrong code: try again in it.
    for (var i = 1; i < 10; i++) {
      await tester.enterText(
        find.byKey(const Key('friend-code-field')),
        'DART-0000-000$i',
      );
      await tester.tap(find.byKey(const Key('friend-code-send')));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const Key('friend-code-field')), code);
    await tester.tap(find.byKey(const Key('friend-code-send')));
    await tester.pumpAndSettle();

    expect(
      find.text('Trop d’essais. Réessayez dans une heure.'),
      findsOneWidget,
    );
  });

  testWidgets('"Changer de code" asks first, and the old code stops working', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    final old = await ana.myFriendCode();
    await pumpFriends(tester, ana);

    await tester.tap(find.byKey(const Key('friends-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Changer de code'));
    await tester.pumpAndSettle();
    expect(find.text('L’ancien code ne marchera plus.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-change-code')));
    await tester.pumpAndSettle();

    final fresh = await ana.myFriendCode();
    expect(fresh, isNot(old));
    expect(
      find.text('Votre code : ${formatFriendCode(fresh)}'),
      findsOneWidget,
    );
    expect(await bob.requestFriend(old), 'unknown');
  });

  testWidgets('cancelling "Changer de code" keeps the code', (tester) async {
    final (ana, _) = await accounts();
    final old = await ana.myFriendCode();
    await pumpFriends(tester, ana);

    await tester.tap(find.byKey(const Key('friends-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Changer de code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(await ana.myFriendCode(), old);
  });

  testWidgets('offline: says so and disables the actions', (tester) async {
    final (ana, _) = await accounts();
    ana.offline = true;
    await pumpFriends(tester, ana);

    expect(
      find.text('Connexion impossible. Vérifiez le réseau, puis réessayez.'),
      findsOneWidget,
    );
    final add = tester.widget<FilledButton>(
      find.byKey(const Key('friends-add')),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('a server without the friends migration says it is not '
      'ready', (tester) async {
    final (ana, _) = await accounts();
    ana.notReady = true;
    await pumpFriends(tester, ana);

    expect(
      find.text(
        'Le serveur des comptes n’est pas encore installé. '
        'Réessayez plus tard.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the QR code is drawn from the link', (tester) async {
    final (ana, _) = await accounts();
    final code = await ana.myFriendCode();
    await pumpFriends(tester, ana);

    await tester.tap(find.byKey(const Key('friends-qr')));
    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text(formatFriendCode(code)), findsOneWidget);
  });

  testWidgets('copying the link and the code tells it', (tester) async {
    final (ana, _) = await accounts();
    final code = await ana.myFriendCode();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpFriends(tester, ana);

    await tester.tap(find.byKey(const Key('friends-copy-link')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Lien copié'), findsOneWidget);
    expect(copied, friendLink(code));
  });

  testWidgets('a code in the page address fills the add dialog', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    final code = await ana.myFriendCode();
    await pumpFriends(tester, bob, initialCode: code);

    final field = tester.widget<TextField>(
      find.byKey(const Key('friend-code-field')),
    );
    expect(field.controller!.text, code);
  });

  testWidgets('Retirer asks first, then ends the friendship and syncs', (
    tester,
  ) async {
    final (ana, bob) = await accounts();
    await bob.requestFriend(await ana.myFriendCode());
    await ana.answerFriendRequest('bob', accept: true);
    final synced = <String>[];
    await pumpFriends(tester, ana, synced: synced);
    synced.clear();

    await tester.tap(find.byKey(const Key('friend-menu-bob')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('friend-remove-bob')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer Bob de vos amis ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await ana.friends(), hasLength(1));

    await tester.tap(find.byKey(const Key('friend-menu-bob')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('friend-remove-bob')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-remove-friend')));
    await tester.pumpAndSettle();

    expect(await ana.friends(), isEmpty);
    expect(await bob.friends(), isEmpty);
    expect(find.byKey(const Key('friend-menu-bob')), findsNothing);
    expect(synced, isNotEmpty);
  });

  testWidgets('English: unknown code', (tester) async {
    final (ana, bob) = await accounts();
    await ana.myFriendCode();
    await pumpFriends(tester, bob, locale: 'en');
    expect(
      find.text('Your code: ${formatFriendCode(await bob.myFriendCode())}'),
      findsOneWidget,
    );

    await addFriend(tester, 'DART-0000-0000');

    expect(find.text('Unknown code'), findsOneWidget);
  });
}
