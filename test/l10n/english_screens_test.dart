import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_screen.dart';
import 'package:darts_points_counter/account/welcome_screen.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../account/fakes.dart';
import '../app_test_harness.dart';

/// Each screen of ticket 02, pumped in English: some English is there,
/// and none of the screen's own French is left.
void expectOnly(List<String> english, List<String> french) {
  for (final text in english) {
    expect(find.text(text), findsWidgets, reason: text);
  }
  for (final text in french) {
    expect(find.text(text), findsNothing, reason: text);
  }
}

void main() {
  ownNameTests();
  testWidgets('home speaks English', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');

    expectOnly(
      [
        'New session',
        'Play',
        'History',
        'Stats',
        'Your games will show up here',
      ],
      [
        'Nouvelle session',
        'Jouer',
        'Historique',
        'Vos parties apparaîtront ici',
      ],
    );
  });

  testWidgets('setup speaks English', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');
    await tester.tap(find.text('New session'));
    await tester.pumpAndSettle();

    expectOnly(
      ['Players', 'Virtual opponent', 'Pick at least one player', '1/3'],
      ['Joueurs', 'Adversaire virtuel', 'Choisissez au moins un joueur'],
    );

    // A count goes through its plural.
    await tester.tap(find.byKey(const Key('add-bot')));
    await tester.pumpAndSettle();
    expect(find.text('Average 60'), findsOneWidget);
    expect(find.text('Moyenne 60'), findsNothing);
    await tester.tap(find.text('Average 60'));
    await tester.pumpAndSettle();

    // The games, then the rules of the one picked.
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();
    expectOnly(['Game', 'Random'], ['Jeu', 'Aléatoire']);
    await tester.tap(find.text('X01'));
    await tester.pumpAndSettle();
    expectOnly(
      ['Rules', 'Start', 'Game rules'],
      ['Règles', 'Commencer', 'Règles du jeu'],
    );
  });

  testWidgets('setup tells a problem in English', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers(), locale: 'en');
    await tester.tap(find.text('New session'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 1'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add-bot')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Average 60'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup-next')));
    await tester.pumpAndSettle();
    // A virtual opponent cannot play Cricket: told when it is tapped.
    await tester.tap(find.text('Cricket'));
    await tester.pump();

    final problem = tester.widget<Text>(
      find.descendant(of: find.byType(SnackBar), matching: find.byType(Text)),
    );
    expect(problem.data, contains('virtual opponent'));
    expect(problem.data, isNot(contains('adversaire')));
  });

  testWidgets('settings speak English', (tester) async {
    final rig = AccountRig();
    final settings = AppSettings(InMemorySettingsStore());
    await tester.pumpWidget(
      screenApp(
        SettingsScreen(settings: settings, account: rig.controller),
        locale: 'en',
      ),
    );
    await tester.pumpAndSettle();

    expectOnly(
      ['Settings', 'Account', 'Sign in', 'Game screen', 'Lock to portrait'],
      ['Réglages', 'Compte', 'Se connecter', 'Écran de jeu'],
    );
  });

  testWidgets('the account screen speaks English, signed out and in', (
    tester,
  ) async {
    final rig = AccountRig();
    await tester.pumpWidget(
      screenApp(AccountScreen(account: rig.controller), locale: 'en'),
    );
    await tester.pumpAndSettle();
    expectOnly(
      ['Account', 'Sign in', 'Create an account', 'Forgot your password?'],
      ['Compte', 'Se connecter', 'Créer un compte', 'Mot de passe oublié ?'],
    );

    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await tester.pumpAndSettle();
    expectOnly(
      ['My account', 'Sign out', 'Delete my account'],
      ['Mon compte', 'Se déconnecter', 'Supprimer mon compte'],
    );
  });

  testWidgets('an account problem is told in English', (tester) async {
    final rig = AccountRig();
    await tester.pumpWidget(
      screenApp(AccountScreen(account: rig.controller), locale: 'en'),
    );
    await tester.enterText(
      find.byKey(const Key('account-email')),
      'ana@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('account-password')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const Key('account-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('the welcome screen speaks English', (tester) async {
    // Tall enough for the whole list to be built.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final rig = AccountRig();
    await tester.pumpWidget(
      screenApp(
        WelcomeScreen(account: rig.controller, onPlayOffline: () {}),
        locale: 'en',
      ),
    );
    await tester.pumpAndSettle();

    expectOnly(
      ['Darts', 'Play offline', 'Create an account', 'Sign in'],
      ['Jouer hors ligne', 'Créer un compte', 'Se connecter'],
    );
  });
}

void ownNameTests() {
  test('an account with neither a name nor an email suggests none', () {
    expect(const AccountUser(id: 'x').suggestedName, isNull);
    expect(
      const AccountUser(id: 'x', email: 'ana@example.com').suggestedName,
      'ana',
    );
  });
}
