# 13: Écran Joueurs

**Status:** done
**Blocked by:** 12

- Réglages > Joueurs : sélection multiple, « Retirer (n) » ; jamais joué : supprimé ; a joué : archivé ; section Archivés avec Restaurer ; soi sans case.
- Synchro de l'archivage et de la restauration.
- Tests.

## Comments

- Added `PlayerCatalog.restore` (ArgumentError when an active player has the name), in memory and Drift (marks dirty; sync pushes `archived` already; sync test with two devices).
- Friends are not selectable (hint) until ticket 20 does unfriending; the own player has no box.
- `SessionLauncher.catalog` getter and an optional `catalog` on `AccountMenuButton` and `SettingsScreen` carry the catalog to Réglages > Joueurs.
