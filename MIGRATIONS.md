# Migrations : darts

> État au 2026-12-07.

## Base locale (Drift, fichier `darts`)

`schemaVersion` est **4**. Les migrations sont écrites dans `onUpgrade` de `lib/storage/app_database.dart`.

| Version | Changement | Détail |
|---|---|---|
| 1 | Schéma initial | Tables `sessions` et `session_events`. Le schéma exact de la v1 n'est pas dans le code actuel : il a été remplacé par la v3 |
| 2 | Ajout de `players` | `createTable(players)` |
| 3 | Renommage du domaine « soirée » en « session » | `soirees` → `sessions` ; `soiree_events` → `session_events` ; colonne `soiree_id` → `session_id` ; type d'événement `soiree_ended` → `session_ended` |
| 4 | Ajout de `settings` | `createTable(settings)` |

### Procédure pour une nouvelle migration

1. Modifier la table dans `app_database.dart`.
2. Incrémenter `schemaVersion` (passer à 5).
3. Ajouter un bloc `if (from < 5) { ... }` dans `onUpgrade`, qui transforme les données existantes.
4. Régénérer `app_database.g.dart` (`build_runner`).
5. Tester l'ouverture d'une base créée en version 4 **et** d'une base vide.

Règle : une migration ne supprime pas de données sans être décidée. Le journal d'événements est la source de vérité d'une session : ne pas réécrire ses événements passés.

## Supabase

Aucune migration versionnée : le dossier `supabase/migrations/` n'existe pas. Si une table est créée un jour, elle doit l'être par fichier de migration horodaté, comme dans le projet `skull`.

## Historique

Le renommage « soirée » → « session » (v3) est le seul changement de nom d'entité. Les anciennes données restent lisibles grâce à `UPDATE session_events SET type = 'session_ended' WHERE type = 'soiree_ended'`.
