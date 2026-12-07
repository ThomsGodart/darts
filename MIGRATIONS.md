# Migrations : darts

> État au 2026-12-07.

## Base locale (Drift, fichier `darts`)

`schemaVersion` est **6**. Les migrations sont écrites dans `onUpgrade` de `lib/storage/app_database.dart` ; chacune est testée dans `test/storage/migration_test.dart`.

| Version | Changement | Détail |
|---|---|---|
| 1 | Schéma initial | Tables `sessions` et `session_events`. Le schéma exact de la v1 n'est pas dans le code actuel : il a été remplacé par la v3 |
| 2 | Ajout de `players` | `createTable(players)` |
| 3 | Renommage du domaine « soirée » en « session » | `soirees` → `sessions` ; `soiree_events` → `session_events` ; colonne `soiree_id` → `session_id` ; type d'événement `soiree_ended` → `session_ended` |
| 4 | Ajout de `settings` | `createTable(settings)` |
| 5 | Identifiants universels, pour les comptes | Colonnes `uid` et `dirty` sur `sessions` et `players` ; table `sync_deletions` ; un UUID par session et par joueur ; dans les journaux, l'id de chaque joueur du catalogue devient son UUID (équipes comprises) ; index uniques `sessions_uid`, `players_uid` |
| 6 | Seules les parties jouées connecté vont au compte | Colonne `in_account` sur `sessions` (ajoutée dès le bloc 5 pour une base plus ancienne, car la lecture des sessions lit toutes les colonnes) ; vraie pour les sessions déjà envoyées d'un appareil qui a synchronisé |

### Procédure pour une nouvelle migration

1. Modifier la table dans `app_database.dart`.
2. Incrémenter `schemaVersion` (passer à 7).
3. Ajouter un bloc `if (from < 7) { ... }` dans `onUpgrade`, qui transforme les données existantes. Une table créée par un bloc plus ancien a déjà les colonnes récentes : ne pas les rajouter (voir le bloc 5).
4. Régénérer `app_database.g.dart` (`dart run build_runner build`).
5. Tester l’ouverture d’une base créée en version 6 **et** d'une base vide.

Règle : une migration ne supprime pas de données sans être décidée. Le journal d'événements est la source de vérité d'une session : on ne réécrit pas ses événements passés. Seule exception, décidée (ADR 0008) : l'id d'un joueur dans un `game_started`, renommé par la migration 5 et quand la synchro fusionne deux joueurs du même nom.

## Supabase

Migrations horodatées dans `supabase/migrations/`, appliquées par `supabase db push`.

| Fichier | Changement |
|---|---|
| `20261207000000_accounts.sql` | Tables `players` et `sessions`, RLS, trigger `touch_row`, fonction `delete_my_account()` |

Une migration Supabase ne modifie jamais une migration déjà appliquée : on en ajoute une nouvelle. Le format de `sessions.events` suit celui du journal local : renommer un type d'événement casse les journaux stockés dans les comptes comme sur les appareils.

## Historique

Le renommage « soirée » → « session » (v3) est le seul changement de nom d'entité. Les anciennes données restent lisibles grâce à `UPDATE session_events SET type = 'session_ended' WHERE type = 'soiree_ended'`.
