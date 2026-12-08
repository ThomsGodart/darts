# Friends read the sessions they played in

Amends ADR 0008, whose rule was "a friend's stats live in the account of whoever's phone they played on; there is no link between accounts". From v1.6, two accounts may be friends, and a session recorded by one goes to the history and stats of each friend who played in it (spec `.scratch/v1.6-comptes-amis/spec-friends.md`, decisions Q2, Q11 to Q15). Server SQL: `.scratch/v1.6-comptes-amis/draft-supabase-friends.sql`, to become `supabase/migrations/20261215000000_friends.sql`.

## Who a friend is

- **On the server.** A `friendships` row per pair (smaller user id first). It comes from a request: B enters A's code, which files a `friend_requests` row; A accepts it (the "Demandes" list in DESIGN.md). Either may end it (`remove_friend`).
- **On a device.** A friend is a catalog player whose id is the friend's **own player id**, so every device and every account names that person the same way in journals. The row carries `friend_account` (the friend's auth user id), set only from the server's friend list (`my_friends()`), never typed. Its name and avatar are the friend's own player's, read from the friend list at each sync; they cannot be edited here.

## The own player is bound on the server

Who may read a session is decided from the player ids in its journal, so the server must know, without trusting the device, which player id is which account. ADR 0008 keeps it in Auth user metadata `player_id`, which a user can set to anything (`updateUser`): someone could put a friend's id there and read the friend's sessions.

- `profiles(user_id, player_id unique)`, written once by `claim_own_player()`, for a player row the caller owns and has not deleted. A player id is bound to one account at most.
- A device claims right after its own player row reached the server (the sync that follows `_ensureOwnPlayer`, `lib/account/account_controller.dart:120`). Friend features need the claim: `my_friend_code()` and `request_friend()` refuse without it. Since a friend's id is only learnt from `my_friends()`, i.e. after both claimed, nobody can claim someone else's id they saw in a journal.
- The metadata stays, for the device (ADR 0008); when both exist and differ, the profile wins and the device rewrites the metadata.
- **The own player's id becomes permanent.** Today it can change: a same-name merge keeps the smaller id (`lib/storage/drift_sync_store.dart:137-156`), and `_ensureOwnPlayer` may adopt another player (`account_controller.dart:133-140`). From v1.6, a merge never takes the own player's id away: the other player merges into it, whatever the order of the ids (every device of the account knows the own id, so they still agree). `profiles.player_id` is never updated.

## Friend codes

- One live code per account: 8 Crockford base32 characters (40 bits), shown `DART-XXXX-XXXX`, in a QR code and a link. Entry is forgiving (case, dashes, the prefix, O for 0, I and L for 1).
- It expires after 7 days; "Nouveau code" draws another and kills the old one. A code is drawn server-side (`gen_random_uuid()` bytes), unique by constraint, retried on collision.
- `request_friend(code)` answers `sent`, `friends`, `already_friends`, `own`, `unknown` or `rate_limited`. Wrong and expired codes give the same `unknown`. **It never returns who owns a code**: the requester learns the friend's name only once accepted. The owner sees the requester's name and avatar (the requester chose to show them by asking).
- Ten wrong codes in an hour block requests for the hour. With 2^40 codes and a few thousand live ones, guessing is out of reach.

## Which sessions a friend gets

- **Rule.** Session S of account A is shared with B when B's own player id is in S's journal (a `game_started` player, or a member of a team) **and** A and B are friends when S is written to the server. A trigger on `sessions` (`share_session`) keeps `session_shares(session_id, user_id, hidden)` up to date on each insert or change of `events`. Virtual opponents and team ids are not UUIDs and are skipped.
- **Teams.** A team session counts for each friend member: the trigger reads the members. Stats already count a member's own visits and a team win for each member (CONTEXT.md, Stats).
- **Read, never write.** A policy lets B select the sessions shared with him; insert, update and delete stay owner-only (`RLS-POLICIES.md`). B may set `hidden` on his own share row and nothing else (column grant).
- **A's changes reach B.** A's corrections rewrite the row, B pulls it like his own. A's deletion is a tombstone (`deleted_at`): the share rows stay so that B pulls it. A correction that removes B from every game removes B's share row; B's device drops the session (below).
- **Unfriending (Q14).** Share rows stay: B keeps reading what was shared, including A's later corrections. New sessions are not shared. The friend's catalog row becomes a local player again (`friend_account` cleared), keeping its id; befriending again links it back with no rewrite.
- **Account deleted.** A's deletion cascades to A's sessions and their shares; B's devices drop those sessions at their next sync. B's deletion removes his shares; A's sessions are untouched.

## How B's devices hold them

- Drift `sessions` gets `owner_account` (null: this device's or this account's own session; otherwise the friend's auth user id) and `hidden`. A session with an owner is **read-only**: never pushed, never resumed, never deleted (the history offers "Masquer" instead), and `dirty` on it only means "hidden flag not pushed yet".
- **Pull.** A's rows come through the same `changesSince` query (RLS adds them); a row whose `owner_id` is not the signed-in account is stored as a friend's session. Its events are always replaced from the server, dirty or not, since only its `hidden` flag is local.
- **Shares.** Each sync also reads the caller's whole `session_shares` list (`session_id, hidden`; a few hundred rows at most). Local friend sessions missing from it are deleted (removal from the journal, A's account deleted); `hidden` is taken when the local one is not dirty. This list, not a cursor, carries hiding: no cursor on a third table, and the cascade cases need it anyway.
- **History and stats** include friend sessions, minus hidden ones (spec-stats.md). They show "Enregistrée par {nom}" from the friend list. Players named in them who are not in B's catalog are not added to it.
- **Signing out** removes them with the account's sessions (they are `in_account`). **Deleting B's account** deletes them, unlike B's own sessions, which stay local (ADR 0008): they are A's data and their share is gone.

## A friend in the catalog

- **Pushed like any player.** A's row for B (`owner_id` A, id = B's own id) goes to A's account, so archiving or `has_played` reach A's other devices. Two accounts may now hold a player with the same id: the server key of `players` becomes `(owner_id, id)`. Without it, A's upsert of B's id would hit B's row and fail on RLS, blocking A's whole sync.
- **Name rules.** The same-name merge of a pull (`drift_sync_store.dart:136-157`) never merges into or away a friend row, nor away the own player; `_ensureOwnPlayer`'s adoption by name skips friend rows (a friend called like the account must not become it). A friend may share a name with a local player (the friend's name is not ours to change); adding or renaming a local player still refuses an active name, friends included. A friend who becomes local again under a name already taken gets the first free suffix ("Bob 2", as `_freeName` does).
- **Order of a sync.** Push (players, own sessions, deletions, hidden flags), then pull: friends first, then players, then sessions, then the share list. Friends first, so that a pulled player row with a friend's id updates the friend row instead of being merged by name.

## Linking an existing player to a friend ("Lier à un ami", Q12)

Only the games played after the link go to the friend; past journals are not rewritten.

- The local player P (id p) is archived and gets `linked_to` = the friend's id. The friend row (id = B's own id) takes its place in pickers. New sessions name B's id, so they are shared; old ones still name p, so the server never shares them. `linked_to` syncs to A's other devices (`players.linked_to`).
- On A's devices, history and stats show P's past games under the friend (ids resolved through `linked_to` for display only). Nothing leaves the device for them.
- **Why not rewrite p into B's id in past journals**, as a merge does (ADR 0008's one exception)? Pushed again, every rewritten session would match the rule above and reach B: exactly what Q12 refuses. Filtering by "session created after the friendship" would need the device's clock to be trusted against the server's. The alias costs one column and a lookup at display time.

## Considered options

- **A `participants uuid[]` column on `sessions`, filled by the device.** No trigger, but the device would decide who reads its rows, and unfriending could not keep old shares apart from new ones. The trigger derives it from the journal and the friendships, server side.
- **Copying the session into B's account.** B's sync would need nothing new, but A's corrections and deletion would need a fan-out job, and copies drift.
- **Friends' names and avatars in a `profiles` table filled by the device.** A second copy of the own player's name. `my_friends()` reads the own player row itself.
- **Friend rows kept out of `players` on the server** (key unchanged). Then archiving a friend would not reach A's other devices, and a friend becoming local again would collide with the friend's own row anyway.
- **One-step friendship (entering a code makes friends).** Simpler, but a guessed or leaked code would show the owner's name and add a stranger without asking. DESIGN.md has the owner accept.

## Consequences

- A friend sees, in a session played together, everyone in it as A typed them (names, scores), but never A's other sessions, players, email or avatar beyond A's own. `docs/release/play-data-safety.md` and `web/privacy.html` must say so (planned section in the former).
- RLS gets one read policy on `sessions` with a subquery on `session_shares` (indexed by its key). A friend's pull is as cheap as before.
- The pull cursor is a server timestamp (ADR 0008). A long transaction can commit a row stamped before a cursor another device already moved past; with friends writing to the same view this becomes likelier. The client should pull from the cursor minus one minute (rows are idempotent).
- `CloudStore` grows: `friends()`, `sharedSessions()`, `setHidden()`, `claimOwnPlayer()`; `CloudSession` gets `ownerId`, `CloudPlayer` its avatar and `linkedTo`. Code, requests and removal go through a separate `FriendsGateway` (`lib/friends/`), with an in-memory version for tests. `InMemoryCloudStore` becomes one server shared by several accounts, so that tests can play Ana and Bob.
- A kept copy of a broadcast share (ADR 0006) and the friend's synced session are two entries in B's history. Accepted for v1.6.
- Friend codes and links need the network; adding a friend offline is not possible (DESIGN.md says so).
