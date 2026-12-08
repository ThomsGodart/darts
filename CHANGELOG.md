# Changelog

## Unreleased

- Stats fixes (ticket 22, review E1 to E4): the Cricket MPR (and the 5, 7, 9 mark rounds) of the stats screen leaves out marks on a number everyone closed, like the end of a game (`CricketScore.roundMarks`, read from the journal, nothing migrated); Golf, Minigolf, Count-Up, Beer tap, Radar and Shanghai show a chip per length (holes, rounds, numbers) and never mix them (`StatsQuery.format`, `gameFormat`); a tie on the best score in Golf, Shanghai, Halve-It, Count-Up and Bob's 27 is a shared win for every tied side (`winnersOf`), with an "Égalité" end screen and "Victoire partagée : ..." in the session detail; a bust counts the darts thrown dart by dart and three by total (rule kept, now tested and written in `CONTEXT.md`). Friends' sessions: a friend's journal never renames my player in the stats, and the kept copy of a shared game is not counted next to the friend's own session of it. E5 kept as is.
- Link, unfriend, account deletion (ticket 20): Settings > Joueurs, a local player's menu "Lier à un ami" archives them and links them (`players.linked_to`, synced) to a friend: their past games show under the friend on the account's devices (journals untouched), only later games name the friend and are shared. Amis: "Retirer" in each friend's menu, after a confirmation (`remove_friend`); the next sync turns the friend into a local player again (a taken name gets "Bob 2"), the sessions already shared stay on both sides, and a friend's session still reads "Partie de Bob" from the journal (setting `friend.player.<account>`). The delete-account confirmation says that sessions shared with friends stay visible to them. The share list is only applied once it was read whole (a failed read drops nothing, tested).
- Friends' sessions in the sync (ticket 19): a session an account does not own (a friend's, or ownerless once its owner deleted the account) is pulled as read-only (`from_friend`, `owner_account`): never pushed, never resumed (`latest()` and the open-session check skip it), never deleted (`delete` refuses it; "Tout effacer" leaves it), and always replaced from the server. Each sync also reads the share list: a friend's session no longer in it leaves the device, and its hidden flag follows the account. History and the last sessions of Jouer show it as "Partie de {nom}" ("Compte supprimé" when its owner is gone); its detail has "Masquer" instead of delete, and so does a long press, with "Annuler" in the snackbar. "Sessions masquées (n)" at the bottom of the history lists them with "Afficher". Hiding is local and pushed at the next sync (kept while offline). Hidden sessions leave the stats; the others count for the player they name. Signing out removes them, and so does losing the account. `SyncLocal.applySessions` takes the account id; new `applyShares`, `LocalChanges.hidden`, `SessionRepository.hiddenSessions` and `setHidden`.
- Friends, codes and requests (needs the friends migration, ticket 17): "Mon compte > Amis" shows your permanent code `DART-XXXX-XXXX` (copy, a QR code, "Copier le lien"), "Ajouter un ami" (type a code), the requests waiting with Refuser and Accepter, and "Vos amis". A wrong or replaced code says "Code inconnu" and never whose it was; ten wrong codes block the hour. "Changer de code" (menu of the screen) asks first; the old code stops working. Offline the actions are disabled with a message; a server without the migration says it is not ready. An accepted friend (either side) is brought into the device's players by the sync, under the friend's own player id, with the name and avatar they chose (`friend_account` set, so "Amis" of the setup lists them); it is pushed, if ever changed here, under your account only. The web app opened from `?friend=CODE` offers that code once signed in; on mobile the code is typed (no app links in v1.6, no scanner, no share sheet: the link is copied). New dependency `qr_flutter` (display only). `FriendsGateway` (`lib/friends/`) has a Supabase and an in-memory version; `SyncLocal.applyFriends` runs before the players are pulled. "Retirer" a friend is ticket 20.

- New session in three steps (`SetupScreen`): 1 Joueurs (the sections, adding a player, the virtual opponent, teams, throwing order, and "Suivant (n)" disabled with its reason under it), 2 Jeu (a grid of the games shown in the settings plus "Aléatoire"; a game the players cannot play is dimmed and says why when tapped), 3 Règles (the rules of the game, as last chosen, with "Règles du jeu" and "Commencer"). Android back steps back (3 to 2 to 1) and only from step 1 leaves to Jouer, so it never exits the app during the steps. The rules form moved to `lib/setup/rules_form.dart`, the game icons to `lib/ui/game_icons.dart`. 501 with the same two players as last time: 4 touches from Jouer (Nouvelle session, Suivant, X01, Commencer).
- After a game: "Revanche" (same rules, the turned order), "Autre jeu" (same players in the same order, opens on step 2) and "Terminer la session"; "Rejouer" and "Partie suivante" are renamed, and "Autre jeu" no longer turns the throwing order. A load failure of the players now offers "Réessayer".

- Settings > Joueurs: a list with a box per player; ticking some shows a bottom bar "Retirer (n)" and, after a confirmation, a player who never played is deleted and one who played is archived (their games stay in history and stats). The "Archivés (n)" section is folded and offers "Restaurer" (refused with a message when an active player has the name by then). The own player and account friends have no box (a hint says why: removing a friend is not unfriending). `PlayerCatalog.restore` is new; archiving and restoring sync to the account's other devices.

- Bottom bar: Jouer, Historique and Stats under a `NavigationBar` (`MainShell`, each destination keeps its scroll and filters), hidden during a game. Android back goes from Historique or Stats to Jouer, and from Jouer leaves the app. Jouer shows "Bonjour {name}", a card for the session left open with "Reprendre", a full-width "Nouvelle session" button and the last three sessions (tap opens the detail); before anything was played it says "Vos parties apparaîtront ici", and while loading it shows a skeleton of the card. The History and Statistics buttons of the home are gone; the lists are read again on each tab change and after a game.

- Friends, server side (not applied to the hosted project yet, ticket 17): migration `20261215000000_friends.sql` (friend codes with "change code", requests, friendships, sessions shared with the friends who played them, read-only for them, kept ownerless for them when the owner deletes the account, avatars and `linked_to` on players keyed `(owner_id, id)`). The account's own player is bound on the server once (`claim_own_player`, called by the sync that follows its creation) and a same-name merge never replaces its id; adopting a player by name skips friends. Until the migration is applied, player pushes report "server not ready". Tests get a multi-account in-memory server (`InMemoryServer`).

- Setup, players: yourself first, then "Amis" (account friends), then "Récents" (played in the last 30 days, latest first); everyone else is folded under "Autres joueurs (n)", with a search (case and accents ignored) from 8 players. A player picked among the others stays in sight when the section is folded. Empty sections show no heading. Friends need the device catalog to carry the friend account (ticket 18); until then "Amis" stays empty.

- Settings > Partie > "Jeux affichés": a box per game, all ticked by default, at least one (the last ticked box is disabled). The setup offers only the ticked games and "Aléatoire" draws only among them, among those the picked players can play; a rematch or next game keeps its own game even if hidden. Stored as the hidden set (`hiddenGames`), so a game added later shows up. Pressing Back during a game now always asks before cancelling it; "Confirmer avant de terminer la session" (renamed) only governs ending the session.

- Settings > Partie: score entry for X01 (by total, the default, or dart by dart; the switch in the game does not change it) and for cricket (board or keypad, for new games), default X01 rules (301, 501 or 701; straight or double out) that fill a new setup but not a rematch, checkout suggestions, vibration on each dart or visit (`HapticFeedback`), keep the screen on, confirm before ending a game or a session, and the side of the buttons (right or left: in a split landscape game the input moves to the left). Each applies at once and is kept on the device; an unknown stored value means the default. X01 now opens by total unless the setting says dart by dart.

- Account in the top bar: an avatar at the top right of home, history and stats opens a menu (Mon compte, Réglages, Se déconnecter; signed out: Se connecter, Réglages), so signing out takes two taps, still asking when changes were not sent. Home greets "Bonjour {name}". "Mon compte" shows a 72 avatar and the name, each with its edit, the email, the sync line with Réessayer on failure, sign out and, apart, delete. After every sign-up, whatever the server answers, the same notice is shown and it never reveals whether the address has an account. "Mot de passe oublié ?" sits right under the password.

- Avatars: every player is drawn as a coloured circle with an icon (10 colours, 12 icons, the dart painted) in the setup list and on the scoreboard. "Avatar…" in a player's menu, and a button by the own player on the account screen, open a picker with a preview. Until chosen, an avatar comes from the player's id, the same on every device.

- Settings has a "Thème" choice (Sombre, Clair, Système), applied at once; Sombre stays the default. The light theme has its own scoreboard colours, held to the same contrast tests as the dark one.

- Local database v7 and avatars on players: players keep an avatar (icon and colour ids, none meaning the default) that syncs between an account's devices; the columns for friends and their sessions are added, unused yet. Until the server has the friends migration, pushing a chosen avatar reports "server not ready".

- Back from Google on the web, the app waits for the sign-in to finish on a slow connection instead of opening without the account.
- A sync no longer misses a change saved on the server just after a later one.
- Deleting the account can no longer leave this device's games counted as an account's, should the app stop halfway.

- The app is available in French and English. A guard test (`test/l10n/no_hardcoded_text_test.dart`) fails on any user-visible text left in `lib/` outside the ARB files; the privacy policy shown in Settings follows the language (`assets/privacy_en.txt`).
- Rules, history, stats and sharing are translated: the full rules of every game with their examples, the session list and detail, the stats tables and the share, join and keep dialogs, in French and English (ADR 0011). Dates and averages follow the language (comma in French, dot in English).

- Game screens are translated: boards, keys, dialogs, game over, stats headings and game names, in French and English (ADR 0011). English names: Around the Clock, Powers of Two, Beer Tap, Ludo; stored game tags do not change.

- Home, setup, settings, account and welcome screens are translated: every text of these screens is in `lib/l10n/*.arb` in French and English, with plurals and placeholders (ADR 0011). The account's own player falls back to "Me" or "Moi" by language.

- The interface speaks French or English: it follows the phone (French, otherwise English), and Settings has a "Langue" choice (Système, Français, English) applied at once. Texts live in `lib/l10n/*.arb` (gen-l10n, ADR 0011); only the language setting and the app title are moved so far.

- Only the games played while signed in go to the account; games played before stay on the device, and signing out keeps them.
- A sync no longer rewrites every journal the account sends back, and no longer holds the database for the whole pull.

- Signed out, the app opens on signing in or creating an account, with "Jouer hors ligne" under it.
- An account has its own player: listed first, picked for a new session, renamed from the account screen, never removed.
- Sync and account requests give up after a time limit, and a server without the accounts' tables is said plainly.

- New games: Minigolf, Football, Warlord, Petits chevaux.
- New game: Radar. "Aléatoire" in the setup picks a game and rules the players can play.
- New games: Hit and Beat, Puissances de deux, Tireuse à bière, Combat, with their rules, end-of-game stats and history stats. Virtual opponents play Hit and Beat and Puissances de deux.

- Optional accounts (email and password, or Google on Android, iOS and web) keep history and statistics across devices. The first sign-in uploads what the device played; signing out empties the device; the account can be deleted from the app. Local database migration 5 gives sessions and players universal ids.

- Fixed: a shared change that keeps a negative number of events is ignored instead of throwing.
- Fixed: the home menu scrolls, and the input pad stops growing past 1.3 times the text size, so a small phone or large text no longer overflows.
- Framework labels and menus are in French (back tooltip, text selection, dates).
- iOS: bundle id `com.godart.darts`, display name `Darts`, privacy manifest.
- Web: privacy page, link previews, sitemap.
- CI on pull requests: format, analysis, tests, secret scan, Android bundle build.
- Store listings: ten games, English version, App Store draft, submission checklist.

## 1.0.0

First Android release (see `docs/release/android-1.0.0.md`).
