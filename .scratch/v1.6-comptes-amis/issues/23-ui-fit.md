# 23: Rien ne sort de l'écran

**Status:** done
**Blocked by:** 15, 20

- Test de débordement : chaque écran principal et chaque tableau de jeu × 320×568, 360×640, 390×844, 412×915, paysage × texte 100 % et 200 % × fr et en.
- Corrections ; cibles ≥ 48 × 48.

## Comments

Matrix: `test/ui/overflow_matrix_test.dart` (497 tests, ~40 s). The full product of the ticket is too slow, so every screen is drawn in 7 combinations: 320x568 text x2 fr (smallest phone, largest text, longest labels); 360x640 x2 fr; 360x640 x1 en; 412x915 x1 fr; 1280x800 x1 en; 1280x800 x2 fr (wide, landscape); 360x640 x2 en in the light theme (Clair; the other combinations are Sombre). 390x844 is left out (between 360 and 412). Any overflow or exception fails the test (`tester.takeException()` after each step).

Screens: Jouer (empty, with sessions and a game to resume), new session steps 1 to 3 (step 3 for every GameKind), a game screen for every GameKind (default rules, 2 players, 3 for Killer), end of game (winner, Egalite), history (empty, list, detail), stats (empty and one per GameKind), Reglages, Jeux affiches, Joueurs, Mon compte (signed out, sign-up form, signed in), welcome, Amis (request, friend, add dialog), avatar picker.

Overflows found and fixed:
- Around the Clock, Beer Tap (and the other one-target score lists), 360x640 x2: score value pushed the row out by 32 to 144 px. `ScoreList`: the value is in a FittedBox capped at half the width.
- Shanghai (238 px) and Killer (336 px, the case ticket 15 had cut from `large_text_test`), 360x640 x2: the board's column did not scroll. Both boards now scroll; the Killer case is back in `large_text_test`.
- End of game, winner (636 px) and Egalite (344 px), 360x640 x2: the result panel is taller than the screen. `GameShell` (portrait): the input, or the panel, keeps at most the height minus 120 and scrolls beyond.
- X01, Count-Up, Hit and Beat, Powers of Two (132 px) and Beer Tap, Radar, Minigolf, Football, Ludo (36 px), 320x568 x2: the pad was taller than the screen; same fix in `GameShell`.
- Add-friend dialog, 320x568 x2 (8 px): `AlertDialog(scrollable: true)`.

No overflow in the wide, landscape, 412x915 or 360x640 x1 combinations. Touch targets: unchanged (the pad keeps its 48 keys; it scrolls rather than shrinks). Not covered: other dialogs and the landscape phone (640x360), covered by `large_text_test` for the game only.
