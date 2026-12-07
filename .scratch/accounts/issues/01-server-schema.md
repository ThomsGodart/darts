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
- 2026-12-07: agent — checked in PGlite (Postgres in Node) with a stand-in `auth` schema: owner reads its rows, another user reads, updates and deletes none, a row inserted for another owner is refused, `anon` is refused on the tables and on `delete_my_account()`, an update cannot change `owner_id`, and deleting the account removes its players and sessions. Still to run against the real project after `supabase db push`.
