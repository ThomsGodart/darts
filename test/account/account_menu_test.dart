import 'package:darts_points_counter/account/account.dart';
import 'package:darts_points_counter/account/account_screen.dart';
import 'package:darts_points_counter/account/welcome_screen.dart';
import 'package:darts_points_counter/history/history_screen.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_launcher.dart';
import 'package:darts_points_counter/settings/app_settings.dart';
import 'package:darts_points_counter/stats/stats_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'account_screen_test.dart' show fill, submit;
import 'fakes.dart';

const _signUpNotice =
    'Si un compte existe déjà avec cet email, vous ne recevrez rien : '
    'essayez de réinitialiser le mot de passe.';

void main() {
  late AppStorage storage;
  late AccountRig rig;

  // Made inside each test: the account's streams and sync must run in the
  // test's zone.
  Future<void> prepare({bool signedIn = true}) async {
    storage = AppStorage();
    rig = AccountRig(playerStorage: storage.players);
    rig.gateway.register('ana@example.com', 'secret-123');
    if (signedIn) await rig.controller.signIn('ana@example.com', 'secret-123');
  }

  Future<void> openHome(WidgetTester tester, {String locale = 'fr'}) =>
      pumpApp(tester, storage, account: rig.controller, locale: locale);

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('account-menu')));
    await tester.pumpAndSettle();
  }

  group('the avatar menu', () {
    testWidgets('signed in: who, my account, settings, sign out', (
      tester,
    ) async {
      await prepare();
      await openHome(tester);
      await openMenu(tester);

      final header = find.byKey(const Key('menu-header'));
      expect(
        find.descendant(of: header, matching: find.text('ana')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: header, matching: find.text('ana@example.com')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('menu-my-account')), findsOneWidget);
      expect(find.byKey(const Key('menu-settings')), findsOneWidget);
      expect(find.byKey(const Key('menu-sign-out')), findsOneWidget);
      expect(find.byKey(const Key('menu-sign-in')), findsNothing);
    });

    testWidgets('signed out: sign in and settings only', (tester) async {
      await prepare(signedIn: false);
      await rig.controller.signOut();
      final settings = InMemorySettingsStore();
      await settings.writeBool('playsOffline', value: true);
      await pumpApp(
        tester,
        storage,
        account: rig.controller,
        settingsStore: settings,
      );
      await openMenu(tester);

      expect(find.byKey(const Key('menu-sign-in')), findsOneWidget);
      expect(find.byKey(const Key('menu-settings')), findsOneWidget);
      expect(find.byKey(const Key('menu-sign-out')), findsNothing);
      expect(find.byKey(const Key('menu-my-account')), findsNothing);

      await tester.tap(find.byKey(const Key('menu-sign-in')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('account-submit')), findsOneWidget);
    });

    testWidgets('my account and settings open from it', (tester) async {
      await prepare();
      await openHome(tester);

      await openMenu(tester);
      await tester.tap(find.byKey(const Key('menu-my-account')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('account-email-shown')), findsOneWidget);
      await tester.goBack();
      await tester.pumpAndSettle();

      await openMenu(tester);
      await tester.tap(find.byKey(const Key('menu-settings')));
      await tester.pumpAndSettle();
      expect(find.text('Réglages'), findsOneWidget);
    });

    testWidgets('signing out takes two taps', (tester) async {
      await prepare();
      await openHome(tester);

      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu-sign-out')));
      await tester.pumpAndSettle();

      expect(rig.controller.user, isNull);
      expect(find.byKey(const Key('welcome')), findsOneWidget);
    });

    testWidgets('changes not sent are asked about first', (tester) async {
      await prepare();
      await openHome(tester);
      rig.cloud.offline = true;

      await openMenu(tester);
      await tester.tap(find.byKey(const Key('menu-sign-out')));
      await tester.pumpAndSettle();
      expect(find.text('Synchronisation impossible'), findsOneWidget);
      await tester.tap(find.text('Rester connecté'));
      await tester.pumpAndSettle();
      expect(rig.controller.user, isNotNull);

      await openMenu(tester);
      await tester.tap(find.byKey(const Key('menu-sign-out')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Se déconnecter quand même'));
      await tester.pumpAndSettle();
      expect(rig.controller.user, isNull);
    });

    testWidgets('is in the top bar of history and stats too', (tester) async {
      await prepare();
      final launcher = SessionLauncher(
        InMemorySessionRepository(storage.sessions),
        InMemoryPlayerCatalog(storage.players),
      );
      addTearDown(launcher.dispose);
      final settings = AppSettings(InMemorySettingsStore());
      await tester.pumpWidget(
        screenApp(
          HistoryScreen(
            launcher: launcher,
            account: rig.controller,
            settings: settings,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('account-menu')), findsOneWidget);

      await tester.pumpWidget(
        screenApp(
          StatsScreen(
            launcher: launcher,
            settings: settings,
            account: rig.controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('account-menu')), findsOneWidget);
    });
  });

  group('the greeting on home', () {
    testWidgets('names the own player, in French', (tester) async {
      await prepare();
      await openHome(tester);
      expect(find.text('Bonjour ana'), findsOneWidget);

      await rig.controller.renameOwnPlayer('Annie');
      await tester.pumpAndSettle();
      expect(find.text('Bonjour Annie'), findsOneWidget);
    });

    testWidgets('says Hello in English', (tester) async {
      await prepare();
      await openHome(tester, locale: 'en');
      expect(find.text('Hello ana'), findsOneWidget);
    });

    testWidgets('is absent when signed out', (tester) async {
      await prepare(signedIn: false);
      final settings = InMemorySettingsStore();
      await settings.writeBool('playsOffline', value: true);
      await pumpApp(
        tester,
        storage,
        account: rig.controller,
        settingsStore: settings,
      );
      expect(find.byKey(const Key('home-greeting')), findsNothing);
    });

    test(
      'the name comes from the player, else Google, else the email',
      () async {
        await prepare(signedIn: false);
        rig.gateway.googleName = 'Ana Lopez';
        expect(rig.controller.displayName, isNull);

        await rig.controller.signIn('ana@example.com', 'secret-123');
        expect(rig.controller.displayName, 'ana');

        await rig.controller.signOut();
        await rig.controller.signInWithGoogle();
        expect(rig.controller.displayName, 'Ana Lopez');
      },
    );
  });

  group('Mon compte', () {
    Future<void> openAccount(WidgetTester tester) async {
      await prepare();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        screenApp(AccountScreen(account: rig.controller)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the header, sync, sign out and delete', (tester) async {
      await openAccount(tester);

      expect(find.text('Mon compte'), findsOneWidget);
      expect(find.text('ana'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
      expect(find.byKey(const Key('sync-status')), findsOneWidget);
      expect(find.byKey(const Key('sign-out')), findsOneWidget);
      // Amis comes with ticket 18; no dead row until then.
      expect(find.text('Amis'), findsNothing);

      final delete = tester.widget<TextButton>(
        find.byKey(const Key('delete-account')),
      );
      final colors = Theme.of(
        tester.element(find.byKey(const Key('delete-account'))),
      ).colorScheme;
      expect(delete.style?.foregroundColor?.resolve({}), colors.error);
      // Under the sign-out row.
      expect(
        tester.getTopLeft(find.byKey(const Key('delete-account'))).dy,
        greaterThan(tester.getBottomLeft(find.byKey(const Key('sign-out'))).dy),
      );
    });

    testWidgets('a failed sync says so and offers Réessayer', (tester) async {
      await openAccount(tester);
      expect(find.text('Réessayer'), findsNothing);

      rig.cloud.offline = true;
      await tester.tap(find.byKey(const Key('sync-now')));
      await tester.pumpAndSettle();
      expect(find.text('Réessayer'), findsOneWidget);

      rig.cloud.offline = false;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('Réessayer'), findsNothing);
      expect(find.textContaining('Synchronisé'), findsOneWidget);
    });

    testWidgets('the avatar and the name each have their edit', (tester) async {
      await openAccount(tester);

      await tester.tap(find.byKey(const Key('avatar-own-player')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('avatar-ok')), findsOneWidget);
      await tester.tap(find.byKey(const Key('avatar-icon-rocket')));
      await tester.tap(find.byKey(const Key('avatar-ok')));
      await tester.pumpAndSettle();
      expect(rig.controller.ownPlayer!.avatarIcon, 'rocket');

      await tester.tap(find.byKey(const Key('rename-own-player')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('own-player-name')), 'Annie');
      await tester.tap(find.widgetWithText(FilledButton, 'Renommer'));
      await tester.pumpAndSettle();
      expect(find.text('Annie'), findsOneWidget);
    });
  });

  group('signing up', () {
    Future<void> signUp(WidgetTester tester, String email) async {
      await tester.tap(find.text('Créer un compte'));
      await tester.pump();
      await fill(tester, email, 'secret-123');
      await submit(tester);
    }

    Future<void> pump(WidgetTester tester, AccountRig rig) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        screenApp(AccountScreen(account: rig.controller)),
      );
    }

    testWidgets('a new address gets the neutral notice', (tester) async {
      final rig = AccountRig(confirmsEmail: true);
      await pump(tester, rig);
      await signUp(tester, 'new@example.com');

      expect(
        tester.widget<Text>(find.byKey(const Key('account-notice'))).data,
        contains(_signUpNotice),
      );
    });

    testWidgets('a known address gets the same notice, not an error, '
        'whether the server confirms emails or not', (tester) async {
      String? noticeFor(WidgetTester tester) =>
          tester.widget<Text>(find.byKey(const Key('account-notice'))).data;

      final notices = <String?>[];
      for (final confirms in [true, false]) {
        final rig = AccountRig(confirmsEmail: confirms);
        rig.gateway.register('ana@example.com', 'secret-123');
        await pump(tester, rig);
        await signUp(tester, 'ana@example.com');
        expect(find.byKey(const Key('account-error')), findsNothing);
        notices.add(noticeFor(tester));
        expect(rig.controller.user, isNull);
        await tester.pumpWidget(const SizedBox());
      }

      await tester.pumpWidget(const SizedBox());
      final fresh = AccountRig(confirmsEmail: true);
      await pump(tester, fresh);
      await signUp(tester, 'brand-new@example.com');
      notices.add(noticeFor(tester));

      expect(notices.toSet(), hasLength(1));
      expect(notices.first, contains(_signUpNotice));
    });

    testWidgets('a taken address signing up is no AccountProblem on screen', (
      tester,
    ) async {
      final rig = AccountRig();
      rig.gateway.failNext(AccountProblem.emailTaken);
      await pump(tester, rig);
      await signUp(tester, 'ana@example.com');

      expect(
        find.text('Un compte existe déjà pour cette adresse. Connectez-vous.'),
        findsNothing,
      );
      expect(find.textContaining(_signUpNotice), findsOneWidget);
    });
  });

  group('Mot de passe oublié ? at 360 x 640', () {
    void phone(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    void expectUnderPassword(WidgetTester tester) {
      final password = tester.getRect(
        find.byKey(const Key('account-password')),
      );
      final link = tester.getRect(
        find.byKey(const Key('account-forgot-password')),
      );
      expect(link.top, greaterThanOrEqualTo(password.bottom));
      expect(link.top - password.bottom, lessThan(24));
      expect(link.bottom, lessThanOrEqualTo(640));
      expect(link.right, lessThanOrEqualTo(360));
    }

    testWidgets('on the welcome screen', (tester) async {
      await prepare(signedIn: false);
      phone(tester);
      await tester.pumpWidget(
        screenApp(WelcomeScreen(account: rig.controller, onPlayOffline: () {})),
      );
      await tester.pumpAndSettle();
      expectUnderPassword(tester);
    });

    testWidgets('in the sign-in panel', (tester) async {
      await prepare(signedIn: false);
      phone(tester);
      await tester.pumpWidget(
        screenApp(AccountScreen(account: rig.controller)),
      );
      await tester.pumpAndSettle();
      expectUnderPassword(tester);
    });
  });
}
