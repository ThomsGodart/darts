# 12: Joueurs : les bons d'abord

**Status:** done
**Blocked by:** 08

- Ordre : soi, amis, joueurs des 30 derniers jours (récent d'abord) ; le reste sous « Autres joueurs (n) » ; recherche dès 8 joueurs.
- Tests avec 40 joueurs.

## Comments

- Done. Setup list: own player, "Amis", "Récents" (played in the last 30 days, newest first, from the session history through `SessionLauncher.lastPlayedAt()`), then "Autres joueurs (n)" folded; search field from 8 players (case and accent insensitive). Headers only when a section is not empty. The fold only exists when something sits above it; below 8 players, or with no own/friend/recent, the others are a plain list.
- A picked player in the folded section stays listed above the fold while it is closed (no auto-expand).
- Friends: `Player.isFriend` (lib/session/player.dart), set by the catalog. `InMemoryPlayerCatalog.setFriend` sets it (tests). `DriftPlayerCatalog` (lib/storage, out of scope here) does not set it yet: for ticket 18, it must build players with `isFriend: friendAccount != null`. Until then the Amis section is empty on a real device.
