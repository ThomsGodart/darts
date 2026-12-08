# 06: Base locale v7 et synchro des avatars

**Status:** done
**Blocked by:** 05

- Drift v7 selon `MIGRATIONS.md` (section v1.6) : toutes les colonnes prévues (`players` : avatar_icon, avatar_color, friend_account, linked_to ; `sessions` : owner_account, hidden, drapeau « d'un ami ») ; ajoutées aussi dans le bloc 5.
- `Player` porte l'avatar ; `CloudPlayer` et `SupabaseCloudStore` l'envoient et le reçoivent (colonnes serveur : migration du ticket 16 ; d'ici là, `InMemoryCloudStore`).
- Tests de migration depuis v1, v4, v5, v6 ; synchro d'un avatar entre deux appareils.

## Comments

- Drift v7 done: columns `players.avatar_icon`, `avatar_color`, `friend_account`, `linked_to`; `sessions.from_friend`, `owner_account`, `hidden`. Added in the v5 block (with `from >= 2` for players) and in a `from >= 5 && from < 7` block. Migration tests from v1, v2, v3, v4, v5, v6.
- `Player.avatarIcon/avatarColor` (not in equality, not in journals, ADR 0013); `PlayerCatalog.setAvatar(player, {icon, color})` validates `^[a-z_]{1,32}$` and marks the player dirty. The palette allowlist stays with ticket 07.
- `CloudPlayer` carries the avatar; `SupabaseCloudStore` sends `avatar_icon`/`avatar_color` only when a pushed player has one, and maps PGRST204 (unknown column) to `CloudNotReady`. Reads tolerate missing keys. Not tested against a real server (migration of ticket 16 not applied).
