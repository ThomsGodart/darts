# Politiques RLS : darts

> État au 2026-12-07. Source : `supabase/migrations/20261207000000_accounts.sql`.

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
