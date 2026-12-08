# 15: Nouvelle session en 3 étapes

**Status:** done
**Blocked by:** 14, 12

- Joueurs → Jeu (grille des jeux affichés + Aléatoire ; jeu impossible grisé avec sa raison) → Règles (derniers choix) → Commencer.
- Après une partie : Revanche, Autre jeu (mêmes joueurs, même ordre), Terminer.
- Test : 501 à deux joueurs récents en 4 touchers au plus ; retour Android ne quitte jamais l'app pendant les étapes.

## Comments

- `SetupScreen` (`lib/setup/setup_screen.dart`) is now the three steps over the same `SetupController` (no fork): 1 Joueurs, 2 Jeu, 3 Règles; `initialStep` opens it on the games for "Autre jeu". One route, the step is state; `PopScope(canPop: step == players)` makes Android back and the app bar arrow step back, and only the first step pops to Jouer, so back never exits the app. The rules form is in `lib/setup/rules_form.dart` (`RulesForm`, `showRules`), the game icons in `lib/ui/game_icons.dart`.
- Controller: `problemFor(kind)` (why the sides cannot play a game; `problem` is that of the game picked), `configOf(kind)`, `playersProblem` (nobody picked, or an empty team: what disables Suivant).
- Tap count (test `test/setup/new_session_flow_test.dart`, first test): from Jouer with the same two players as the last session, 4 touches: Nouvelle session, Suivant, X01, Commencer (players and order are prefilled from the last game, the game card goes straight to the rules, 501 is the rules default). With other players each one picked or unpicked is one more touch; with the own player already picked plus one other, it is 5 (Nouvelle session, the player, Suivant, X01, Commencer). The acceptance counts the first case.
- After a game: Revanche (rematch, same rules, turned order), Autre jeu (same players, same order, step 2; `SessionController.nextSetup` no longer turns the order), Terminer la session. They stay in the existing result panel of the game screen (outlined button for Autre jeu) instead of a modal bottom sheet: the panel already sits where the sheet would and works in landscape. Labels renamed: "Rejouer" is "Revanche", "Partie suivante" is "Autre jeu"; "Lancer la partie" is "Commencer"; the "Règles" button is "Règles du jeu".
- A game the sides cannot play stays on the grid, dimmed (`Opacity` 0.4, semantics disabled); tapping it shows the reason in a snackbar (the existing setup problem texts, now per game). "Aléatoire" does the same with `setupRandomNone`.
- Strings added: `setupStepGame`, `setupStepRules`, `setupStepCount`, `setupNext`, `setupNextNeedPlayer`, `setupLoadRetry`, `setupRandomNone`; removed as unused: `setupTitleNewSession`, `setupTitleNextGame`, `setupTitleNewGame`, `setupGameTitle`, `setupRandomTooltip`.
- Tests: new `test/setup/new_session_flow_test.dart` (4 touches, back through the steps with the system back, the arrow, Suivant disabled with its reason, visible games only, disabled game with its reason, Aléatoire, Autre jeu keeps players and order, Revanche, Terminer). The setup tests were moved to the stepped flow through two harness helpers (`chooseRules`, and `launchGame` using it); `Killer` in `test/ui/large_text_test.dart` now only checks the setup, because with the three players Killer needs the Killer board overflows at twice the text size (found now that the game really starts; belongs to ticket 23).
- Not done: the "Équipes : Aucune" dropdown of the wireframe stays the existing segmented choice, shown from three players.
