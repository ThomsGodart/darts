# Friends read the sessions they played in

Amends ADR 0008, whose rule was "a friend's stats live in the account of whoever's phone they played on; there is no link between accounts". From v1.6, two accounts may be friends, and a session recorded by one goes to the history and stats of each friend who played in it (spec `.scratch/v1.6-comptes-amis/spec-friends.md`, decisions Q2, Q11 to Q15). Server SQL: `.scratch/v1.6-comptes-amis/draft-supabase-friends.sql`, to become `supabase/migrations/20261215000000_friends.sql`.

## Who a friend is

- **On the server.** A `friendships` row per pair (smaller user id first). It comes from a request: B enters A's code, which files a `friend_requests` row; A accepts it (the "Demandes" list in DESIGN.md). Either may end it (`remove_friend`).
- **On a device.** A friend is a catalog player whose id is the friend's **own player id**, so every device and every account names that person the same way in journals. The row carries `friend_account` (the friend's auth user id), set only from the server's friend list (`my_friends()`), never typed. Its name and avatar are the friend's own player's, read from the friend list at each sync; they cannot be edited here.

## The own player is bound on the server

Who may read a session is decided from the player ids in its journal, so the server must know, without trusting the device, which player id is which account. ADR 0008 keeps it in Auth user metadata `player_id`, which a user can set to anything (`updateUser`): someone could put a friend's id there and read the friend's sessions.

- `profiles(user_id, player_id unique)`, written once by `claim_own_player()`, for a player row the caller owns and has not deleted. A player id is bound to one account at most. The foreign key to `players` does not cascade: the bound row cannot be hard-deleted (devices only set `deleted_at`), so an account cannot drop its profile and claim a second id.
- **An id another account holds a row of is refused** (review of 2026-12-08, M1): it is someone in that account's games, maybe one of its local players, seen in a shared journal; claiming it would share that account's sessions with the claimer. Checked against the client: friend rows enter a catalog only after the friend claimed (`my_friends()` needs a profile), and keeping a joined session (`SessionLauncher.keep`) gives its people local ids, so an honest first claim is not refused. Cost: someone who knows an unbound id (seen in a live share's journal) can hold a row of it first and block that person's claim, without reading anything. Accounts made before the migration are bound by the migration itself, from their metadata, before anyone can do this; new accounts claim at their first sync. Also refused: an account re-created after a deletion on a device that kept the old own player, when a former friend's account still holds that id. Follow-up for the client: on "not your player", give the own player a fresh id.
- A device claims right after its own player row reached the server (the sync that follows `_ensureOwnPlayer`, `lib/account/account_controller.dart:120`). Friend features need the claim: `my_friend_code()` and `request_friend()` refuse without it. Since a friend's id is only learnt from `my_friends()`, i.e. after both claimed, nobody can claim someone else's id they saw in a journal.
- The metadata stays, for the device (ADR 0008); when both exist and differ, the profile wins and the device rewrites the metadata.
- **The own player's id becomes permanent.** Today it can change: a same-name merge keeps the smaller id (`lib/storage/drift_sync_store.dart:137-156`), and `_ensureOwnPlayer` may adopt another player (`account_controller.dart:133-140`). From v1.6, a merge never takes the own player's id away: the other player merges into it, whatever the order of the ids (every device of the account knows the own id, so they still agree). `profiles.player_id` is never updated.

## Friend codes

- One code per account, **permanent**: 8 Crockford base32 characters (40 bits), shown `DART-XXXX-XXXX`, with a QR code (drawn with `qr_flutter`, display only, approved 2026-12-08) and a link. Entry is forgiving (case, dashes, the prefix, O for 0, I and L for 1).
- It does not expire. "Changer de code", tucked in the Amis screen's menu, draws another for a code that leaked; the old one stops working at once. A code is drawn server-side (`gen_random_uuid()` bytes), unique by constraint, retried on collision.
- **No in-app scanner and no app links in v1.6.** The QR code and the link carry `https://thomsgodart.github.io/darts/?ami=XXXXXXXX`: scanned with the phone's camera or opened, they open the **web app**, which handles the code like the app. In the app, the friend types the code (ADR 0014). Direct App Links / universal links come later, with the custom domain (`.scratch/infra-migration/spec.md`).
- `request_friend(code)` answers `sent`, `friends`, `already_friends`, `own`, `unknown` or `rate_limited`. A wrong code and a replaced one give the same `unknown`. **It never returns who owns a code**: the requester learns the friend's name only once accepted. The owner sees the requester's name and avatar (the requester chose to show them by asking).
- Ten attempts in an hour block requests for the hour; wrong codes and sent requests count together, so a refused request cannot be re-sent without limit. With 2^40 codes and a few thousand in use, guessing is out of reach, permanent codes included. Each request still needs the owner's acceptance.

## Which sessions a friend gets

- **Rule.** Session S of account A is shared with B when B's own player id is in S's journal (a `game_started` player, or a member of a team) **and** A and B are friends when S is written to the server. A trigger on `sessions` (`share_session`) keeps `session_shares(session_id, user_id, hidden)` up to date on each insert or change of `events`. Virtual opponents and team ids are not UUIDs and are skipped; a malformed event names nobody (lax jsonpath), so it never blocks the session's writes.
- **When it is evaluated.** Only when a write changes `events` or `deleted_at`: a device re-pushing the same journal changes nothing. So a session saved **before** the friendship, or before the friend's claim, is shared at its next change of `events` only, not by the friendship itself.
- **Teams.** A team session counts for each friend member: the trigger reads the members. Stats already count a member's own visits and a team win for each member (CONTEXT.md, Stats).
- **Read, never write.** A policy lets B select the sessions shared with him; insert, update and delete stay owner-only (`RLS-POLICIES.md`). B may set `hidden` on his own share row and nothing else (column grant).
- **A's changes reach B.** A's corrections rewrite the row, B pulls it like his own. A's deletion is a tombstone (`deleted_at`): the share rows stay so that B pulls it. A correction that removes B from every game removes B's share row; B's device drops the session (below).
- **Unfriending (Q14).** Share rows stay: B keeps reading what was shared, including A's later corrections. New sessions are not shared. The friend's catalog row becomes a local player again (`friend_account` cleared), keeping its id; befriending again links it back with no rewrite.
- **A's account deleted (owner's decision, 2026-12-08).** A's sessions shared with friends **stay readable by those friends, on the server**: the foreign key sets `sessions.owner_id` to null instead of cascading, so the session has no owner, matches no write policy, and is read-only for everyone; it stays readable through its existing `session_shares` rows, and B gets it again on a new device. `delete_my_account()` first deletes A's sessions that no friend reads (a shared tombstone stays, so that friends pull the deletion; it goes with its last share); A's players, profile, code, requests and friendships go by cascade. The journal still holds A's name as typed and A's scores: the privacy page says so, and the delete-account confirmation should too. An ownerless session whose last reader deletes their account is deleted (trigger `drop_orphan_session`). `touch_row` no longer restores `owner_id` when an update clears it, else the foreign key's `set null` would be undone and the deletion would fail.
- **B's account deleted.** B's shares go by cascade; A's sessions are untouched.

## How B's devices hold them

- Drift `sessions` gets `from_friend` (a friend recorded it: **read-only**), `owner_account` (that friend's auth user id; null once their account is deleted, or for my own sessions) and `hidden`. A friend's session is never pushed, never resumed, never deleted (the history offers "Masquer" instead), and `dirty` on it only means "hidden flag not pushed yet".
- **Pull.** A's rows come through the same `changesSince` query (RLS adds them); a row whose `owner_id` is not the signed-in account, **null included**, is stored as a friend's session. Its events are always replaced from the server, dirty or not, since only its `hidden` flag is local. An ownerless row clears `owner_account` and keeps `from_friend`.
- **Shares.** Each sync also reads the caller's whole `session_shares` list (`session_id, hidden`; a few hundred rows at most). Local friend sessions missing from it are deleted (removal from the journal, the session deleted). A session whose owner deleted their account keeps its share row, so it is **not** dropped. `hidden` is taken when the local one is not dirty. This list, not a cursor, carries hiding: no cursor on a third table, and the cascade cases need it anyway.
- **History and stats** include friend sessions, minus hidden ones (spec-stats.md). They show "Enregistrée par {nom}" from the friend list, or the recording player's name from the journal once the friend is gone. Players named in them who are not in B's catalog are not added to it.
- **Signing out** removes them with the account's sessions (they are `in_account`). **Deleting B's account** deletes them from B's device, unlike B's own sessions, which stay local (ADR 0008): they are A's data and B's share is gone.

## A friend in the catalog

- **Pushed like any player.** A's row for B (`owner_id` A, id = B's own id) goes to A's account, so archiving or `has_played` reach A's other devices. Two accounts may now hold a player with the same id: the server key of `players` becomes `(owner_id, id)`. Without it, A's upsert of B's id would hit B's row and fail on RLS, blocking A's whole sync.
- **Name rules.** The same-name merge of a pull (`drift_sync_store.dart:136-157`) never merges into or away a friend row, nor away the own player; `_ensureOwnPlayer`'s adoption by name skips friend rows (a friend called like the account must not become it). A friend may share a name with a local player (the friend's name is not ours to change); adding or renaming a local player still refuses an active name, friends included. A friend who becomes local again under a name already taken gets the first free suffix ("Bob 2", as `_freeName` does).
- **Order of a sync.** Push (players, own sessions, deletions, hidden flags), then pull: friends first, then players, then sessions, then the share list. Friends first, so that a pulled player row with a friend's id updates the friend row instead of being merged by name.

## Linking an existing player to a friend ("Lier à un ami", Q12)

Only the games played after the link go to the friend; past journals are not rewritten.

- The local player P (id p) is archived and gets `linked_to` = the friend's id. The friend row (id = B's own id) takes its place in pickers. New sessions name B's id, so they are shared; old ones still name p, so the server never shares them. `linked_to` syncs to A's other devices (`players.linked_to`).
- On A's devices, history and stats show P's past games together with the friend's new ones, under the friend (ids resolved through `linked_to` for display only; confirmed 2026-12-08). Nothing leaves the device for them.
- **Why not rewrite p into B's id in past journals**, as a merge does (ADR 0008's one exception)? Pushed again, every rewritten session would match the rule above and reach B: exactly what Q12 refuses. Filtering by "session created after the friendship" would need the device's clock to be trusted against the server's. The alias costs one column and a lookup at display time.

## Considered options

- **A `participants uuid[]` column on `sessions`, filled by the device.** No trigger, but the device would decide who reads its rows, and unfriending could not keep old shares apart from new ones. The trigger derives it from the journal and the friendships, server side.
- **Copying the session into B's account.** B's sync would need nothing new, but A's corrections and deletion would need a fan-out job, and copies drift.
- **Deleting a shared session with its owner's account** (cascade). Simplest and the strictest erasure, but B would lose games he played. The owner chose to keep them for the friends.
- **Friends' names and avatars in a `profiles` table filled by the device.** A second copy of the own player's name. `my_friends()` reads the own player row itself.
- **Friend rows kept out of `players` on the server** (key unchanged). Then archiving a friend would not reach A's other devices, and a friend becoming local again would collide with the friend's own row anyway.
- **One-step friendship (entering a code makes friends).** Simpler, but a guessed or leaked code would show the owner's name and add a stranger without asking. DESIGN.md has the owner accept.

## Consequences

- A friend sees, in a session played together, everyone in it as A typed them (names, scores), but never A's other sessions, players, email or avatar beyond A's own. After A deletes the account, the friend keeps those sessions, A's name as typed included. `docs/release/play-data-safety.md` and `web/privacy.html` must say so (planned section in the former).
- RLS gets one read policy on `sessions` with a subquery on `session_shares` (indexed by its key). A friend's pull is as cheap as before.
- The pull cursor is a server timestamp (ADR 0008). A long transaction can commit a row stamped before a cursor another device already moved past; with friends writing to the same view this becomes likelier. **Decided:** the client pulls from the cursor minus one minute (rows are idempotent).
- `CloudStore` grows: `friends()`, `sharedSessions()`, `setHidden()`, `claimOwnPlayer()`; `CloudSession` gets `ownerId` (nullable), `CloudPlayer` its avatar and `linkedTo`. Code, requests and removal go through a separate `FriendsGateway` (`lib/friends/`), with an in-memory version for tests. `InMemoryCloudStore` becomes one server shared by several accounts, so that tests can play Ana and Bob.
- A kept copy of a broadcast share (ADR 0006) and the friend's synced session are two entries in B's history. Accepted for v1.6.
- Friend codes need the network; adding a friend offline is not possible (DESIGN.md says so).

## Amended 2026-12-08: names may repeat

Owner decision: two players, local, friend or own, may have the same name. The refusal of an active name (add, rename, restore, link, rename of the own player) is gone, and so is the same-name merge of a pull: two "Bob" from two devices stay two players, and ids alone decide who is who. Consequences for the rules above:

- The own player's id still never changes. It no longer needs protecting from a merge, since nothing merges.
- Adoption by name (`_ensureOwnPlayer`) takes a player only when exactly one non-friend active player has the account's name; with two or more it makes a new own player rather than guess. A friend is still never adopted.
- A former friend keeps its name, whoever else has it: the "Bob 2" suffix is gone. A joined session's kept copy (ADR 0006) adds a new guest player under the same name as given.
- An empty name is still refused. `SyncLocal.applyPlayers(ownPlayerId:)` is still passed but no longer used.
- Cost: two players of one name look alike in lists; the avatar tells them apart, and a friend shows its account badge in the player pick.

