import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_screen.dart';
import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/settings/settings_screen.dart';
import 'package:darts_points_counter/ui/player_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'fakes.dart';

Future<void> pumpAccount(WidgetTester tester, AccountRig rig) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(screenApp(AccountScreen(account: rig.controller)));
}

Future<void> fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byKey(const Key('account-email')), email);
  await tester.enterText(find.byKey(const Key('account-password')), password);
}

Future<void> submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('account-submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signing in shows the account and its sync', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);

    await fill(tester, 'ana@example.com', 'Secret-123');
    await submit(tester);

    expect(find.text('ana@example.com'), findsOneWidget);
    expect(find.text('Synchronisé à 18:05'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('a wrong password is said, in French', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);

    await fill(tester, 'ana@example.com', 'wrong-one');
    await submit(tester);

    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
    expect(rig.controller.user, isNull);
  });

  testWidgets('the form checks the address and the password length first', (
    tester,
  ) async {
    final rig = AccountRig();
    await pumpAccount(tester, rig);
    await tester.tap(find.text('Créer un compte'));
    await tester.pump();

    await fill(tester, 'not-an-email', 'short');
    await submit(tester);

    expect(find.text('Saisissez une adresse email.'), findsOneWidget);
    expect(
      find.text(
        '8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole.',
      ),
      findsOneWidget,
    );
    expect(rig.gateway.exists('not-an-email'), isFalse);
  });

  testWidgets('a new account waits for its email to be confirmed', (
    tester,
  ) async {
    final rig = AccountRig(confirmsEmail: true);
    await pumpAccount(tester, rig);
    await tester.tap(find.text('Créer un compte'));
    await tester.pump();

    await fill(tester, 'ana@example.com', 'Secret-123');
    await submit(tester);

    expect(
      find.textContaining('Si un compte existe déjà avec cet email'),
      findsOneWidget,
    );
    expect(rig.controller.user, isNull);

    await submit(tester);
    expect(
      find.textContaining('Confirmez d’abord votre adresse'),
      findsOneWidget,
    );

    rig.gateway.confirm('ana@example.com');
    await submit(tester);
    expect(find.text('ana@example.com'), findsOneWidget);
  });

  testWidgets('a forgotten password sends a link, whatever the address', (
    tester,
  ) async {
    final rig = AccountRig();
    await pumpAccount(tester, rig);

    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reset-email')),
      'ana@example.com',
    );
    await tester.tap(find.text('Envoyer le lien'));
    await tester.pumpAndSettle();

    expect(rig.gateway.resetsSent, ['ana@example.com']);
    expect(
      find.textContaining('Si un compte existe pour ana@example.com'),
      findsOneWidget,
    );
  });

  testWidgets('Google signs in; closing its window says nothing', (
    tester,
  ) async {
    final rig = AccountRig();
    await pumpAccount(tester, rig);

    rig.gateway.failNext(AccountProblem.cancelled);
    await tester.tap(find.byKey(const Key('account-google')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-error')), findsNothing);

    await tester.tap(find.byKey(const Key('account-google')));
    await tester.pumpAndSettle();
    expect(find.text('google@example.com'), findsOneWidget);
  });

  testWidgets('without Google in the build, there is no Google button', (
    tester,
  ) async {
    await pumpAccount(tester, AccountRig(offersGoogle: false));
    expect(find.byKey(const Key('account-google')), findsNothing);
  });

  testWidgets('signing out returns to the sign-in form', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('account-submit')), findsOneWidget);
    expect(rig.local.cleared, isTrue);
  });

  testWidgets('signing out offline asks before losing changes', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);
    await tester.pumpAndSettle();
    rig.cloud.offline = true;

    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Synchronisation impossible'), findsOneWidget);
    await tester.tap(find.text('Rester connecté'));
    await tester.pumpAndSettle();
    expect(rig.controller.user, isNotNull);

    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter quand même'));
    await tester.pumpAndSettle();
    expect(rig.controller.user, isNull);
  });

  testWidgets('deleting the account asks first', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('delete-account')));
    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(rig.gateway.exists('ana@example.com'), isTrue);

    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-account')));
    await tester.pumpAndSettle();
    expect(rig.gateway.exists('ana@example.com'), isFalse);
    expect(find.byKey(const Key('account-submit')), findsOneWidget);
  });

  testWidgets('a reset link opened in the app asks for a new password', (
    tester,
  ) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await tester.pumpWidget(
      screenApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showNewPasswordDialog(context, rig.controller),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('new-password')),
      'New-secret-1',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Nouveau mot de passe'), findsNothing);
    await rig.controller.signOut();
    await rig.controller.signIn('ana@example.com', 'New-secret-1');
    expect(rig.controller.user, isNotNull);
  });

  testWidgets('settings lead to the account; without one, no section', (
    tester,
  ) async {
    final rig = AccountRig();
    final settings = AppSettings(InMemorySettingsStore());
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(settings: settings, account: rig.controller),
      ),
    );
    await tester.tap(find.byKey(const Key('account-tile')));
    await tester.pumpAndSettle();
    expect(find.text('Compte'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(settings: settings),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-tile')), findsNothing);
  });

  testWidgets('the own player is shown and can be renamed', (tester) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);
    await tester.pumpAndSettle();

    expect(find.text('ana'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rename-own-player')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('own-player-name')), 'Annie');
    await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
    await tester.pumpAndSettle();
    expect(find.text('Annie'), findsOneWidget);
  });

  testWidgets('the own player picks an avatar from the account screen', (
    tester,
  ) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    await rig.controller.signIn('ana@example.com', 'Secret-123');
    await pumpAccount(tester, rig);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('avatar-own-player')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('avatar-icon-rocket')));
    await tester.tap(find.byKey(const Key('avatar-color-teal')));
    await tester.tap(find.byKey(const Key('avatar-ok')));
    await tester.pumpAndSettle();

    final own = rig.controller.ownPlayer!;
    expect((own.avatarIcon, own.avatarColor), ('rocket', 'teal'));
    final badge = tester.widget<AvatarBadge>(
      find.descendant(
        of: find.byKey(const Key('avatar-own-player')),
        matching: find.byType(AvatarBadge),
      ),
    );
    expect((badge.icon, badge.color), ('rocket', 'teal'));
  });

  testWidgets('a server without the accounts\' tables is said plainly', (
    tester,
  ) async {
    final rig = AccountRig();
    rig.gateway.register('ana@example.com', 'Secret-123');
    rig.cloud.notReady = true;
    await pumpAccount(tester, rig);
    await fill(tester, 'ana@example.com', 'Secret-123');
    await submit(tester);

    expect(find.textContaining('pas encore installé'), findsOneWidget);
  });
}
