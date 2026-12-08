import 'dart:ui' show Tristate;

import 'package:darts_points_counter/l10n/l10n.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/theme/avatar_palette.dart';
import 'package:darts_points_counter/ui/avatar_picker.dart';
import 'package:darts_points_counter/ui/player_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';

const _ana = Player(id: 'p1', name: 'Ana');

Future<void> _pump(WidgetTester tester, Widget child, {double width = 800}) {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

AvatarBadge _badgeIn(WidgetTester tester, Finder within) => tester.widget(
  find.descendant(of: within, matching: find.byType(AvatarBadge)).first,
);

void main() {
  testWidgets('an avatar draws the stored ids and is named after the player', (
    tester,
  ) async {
    await _pump(
      tester,
      const PlayerAvatar(
        player: Player(
          id: 'p1',
          name: 'Ana',
          avatarIcon: 'rocket',
          avatarColor: 'teal',
        ),
      ),
    );
    final badge = tester.widget<AvatarBadge>(find.byType(AvatarBadge));
    expect((badge.icon, badge.color), ('rocket', 'teal'));
    expect(find.bySemanticsLabel('Ana'), findsOneWidget);
  });

  testWidgets('without a choice an avatar is the default of the id', (
    tester,
  ) async {
    await _pump(tester, const PlayerAvatar(player: _ana));
    final badge = tester.widget<AvatarBadge>(find.byType(AvatarBadge));
    final look = defaultAvatarOf('p1');
    expect((badge.icon, badge.color), (look.icon, look.color));
  });

  group('the picker', () {
    Future<void> open(
      WidgetTester tester,
      List<AvatarChoice?> results, {
      double width = 800,
    }) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                results.add(await showAvatarPicker(context, _ana)),
            child: const Text('open'),
          ),
        ),
        width: width,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('returns the chosen ids', (tester) async {
      final results = <AvatarChoice?>[];
      await open(tester, results);
      await tester.tap(find.byKey(const Key('avatar-icon-rocket')));
      await tester.tap(find.byKey(const Key('avatar-color-teal')));
      await tester.pump();
      final preview = tester.widget<AvatarBadge>(
        find.byKey(const Key('avatar-preview')),
      );
      expect((preview.icon, preview.color), ('rocket', 'teal'));
      await tester.tap(find.byKey(const Key('avatar-ok')));
      await tester.pumpAndSettle();
      expect(results.single, (icon: 'rocket', color: 'teal'));
    });

    testWidgets('returns null when closed', (tester) async {
      final results = <AvatarChoice?>[];
      await open(tester, results);
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });

    testWidgets('names every choice for a screen reader, and flags the one '
        'chosen', (tester) async {
      await open(tester, []);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Fusée'), findsOneWidget);
      expect(find.bySemanticsLabel('Sarcelle'), findsOneWidget);
      final look = defaultAvatarOf('p1');
      final selected = tester.getSemantics(
        find.byKey(Key('avatar-color-${look.color}')),
      );
      expect(selected.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('the chosen colour shows a check, not its colour alone', (
      tester,
    ) async {
      await open(tester, []);
      expect(
        find.descendant(
          of: find.byKey(Key('avatar-color-${defaultAvatarOf('p1').color}')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('fills the screen under 600 wide', (tester) async {
      await open(tester, [], width: 360);
      expect(tester.getSize(find.byType(Dialog)).width, 360);
      expect(tester.takeException(), isNull);
    });
  });

  group('in the app', () {
    testWidgets('choosing in the setup updates the list', (tester) async {
      await pumpApp(tester, await AppStorage.withTwoPlayers());
      await tester.tap(find.text('Nouvelle session'));
      await tester.pumpAndSettle();
      final row = find.widgetWithText(CheckboxListTile, 'Joueur 1');

      await tester.tap(find.byTooltip('Options de Joueur 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Avatar…'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('avatar-icon-rocket')));
      await tester.tap(find.byKey(const Key('avatar-color-teal')));
      await tester.tap(find.byKey(const Key('avatar-ok')));
      await tester.pumpAndSettle();

      final badge = _badgeIn(tester, row);
      expect((badge.icon, badge.color), ('rocket', 'teal'));
      // The other player is untouched.
      final other = _badgeIn(
        tester,
        find.widgetWithText(CheckboxListTile, 'Joueur 2'),
      );
      expect(other.icon == 'rocket' && other.color == 'teal', isFalse);
    });

    testWidgets('the scoreboard shows the avatars at 360 wide', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      final catalog = InMemoryPlayerCatalog(storage.players);
      final players = await catalog.active();
      await catalog.setAvatar(players.first, icon: 'rocket', color: 'teal');
      await pumpApp(tester, storage);
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      await launchGame(tester);

      expect(find.byType(PlayerAvatar), findsNWidgets(2));
      expect(find.bySemanticsLabel('Joueur 1'), findsWidgets);
      // The active player first, the other one waiting under.
      final badges = tester.widgetList<AvatarBadge>(find.byType(AvatarBadge));
      expect((badges.first.icon, badges.first.color), ('rocket', 'teal'));
      expect(tester.takeException(), isNull);
    });
  });
}
