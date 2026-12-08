# 20: Lier, retirer, supprimer le compte

**Status:** done
**Blocked by:** 19

- « Lier à un ami » : l'ancien joueur archivé avec `linked_to` ; anciennes parties montrées sous l'ami sur cet appareil ; seules les nouvelles vont à l'ami.
- Retirer un ami : parties déjà partagées gardées chez lui ; joueur redevient local.
- Suppression du compte : sessions partagées gardées chez les amis, en lecture seule ; message de confirmation qui le dit ; page vie privée.
- Tests.

## Comments

- Done. Link: `PlayerCatalog.link` archives the local player and sets `linked_to` (synced); the history and stats show its past games under the friend (ids resolved at read time, journals untouched). The server decides sharing from the journal alone, so only later games, which name the friend, are shared. Restoring a linked player keeps `linked_to` but it is ignored while the player is active.
- Unfriend: "Retirer" in the friend's menu on Amis, with confirmation; `applyFriends` clears `friend_account` of friends no longer in `my_friends()` (also after their account deletion).
- Follow-up B (ticket 19): the share list is read whole before anything is applied, so a failed read drops nothing; test added (`failShares`). Page size equals the server's `max_rows` (1000), so a short page is the last one.
- Follow-up C: after unfriending, "Partie de {name}" is read from the journal through the setting `friend.player.<account>`.
- Not done: `web/privacy.html` still has no friends section (planned for when friends ship, see `docs/release/play-data-safety.md`).
