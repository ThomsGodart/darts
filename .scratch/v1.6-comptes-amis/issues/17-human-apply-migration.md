# 17: Appliquer la migration (humain)

**Status:** ready-for-human
**Blocked by:** 16

- [ ] `npx --yes supabase@latest db push --linked`
- [ ] Lancer les vérifications de `RLS-POLICIES.md` (section « Amis et sessions partagées », « À vérifier après `supabase db push` » : 11 points, avec trois comptes A, B, C) et noter le résultat ici.

Avant : lire `supabase/migrations/20261215000000_friends.sql` (écrite au ticket 16, relue contre `RLS-POLICIES.md`, rejouée dans PGlite par `.scratch/v1.6-comptes-amis/friends-sql-check.mjs`). `supabase db push --linked` applique les fichiers de `supabase/migrations/` pas encore appliqués : ici seulement celui-ci (les comptes le sont). Lancer d'abord `npx --yes supabase@latest db push --linked --dry-run` pour voir la liste.

Après : le client 1.6 ne marche contre ce projet qu'une fois la migration appliquée (`onConflict: 'owner_id,id'`, sinon « serveur pas prêt »).
