# 18: Code d'ami, demandes, écran Amis

**Status:** done
**Blocked by:** 16

- Code permanent `DART-XXXX-XXXX` ; « Changer de code » dans le menu ; copier ; QR (`qr_flutter`) et lien vers l'app web.
- Ajouter un ami par code ; demandes à accepter ou refuser ; liste des amis ; états vide, hors ligne, code inconnu (sans dire à qui).
- Un ami accepté apparaît dans les joueurs avec son nom et son avatar.
- Tests avec le cloud multi-comptes.

## Comments

- `lib/friends/`: `FriendsGateway` (code, change code, request by code, requests, answer, friends) with `SupabaseFriendsGateway` (RPCs; PGRST202/42883 told as `CloudNotReady` through `SupabaseCloudStore.guarded`; P0001 as `CloudRefused` = own player not bound yet) and `InMemoryFriendsGateway` over `InMemoryServer`; `FriendsScreen`; `friend_code.dart` (display, link, `?friend=` parsing, `?ami=` also read since ADR 0012 wrote it). `AccountController.friends` is optional: no gateway, no Amis row.
- Friends reach the catalog through the sync: `SyncEngine.run` calls `CloudStore.friends()` then `SyncLocal.applyFriends` (before the players pull, ADR 0012). `DriftSyncStore.applyFriends` updates the row whose uid is the friend's own player id (name, avatar, `friend_account`), else inserts it (not dirty, not pushed). The Amis screen runs a sync on opening and after accepting or after a request that turned into a friendship. A row later changed here (archived) is pushed like any player, keyed (owner, id), so never as the friend's own row.
- `qr_flutter` 4.1.0. Share link: no share package in pubspec, so "Copier le lien" only. The QR carries `https://thomsgodart.github.io/darts/?friend=CODE`.
- Tests: `test/friends/` (friend_code 3, friends_sync 4 on two Drift devices Ana and Bob, friends_screen 14, friends_account 2).
- Left for ticket 20: "Retirer", clearing `friend_account` of a friend gone from the list. `web/` handling of `?friend=` is the same app (Flutter web), nothing separate. `docs/release/play-data-safety.md`: nothing new against the planned section.
