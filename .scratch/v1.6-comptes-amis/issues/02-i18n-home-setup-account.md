# 02: Textes : accueil, joueurs, réglages, compte

**Status:** done
**Blocked by:** 01

- `lib/home`, `lib/setup`, `lib/settings`, `lib/account`, `lib/app.dart`, `lib/session_launcher.dart` : chaque texte visible vers l'ARB, en français et en anglais.
- Tests de ces écrans : par `Key` ou texte généré ; un test par écran en anglais.

## Comments

- Done. 151 keys added to `app_fr.arb` (template, each with an `@key` description) and `app_en.arb`, prefixed `common…`, `home…`, `setup…`, `settings…`, `welcome…`, `account…`. Counts use ICU plurals (`setupLives`, `setupRounds`, `setupHoles`, `setupPieces`, `setupDoubles`, `setupSets`, `setupTeamCount`); sentences with a name, an email or a game use placeholders.
- Domain code stays free of Flutter: `SetupController.loadError` (a French sentence) became `loadFailed` (bool); `AccountUser.suggestedName` returns null instead of `'Moi'`, and `AccountController.ownNameFallback` (set by `app.dart` from `accountFallbackName`) names the own player; the account screens keep an `AccountProblem` / `PlayerNameProblem` / notice kind in their state and turn it into text when built, so a language change reaches a message already shown. `accountProblemText` now takes the `AppLocalizations`.
- Left in French on purpose: `assets/privacy_fr.txt` (the privacy policy, a document; settings load it whatever the language). An English version needs the owner's wording. Texts coming from `lib/ui` (`kindLabel`, `configLabel`, `gameRules`, `FullscreenButton`, `PersistFailureBanner`) and from `lib/history`, `lib/stats`, `lib/share` belong to tickets 03 to 05.
- Tests: `screenApp(home, locale:)` in the harness for a screen pumped alone; `test/l10n/english_screens_test.dart` pumps home, setup, settings, account and welcome in English.
