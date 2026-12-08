# 10: Réglages de partie

**Status:** done
**Blocked by:** 09

- Saisie X01 (total / fléchette par fléchette), saisie Cricket (cible / clavier), règles X01 par défaut, suggestions de sortie, vibration (`HapticFeedback`), confirmer avant de finir, côté des boutons, écran toujours allumé ; clés de `SCHEMA.md`.
- Le choix fait pendant une partie ne change pas le réglage.
- Un test par réglage : appliqué sans redémarrer, gardé au redémarrage.

## Comments

- Done. `AppSettings` gains `x01Entry`, `cricketEntry`, `x01StartScore`, `x01OutRule`, `checkoutHints`, `hapticOnThrow`, `keepScreenOn`, `confirmGameEnd`, `inputSide` (exact keys of `SCHEMA.md`, now moved to the current settings section; unknown value means the default). Settings > "Partie" group (keys `x01-entry`, `cricket-entry`, `x01-start-score`, `x01-out-rule`, `checkout-hints`, `haptic-on-throw`, `keep-screen-on`, `confirm-game-end`, `input-side`), placed after Thème.
- `GameScreen` takes `settings` (defaults when null): X01 opens by total or darts per the setting (the in-game switch only changes the visit); `Scoreboard.showCheckout`; haptics `lightImpact` on each dart or total (the existing `heavyImpact` hand-off is silenced too); `keepScreenOn` gates the wakelock; `confirmGameEnd` skips both the end-session and the cancel-game dialogs. `SetupController(settings:)` prefills new X01 and cricket setups; a `from` setup (rematch, next game) keeps its own rules. `GameShell.inputOnLeft` swaps the panes when the game is split in two (landscape or wide); portrait is unchanged. Documented in DESIGN.md.
- Behaviour change: X01 now opens by total (the `SCHEMA.md` default); it used to open dart by dart. Four existing tests that expected darts first now set the store (`dartsEntryStore()` in the harness).
- The settings screen test for version and privacy now scrolls: the new group pushes them down.
