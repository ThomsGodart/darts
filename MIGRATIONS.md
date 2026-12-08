# Migrations : darts

> État au commit `cde9629` (branche v1.6). Migration Supabase des amis : écrite, **pas appliquée** au projet hébergé (ticket 17).

## Base locale (Drift, fichier `darts`)

`schemaVersion` est **7**. Les migrations sont écrites dans `onUpgrade` de `lib/storage/app_database.dart` ; chacune est testée dans `test/storage/migration_test.dart`.

| Version | Changement | Détail |
|---|---|---|
| 1 | Schéma initial | Tables `sessions` et `session_events`. Le schéma exact de la v1 n'est pas dans le code actuel : il a été remplacé par la v3 |
| 2 | Ajout de `players` | `createTable(players)` |
| 3 | Renommage du domaine « soirée » en « session » | `soirees` → `sessions` ; `soiree_events` → `session_events` ; colonne `soiree_id` → `session_id` ; type d'événement `soiree_ended` → `session_ended` |
| 4 | Ajout de `settings` | `createTable(settings)` |
| 5 | Identifiants universels, pour les comptes | Colonnes `uid` et `dirty` sur `sessions` et `players` ; table `sync_deletions` ; un UUID par session et par joueur ; dans les journaux, l'id de chaque joueur du catalogue devient son UUID (équipes comprises) ; index uniques `sessions_uid`, `players_uid` |
| 6 | Seules les parties jouées connecté vont au compte | Colonne `in_account` sur `sessions` (ajoutée dès le bloc 5 pour une base plus ancienne, car la lecture des sessions lit toutes les colonnes) ; vraie pour les sessions déjà envoyées d'un appareil qui a synchronisé |
| 7 | Avatars, amis, sessions d'amis | `players` : `avatar_icon`, `avatar_color`, `friend_account`, `linked_to` (textes nuls) ; `sessions` : `from_friend` (booléen, défaut faux), `owner_account` (texte nul), `hidden` (booléen, défaut faux). Aucune donnée transformée : tout est nul ou faux. Ajoutées dès le bloc 5 pour une base plus ancienne (même raison que `in_account`), et par le bloc 7 pour une base v5 ou v6 |

### Procédure pour une nouvelle migration

1. Modifier la table dans `app_database.dart`.
2. Incrémenter `schemaVersion` (passer à 8).
3. Ajouter un bloc `if (from < 8) { ... }` dans `onUpgrade`, qui transforme les données existantes. Une table créée par un bloc plus ancien a déjà les colonnes récentes : ne pas les rajouter (voir le bloc 5).
4. Régénérer `app_database.g.dart` (`dart run build_runner build`).
5. Tester l’ouverture d’une base créée en version 7 **et** d'une base vide. Si une colonne est lue par `select(sessions)` ou `select(players)` dans un bloc plus ancien (le bloc 5), l'ajouter aussi à ce bloc.

Règle : une migration ne supprime pas de données sans être décidée. Le journal d'événements est la source de vérité d'une session : on ne réécrit pas ses événements passés. Seule exception, décidée (ADR 0008) : l'id d'un joueur dans un `game_started`, renommé par la migration 5 (la synchro ne fusionne plus deux joueurs du même nom depuis le 2026-12-08).

## Supabase

Migrations horodatées dans `supabase/migrations/`, appliquées par `supabase db push`.

| Fichier | Changement |
|---|---|
| `20261207000000_accounts.sql` | Tables `players` et `sessions`, RLS, trigger `touch_row`, fonction `delete_my_account()`. Appliquée |
| `20261215000000_friends.sql` | Avatars, amis, sessions partagées (ci-dessous). **Écrite et relue, pas encore appliquée au projet distant** (ticket 17) |

Une migration Supabase ne modifie jamais une migration déjà appliquée : on en ajoute une nouvelle. Le format de `sessions.events` suit celui du journal local : renommer un type d'événement casse les journaux stockés dans les comptes comme sur les appareils.

## Historique

Le renommage « soirée » → « session » (v3) est le seul changement de nom d'entité. Les anciennes données restent lisibles grâce à `UPDATE session_events SET type = 'session_ended' WHERE type = 'soiree_ended'`.

## Amis (v1.6)

> **Écrite, relue, rien d'appliqué au projet distant.** Ne pas lancer `supabase db push` sans l'accord du propriétaire. Commande du ticket 17 : `npx --yes supabase@latest db push --linked`, puis les vérifications de [RLS-POLICIES.md](RLS-POLICIES.md).

### Drift

La version 7 est faite (voir le tableau plus haut). Variante à considérer (hors périmètre) : faire lire au bloc 5 des colonnes nommées (`customSelect`) pour ne plus avoir à y ajouter les colonnes des versions suivantes.

### Supabase : `20261215000000_friends.sql` (seconde migration, décidé le 2026-12-08)

Partie du brouillon `.scratch/v1.6-comptes-amis/draft-supabase-friends.sql`, relue ligne à ligne ; seul changement : `claim_own_player` répond « not your player » aussi pour un id déjà lié à un autre compte (la violation d'unicité ne fuit plus). Puis corrigée après la revue de sécurité et de base du 2026-12-08 (liste plus bas). Rejouée avec les deux migrations dans PGlite (`.scratch/v1.6-comptes-amis/friends-sql-check.mjs`, 128/128). Contenu :

1. `players` : colonnes `avatar_icon`, `avatar_color`, `linked_to` ; clé primaire `id` remplacée par `(owner_id, id)`.
2. `sessions` : `owner_id` nullable, clé étrangère `on delete set null` (ajoutée `not valid`, validée par la dernière instruction) ; index `sessions_updated (updated_at)` ; `touch_row()` remplacée (ne remet plus un propriétaire vidé) ; `delete_my_account()` remplacée (supprime d'abord les sessions que personne d'autre ne lit ; une tombe partagée reste pour les amis).
3. Tables `profiles` (clé étrangère vers `players` sans cascade ; remplie pour les comptes existants à partir de leur métadonnée `player_id`), `friend_codes`, `friend_requests`, `friendships`, `friend_code_attempts`, `session_shares` (index `(user_id, session_id)`), avec RLS.
4. Fonction `session_player_ids` (jsonpath `lax`), trigger `share_session` sur `sessions` (rien à faire quand `events` et `deleted_at` n'ont pas changé), trigger `drop_orphan_session` sur `session_shares`.
5. Politique de lecture des sessions partagées ; droits (voir [RLS-POLICIES.md](RLS-POLICIES.md)).
6. Fonctions de l'API des amis (code d'ami permanent, sans expiration).

Ordre de déploiement : la migration des comptes est appliquée, mais aucune version avec comptes n'est publiée. Changer la clé de `players` ne casse donc aucun client publié. Une version avec comptes sortie avant la 1.6 verrait son `upsert` `onConflict: 'id'` échouer après cette migration (plus de contrainte unique sur `id` seul) : publier la 1.6 avec la migration, ou garder un index unique temporaire. Le client 1.6 envoie `owner_id` et utilise `onConflict: 'owner_id,id'` pour **tous** ses envois de joueurs : tant que cette migration n'est pas appliquée, le serveur répond `42P10` (aucune contrainte unique ne correspond), que l'appli montre comme « serveur pas prêt » (`CloudNotReady`), comme `PGRST204` (colonne d'avatar inconnue) et `PGRST202` (fonction `claim_own_player` inconnue ; ce dernier n'échoue jamais la synchro : le lien du joueur propre est retenté à la suivante). Appliquer la migration **avant** de lancer ou publier le client 1.6 contre ce projet.

Corrections de la revue du 2026-12-08 (avant toute application) :

- M1 : la clé étrangère `profiles → players` ne cascade plus (un compte ne peut plus supprimer sa ligne liée pour perdre son profil et lier un autre id) ; `claim_own_player` refuse un id dont un autre compte tient une ligne `players`.
- L1 : les comptes existants sont liés par la migration au joueur de leur métadonnée (personne d'autre ne tient encore leur id).
- L2 : `request_friend` compte aussi les demandes envoyées dans la limite de 10 par heure.
- Base : index `sessions_updated` et `session_shares (user_id, session_id)`, politique « friend reads shared » non corrélée, jsonpath `lax` dans `session_player_ids`, trigger qui calcule les ids une fois et ne fait rien sur un journal inchangé, clé étrangère `not valid` puis validée, tombes partagées gardées à la suppression du compte.

La migration s'applique **entière** : `supabase db push` l'exécute dans une seule transaction. Ne jamais la coller par morceaux dans l'éditeur SQL : un morceau appliqué seul laisse un état que ni la migration ni le retour arrière n'attendent.

### Retour arrière

Script : `supabase/rollback/20261215000000_friends_down.sql` (hors de `supabase/migrations/` : `db push` ne doit jamais le lancer). Rejoué dans PGlite par `friends-sql-check.mjs` (descente, puis remontée).

- **Valable seulement avant toute donnée d'ami.** Il supprime les tables d'amis et les colonnes d'avatar avec leur contenu. Il échoue, sans rien changer, dès qu'une session n'a plus de propriétaire ou que deux comptes tiennent un joueur du même id : à ce stade, corriger par une nouvelle migration, pas revenir en arrière.
- L'appliquer **entier**, en une fois (il ouvre et valide sa propre transaction) : collé en entier dans l'éditeur SQL, ou `psql -f`. Jamais par morceaux.
- Ensuite : `npx --yes supabase@latest migration repair --status reverted 20261215000000 --linked`, pour que la migration redevienne « à appliquer ».
- Le client 1.6 ne marche plus contre le projet après le retour arrière (« serveur pas prêt »).
