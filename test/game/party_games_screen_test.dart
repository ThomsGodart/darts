import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'game_screen_test.dart' show typeTotal;

const players = ['Joueur 1', 'Joueur 2'];

String titleOf(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('score-list-title'))).data!;

Finder onBoard(String key, String text) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

/// Picks the ring, then taps the key, labelled as the dart is ("T20").
Future<void> dart(WidgetTester tester, String ring, String notation) async {
  await tester.tap(find.text(ring));
  await tester.pump();
  await tester.tap(find.text(notation));
  await tester.pump();
}

Future<void> endVisit(WidgetTester tester) async {
  await tester.tap(find.text('Fin de tour'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Hit and Beat: a total sets the target; falling short costs '
      'a life', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Hit and Beat');

    expect(titleOf(tester), 'Nouvelle cible');
    await typeTotal(tester, 45);
    expect(titleOf(tester), 'Cible 45');
    await typeTotal(tester, 30);

    expect(titleOf(tester), 'Nouvelle cible');
    expect(onBoard('hit-and-beat-board', '2'), findsOneWidget);
    expect(onBoard('hit-and-beat-board', '3'), findsOneWidget);
  });

  testWidgets('Powers of Two: only a power of two comes off', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Puissances de deux');

    await typeTotal(tester, 64);
    await typeTotal(tester, 60);

    expect(onBoard('powers-of-two-board', '63'), findsOneWidget);
    expect(onBoard('powers-of-two-board', '127'), findsOneWidget);
  });

  testWidgets('Beer tap: each dart pours its score', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Tireuse à bière', const [], false);

    expect(titleOf(tester), 'Manche 1 / 10');
    await dart(tester, 'Triple', 'T20');
    expect(onBoard('beer-tap-board', '0 · 60 ml'), findsOneWidget);
  });

  testWidgets('Combat: numbers first, then hits take lives, and the last '
      'one standing wins', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Combat', const [], false);

    expect(titleOf(tester), 'Choix des numéros');
    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('19'));
    await tester.pumpAndSettle();
    expect(titleOf(tester), 'Combat');

    await dart(tester, 'Triple', 'T19');
    expect(onBoard('combat-board', '2'), findsOneWidget);
    await dart(tester, 'Double', 'D19');
    await tester.pumpAndSettle();

    expect(find.text('dégâts'), findsOneWidget);
  });

  testWidgets('Radar: the board shows the three spots and the damage', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Radar', const [], false);

    expect(titleOf(tester), 'Manche 1 / 10');
    final hint = tester
        .widget<Text>(find.byKey(const Key('score-list-hint')))
        .data!;
    final treble = RegExp(r'T\d+').firstMatch(hint)!.group(0)!;
    await dart(tester, 'Triple', treble);
    expect(onBoard('radar-board', '3'), findsOneWidget);
  });

  testWidgets('Aléatoire picks a game in the setup, ready to start', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Aléatoire', const [], false);

    expect(find.text('Lancer la partie'), findsNothing, reason: 'started');
  });

  String hintOf(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('score-list-hint'))).data!;

  testWidgets('Minigolf: the board says how far and where to aim', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Minigolf', const [], false);

    expect(titleOf(tester), 'Trou 1 / 6');
    expect(hintOf(tester), contains('trou à 5,0 m, visez le 20'));
    await dart(tester, 'Double', 'D20');
    expect(hintOf(tester), contains('trou à 2,0 m'));
    await dart(tester, 'Simple', '20');
    expect(onBoard('minigolf-board', 'Joueur 1 · rentrée'), findsOneWidget);
  });

  testWidgets('Football: a treble 20 takes the ball 3 steps up', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Football', const [], false);

    expect(hintOf(tester), 'Ballon au centre');
    await dart(tester, 'Triple', 'T20');
    expect(hintOf(tester), 'Ballon à 3 du but de Joueur 2');
  });

  testWidgets('Warlord: homes first, then a free neighbour is taken', (
    tester,
  ) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Warlord', const [], false);

    expect(titleOf(tester), 'Choix des départs');
    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    expect(titleOf(tester), 'Manche 1 / 15');
    expect(hintOf(tester), startsWith('À prendre : 1, 5'));

    // The board shows a 1 too: tap the key.
    await tester.tap(find.widgetWithText(FilledButton, '1'));
    await tester.pump();
    expect(onBoard('warlord-board', 'Joueur 1 · 20, 1'), findsOneWidget);
  });

  testWidgets('Petits chevaux: the visit shows its two dice', (tester) async {
    await pumpApp(tester, await AppStorage.withTwoPlayers());
    await launchGame(tester, players, 'Petits chevaux', const [], false);

    expect(titleOf(tester), matches(RegExp(r'^Dés : [1-6] et [1-6]$')));
    expect(hintOf(tester), startsWith('Touchez le '));
  });
}
