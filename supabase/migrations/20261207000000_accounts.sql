-- Accounts keep their players and sessions here (docs/adr/0008).
-- Every row belongs to one auth user; row-level security lets a user
-- reach only their own rows.

create table public.players (
  id uuid primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 100),
  archived boolean not null default false,
  has_played boolean not null default false,
  deleted_at timestamptz,
  updated_at timestamptz not null default now()
);

-- A session is its whole journal: an array of {type, payload, recordedAt}.
create table public.sessions (
  id uuid primary key,
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  events jsonb not null default '[]'::jsonb
    check (jsonb_typeof(events) = 'array'),
  deleted_at timestamptz,
  updated_at timestamptz not null default now()
);

create index players_owner_updated on public.players (owner_id, updated_at);
create index sessions_owner_updated on public.sessions (owner_id, updated_at);

-- The server sets updated_at, so that "changed since my last pull" does
-- not depend on device clocks. A row cannot change owner.
create function public.touch_row() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := clock_timestamp();
  if tg_op = 'UPDATE' then
    new.owner_id := old.owner_id;
  end if;
  return new;
end;
$$;

create trigger players_touch before insert or update on public.players
  for each row execute function public.touch_row();
create trigger sessions_touch before insert or update on public.sessions
  for each row execute function public.touch_row();

alter table public.players enable row level security;
alter table public.sessions enable row level security;

create policy "players: owner reads" on public.players
  for select to authenticated using (owner_id = (select auth.uid()));
create policy "players: owner inserts" on public.players
  for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "players: owner updates" on public.players
  for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));
create policy "players: owner deletes" on public.players
  for delete to authenticated using (owner_id = (select auth.uid()));

create policy "sessions: owner reads" on public.sessions
  for select to authenticated using (owner_id = (select auth.uid()));
create policy "sessions: owner inserts" on public.sessions
  for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "sessions: owner updates" on public.sessions
  for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));
create policy "sessions: owner deletes" on public.sessions
  for delete to authenticated using (owner_id = (select auth.uid()));

revoke all on public.players, public.sessions from anon;
grant select, insert, update, delete on public.players, public.sessions
  to authenticated;

-- Both stores require deleting an account from the app. Deleting the auth
-- user removes its rows by cascade.
create function public.delete_my_account() returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke execute on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
