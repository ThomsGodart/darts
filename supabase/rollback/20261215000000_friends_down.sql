-- Rollback of supabase/migrations/20261215000000_friends.sql.
--
-- ONLY VALID BEFORE ANY FRIEND DATA EXISTS. It drops the friend tables
-- (codes, requests, friendships, shares, profiles) and the avatar and
-- linked_to columns, with their content. It fails, and changes nothing,
-- when a session has no owner any more (an account deleted while sharing)
-- or when two accounts hold a player with the same id (a friend in a
-- catalog): by then the friends release is in use; fix forward instead.
--
-- Apply the file WHOLE, in one transaction (it opens and commits its
-- own), e.g. pasted entirely in the SQL editor or `psql -f`. Never paste
-- it in pieces: a half-applied rollback leaves the API broken.
-- Then mark the migration as not applied, so that `db push` would apply
-- it again: `supabase migration repair --status reverted 20261215000000`.
-- Not in supabase/migrations/ on purpose: `db push` must never run it.

begin;

drop trigger sessions_share on public.sessions;
drop trigger session_shares_drop_orphan on public.session_shares;
drop policy "sessions: friend reads shared" on public.sessions;

drop function public.claim_own_player(uuid);
drop function public.my_friend_code();
drop function public.rotate_friend_code();
drop function public.request_friend(text);
drop function public.my_friend_requests();
drop function public.answer_friend_request(uuid, boolean);
drop function public.remove_friend(uuid);
drop function public.my_friends();

drop table public.session_shares;
drop table public.friend_code_attempts;
drop table public.friendships;
drop table public.friend_requests;
drop table public.friend_codes;
drop table public.profiles;

drop function public.share_session();
drop function public.drop_orphan_session();
drop function public.session_player_ids(jsonb);
drop function public.new_friend_code();

drop index public.sessions_updated;

-- The accounts migration's versions.
create or replace function public.touch_row() returns trigger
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

create or replace function public.delete_my_account() returns void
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

-- Fails when an ownerless session exists.
alter table public.sessions drop constraint sessions_owner_id_fkey;
alter table public.sessions add constraint sessions_owner_id_fkey
  foreign key (owner_id) references auth.users (id) on delete cascade;
alter table public.sessions alter column owner_id set not null;

-- Fails when two accounts hold a player with the same id.
alter table public.players drop constraint players_pkey;
alter table public.players add primary key (id);
alter table public.players
  drop column avatar_icon,
  drop column avatar_color,
  drop column linked_to;

commit;
