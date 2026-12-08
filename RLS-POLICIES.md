# Politiques RLS : darts

> État au 2026-12-08. Sources : `supabase/migrations/20261207000000_accounts.sql` (comptes) et `supabase/migrations/20261215000000_friends.sql` (amis, v1.6). **La migration des amis est écrite et relue, pas encore appliquée au projet distant** (ticket 17, à la main du propriétaire) : tant qu'elle ne l'est pas, seules les règles de la première partie sont en vigueur sur le serveur.

## Résumé

Les tables `public.players` et `public.sessions` ont la RLS activée. Un utilisateur connecté n'atteint que ses propres lignes ; un visiteur anonyme (clé publique seule) n'atteint rien.

| Table | Opération | Rôle | Règle |
|---|---|---|---|
| `players`, `sessions` | `select` | `authenticated` | `owner_id = (select auth.uid())` |
| `players`, `sessions` | `insert` | `authenticated` | `with check owner_id = (select auth.uid())` |
| `players`, `sessions` | `update` | `authenticated` | `using` et `with check` : `owner_id = (select auth.uid())` |
| `players`, `sessions` | `delete` | `authenticated` | `owner_id = (select auth.uid())` |

Droits : `anon` n'a aucun droit sur ces tables ; `authenticated` a `select, insert, update, delete`, filtrés par les politiques.

## Garde-fous hors politiques

- `owner_id` vaut `auth.uid()` par défaut, et le trigger `touch_row` empêche un `update` de changer de propriétaire.
- `updated_at` est posé par le serveur : un appareil ne peut pas antidater une ligne pour la cacher aux autres.
- `delete_my_account()` est `security definer`, `search_path` vide, exécutable par `authenticated` seulement ; elle ne supprime que `auth.uid()`, et la cascade efface ses lignes.

## Partage en direct (Realtime)

Le partage passe par des canaux de diffusion nommés `darts-share:<code>`, sans connexion ni stockage. Quiconque connaît le code peut lire et envoyer des messages sur le canal : risque accepté, borné par l'appareil qui partage (ADR 0006).

## Clé publique

La clé publiée dans le client est prévue pour être publique. Elle ne protège rien : la protection repose sur les politiques ci-dessus.

## À vérifier après `supabase db push`

1. Avec deux comptes, A ne lit ni ne modifie les lignes de B (requête directe à l'API REST avec le jeton de A).
2. Sans jeton, `select` sur `players` et `sessions` renvoie une erreur ou zéro ligne.
3. `delete_my_account()` sans jeton échoue.

## Amis et sessions partagées (v1.6) : migration écrite, pas encore appliquée

> Source : `supabase/migrations/20261215000000_friends.sql`. Décision : [ADR 0012](docs/adr/0012-friends-read-the-sessions-they-played-in.md). Principe : refus par défaut ; les tables d'amis ne sont atteintes que par des fonctions `security definer` relues ligne à ligne. Relue contre ce document le 2026-12-08, et rejouée dans un Postgres en mémoire (PGlite) : `.scratch/v1.6-comptes-amis/friends-sql-check.mjs` applique les deux migrations et joue 103 vérifications (les 11 ci-dessous et les refus : `anon`, tables d'amis, colonnes de `session_shares`, clé `(owner_id, id)`). Ce n'est pas un test du projet distant : le ticket 17 refait les vérifications sur lui.

### Par table

| Table | RLS | Politiques | Droits clients | Qui écrit |
|---|---|---|---|---|
| `players` | oui | inchangées (propriétaire seul) | inchangés | le propriétaire |
| `sessions` | oui | + `select` « friend reads shared » : `exists (select 1 from session_shares s where s.session_id = sessions.id and s.user_id = (select auth.uid()))` | inchangés | le propriétaire seul (politiques d'écriture inchangées) ; **personne** pour une session sans propriétaire (`owner_id` nul : `owner_id = auth.uid()` n'est jamais vrai) |
| `session_shares` | oui | `select` : `user_id = (select auth.uid())` ; `update` : `using` et `with check` `user_id = (select auth.uid())` | `select` ; `update (hidden)` seulement | le trigger `share_session` (insert, delete) ; l'ami pour `hidden` |
| `profiles` | oui | aucune | aucun | `claim_own_player()` |
| `friend_codes` | oui | aucune | aucun | `my_friend_code()`, `rotate_friend_code()` (« Changer de code ») |
| `friend_requests` | oui | aucune | aucun | `request_friend()`, `answer_friend_request()` |
| `friendships` | oui | aucune | aucun | `request_friend()`, `answer_friend_request()`, `remove_friend()` |
| `friend_code_attempts` | oui | aucune | aucun | `request_friend()` |

`anon` n'a aucun droit sur aucune de ces tables ni fonctions. Les droits par défaut de Supabase sur les nouvelles tables et fonctions sont retirés explicitement (`revoke ... from anon, authenticated` ; `revoke execute ... from public, anon`).

### Fonctions (toutes `set search_path = ''` ; celles qui écrivent refusent `auth.uid()` nul, `my_friend_requests()` et `my_friends()` ne rendent alors aucune ligne)

| Fonction | Mode | Exécutable par | Ce qu'elle garantit |
|---|---|---|---|
| `claim_own_player(p_player)` | definer | `authenticated` | Lie une seule fois ; la ligne `players (auth.uid(), p_player)` doit exister et ne pas être supprimée ; un id déjà lié à un compte est refusé (`unique`) avec le même message « not your player » que pour une ligne qui n'est pas à l'appelant : on n'apprend pas qu'un id est lié |
| `my_friend_code()` / `rotate_friend_code()` | definer | `authenticated` | Ne lit et n'écrit que le code de l'appelant ; exige un profil ; code permanent, `rotate` rend l'ancien inutilisable aussitôt |
| `request_friend(p_code)` | definer | `authenticated` | Ne renvoie qu'un statut (`sent`, `friends`, `already_friends`, `own`, `unknown`, `rate_limited`, `no_own_player`), jamais le propriétaire du code ; code faux ou remplacé : même `unknown` ; 10 codes faux par heure au plus |
| `my_friend_requests()` | definer | `authenticated` | Seulement les demandes adressées à l'appelant ; nom et avatar du demandeur, ni email ni id de joueur |
| `answer_friend_request(p_from, p_accept)` | definer | `authenticated` | Seulement une demande adressée à l'appelant |
| `remove_friend(p_friend)` | definer | `authenticated` | Seulement une amitié de l'appelant ; ne touche pas `session_shares` |
| `my_friends()` | definer | `authenticated` | Seulement les amis de l'appelant : id de compte, id du joueur propre, nom, avatar |
| `share_session()` | definer, trigger | personne (trigger) | Partage avec un compte seulement s'il est ami du propriétaire **et** que son joueur propre lié (`profiles`) est dans le journal |
| `drop_orphan_session()` | definer, trigger | personne (trigger) | Après la suppression d'une ligne `session_shares` : supprime la session seulement si elle n'a plus de propriétaire **et** plus aucun lecteur |
| `delete_my_account()` (remplacée) | definer | `authenticated` | Ne supprime que les sessions de `auth.uid()` sans lecteur ou déjà supprimées, puis l'utilisateur ; ses sessions partagées restent, sans propriétaire |
| `session_player_ids(jsonb)`, `new_friend_code()` | invoker | personne | Aides internes |

### Garde-fous hors politiques

- La métadonnée Auth `player_id` est modifiable par l'utilisateur : elle ne sert à aucune décision d'accès. Seul `profiles` compte.
- `touch_row` garde le propriétaire d'une session : un ami ne peut pas se l'approprier, et ses écritures sont de toute façon refusées par les politiques. Seule exception : une mise à jour qui vide `owner_id`, c'est-à-dire la clé étrangère `on delete set null` quand le propriétaire supprime son compte ; un client ne peut pas la faire, car chaque politique d'écriture exige `owner_id = auth.uid()`.
- Un ami qui enverrait une session d'un autre (bogue) voit son `upsert` refusé par la RLS (`update` hors propriétaire) : l'appareil ne pousse jamais une session dont `owner_account` est posé.

### À vérifier après `supabase db push` (tests de la spec friends)

Le client 1.6 envoie `owner_id` et fait ses `upsert` de joueurs avec `onConflict: 'owner_id,id'` : avant cette migration, le serveur répond `42P10`, montré comme « serveur pas prêt ». Un client sans cela (`onConflict: 'id'`) échoue après elle.

Avec trois comptes A, B, C ; A et B amis ; C ami de personne ; jeton de chacun sur l'API REST :

1. B lit une session de A où joue son joueur propre ; B ne lit pas une session de A où il ne joue pas (spec : « Bob ne peut ni modifier ni lire »).
2. B : `update` et `delete` sur cette session de A renvoient 0 ligne ou une erreur ; `upsert` du même id échoue.
3. B : `update session_shares set hidden = true` sur sa ligne : réussit ; sur `session_id` ou `user_id` : refusé (droit de colonne) ; sur la ligne d'un autre : 0 ligne.
4. C : `select` direct sur `profiles`, `friend_codes`, `friend_requests`, `friendships` : 0 ligne ou refus.
5. C : `request_friend` avec un code faux, puis avec l'ancien code de A après « Changer de code » : `unknown` les deux fois ; 11e code faux dans l'heure : `rate_limited`.
6. A retire B : la session déjà partagée reste lisible par B ; une nouvelle session de A avec B ne l'est pas.
7. A supprime la session : B la lit avec `deleted_at` posé et `events` vide.
8. A met dans sa métadonnée `player_id` l'id du joueur propre de C : A ne lit aucune session de C ; `claim_own_player` avec l'id de C échoue.
9. Sans jeton : chaque fonction de l'API échoue ; `select` sur `session_shares` refusé.
10. A supprime son compte : B lit toujours la session partagée (`owner_id` nul) et la retrouve depuis un nouvel appareil ; les sessions de A non partagées, ses joueurs, son profil, son code et ses amitiés ont disparu ; B ne peut ni modifier ni supprimer la session sans propriétaire ; un `insert` avec `owner_id` nul est refusé.
11. B supprime ensuite son compte (dernier lecteur) : la session sans propriétaire est supprimée.
