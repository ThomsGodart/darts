# 14: Barre du bas et écran Jouer

**Status:** done
**Blocked by:** 08, 11

- `MainShell` : `NavigationBar` Jouer / Historique / Stats, `IndexedStack` (ADR 0014), cachée pendant une partie.
- Jouer selon DESIGN.md (session en cours, Nouvelle session, dernières sessions, états vide et chargement).
- Retour Android selon DESIGN.md.
- Tests.

## Comments

- `MainShell` (`lib/shell/main_shell.dart`): `NavigationBar` + `IndexedStack`, `PopScope` (`canPop` only on Jouer). Games and other routes are pushed over it, which hides the bar. A `DataRefresh` notifier (`lib/shell/data_refresh.dart`) makes the three tabs read their data again on a tab change and after a game, keeping scroll and filters.
- Jouer follows DESIGN.md; the new-session button still opens today's setup screen (ticket 15). The resume card lists players and games count (the wireframe's "manche 3" is not shown); the last sessions show date, players and games count (no game name or trophy yet). Joining a shared session stays a text button under the new-session button.
- Without an account the settings gear stays on Jouer only; History and Stats show no menu then, as before.
- Strings: `navPlay`, `navHistory`, `navStats`, `homeResumeCardTitle`, `homeFirstLaunch`, `homeLastSessions` added; `homeResume` is now "Reprendre"; `homeHistory`, `homeStats`, `homeNothingToResume` removed.
- Tests: `test/shell/main_shell_test.dart`; home, history, stats, l10n and large-text tests updated to the bar.
