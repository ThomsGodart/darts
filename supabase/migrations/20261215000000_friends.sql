-- Friends (v1.6, ticket 16), second migration after 20261207000000_accounts.sql.
-- Reviewed from .scratch/v1.6-comptes-amis/draft-supabase-friends.sql.
-- Not applied to the hosted project: ticket 17 (the owner) does it.
--
-- Avatars on players, the account's own player bound on the server,
-- friends by code, and sessions shared with the friends who played them
-- (docs/adr/0012, docs/adr/0013).
--
-- Access model, default deny:
--   * every new table has RLS on;
--   * friend_codes, friend_requests, friendships, friend_code_attempts and
--     profiles have NO policy and NO grant: only the security definer
--     functions below touch them;
--   * session_shares: a user reads, and may flip `hidden` on, their own
--     rows; nobody inserts or deletes them but the trigger;
--   * sessions: one more SELECT policy for the friends a session is shared
--     with. Write policies are unchanged: only the owner writes, and a
--     session whose owner deleted their account (owner_id null) is written
--     by nobody.

-- 1. Players ---------------------------------------------------------------

-- Avatars are ids, never colour values (docs/adr/0013). Null: derived from
-- the player's id on the device. The format is checked, not the list, so
-- that adding an icon needs no migration; a device that does not know an
-- id falls back to the derived one.
alter table public.players
  add column avatar_icon text check (avatar_icon ~ '^[a-z_]{1,32}$'),
  add column avatar_color text check (avatar_color ~ '^[a-z_]{1,32}$'),
  -- "Lier à un ami": this (archived) player's past games are the friend
  -- player's on this account's devices (docs/adr/0012). Owner data only.
  add column linked_to uuid;

-- A friend is a player in the friend's own catalog AND in mine, under the
-- same id (their own player's). Two accounts may then hold a row with the
-- same id: the key becomes (owner, id). Clients upsert with
-- onConflict: 'owner_id,id' and send owner_id.
alter table public.players drop constraint players_pkey;
alter table public.players add primary key (owner_id, id);

-- 2. The account's own player, bound on the server ------------------------

-- Auth user metadata (`player_id`, ADR 0008) is writable by the user and
-- cannot be trusted to decide who reads what. This row can: it is written
-- once, by claim_own_player(), for a player row the caller owns, and a
-- player id is bound to one account at most.
-- The player foreign key does not cascade: the bound row cannot be
-- hard-deleted (clients only set deleted_at), so a profile cannot be
-- dropped and a second id claimed. Deleting the auth user still removes
-- both, the profile and the players, by their auth.users cascades.
create table public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  player_id uuid not null unique,
  created_at timestamptz not null default now(),
  foreign key (user_id, player_id)
    references public.players (owner_id, id)
);

-- Accounts made before this migration are bound now, before anyone can
-- hold their id (no friend exists yet): the player the account's
-- metadata names, when the account owns that row. Until this migration a
-- player id was the key of the whole table, so no other account holds it.
insert into public.profiles (user_id, player_id)
select u.id, p.id
from auth.users u
join public.players p
  on p.owner_id = u.id
  and p.id::text = lower(u.raw_user_meta_data ->> 'player_id')
  and p.deleted_at is null;

-- 3. Friends ----------------------------------------------------------------

-- One code per account, permanent. 8 Crockford base32 characters
-- (40 bits), shown as DART-XXXX-XXXX. "Changer de code" draws a new one
-- (a code that leaked); the old one stops working at once.
create table public.friend_codes (
  user_id uuid primary key references auth.users (id) on delete cascade,
  code text not null unique check (code ~ '^[0-9A-HJKMNP-TV-Z]{8}$'),
  created_at timestamptz not null default now()
);

-- Someone entered my code; I accept or refuse.
create table public.friend_requests (
  from_user uuid not null references auth.users (id) on delete cascade,
  to_user uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (from_user, to_user),
  check (from_user <> to_user)
);
create index friend_requests_to on public.friend_requests (to_user);

-- One row per pair, the smaller id first.
create table public.friendships (
  user_low uuid not null references auth.users (id) on delete cascade,
  user_high uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_low, user_high),
  check (user_low < user_high)
);
create index friendships_high on public.friendships (user_high);

-- Wrong codes entered, and requests sent, to slow down guessing and
-- re-sending a refused request.
create table public.friend_code_attempts (
  user_id uuid not null references auth.users (id) on delete cascade,
  at timestamptz not null default now()
);
create index friend_code_attempts_user_at
  on public.friend_code_attempts (user_id, at);

-- 4. Sessions shared with friends -----------------------------------------

-- A session shared with friends outlives its owner's account (owner's
-- decision, 2026-12-08): deleting the user sets owner_id to null instead
-- of deleting the row. delete_my_account() deletes the owner's other
-- sessions first. An ownerless session matches no write policy
-- (owner_id = auth.uid() is never true for null): read-only for everyone.
alter table public.sessions alter column owner_id drop not null;
alter table public.sessions drop constraint sessions_owner_id_fkey;
-- Added not valid, validated by the migration's last statement. Inside
-- db push's single transaction the drop's lock lasts to the end anyway;
-- this only moves the scan of existing rows last.
alter table public.sessions add constraint sessions_owner_id_fkey
  foreign key (owner_id) references auth.users (id) on delete set null
  not valid;

-- The pull reads "changed since" over the owner's and the shared
-- sessions; the owner index cannot serve the second half.
create index sessions_updated on public.sessions (updated_at);

-- touch_row kept the owner on every update, which would undo the
-- foreign key's "set null" and make deleting the user fail. It now keeps
-- the owner unless the update clears it; a client cannot clear it, since
-- every write policy checks owner_id = auth.uid().
create or replace function public.touch_row() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := clock_timestamp();
  if tg_op = 'UPDATE' and new.owner_id is not null then
    new.owner_id := old.owner_id;
  end if;
  return new;
end;
$$;

-- Session S of owner A is shared with B when B's own player is in S's
-- journal and A and B were friends when S was written. Rows survive an
-- unfriending and A's account deletion; they go when B is no longer in
-- the journal, when S is deleted, or with B's account.
create table public.session_shares (
  session_id uuid not null references public.sessions (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  -- Hidden by B, from B's history and stats only.
  hidden boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (session_id, user_id)
);
create index session_shares_user
  on public.session_shares (user_id, session_id);

-- The people named in a journal: each game_started's players, a team's
-- members instead of the team, and only ids that are UUIDs (virtual
-- opponents are `bot:<avg>`, teams `team:<id>+<id>`). The jsonpath is
-- lax: a malformed event names nobody instead of raising, which would
-- refuse every later write of the session.
create function public.session_player_ids(events jsonb) returns setof uuid
language sql
immutable
set search_path = ''
as $$
  select distinct (m.person ->> 'id')::uuid
  from jsonb_path_query(events,
    'lax $[*] ? (@.type == "game_started").payload.players[*]') as p(player)
  cross join lateral jsonb_array_elements(
    case
      when jsonb_typeof(p.player -> 'members') = 'array'
        and jsonb_array_length(p.player -> 'members') > 0
      then p.player -> 'members'
      else jsonb_build_array(p.player)
    end) as m(person)
  where m.person ->> 'id'
      ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
$$;

create function public.share_session() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  ids uuid[];
begin
  -- A deleted session keeps its shares: friends pull the tombstone.
  if new.deleted_at is not null then
    return null;
  end if;
  -- A re-push of the same journal changes nobody's shares. So a session
  -- saved before a friendship or a claim is shared at its next change.
  if tg_op = 'UPDATE' and new.events is not distinct from old.events
     and new.deleted_at is not distinct from old.deleted_at then
    return null;
  end if;
  ids := array(select public.session_player_ids(new.events));
  -- A correction that took someone out of every game takes the session
  -- from them.
  delete from public.session_shares s
  where s.session_id = new.id
    and not exists (
      select 1 from public.profiles pr
      where pr.user_id = s.user_id and pr.player_id = any (ids));
  -- Friends now in the journal get it.
  insert into public.session_shares (session_id, user_id)
  select new.id, pr.user_id
  from public.profiles pr
  where pr.player_id = any (ids)
    and pr.user_id <> new.owner_id
    and exists (
      select 1 from public.friendships f
      where f.user_low = least(new.owner_id, pr.user_id)
        and f.user_high = greatest(new.owner_id, pr.user_id))
  on conflict (session_id, user_id) do nothing;
  return null;
end;
$$;

create trigger sessions_share
  after insert or update of events, deleted_at on public.sessions
  for each row execute function public.share_session();

-- An ownerless session nobody can read any more (its last friend deleted
-- their account) is deleted: nobody could ever reach it.
create function public.drop_orphan_session() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.sessions s
  where s.id = old.session_id
    and s.owner_id is null
    and not exists (
      select 1 from public.session_shares x where x.session_id = old.session_id);
  return null;
end;
$$;

create trigger session_shares_drop_orphan
  after delete on public.session_shares
  for each row execute function public.drop_orphan_session();

-- 5. Row-level security -----------------------------------------------------

alter table public.profiles enable row level security;
alter table public.friend_codes enable row level security;
alter table public.friend_requests enable row level security;
alter table public.friendships enable row level security;
alter table public.friend_code_attempts enable row level security;
alter table public.session_shares enable row level security;

-- No policy on profiles, friend_codes, friend_requests, friendships,
-- friend_code_attempts: denied to every client role.

create policy "session_shares: friend reads own" on public.session_shares
  for select to authenticated using (user_id = (select auth.uid()));
create policy "session_shares: friend hides own" on public.session_shares
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Policies of the same command are OR-ed: the owner's policy still
-- stands; this one adds the friends a session is shared with. Read only.
create policy "sessions: friend reads shared" on public.sessions
  for select to authenticated
  using (id in (
    select s.session_id from public.session_shares s
    where s.user_id = (select auth.uid())));

-- Supabase grants new tables to anon and authenticated by default: take
-- it back, then grant only what the policies above filter.
revoke all on public.profiles, public.friend_codes, public.friend_requests,
  public.friendships, public.friend_code_attempts, public.session_shares
  from anon, authenticated;
grant select on public.session_shares to authenticated;
grant update (hidden) on public.session_shares to authenticated;

-- 6. Functions (the only way to the friend tables) -------------------------

-- 8 random Crockford base32 characters from a v4 UUID's random bytes
-- (bytes 6 and 8 carry the version and variant bits: skipped).
create function public.new_friend_code() returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  alphabet constant text := '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  bytes bytea := decode(replace(gen_random_uuid()::text, '-', ''), 'hex');
  code text := '';
  i int;
begin
  foreach i in array array[0, 1, 2, 3, 4, 5, 10, 11] loop
    code := code || substr(alphabet, get_byte(bytes, i) % 32 + 1, 1);
  end loop;
  return code;
end;
$$;

-- Binds the caller's own player, once. The player row must be the
-- caller's and not deleted; a player id already bound to any account is
-- refused (unique), so nobody can claim a friend's id seen in a journal.
-- An id another account holds a row of (deleted or not) is refused too:
-- it is someone in that account's games, maybe a local player of it,
-- and claiming it would share that account's sessions with the caller.
create function public.claim_own_player(p_player uuid) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  if exists (select 1 from public.profiles where user_id = me) then
    if exists (select 1 from public.profiles
               where user_id = me and player_id = p_player) then
      return;
    end if;
    raise exception 'own player already bound' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.players
             where id = p_player and owner_id <> me) then
    raise exception 'not your player' using errcode = 'P0001';
  end if;
  if not exists (select 1 from public.players
                 where owner_id = me and id = p_player
                   and deleted_at is null) then
    raise exception 'not your player' using errcode = 'P0001';
  end if;
  begin
    insert into public.profiles (user_id, player_id) values (me, p_player);
  exception when unique_violation then
    -- The id is bound to another account: say nothing more than for any
    -- player that is not the caller's.
    raise exception 'not your player' using errcode = 'P0001';
  end;
end;
$$;

-- "Changer de code": draws a new code for the caller; the old one stops
-- working at once. Codes do not expire otherwise.
create function public.rotate_friend_code() returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  drawn text;
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  if not exists (select 1 from public.profiles where user_id = me) then
    raise exception 'no own player' using errcode = 'P0001';
  end if;
  loop
    drawn := public.new_friend_code();
    begin
      insert into public.friend_codes (user_id, code)
      values (me, drawn)
      on conflict (user_id) do update
        set code = excluded.code, created_at = now();
      return drawn;
    exception when unique_violation then
      -- The code is someone else's: draw again.
    end;
  end loop;
end;
$$;

-- The caller's code, drawn the first time.
create function public.my_friend_code() returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  existing text;
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  select c.code into existing from public.friend_codes c where c.user_id = me;
  return coalesce(existing, public.rotate_friend_code());
end;
$$;

-- Asks the owner of [p_code] to be friends. Never says who owns a code.
-- Returns one of: 'sent', 'friends' (they had asked me: now friends),
-- 'already_friends', 'own', 'unknown' (wrong, or replaced by a new one),
-- 'rate_limited', 'no_own_player'.
create function public.request_friend(p_code text) returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  wanted text;
  target uuid;
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  if not exists (select 1 from public.profiles where user_id = me) then
    return 'no_own_player';
  end if;
  delete from public.friend_code_attempts
  where user_id = me and at < now() - interval '1 day';
  if (select count(*) from public.friend_code_attempts
      where user_id = me and at > now() - interval '1 hour') >= 10 then
    return 'rate_limited';
  end if;
  -- "dart-7k3q-m2xa", "DART7K3QM2XA" and "7K3QM2XA" are the same code;
  -- Crockford reads O as 0, I and L as 1.
  wanted := upper(regexp_replace(coalesce(p_code, ''), '[^0-9A-Za-z]', '', 'g'));
  if char_length(wanted) = 12 and left(wanted, 4) = 'DART' then
    wanted := substr(wanted, 5);
  end if;
  wanted := translate(wanted, 'OIL', '011');
  select c.user_id into target from public.friend_codes c
  where c.code = wanted;
  if target is null then
    insert into public.friend_code_attempts (user_id) values (me);
    return 'unknown';
  end if;
  if target = me then
    return 'own';
  end if;
  if exists (select 1 from public.friendships
             where user_low = least(me, target)
               and user_high = greatest(me, target)) then
    return 'already_friends';
  end if;
  if exists (select 1 from public.friend_requests
             where from_user = target and to_user = me) then
    delete from public.friend_requests
    where from_user = target and to_user = me;
    insert into public.friendships (user_low, user_high)
    values (least(me, target), greatest(me, target))
    on conflict do nothing;
    return 'friends';
  end if;
  insert into public.friend_requests (from_user, to_user)
  values (me, target)
  on conflict do nothing;
  -- Counted like a wrong code: a refused request cannot be re-sent more
  -- than the hourly limit allows.
  insert into public.friend_code_attempts (user_id) values (me);
  return 'sent';
end;
$$;

-- Requests waiting for the caller, with what the requester chose to show
-- by asking: their own player's name and avatar. Never an email, never a
-- player id.
create function public.my_friend_requests()
returns table (from_user uuid, name text, avatar_icon text,
               avatar_color text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select r.from_user, p.name, p.avatar_icon, p.avatar_color, r.created_at
  from public.friend_requests r
  join public.profiles pr on pr.user_id = r.from_user
  join public.players p on p.owner_id = pr.user_id and p.id = pr.player_id
  where r.to_user = (select auth.uid())
  order by r.created_at
$$;

create function public.answer_friend_request(p_from uuid, p_accept boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  delete from public.friend_requests
  where from_user = p_from and to_user = me;
  if found and p_accept then
    insert into public.friendships (user_low, user_high)
    values (least(me, p_from), greatest(me, p_from))
    on conflict do nothing;
  end if;
end;
$$;

-- Either friend ends it. Shared sessions stay shared (session_shares is
-- left alone); new ones are not.
create function public.remove_friend(p_friend uuid) returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  delete from public.friendships
  where user_low = least(me, p_friend) and user_high = greatest(me, p_friend);
end;
$$;

-- The caller's friends: their account id, their own player's id, name and
-- avatar. Nothing else of theirs.
create function public.my_friends()
returns table (user_id uuid, player_id uuid, name text, avatar_icon text,
               avatar_color text, since timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select pr.user_id, pr.player_id, p.name, p.avatar_icon, p.avatar_color,
         f.created_at
  from public.friendships f
  join public.profiles pr
    on pr.user_id = case when f.user_low = (select auth.uid())
                         then f.user_high else f.user_low end
  join public.players p on p.owner_id = pr.user_id and p.id = pr.player_id
  where (select auth.uid()) in (f.user_low, f.user_high)
$$;

-- Replaces the accounts migration's version. Before the user goes, their
-- sessions that no friend reads are deleted; the ones shared with
-- friends stay, ownerless (owner_id set null by the foreign key), still
-- readable through their session_shares. A shared tombstone stays too,
-- so that friends pull the deletion; drop_orphan_session() removes it
-- with its last share. Players,
-- profile, code, requests, friendships and the user's own shares go by
-- cascade.
create or replace function public.delete_my_account() returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'not signed in';
  end if;
  delete from public.sessions s
  where s.owner_id = me
    and not exists (
      select 1 from public.session_shares x where x.session_id = s.id);
  delete from auth.users where id = me;
end;
$$;

-- Supabase grants execute on new functions to anon and authenticated by
-- default: helpers to nobody, the API to signed-in users only.
revoke execute on function
  public.session_player_ids(jsonb),
  public.share_session(),
  public.drop_orphan_session(),
  public.new_friend_code()
  from public, anon, authenticated;
revoke execute on function
  public.claim_own_player(uuid),
  public.rotate_friend_code(),
  public.my_friend_code(),
  public.request_friend(text),
  public.my_friend_requests(),
  public.answer_friend_request(uuid, boolean),
  public.remove_friend(uuid),
  public.my_friends()
  from public, anon;
grant execute on function
  public.claim_own_player(uuid),
  public.rotate_friend_code(),
  public.my_friend_code(),
  public.request_friend(text),
  public.my_friend_requests(),
  public.answer_friend_request(uuid, boolean),
  public.remove_friend(uuid),
  public.my_friends()
  to authenticated;

-- Last: checks the rows already there against the new foreign key.
alter table public.sessions validate constraint sessions_owner_id_fkey;
