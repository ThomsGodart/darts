import 'package:darts_points_counter/account/account_screen.dart';
import 'package:darts_points_counter/app.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/sync/cloud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/account_screen_test.dart' show fill, submit;
import '../account/fakes.dart';
import '../app_test_harness.dart';

void main() {
  testWidgets('Mon compte lists Amis above Se déconnecter and opens it', (
    tester,
  ) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'secret-123');
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(screenApp(AccountScreen(account: rig.controller)));
    await fill(tester, 'ana@example.com', 'secret-123');
    await submit(tester);

    expect(
      tester.getTopLeft(find.byKey(const Key('friends-row'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('sign-out'))).dy),
    );
    await tester.tap(find.byKey(const Key('friends-row')));
    await tester.pumpAndSettle();
    // The server has no own player for this account yet: the screen opens
    // and says the claim was refused rather than showing a code.
    expect(
      find.text(
        'Votre joueur n’a pas pu être lié à votre compte. '
        'Déconnectez-vous puis reconnectez-vous pour réessayer.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ajouter un ami'), findsOneWidget);
  });

  testWidgets('the web app opened from a friend\'s link offers the code once '
      'signed in', (tester) async {
    final storage = AppStorage();
    final rig = AccountRig(playerStorage: storage.players);
    rig.gateway.register('ana@example.com', 'secret-123');
    await rig.controller.signIn('ana@example.com', 'secret-123');
    await rig.cloud.pushPlayers([const CloudPlayer(id: 'p1', name: 'Ana')]);
    await rig.cloud.claimOwnPlayer('p1');
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DartsApp(
        repository: InMemorySessionRepository(storage.sessions),
        catalog: InMemoryPlayerCatalog(storage.players),
        settingsStore: InMemorySettingsStore()..writeString('locale', 'fr'),
        account: rig.controller,
        friendCode: '7K3QM2XA',
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.byKey(const Key('friend-code-field')),
    );
    expect(field.controller!.text, '7K3QM2XA');
  });
}
