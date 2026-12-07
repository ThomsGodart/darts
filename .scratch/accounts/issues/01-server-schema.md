# 01: Schéma serveur et RLS

**What to build:** Tables `players` et `sessions` dans Supabase, RLS par `auth.uid()`, fonction `delete_my_account()`, configuration auth (email, Google).

**Blocked by:** None.

**Status:** done

- [x] Migration SQL versionnée dans `supabase/migrations/`
- [x] RLS activée, une politique par opération, `owner_id = (select auth.uid())`
- [x] `updated_at` posé par le serveur (trigger)
- [x] `delete_my_account()` en `security definer`, `search_path` vide
- [x] `supabase/config.toml` : email, Google, URLs de redirection
- [x] SCHEMA.md, DATA-MODEL.md, MIGRATIONS.md, RLS-POLICIES.md à jour

## Comments
- 2026-12-07: agent — migration written but not run: no Docker or Supabase CLI here. To verify after `supabase db push` (checks at the end of `RLS-POLICIES.md`).
