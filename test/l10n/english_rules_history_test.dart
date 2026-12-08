import 'dart:math';

import 'package:darts_points_counter/l10n/app_localizations_en.dart';
import 'package:darts_points_counter/l10n/app_localizations_fr.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:darts_points_counter/session_controller.dart';
import 'package:darts_points_counter/share/session_share.dart';
import 'package:darts_points_counter/share/share_dialogs.dart';
import 'package:darts_points_counter/share/share_transport.dart';
import 'package:darts_points_counter/ui/average_label.dart';
import 'package:darts_points_counter/ui/game_labels.dart';
import 'package:darts_points_counter/ui/game_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_test_harness.dart';
import 'english_screens_test.dart' show expectOnly;

/// Words no English rule may contain, and the letters only French has.
const _french = [
  'fléchette',
  'volée',
  'joueur',
  'manche',
  'gagne',
  'numéro',
  'cible',
  'partie',
];
final _accents = RegExp('[àâçéèêëîïôùûü]');

void expectNoFrench(String text, {String? reason}) {
  final lower = text.toLowerCase();
  for (final word in _french) {
    expect(lower, isNot(contains(word)), reason: '$reason: $text');
  }
  expect(lower, isNot(contains(_accents)), reason: '$reason: $text');
}

const _ana = Player(id: 'ana', name: 'Ana');
const _bob = Player(id: 'bob', name: 'Bob');
const _cat = Player(id: 'cat', name: 'Cat');

/// A screen with one button opening what [open] shows, in English.
Widget _opener(Future<void> Function(BuildContext) open) => screenApp(
  Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  ),
  locale: 'en',
);

Future<void> _storeSessions(AppStorage storage) async {
  final players = await InMemoryPlayerCatalog(storage.players).active();
  final repository = InMemorySessionRepository(storage.sessions);
  (await repository.create())
    ..startGame(players, config: const X01Config(startScore: 40))
    ..submitVisitTotal(40, dartsAtCheckout: 1)
    ..endSession();
  (await repository.create())
    ..startGame(players, config: const X01Config(startScore: 101))
    ..endSession();
}

void main() {
  final english = AppLocalizationsEn();
  final french = AppLocalizationsFr();

  group('rules', () {
    final configs = <GameConfig>[
      for (final kind in GameKind.values) defaultConfigOf(kind),
      const X01Config(outRule: OutRule.straight),
      const X01Config(outRule: OutRule.master, doubleIn: true),
      const X01Config(legsToWin: 3),
      const X01Config(legsToWin: 3, setsToWin: 2),
      const CricketConfig(variant: CricketVariant.cutThroat),
      const KillerConfig(doublesToKiller: 3),
      const AroundTheClockConfig(finishOnBull: false),
      const ShanghaiConfig(instantShanghai: false),
    ];

    test('every game and variant has English rules, with no French', () {
      for (final config in configs) {
        final rules = gameRules(config, english);
        final name = '${config.kind.name} $config';
        expect(rules, isNotEmpty, reason: name);
        // Same statements as in French.
        expect(rules.length, gameRules(config, french).length, reason: name);
        for (final rule in rules) {
          expect(rule, endsWith('.'), reason: name);
          expectNoFrench(rule, reason: name);
        }
      }
    });

    test('the English rules keep the numbers and examples', () {
      String all(GameConfig config) => gameRules(config, english).join(' ');

      expect(all(const X01Config(startScore: 701)), contains('701'));
      expect(all(const X01Config()), contains('a double 20'));
      expect(
        all(const X01Config(outRule: OutRule.master)),
        contains('a treble 19 finishes'),
      );
      expect(
        all(const X01Config(legsToWin: 3, setsToWin: 2)),
        contains('first to 3 legs wins the set'),
      );
      expect(all(const GolfConfig(holes: 18)), contains('18 holes'));
      expect(
        all(const ShanghaiConfig(length: ShanghaiLength.fourteenToTwenty)),
        contains('from 14 to 20'),
      );
      expect(all(const KillerConfig(lives: 5)), contains('5 lives'));
      expect(all(const BeerTapConfig()), contains('spills 40 ml'));
    });

    testWidgets('the rules dialog of every game opens in English', (
      tester,
    ) async {
      await pumpApp(
        tester,
        await AppStorage.withPlayers(['Joueur 1', 'Joueur 2', 'Joueur 3']),
        locale: 'en',
      );
      await tester.tap(find.text('New session'));
      await tester.pumpAndSettle();
      for (final name in ['Joueur 1', 'Joueur 2', 'Joueur 3']) {
        await tester.tap(find.widgetWithText(CheckboxListTile, name));
        await tester.pump();
      }
      await tester.tap(find.byKey(const Key('setup-next')));
      await tester.pumpAndSettle();

      for (final kind in GameKind.values) {
        if (kind == GameKind.football) {
          // Football is played by two: one player steps out.
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(CheckboxListTile, 'Joueur 3'));
          await tester.pump();
          await tester.tap(find.byKey(const Key('setup-next')));
          await tester.pumpAndSettle();
        }
        await tapInSetup(tester, kindLabel(kind, english));
        await tester.tap(find.byKey(const Key('rules-button')));
        await tester.pumpAndSettle();

        final dialog = find.byKey(const Key('rules-dialog'));
        expect(dialog, findsOneWidget, reason: kind.name);
        expect(
          find.descendant(of: dialog, matching: find.textContaining('Rules')),
          findsOneWidget,
          reason: kind.name,
        );
        final texts = find.descendant(of: dialog, matching: find.byType(Text));
        expect(texts.evaluate().length, greaterThan(4), reason: kind.name);
        for (final element in texts.evaluate()) {
          expectNoFrench(
            (element.widget as Text).data ?? '',
            reason: kind.name,
          );
        }
        await tester.tap(find.text('Got it'));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });
  });

  group('history', () {
    testWidgets('the list and a session detail speak English', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      await _storeSessions(storage);
      await pumpApp(tester, storage, locale: 'en');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      expectOnly(
        ['History', 'Joueur 1, Joueur 2 · 1 game'],
        ['Historique', 'Joueur 1, Joueur 2 · 1 partie'],
      );
      // "Sat, Oct 3, 2026 · 9:05 PM": the English way, not "sam. 03/10/2026".
      expect(
        find.textContaining(
          RegExp(
            r'^[A-Z][a-z]{2}, [A-Z][a-z]{2} \d{1,2}, \d{4} · \d{1,2}:\d{2} [AP]M$',
          ),
        ),
        findsNWidgets(2),
      );

      // The newest session: a game left unfinished.
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      expectOnly(
        ['Game 1 · 101 Double-out', 'Not finished'],
        ['Partie 1 · 101 Double-out', 'Non terminée'],
      );
      expect(find.byTooltip('Delete the session'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // The oldest: a winner, its length, the session stats.
      await tester.tap(find.byType(ListTile).last);
      await tester.pumpAndSettle();
      expectOnly(
        [
          'Game 1 · 40 Double-out',
          'Winner: Joueur 1 · 1 visit · 1 dart',
          'Session stats',
        ],
        ['Vainqueur', 'Stats de la session'],
      );

      await tester.tap(find.byTooltip('Delete the session'));
      await tester.pumpAndSettle();
      expectOnly(
        [
          'Delete this session?',
          'Its games will be erased for good.',
          'Cancel',
          'Delete',
        ],
        ['Supprimer cette session ?', 'Annuler'],
      );
    });

    testWidgets('deleting from the list asks in English', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      await _storeSessions(storage);
      await pumpApp(tester, storage, locale: 'en');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(ListTile).last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Its games will be erased for good.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('history-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear everything'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'The 2 sessions in the history and their statistics',
        ),
        findsOneWidget,
      );
    });

    testWidgets('an empty history speaks English', (tester) async {
      await pumpApp(tester, AppStorage(), locale: 'en');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expectOnly(['No sessions yet'], ['Aucune session pour l’instant']);
    });
  });

  group('stats', () {
    testWidgets('the stats screen speaks English', (tester) async {
      final storage = await AppStorage.withTwoPlayers();
      await _storeSessions(storage);
      await pumpApp(tester, storage, locale: 'en');
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();

      expectOnly(
        [
          'Statistics',
          'All time',
          '24 h',
          '7 d',
          '30 d',
          'Games finished',
          'Wins',
          'Average',
          'First 9 average',
          'Best visit',
          'Checkout',
          'Best checkout',
          'Shortest leg',
          'Darts per leg won',
          'Darts thrown',
          '1 (100%)',
          '1 darts',
        ],
        [
          'Statistiques',
          'Global',
          '7 j',
          'Parties terminées',
          'Victoires',
          'Moyenne',
          'Meilleure volée',
        ],
      );

      await tester.tap(find.byKey(const Key('stats-players')));
      await tester.pumpAndSettle();
      expectOnly(
        ['Players shown', 'Uncheck all', 'Done'],
        ['Joueurs affichés', 'Tout décocher', 'Valider'],
      );
    });

    testWidgets('cricket stats and the empty states speak English', (
      tester,
    ) async {
      final storage = await AppStorage.withTwoPlayers();
      final players = await InMemoryPlayerCatalog(storage.players).active();
      (await InMemorySessionRepository(storage.sessions).create())
        ..startGame(players, config: const CricketConfig())
        ..throwDart(const Dart.treble(20))
        ..endVisit()
        ..endSession();
      await pumpApp(tester, storage, locale: 'en');
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();

      expectOnly(
        [
          'MPR',
          'Best round',
          '5+ marks',
          '7+ marks',
          '9 marks',
          'Rounds per game',
          'Shortest game',
          'Points per game',
          'Bulls',
          'Rounds played',
        ],
        ['Meilleur round', '5 marques et +', 'Partie la plus courte'],
      );
      await tester.tap(find.text('7 d'));
      await tester.pumpAndSettle();
      expect(find.text('No games for this choice'), findsNothing);
    });

    testWidgets('nothing played yet', (tester) async {
      await pumpApp(tester, AppStorage(), locale: 'en');
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expectOnly(
        ['No games played yet'],
        ['Aucune partie jouée pour l’instant'],
      );
    });
  });

  group('numbers and dates', () {
    test('an average has a comma in French and a dot in English', () {
      expect(averageLabel(45.2, french), '45,2');
      expect(averageLabel(45.2, english), '45.2');
      expect(averageLabel(60, french), '60,0');
      expect(averageLabel(null, french), '–');
      expect(averageLabel(null, english), '–');
      expect(mprLabel(3, french), '3,00');
      expect(mprLabel(3, english), '3.00');
      expect(mprLabel(2.456, english), '2.46');
      expect(mprLabel(null, english), '–');
    });

    test('percentages and counts follow the language', () {
      expect(french.statsPercent(60), '60 %');
      expect(english.statsPercent(60), '60%');
      expect(french.statsMarksValue(1), '1 marque');
      expect(english.statsMarksValue(1), '1 mark');
      expect(english.statsMarksValue(7), '7 marks');
      expect(english.shareJoined(1), '1 device has joined');
      expect(english.shareJoined(3), '3 devices have joined');
      expect(french.shareJoined(3), '3 appareils ont rejoint');
    });

    testWidgets('a decimal average shows with the language\'s separator', (
      tester,
    ) async {
      Future<void> openStats(String locale, String statsLabel) async {
        final storage = await AppStorage.withTwoPlayers();
        final players = await InMemoryPlayerCatalog(storage.players).active();
        (await InMemorySessionRepository(storage.sessions).create())
          ..startGame(players, config: const X01Config(startScore: 101))
          ..submitVisitTotal(101, dartsAtCheckout: 3)
          ..endSession();
        await pumpApp(tester, storage, locale: locale);
        await tester.tap(find.text(statsLabel));
        await tester.pumpAndSettle();
      }

      await openStats('fr', 'Stats');
      expect(find.text('101,0'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
      await openStats('en', 'Stats');
      expect(find.text('101.0'), findsWidgets);
    });
  });

  group('share dialogs', () {
    testWidgets('the share dialog speaks English', (tester) async {
      final hub = InMemoryShareHub();
      final controller = SessionController(Session(InMemoryJournal()))
        ..startGame([_ana, _bob]);
      final share = SessionShare(
        hub.transport(),
        controller,
        random: Random(7),
      );
      await tester.pumpWidget(
        _opener((context) => showShareDialog(context, share)),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expectOnly(
        [
          'Shared session',
          'Input on this phone only',
          'The other phones only display.',
          'Stop sharing',
          'Close',
        ],
        [
          'Session partagée',
          'Saisie sur ce téléphone seulement',
          'Arrêter le partage',
          'Fermer',
        ],
      );
      expect(
        find.textContaining('It shows the game, and can enter scores too.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('share-lock-input')));
      await tester.pumpAndSettle();
      expect(find.textContaining('and can enter scores too'), findsNothing);
      expect(find.textContaining('“Join a session”'), findsOneWidget);
    });

    testWidgets('the join dialog speaks English and tells why it failed', (
      tester,
    ) async {
      Object? failure = Exception('no such code');
      await tester.pumpWidget(
        _opener((context) async {
          await showJoinDialog(context, (code) async => throw failure!);
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expectOnly(
        ['Join a session', 'Code', 'Cancel', 'Join'],
        ['Rejoindre une session', 'Annuler', 'Rejoindre'],
      );
      expect(
        find.textContaining('The code is shown on the phone sharing'),
        findsOneWidget,
      );

      Future<void> tryJoin(String error) async {
        await tester.enterText(find.byKey(const Key('join-code')), '123456');
        await tester.pump();
        await tester.tap(find.widgetWithText(FilledButton, 'Join'));
        await tester.pumpAndSettle();
        expect(find.text(error), findsOneWidget);
      }

      await tryJoin('No shared session under this code.');
      failure = const ShareUnreachable();
      await tryJoin('Could not connect. Check the network.');
      failure = const IncompatibleShare();
      await tryJoin(
        'One of the phones runs a different version of the app: update it on both.',
      );
    });

    testWidgets('the keep dialog speaks English', (tester) async {
      await tester.pumpWidget(
        _opener((context) async {
          await showKeepDialog(context, (
            people: [
              (shared: _ana, match: _ana),
              (shared: _bob, match: _ana),
              (shared: _cat, match: null),
            ],
            known: [_ana],
            endsOpenSession: true,
          ));
        }),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expectOnly(
        [
          'Keep this session?',
          'It is added to the history and statistics of this phone. Who is who?',
          'Two people cannot be the same player.',
          'The current session on this phone will be ended: it goes into the history.',
          'Do not keep',
          'Keep',
        ],
        ['Garder cette session ?', 'Ne pas garder', 'Garder'],
      );
      expect(find.text('New player'), findsOneWidget);
    });
  });
}
