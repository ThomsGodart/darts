# 01: Schéma serveur et RLS

**What to build:** Tables `players` et `sessions` dans Supabase, RLS par `auth.uid()`, fonction `delete_my_account()`, configuration auth (email, Google).

**Blocked by:** None.

**Status:** ready-for-agent

- [ ] Migration SQL versionnée dans `supabase/migrations/`
- [ ] RLS activée, une politique par opération, `owner_id = (select auth.uid())`
- [ ] `updated_at` posé par le serveur (trigger)
- [ ] `delete_my_account()` en `security definer`, `search_path` vide
- [ ] `supabase/config.toml` : email, Google, URLs de redirection
- [ ] SCHEMA.md, DATA-MODEL.md, MIGRATIONS.md, RLS-POLICIES.md à jour

## Comments
