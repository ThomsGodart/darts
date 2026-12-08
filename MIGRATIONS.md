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

## Prévu (v1.6)

> **Planned, rien d'appliqué.** Ne pas lancer `supabase db push` sans l'accord du propriétaire.

### Drift : version 7

| Version | Changement | Détail |
|---|---|---|
| 7 | Avatars, amis, sessions d'amis | `players` : `avatar_icon`, `avatar_color`, `friend_account`, `linked_to` (textes nuls) ; `sessions` : `from_friend` (booléen, défaut faux), `owner_account` (texte nul), `hidden` (booléen, défaut faux). Aucune donnée transformée : tout est nul ou faux |

Plan de `onUpgrade` (même piège que le bloc 5, qui lit toutes les colonnes du schéma courant avec `select(sessions)` et `select(players)`) :

1. Dans le bloc `from < 5`, après les colonnes de la v5 : ajouter `sessions.fromFriend`, `sessions.ownerAccount`, `sessions.hidden`, et, si `from >= 2`, `players.avatarIcon`, `avatarColor`, `friendAccount`, `linkedTo`. Une base d'avant la v2 les a déjà par `createTable(players)`.
2. Nouveau bloc `if (from < 7) { if (from >= 5) { ... les mêmes sept colonnes ... } }`.
3. `schemaVersion` à 7 ; `dart run build_runner build --delete-conflicting-outputs`.
4. Tests (`test/storage/migration_test.dart`) : ouvrir une base v6 avec sessions et joueurs, une base v4, une base vide ; vérifier les colonnes et que rien d'autre ne change.

Variante à considérer (hors périmètre) : faire lire au bloc 5 des colonnes nommées (`customSelect`) pour ne plus avoir à y ajouter les colonnes des versions suivantes.

### Supabase : `20261215000000_friends.sql` (seconde migration, décidé le 2026-12-08)

Brouillon : `.scratch/v1.6-comptes-amis/draft-supabase-friends.sql`. Contenu :

1. `players` : colonnes `avatar_icon`, `avatar_color`, `linked_to` ; clé primaire `id` remplacée par `(owner_id, id)`.
2. `sessions` : `owner_id` nullable, clé étrangère `on delete set null` ; `touch_row()` remplacée (ne remet plus un propriétaire vidé) ; `delete_my_account()` remplacée (supprime d'abord les sessions que personne d'autre ne lit et les pierres tombales).
3. Tables `profiles`, `friend_codes`, `friend_requests`, `friendships`, `friend_code_attempts`, `session_shares`, avec RLS.
4. Fonction `session_player_ids`, trigger `share_session` sur `sessions`, trigger `drop_orphan_session` sur `session_shares`.
5. Politique de lecture des sessions partagées ; droits (voir [RLS-POLICIES.md](RLS-POLICIES.md)).
6. Fonctions de l'API des amis (code d'ami permanent, sans expiration).

Ordre de déploiement : la migration des comptes (`20261207000000_accounts.sql`) n'est pas appliquée et aucune version avec comptes n'est publiée. Changer la clé de `players` ne casse donc aucun client. Si une version avec comptes sortait avant la 1.6, son `upsert` `onConflict: 'id'` échouerait après cette migration (plus de contrainte unique sur `id` seul) : publier la 1.6 avec la migration, ou garder un index unique temporaire. Le client 1.6 envoie `owner_id` et utilise `onConflict: 'owner_id,id'`.

Retour arrière : la migration n'efface rien d'existant. Pour l'annuler avant toute donnée d'ami : supprimer les tables nouvelles, le trigger et les fonctions, rétablir la clé `id` (possible tant qu'aucun id n'existe chez deux comptes).

Si des sessions sans propriétaire existent déjà, `owner_id` ne peut plus redevenir `not null` : les supprimer d'abord (décision du propriétaire), ou garder la colonne nullable.
