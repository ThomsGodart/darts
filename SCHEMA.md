# Schéma : darts

> État au 2026-12-07, d'après le dépôt. Sources de vérité : `lib/storage/app_database.dart` (Drift), `supabase/migrations/` et `supabase/config.toml`.

## Vue d'ensemble

| Où | Technologie | Contenu | Persistant |
|---|---|---|---|
| Appareil (fichier `darts`) | SQLite via Drift, `schemaVersion = 6` | Sessions, journal d'événements, joueurs, réglages, suppressions à synchroniser | Oui |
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

Le fichier SQLite s'appelle `darts`. Sur le web, il passe par un worker WebAssembly placé dans `web/` (voir README).

## Tables Supabase (`public`)

Migration : `supabase/migrations/20261207000000_accounts.sql`.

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
- La migration Supabase n'a pas encore été appliquée au projet distant : `supabase db push` (ticket `.scratch/accounts/issues/05-console-setup.md`).
