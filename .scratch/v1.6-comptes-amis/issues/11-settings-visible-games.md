# 11: Jeux affichés

**Status:** done
**Blocked by:** 09

- Réglage : cases par jeu, tous cochés par défaut, au moins un.
- Le choix du jeu et « Aléatoire » ne proposent que les jeux cochés.
- Tests.

## Comments

- Settings > Partie > « Jeux affichés » opens `VisibleGamesScreen` (one `CheckboxListTile` per `GameKind`; the last ticked one is disabled, with a hint text). `AppSettings.hiddenGames` / `visibleGames` / `setGameVisible`, stored as `hiddenGames` (sorted JSON of names; unknown names ignored; all-hidden or invalid reads as none hidden). SCHEMA.md updated.
- `SetupController.offeredKinds` = shown games + the game the setup was prefilled from (a rematch of a hidden game still works). `randomGameConfig` stays pure and takes `kinds:`; `pickRandom` and `canPickRandom` use only the shown games (the chip is disabled when no shown game fits the sides). A new setup opens on the first shown game if X01 is hidden.
- Fix from ticket 10 review: Back during a game always asks before cancelling (the `confirmGameEnd` setting no longer skips it). The setting now only governs ending the session; label renamed "Confirmer avant de terminer la session" / "Confirm before ending the session". Ticket 10's test was changed accordingly.
