# Accounts sync whole journals through Supabase

**Amended** by [ADR 0012](0012-friends-read-the-sessions-they-played-in.md) (planned v1.6): friends, the own player bound on the server, and the server key of `players`.

A person may create an account (email and password, or Google) to keep their history and statistics across devices. The account is optional: the app stays local-first, plays offline, and works the same without one. Accounts use **Supabase Auth**, already the backend for sharing, and the data sits in two Postgres tables protected by row-level security on `auth.uid()`.

An account owns its players: the player catalog of a device signed in to it becomes the account's catalog, synced to its other devices. A friend's stats live in the account of whoever's phone they played on; there is no link between accounts.

## How data syncs

- **Identity.** Sessions and players get a UUID (`uid`), generated on the device. A player's id in a journal is that UUID, so the same player has the same id on every device of an account and stats add up. Migration 5 gives existing players a UUID and rewrites their id in stored journals.
- **A session is one row.** The server keeps each session's whole journal as one JSON array (`sessions.events`), not one row per event: a journal is a few hundred events, a session is played on one device, and the unit of sync is the session.
- **Dirty flags.** A local session or player that changed since it was last pushed is marked `dirty`. A sync pushes dirty rows, then pulls the rows changed on the server since the last pull (`updated_at` set by the server).
- **Conflicts.** A session is played on one device, so a conflict means two devices edited the same row. A row still dirty locally is not overwritten by a pull: it is pushed and wins. Players match by name: a pulled player whose name is the one of an active local player with another id absorbs it, and the journals that named the local id are rewritten.
- **Deletions** are tombstones: `deleted_at` on the server, a local `sync_deletions` row until it is pushed.
- **When.** At startup when signed in, right after signing in, when the app goes to the background, and on demand from the account screen.

## The account's own player

An account has one player who is the person signed in. Its id is kept in the account itself (Supabase user metadata `player_id`), so every device of the account knows it without a new table. On sign-in, a device adopts its player of the same name as the account (Google's name, or the part of the email before the @), or makes one. A device that has not received that player yet, with the account out of reach, waits rather than make a second one. The own player is listed first, picked for a new session, renamed from the account screen, and cannot be removed.

## The welcome screen

Signed out, the app opens on signing in or creating an account, with "Jouer hors ligne" under it. Playing offline is remembered; signing out or deleting the account asks again.

## Signing in, out, and deleting

- **Only games played signed in.** A device records when it signed in to the account (`sync.since.<account>`). It pushes the sessions started since then, and marks them, like the ones it pulls, as the account's (`sessions.in_account`). Games played before signing in stay on the device only (decided 2026-12-07; it replaced uploading the whole local history). Players all go to the account: it owns them.
- **Signing out** pushes what is left, then removes the account's sessions and every player from the device: they stay in the account. Games played without the account stay on the device. If the push fails, the person chooses between waiting and losing the unsynced changes.
- **Deleting the account** (`delete_my_account()`, required by both stores) removes the user and, by cascade, every row on the server. The device keeps its local copy, now local-only.

## Considered options

- **better-auth.** A TypeScript library: it needs a Node or Bun server to host, its own database, a hand-written Dart client and a sync API. Supabase already gives sign-in from Flutter, Postgres and row-level security with no server to run.
- **One server row per event.** Mirrors the local table, but undo deletes the last event and sync would have to track holes; a session row is replaced whole.
- **Accounts required.** Simpler model, but the app would stop working offline before the first sign-in, and store reviewers would need a test account.
- **A player is an account.** A friend's games would land in their own account, but it needs invites, links between accounts and data shared across them.

## Consequences

- A journal past roughly 10,000 events would make a large row; nothing played comes near.
- The same session open on two devices of one account (sharing to yourself) is two sessions in the history.
- Google sign-in runs natively on Android and iOS, by redirect on the web, and is not offered on desktop builds: email works everywhere.
- Email confirmation and password reset links open the web app, which handles them.

## Amended 2026-12-08: no merge by name

Players are no longer merged by name when two devices of an account pull each other's players (see ADR 0012, amended the same day): two players of the same name stay two, and the journals are never rewritten for it. Adoption of the own player by name now needs the name to be unambiguous: exactly one non-friend active player has it, otherwise a new own player is made.

