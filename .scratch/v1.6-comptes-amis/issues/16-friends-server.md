# 16: Amis : serveur

**Status:** done
**Blocked by:** 06

- `supabase/migrations/<date>_friends.sql` depuis `draft-supabase-friends.sql` (relu, inchangé sauf correction nécessaire, notée).
- `InMemoryCloudStore` multi-comptes qui imite partages, RLS et suppression de compte, pour les tests Ana/Bob.
- Joueur propre : `claim_own_player` ; jamais changé ensuite ; une fusion par nom se fait vers lui ; l'adoption par nom ignore les amis.
- Ne pas appliquer la migration au projet (ticket 17).

## Comments

- Migration `supabase/migrations/20261215000000_friends.sql` = the draft, read line by line against RLS-POLICIES.md and replayed with the accounts migration in PGlite (Postgres in WASM, Supabase roles and `auth.uid()` stubbed): `.scratch/v1.6-comptes-amis/friends-sql-check.mjs`, 103 checks pass (RLS on, no policy and no grant on the friend tables, anon refused, column grant on `hidden`, rate limit, rotated code, shares from journals incl. teams and bots, tombstones, unfriend, account deletion keeps shared sessions ownerless and drops them with the last reader, `touch_row` owner fix). Not run on the hosted project.
- Changes against the draft: (1) header comment says migration, not draft; (2) `claim_own_player` catches `unique_violation` and raises the same "not your player" as for a row that is not the caller's, so the error does not tell that an id is bound to an account. Nothing else.
- `InMemoryServer` / `InMemoryCloudStore` (`lib/sync/in_memory_server.dart`; `InMemoryCloudStore()` alone is the old single-account store): owner-scoped rows, `(owner, id)` players, claim, codes (forgiving entry, rate limit, rotation), requests, friendships, shares from journals, hidden per share, ownerless sessions after deletion. `CloudStore` grew `claimOwnPlayer`, `friends`, `sharedSessions`, `setHidden`; `CloudSession.ownerId`, `CloudPlayer.linkedTo`; `CloudRefused`. Supabase side implemented (RPC, `session_shares`), not tested against a server.
- `SupabaseCloudStore`: players upsert with `owner_id` and `onConflict: 'owner_id,id'` (needs the migration; `42P10` is told as `CloudNotReady`).
- Own player: `AccountController` passes the own id to every pull (`SyncEngine.run(ownPlayerId:)`, `SyncLocal.applyPlayers(ownPlayerId:)`), claims it on the first sync after the one that created it, once per run, errors only logged. `DriftSyncStore`: the own player is never replaced by a merge (the other merges into it), friend rows are neither merged into nor away. `DriftPlayerCatalog` now sets `Player.isFriend` from `friend_account`, so adoption by name skips friends.
- Not done here (other tickets): `FriendsGateway` and the screens (18), pulling friends' sessions into Drift, `friends()`/`sharedSessions()` use in the sync (19), link, unfriend, deletion UI (20). The "profile wins over the metadata" rule needs a function that returns the own profile; the draft has none, so the metadata stays the device's source for now.
