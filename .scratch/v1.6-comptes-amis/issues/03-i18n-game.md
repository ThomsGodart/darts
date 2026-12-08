# 03: Textes : écrans de jeu

**Status:** done
**Blocked by:** 01

- `lib/game`, `lib/ui/game_labels.dart`, `lib/ui/game_stats.dart` ; noms anglais : Around the Clock, Powers of Two, Beer Tap, Ludo ; Cricket, Shanghai, Killer inchangés.
- Les tags stockés (ADR 0002) ne changent pas.
- Tests de ces écrans adaptés ; un tableau par jeu affiché en anglais.

## Comments

- Done. 176 keys added to `app_fr.arb` (template, each with an `@key` description) and `app_en.arb`, prefixed `kind…` (game names), `config…` (rules labels), `game…` (screen, dialogs, stats headings, game over), `board…` (boards, keys, spoken labels); `commonYes` joins `common…`. Counts reuse `setupLives`-style plurals (`setupHoles`, `setupRounds`, `setupPieces`, `setupSets`, `setupLegsFirstTo`) or new ICU plurals (`boardStrokes`, `boardMarks`, `gameLength…`, winners `gameWins…` by number of throwers).
- `kindLabel`, `configLabel`, `variantLabel`, `outRuleLabel`, `matchScoreHeading`, `gameStats`, `sessionStats`, `gameOverStats`, `gameLengthLabel`, `killerLivesLabel`, `halveItKeys`, `aroundTheClockKeys` take an `AppLocalizations`; call sites in setup, history and stats updated (only the call). New `matchScoreLine` gives "Manches : Ana 2 · Bob 1". `PersistFailureBanner.message` is gone (the text is `gamePersistFailure`). Stored tags are untouched.
- English names: Tour de l’horloge → Around the Clock, Puissances de deux → Powers of Two, Tireuse à bière → Beer Tap, Petits chevaux → Ludo; Combat stays Combat (no common English darts name). French "manche" is "leg" in a match and X01, "round" in the party games, "inning" in Baseball. Minigolf distances follow the language (4,2 m / 4.2 m).
- Left as is on purpose: darts notation (T20, D16, S4, 25, 50), BUST / OUT / KILLER (same word in both languages, but behind keys), "ml".
- Tests: `test/l10n/english_games_test.dart` (every game name, rules labels, X01, X01 game over, Cricket, Killer, Shanghai, Golf, Beer Tap and Ludo boards in English). Tests pumping a widget of `lib/game` or `lib/ui` in a bare `MaterialApp` now give it the localization delegates.
