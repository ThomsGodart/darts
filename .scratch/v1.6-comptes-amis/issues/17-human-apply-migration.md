# 17: Appliquer la migration (humain)

**Status:** ready-for-human
**Blocked by:** 16

- [ ] `npx --yes supabase@latest db push --linked`
- [ ] Lancer les vérifications de `RLS-POLICIES.md` (section « Amis et sessions partagées », « À vérifier après `supabase db push` » : 14 points, avec trois comptes A, B, C, plus un quatrième pour les points 5 et 8) et noter le résultat ici.

Avant : lire `supabase/migrations/20261215000000_friends.sql` (écrite au ticket 16, relue contre `RLS-POLICIES.md`, rejouée dans PGlite par `.scratch/v1.6-comptes-amis/friends-sql-check.mjs`). Corrigée le 2026-12-08 après la revue de sécurité et de base (M1, L1, L2, index, trigger, tombes, clé étrangère `not valid`) et rejouée : 128/128. Les points 12 à 14 et la seconde moitié des points 5 et 8 sont nouveaux : ils couvrent ces corrections.

Appliquer la migration **entière** (`db push` le fait en une transaction), jamais par morceaux dans l'éditeur SQL. Retour arrière, seulement avant toute donnée d'ami : `supabase/rollback/20261215000000_friends_down.sql`, entier, puis `migration repair --status reverted 20261215000000` (voir `MIGRATIONS.md`). `supabase db push --linked` applique les fichiers de `supabase/migrations/` pas encore appliqués : ici seulement celui-ci (les comptes le sont). Lancer d'abord `npx --yes supabase@latest db push --linked --dry-run` pour voir la liste.

Après : le client 1.6 ne marche contre ce projet qu'une fois la migration appliquée (`onConflict: 'owner_id,id'`, sinon « serveur pas prêt »).
