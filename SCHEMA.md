# Schéma : darts

> État au commit `cde9629` (branche v1.6), d'après le dépôt. Sources de vérité : `lib/storage/app_database.dart` (Drift), `supabase/migrations/` et `supabase/config.toml`.

## Vue d'ensemble

| Où | Technologie | Contenu | Persistant |
|---|---|---|---|
| Appareil (fichier `darts`) | SQLite via Drift, `schemaVersion = 7` | Sessions, journal d'événements, joueurs, réglages, suppressions à synchroniser | Oui |
| Supabase, tables | Postgres, RLS | Joueurs et sessions des comptes (facultatifs) | Oui |
| Supabase, Auth | Supabase Auth | Comptes : email + mot de passe, ou Google | Oui |
| Supabase, Realtime | Diffusion (*broadcast*) | Messages de partage d'une session en direct | Non |

Synchronisation entre l'appareil et le compte : [docs/adr/0008](docs/adr/0008-accounts-sync-whole-journals-through-supabase.md).

## Base locale (Drift)

| Table | Clé | Rôle |
|---|---|---|
| `sessions` | `id` (auto-incrément) ; `uid` unique | Une session de jeu, créée à l'ouverture |
| `session_events` | `(session_id, seq)` | Journal de la session : un événement par ligne, dans l'ordre |
| `players` | `id` (auto-incrément) ; `uid` unique | Catalogue des joueurs, avec archivage et indicateur « a déjà joué » |
| `settings` | `key` | Réglages, une ligne par clé ; aussi le curseur de synchro `sync.cursor.<compte>` |
| `sync_deletions` | `uid` | Session ou joueur supprimé ici, en attente d'être signalé au compte |

`sessions` et `players` portent aussi `dirty` : modifié depuis le dernier envoi au compte. `sessions.in_account` : session du compte connecté (envoyée ou reçue) ; une partie jouée avant la connexion reste sur l’appareil. Réglage `sync.since.<compte>` : instant de connexion de l’appareil au compte. Index uniques : `sessions_uid`, `players_uid`.

Colonnes de la v7 (v1.6) : toutes servent (avatars, amis, sessions d'amis, « Lier à un ami »).

| Table | Colonne | Type | Rôle |
|---|---|---|---|
| `players` | `avatar_icon` | texte, nul | Id d'icône (`dart`, `target`…) ; nul : tirée de l'id du joueur. Synchronisé avec le compte |
| `players` | `avatar_color` | texte, nul | Id de couleur (`red`, `teal`…) ; nul : tirée de l'id. Synchronisé avec le compte |
| `players` | `friend_account` | texte, nul | Id du compte de l'ami (Supabase Auth) : ce joueur est un ami ; posé par la liste d'amis du serveur, jamais saisi |
| `players` | `linked_to` | texte, nul | « Lier à un ami » : les anciennes parties de ce joueur (archivé) s'affichent sous l'ami dont c'est l'id |
| `sessions` | `from_friend` | booléen, défaut `false` | Session enregistrée par un ami (propriétaire différent du compte connecté, nul compris) : lecture seule, jamais envoyée, reprise ni supprimée d'ici ; `in_account` vrai, donc retirée à la déconnexion ; son journal est toujours celui du serveur ; retirée de l'appareil quand elle n'est plus dans la liste de partage |
| `sessions` | `owner_account` | texte, nul | Id du compte de l'ami qui l'a enregistrée ; nul pour mes sessions, et une fois le compte de l'ami supprimé |
| `sessions` | `hidden` | booléen, défaut `false` | Session d'un ami masquée par moi (historique et stats), sur tous mes appareils (reprise de la liste de partage) ; pour une session d'ami, `dirty` vrai veut dire seulement « `hidden` pas encore envoyé » |

L'avatar n'entre jamais dans un journal : le catalogue le porte (ADR 0013).

### Réglages (`settings`)

Une ligne par clé ; clés stockées, jamais renommées. Une valeur inconnue vaut le défaut. Les réglages restent sur l'appareil, jamais sur le compte. Autres clés : `portraitLock`, `playsOffline`, `statsHiddenPlayers`, `sync.cursor.<compte>`, `sync.since.<compte>`, `friend.player.<compte>` (l'id du joueur propre d'un ancien ami, posé quand l'ami quitte la liste : ses sessions gardées s'intitulent encore « Partie de Bob »).

| Clé | Valeurs stockées | Défaut (clé absente) |
|---|---|---|
| `locale` | `system`, `fr`, `en` | `system` |
| `themeMode` | `dark`, `light`, `system` | `dark` |
| `x01Entry` | `total`, `darts` : saisie d'une volée X01 à l'ouverture ; le choix fait en partie ne le change pas | `total` |
| `cricketEntry` | `CricketInput.name` : `board`, `keypad` ; sert aux nouvelles parties, une revanche garde sa configuration | `board` |
| `x01StartScore` | `301`, `501`, `701` ; préremplit une nouvelle partie X01, pas une revanche | `501` |
| `x01OutRule` | `OutRule.name` : `straight`, `double` (le réglage n'offre pas `master`) | `double` |
| `checkoutHints` | `true` / `false` | `true` |
| `hapticOnThrow` | `true` / `false` | `true` |
| `keepScreenOn` | `true` / `false` | `true` |
| `confirmGameEnd` | `true` / `false` | `true` |
| `boardEntry` | `true` / `false` : la saisie « Cible » (toucher une cible dessinée) est proposée dans le choix de saisie en partie ; ne touche pas le Cricket sur la cible (`cricketEntry`) | `false` |
| `inputSide` | `right`, `left` | `right` |
| `hiddenGames` | JSON : liste triée de noms de `GameKind` (ADR 0002) cachés ; seuls les jeux non cachés sont proposés par le choix du jeu et « Aléatoire » ; une revanche garde son jeu même caché | `[]` (tous affichés) |

Le fichier SQLite s'appelle `darts`. Sur le web, il passe par un worker WebAssembly placé dans `web/` (voir README).

## Tables Supabase (`public`)

Migration : `supabase/migrations/20261207000000_accounts.sql` (appliquée). Les tables ci-dessous sont décrites **avant** la migration des amis : celle-ci change la clé de `players` en `(owner_id, id)`, rend `sessions.owner_id` nullable et ajoute des colonnes et des tables (voir « Avatars, amis, sessions partagées »).

### `players`

| Colonne | Type | Contrainte |
|---|---|---|
| `id` | `uuid` | clé primaire (le `uid` local) |
| `owner_id` | `uuid` | `auth.users(id)`, `on delete cascade`, défaut `auth.uid()` |
| `name` | `text` | 1 à 100 caractères |
| `archived` | `boolean` | défaut `false` |
| `has_played` | `boolean` | défaut `false` |
| `deleted_at` | `timestamptz` | nul sauf suppression |
| `updated_at` | `timestamptz` | posé par le trigger `touch_row` |

### `sessions`

| Colonne | Type | Contrainte |
|---|---|---|
| `id` | `uuid` | clé primaire (le `uid` local) |
| `owner_id` | `uuid` | `auth.users(id)`, `on delete cascade`, défaut `auth.uid()` |
| `created_at` | `timestamptz` | création de la session sur l'appareil |
| `events` | `jsonb` | tableau `[{type, payload, recordedAt}]` : le journal entier |
| `deleted_at` | `timestamptz` | nul sauf suppression ; `events` vidé |
| `updated_at` | `timestamptz` | posé par le trigger `touch_row` |

Index : `(owner_id, updated_at)` sur chaque table. Fonctions : `touch_row()` (trigger, garde aussi `owner_id`), `delete_my_account()` (RPC).

## Diffusion Realtime (Supabase)

| Élément | Valeur |
|---|---|
| Canal | `darts-share:<code>` (code de partage) |
| Évènement | `share` |
| Persistance | Aucune : message relayé, pas écrit |
| Authentification | Aucune |

Source : `lib/share/supabase_share_transport.dart`.

## Points d'attention

- Migrations : [MIGRATIONS.md](MIGRATIONS.md). Modèle : [DATA-MODEL.md](DATA-MODEL.md). Accès : [RLS-POLICIES.md](RLS-POLICIES.md).
- La migration des comptes est appliquée au projet distant (confirmé par le propriétaire, 2026-12-08). Celle des amis (`20261215000000_friends.sql`) ne l'est pas : ticket `.scratch/v1.6-comptes-amis/issues/17-human-apply-migration.md`.

## Avatars, amis, sessions partagées (v1.6) : migration écrite, pas encore appliquée

> **Écrite et relue (ticket 16), pas encore appliquée au projet distant** (ticket 17) : `supabase/migrations/20261215000000_friends.sql`. Le client (avatars, clé `(owner_id, id)`, amis, sessions d'amis, « Lier à un ami ») l'utilise déjà et répond « serveur pas prêt » tant qu'elle manque. Décisions : [ADR 0012](docs/adr/0012-friends-read-the-sessions-they-played-in.md), [ADR 0013](docs/adr/0013-avatars-are-ids-on-players.md).

### Base locale

Les colonnes de la v7 sont décrites plus haut (« Base locale (Drift) »).

Le réglage `hiddenGames` (jeux cachés) est livré : voir « Base locale (Drift) > Réglages ». Il ne peut pas contenir tous les jeux (refusé par `AppSettings`).

### Supabase (`public`)

`players`, colonnes ajoutées : `avatar_icon text`, `avatar_color text` (format `^[a-z_]{1,32}$`), `linked_to uuid`. **Clé primaire : `(owner_id, id)`** au lieu de `id` : un ami est une ligne dans le catalogue de chaque compte qui l'a, sous le même id.

`sessions` : `owner_id` devient **nullable**, clé étrangère `on delete set null` (au lieu de `cascade` ; ajoutée `not valid`, validée par la dernière instruction de la migration) : une session partagée avec des amis survit à la suppression du compte de son propriétaire, sans propriétaire, en lecture seule pour tous. `touch_row()` ne remet plus l'ancien propriétaire quand une mise à jour le vide.

| Table | Clé | Colonnes | Rôle |
|---|---|---|---|
| `profiles` | `user_id` | `player_id uuid` unique, `created_at` ; clé étrangère `(user_id, player_id)` → `players (owner_id, id)`, **sans cascade** (la ligne liée ne peut pas être supprimée pour de bon) | Joueur propre du compte, lié côté serveur, une fois pour toutes ; les comptes existants sont liés par la migration (joueur nommé par leur métadonnée) |
| `friend_codes` | `user_id` | `code text` unique (8 caractères base32 de Crockford), `created_at` | Code d'ami du compte, permanent ; remplacé par « Changer de code » |
| `friend_requests` | `(from_user, to_user)` | `created_at` | Demande d'amitié en attente |
| `friendships` | `(user_low, user_high)` | `created_at` ; `user_low < user_high` | Une amitié, une ligne par paire |
| `friend_code_attempts` | — (pas de clé primaire) | `user_id`, `at` | Un enregistrement par code faux saisi **et** par demande envoyée, pour freiner les essais (10 par heure). Les lignes de plus d'un jour de l'appelant sont supprimées à chacun de ses appels de `request_friend` ; elles partent aussi avec le compte (cascade) |
| `session_shares` | `(session_id, user_id)` | `hidden boolean`, `created_at` | Session partagée avec un ami qui y joue |

Toutes les clés `user_id`, `from_user`, `to_user`, `user_low`, `user_high` référencent `auth.users(id)` avec `on delete cascade` ; `session_shares.session_id` référence `sessions(id)` avec `on delete cascade`.

Index : `friend_requests (to_user)`, `friendships (user_high)`, `friend_code_attempts (user_id, at)`, `session_shares_user (user_id, session_id)`, `sessions_updated (updated_at)` (la synchro lit « changé depuis » sur les sessions du compte et celles partagées avec lui).

Fonctions : `session_player_ids(jsonb)` (ids des personnes d'un journal), trigger `share_session()` (`after insert or update of events, deleted_at` sur `sessions`), trigger `drop_orphan_session()` (`after delete` sur `session_shares` : supprime une session sans propriétaire que plus personne ne lit), `touch_row()` et `delete_my_account()` remplacées, `new_friend_code()`, et l'API : `claim_own_player`, `my_friend_code`, `rotate_friend_code`, `request_friend`, `my_friend_requests`, `answer_friend_request`, `remove_friend`, `my_friends`.
