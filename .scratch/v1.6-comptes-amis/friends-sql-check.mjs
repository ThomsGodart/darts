// Runs the two migrations in an in-memory Postgres (PGlite, WASM) with stubs for
// Supabase's roles and auth.uid(), then plays the server checks of RLS-POLICIES.md.
// Not part of the app: install once in a scratch folder, `npm i @electric-sql/pglite`,
// copy this file there and run `node friends-sql-check.mjs <path to supabase/migrations/>`.
import { PGlite } from '@electric-sql/pglite';
import fs from 'fs';
const db = new PGlite();
const root = (process.argv[2] ?? 'supabase/migrations/').replace(/[/]?$/, '/');
await db.exec(`
create role anon nologin; create role authenticated nologin; create role service_role nologin;
create schema auth;
create table auth.users (id uuid primary key, raw_user_meta_data jsonb);
create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
grant usage on schema public, auth to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
`);
await db.exec(fs.readFileSync(root + '20261207000000_accounts.sql', 'utf8'));
const U = { A: '00000000-0000-0000-0000-00000000000a', B: '00000000-0000-0000-0000-00000000000b', C: '00000000-0000-0000-0000-00000000000c', D: '00000000-0000-0000-0000-00000000000d',
  E: '00000000-0000-0000-0000-00000000000e', M: '00000000-0000-0000-0000-000000000011', N: '00000000-0000-0000-0000-000000000012',
  V: '00000000-0000-0000-0000-000000000013', W: '00000000-0000-0000-0000-000000000014', X: '00000000-0000-0000-0000-000000000015', Y: '00000000-0000-0000-0000-000000000016' };
const P = { A: 'aaaaaaaa-0000-4000-8000-00000000000a', B: 'bbbbbbbb-0000-4000-8000-00000000000b', C: 'cccccccc-0000-4000-8000-00000000000c', D: 'dddddddd-0000-4000-8000-00000000000d',
  E: 'eeeeeeee-0000-4000-8000-00000000000e', M: '11111111-0000-4000-8000-000000000011', V: '13131313-0000-4000-8000-000000000013', W: '14141414-0000-4000-8000-000000000014' };
for (const u of Object.values(U)) await db.query('insert into auth.users values ($1)', [u]);
// Accounts made before the friends migration (backfill): V names its own
// player in its metadata; W names X's player (not bound); Y's
// metadata is not a UUID (ignored, the migration still applies).
await db.query(`update auth.users set raw_user_meta_data = jsonb_build_object('player_id', $2::text) where id = $1`, [U.V, P.V.toUpperCase()]);
await db.query(`update auth.users set raw_user_meta_data = jsonb_build_object('player_id', $2::text) where id = $1`, [U.W, P.W]);
await db.query(`update auth.users set raw_user_meta_data = '{"player_id":"not a uuid"}' where id = $1`, [U.Y]);
await db.query('insert into public.players (id, name, owner_id) values ($1, $2, $3), ($4, $5, $6)', [P.V, 'V', U.V, P.W, 'X', U.X]);
await db.exec(fs.readFileSync(root + '20261215000000_friends.sql', 'utf8'));
let fails = 0, n = 0;
async function as(who, sql, params = []) {
  if (who === 'anon') { await db.exec("reset role; set role anon; select set_config('request.jwt.claim.sub','',false)"); }
  else if (who === 'su') { await db.exec('reset role'); }
  else { await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub','${U[who]}',false)`); }
  try { const r = await db.query(sql, params); await db.exec('reset role'); return { ok: true, rows: r.rows, n: r.affectedRows }; }
  catch (e) { await db.exec('reset role'); return { ok: false, err: e.message }; }
}
function check(name, cond, extra) { n++; if (!cond) { fails++; console.log('FAIL', name, extra ?? ''); } else console.log('ok  ', name); }
const ev = (...players) => JSON.stringify([{ type: 'game_started', payload: { players, kind: 'x01' }, recordedAt: '2026-01-01T00:00:00Z' }]);
const pl = (k) => ({ id: P[k], name: k });
const putSession = (who, id, events) => as(who, 'insert into public.sessions (id, created_at, events, owner_id) values ($1, now(), $2::jsonb, auth.uid()) on conflict (id) do update set events = excluded.events, deleted_at = null', [id, events]);
const S = (i) => `5e550000-0000-4000-8000-00000000000${i}`;

// players + claims
for (const k of ['A', 'B', 'C', 'D']) {
  let r = await as(k, 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [P[k], k]);
  check('insert own player ' + k, r.ok, r.err);
  r = await as(k, 'select public.claim_own_player($1)', [P[k]]);
  check('claim ' + k, r.ok, r.err);
}
let r = await as('A', 'select public.claim_own_player($1)', [P.A]); check('claim twice same ok', r.ok, r.err);
r = await as('A', 'select public.claim_own_player($1)', [P.B]); check('claim other id refused', !r.ok);
// C inserts a player row named with B's id, tries to claim: refused generic
await as('C', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [P.B, 'fake']);
r = await as('C', 'select public.claim_own_player($1)', [P.B]); check('claim id bound elsewhere refused', !r.ok && /not your player|already bound/.test(r.err), r.err);
r = await as('D', 'select public.claim_own_player($1)', [P.A]); check('claim someone elses row refused', !r.ok, r.err);
r = await as('anon', 'select public.claim_own_player($1)', [P.A]); check('anon claim denied', !r.ok, r.err);
// players keyed by owner,id: A holds B's id too
r = await as('A', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid()) on conflict (owner_id,id) do update set name = excluded.name', [P.B, 'Bob']);
check('A can hold a row with B player id', r.ok, r.err);
r = await as('A', 'select count(*)::int c from public.players where id=$1', [P.B]); check('A sees only own rows of that id', r.rows[0].c === 1, JSON.stringify(r.rows));
// codes
r = await as('A', 'select public.my_friend_code() c'); const codeA = r.rows[0].c; check('A code format', /^[0-9A-HJKMNP-TV-Z]{8}$/.test(codeA), codeA);
r = await as('A', 'select public.my_friend_code() c'); check('code permanent', r.rows[0].c === codeA);
r = await as('B', 'select public.request_friend($1) s', ['dart-' + codeA.slice(0, 4).toLowerCase() + '-' + codeA.slice(4).toLowerCase()]); check('B request sent (forgiving input)', r.rows?.[0].s === 'sent', JSON.stringify(r));
r = await as('B', 'select public.request_friend($1) s', [codeA]); check('again still sent', r.rows[0].s === 'sent');
r = await as('A', 'select * from public.my_friend_requests()'); check('A sees request with name', r.rows.length === 1 && r.rows[0].name === 'B' && !('player_id' in r.rows[0]), JSON.stringify(r.rows));
r = await as('A', 'select public.request_friend($1) s', [codeA]); check('own', r.rows[0].s === 'own');
r = await as('C', 'select * from public.my_friend_requests()'); check('C sees no requests', r.rows.length === 0);
r = await as('C', 'select public.answer_friend_request($1, true)', [U.B]); check('C answering B request is no-op', r.ok);
r = await as('C', 'select count(*)::int c from public.friendships', []); check('C direct friendships denied', !r.ok, JSON.stringify(r));
r = await as('su', 'select count(*)::int c from public.friendships'); check('no friendship created by C', r.rows[0].c === 0);
r = await as('A', 'select public.answer_friend_request($1, true)', [U.B]); check('A accepts', r.ok, r.err);
r = await as('B', 'select * from public.my_friends()'); check('B friends has A with own player id', r.rows.length === 1 && r.rows[0].player_id === P.A && r.rows[0].name === 'A', JSON.stringify(r.rows));
r = await as('B', 'select public.request_friend($1) s', [codeA]); check('already_friends', r.rows[0].s === 'already_friends');
for (const t of ['profiles', 'friend_codes', 'friend_requests', 'friendships', 'friend_code_attempts']) {
  r = await as('C', `select * from public.${t}`); check('C direct select ' + t + ' denied', !r.ok, JSON.stringify(r));
  r = await as('anon', `select * from public.${t}`); check('anon direct select ' + t + ' denied', !r.ok);
  r = await as('C', `delete from public.${t}`); check('C direct delete ' + t + ' denied', !r.ok);
}
// wrong codes + rate limit
r = await as('C', 'select public.request_friend($1) s', ['ZZZZZZZZ']); check('wrong code unknown', r.rows[0].s === 'unknown');
for (let i = 0; i < 9; i++) await as('C', 'select public.request_friend($1) s', ['ZZZZZZZ' + i]);
r = await as('C', 'select public.request_friend($1) s', [codeA]); check('11th attempt rate limited even with right code', r.rows[0].s === 'rate_limited', JSON.stringify(r));
// sessions sharing
r = await putSession('A', S(1), ev(pl('A'), pl('B'), { id: 'bot:150', name: 'Bot', botAverage: 150 })); check('A inserts S1', r.ok, r.err);
r = await putSession('A', S(2), ev(pl('A'), pl('C'))); check('A inserts S2 (C not friend)', r.ok, r.err);
r = await putSession('A', S(3), ev(pl('A'))); check('A inserts S3 (alone)', r.ok, r.err);
r = await putSession('A', S(4), ev({ id: 'team:x+y', name: 'T', members: [pl('A'), pl('B')] })); check('A inserts S4 team', r.ok, r.err);
r = await as('B', 'select id from public.sessions order by id'); check('B reads S1 and S4 only', JSON.stringify(r.rows.map(x => x.id)) === JSON.stringify([S(1), S(4)]), JSON.stringify(r));
r = await as('C', 'select id from public.sessions'); check('C reads nothing', r.rows.length === 0);
r = await as('A', 'select id from public.sessions'); check('A reads all 4', r.rows.length === 4);
r = await as('B', 'update public.sessions set events = $2::jsonb where id=$1', [S(1), '[]']); check('B update S1: 0 rows', r.ok && r.n === 0, JSON.stringify(r));
r = await as('B', 'delete from public.sessions where id=$1', [S(1)]); check('B delete S1: 0 rows', r.ok && r.n === 0);
r = await putSession('B', S(1), '[]'); check('B upsert S1 fails', !r.ok, JSON.stringify(r));
r = await as('B', "update public.sessions set owner_id = auth.uid() where id=$1", [S(1)]); check('B cannot take ownership', r.ok && r.n === 0);
r = await as('B', "insert into public.sessions (id, created_at, owner_id) values ($1, now(), null)", [S(9)]); check('insert with null owner refused', !r.ok);
r = await as('A', "update public.sessions set owner_id = null where id=$1", [S(1)]); check('A cannot clear owner', !r.ok, JSON.stringify(r));
r = await as('A', "update public.sessions set owner_id = $2 where id=$1", [S(1), U.B]); { const o = await as('su','select owner_id from public.sessions where id=$1',[S(1)]); check('A cannot give session (owner restored)', o.rows[0].owner_id === U.A); }
r = await as('B', 'update public.session_shares set hidden = true where session_id=$1', [S(1)]); check('B hides own share', r.ok && r.n === 1, JSON.stringify(r));
r = await as('B', 'update public.session_shares set session_id = $1 where session_id=$2', [S(3), S(1)]); check('B cannot change session_id', !r.ok);
r = await as('B', 'update public.session_shares set user_id = $1', [U.C]); check('B cannot change user_id', !r.ok);
r = await as('B', 'insert into public.session_shares (session_id, user_id) values ($1,$2)', [S(3), U.B]); check('B cannot insert share', !r.ok);
r = await as('B', 'delete from public.session_shares'); check('B cannot delete share', !r.ok);
r = await as('A', 'update public.session_shares set hidden = true'); check('A cannot hide others shares (denied or 0)', !r.ok || r.n === 0, JSON.stringify(r));
r = await as('C', 'select * from public.session_shares'); check('C sees no shares', r.rows.length === 0);
r = await as('anon', 'select * from public.session_shares'); check('anon shares denied', !r.ok);
r = await as('anon', 'select * from public.sessions'); check('anon sessions denied', !r.ok);
// A edits S1 removing B -> share removed
await putSession('A', S(1), ev(pl('A')));
r = await as('B', 'select id from public.sessions order by id'); check('B loses S1 after correction', JSON.stringify(r.rows.map(x => x.id)) === JSON.stringify([S(4)]), JSON.stringify(r));
// A corrects S1 back with B
await putSession('A', S(1), ev(pl('A'), pl('B')));
r = await as('B', 'select id from public.sessions order by id'); check('B has S1 again', r.rows.length === 2);
// unfriend
r = await as('A', 'select public.remove_friend($1)', [U.B]); check('A removes B', r.ok, r.err);
r = await as('B', 'select id from public.sessions'); check('B keeps shared after unfriend', r.rows.length === 2);
await putSession('A', S(5), ev(pl('A'), pl('B')));
r = await as('B', 'select id from public.sessions'); check('new session not shared after unfriend', r.rows.length === 2);
await putSession('A', S(1), ev(pl('A'), pl('B'), pl('A')));
r = await as('B', 'select id, events from public.sessions where id=$1', [S(1)]); check('B still gets A corrections after unfriend', r.rows.length === 1 && r.rows[0].events[0].payload.players.length === 3);
// re-friend via B code
r = await as('B', 'select public.my_friend_code() c'); const codeB = r.rows[0].c;
r = await as('A', 'select public.request_friend($1) s', [codeB]); check('A requests B', r.rows[0].s === 'sent');
r = await as('B', 'select public.answer_friend_request($1,true)', [U.A]);
// tombstone
r = await as('A', "update public.sessions set deleted_at = now(), events = '[]' where id=$1", [S(4)]); check('A tombstones S4', r.ok);
r = await as('B', 'select id, deleted_at is not null d, events from public.sessions where id=$1', [S(4)]); check('B reads tombstone', r.rows.length === 1 && r.rows[0].d && r.rows[0].events.length === 0);
// rotate
r = await as('A', 'select public.rotate_friend_code() c'); const codeA2 = r.rows[0].c; check('rotated differs', codeA2 !== codeA);
r = await as('D', 'select public.request_friend($1) s', [codeA]); check('old code unknown', r.rows[0].s === 'unknown');
// metadata trick: A cannot claim C's id and A reads no C sessions (C not friend). C session
await putSession('C', S(6), ev(pl('C'), pl('A')));
r = await as('A', 'select id from public.sessions where id=$1', [S(6)]); check('A cannot read C session', r.rows.length === 0);
// no-token function calls
for (const f of ['my_friend_code()', 'rotate_friend_code()', "request_friend('X')", 'my_friends()', 'my_friend_requests()', 'delete_my_account()', 'new_friend_code()', "session_player_ids('[]')", "claim_own_player('aaaaaaaa-0000-4000-8000-00000000000a')"]) {
  r = await as('anon', `select * from public.${f}`); check('anon cannot call ' + f, !r.ok, r.err);
}
for (const f of ['new_friend_code()', "session_player_ids('[]')"]) { r = await as('A', `select * from public.${f}`); check('authenticated cannot call helper ' + f, !r.ok); }
r = await as('A', 'select public.share_session()'); check('authenticated cannot call share_session', !r.ok);
// remove-from-friends etc
r = await as('C', 'select public.remove_friend($1)', [U.A]); r = await as('su', 'select count(*)::int c from public.friendships'); check('friendship A-B intact after C remove', r.rows[0].c === 1);
// backfill of accounts made before the migration
r = await as('su', 'select user_id, player_id from public.profiles where user_id in ($1, $2, $3, $4)', [U.V, U.W, U.X, U.Y]);
check('backfill binds V own player (metadata in capitals), not W (names the player of X) nor X nor Y (no UUID)', r.rows.length === 1 && r.rows[0].user_id === U.V && r.rows[0].player_id === P.V, JSON.stringify(r.rows));
r = await as('V', 'select public.my_friend_code() c'); check('backfilled V has a code without claiming', r.ok, r.err);
r = await as('su', "select convalidated v from pg_constraint where conname = 'sessions_owner_id_fkey'"); check('sessions owner foreign key validated', r.rows[0]?.v === true, JSON.stringify(r.rows));
// M1: a friend cannot re-claim another account's local player id
const LOCAL = '10ca1000-0000-4000-8000-000000000001', LOCAL2 = '10ca1000-0000-4000-8000-000000000002', PN = '12121212-0000-4000-8000-000000000012';
await as('A', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid()), ($3,$4,auth.uid())', [LOCAL, 'Bob', LOCAL2, 'Zoe']);
await as('M', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [P.M, 'M']);
r = await as('M', 'select public.claim_own_player($1)', [P.M]); check('claim M', r.ok, r.err);
r = await as('M', 'select public.request_friend($1) s', [codeA2]); await as('A', 'select public.answer_friend_request($1,true)', [U.M]);
await putSession('A', S(7), ev(pl('A'), { id: LOCAL, name: 'Bob' }));
r = await as('M', 'delete from public.players where id=$1', [P.M]); check('M cannot hard-delete own bound player', !r.ok, JSON.stringify(r));
r = await as('su', 'select player_id from public.profiles where user_id=$1', [U.M]); check('M profile intact', r.rows[0]?.player_id === P.M);
await as('M', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [LOCAL, 'Bob']);
r = await as('M', 'select public.claim_own_player($1)', [LOCAL]); check('M re-claim of A local id refused', !r.ok, r.err);
await as('N', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [LOCAL2, 'Zoe']);
r = await as('N', 'select public.claim_own_player($1)', [LOCAL2]); check('fresh account claim of A local id refused', !r.ok && /not your player/.test(r.err), r.err);
await as('N', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [PN, 'N']);
r = await as('N', 'select public.claim_own_player($1)', [PN]); check('N then claims its own id', r.ok, r.err);
await putSession('A', S(7), ev(pl('A'), { id: LOCAL, name: 'Bob' }, pl('A')));
r = await as('M', 'select id from public.sessions'); check('M reads no A session with local Bob', r.rows.length === 0, JSON.stringify(r.rows));
// L2: a refused request cannot be re-sent past the hourly limit
await as('E', 'insert into public.players (id, name, owner_id) values ($1,$2,auth.uid())', [P.E, 'E']); await as('E', 'select public.claim_own_player($1)', [P.E]);
let sent = 0;
for (let i = 0; i < 10; i++) { r = await as('E', 'select public.request_friend($1) s', [codeA2]); if (r.rows[0].s === 'sent') sent++; await as('A', 'select public.answer_friend_request($1,false)', [U.E]); }
r = await as('E', 'select public.request_friend($1) s', [codeA2]); check('10 requests sent, the 11th rate limited', sent === 10 && r.rows[0].s === 'rate_limited', sent + ' ' + JSON.stringify(r.rows));
// malformed journals are stored and name nobody; well-formed parts still share
const S10 = '5e550000-0000-4000-8000-000000000010', S11 = '5e550000-0000-4000-8000-000000000011';
r = await putSession('B', S10, JSON.stringify([{ type: 'game_started', payload: { players: {} } }])); check('journal with players {} accepted', r.ok, r.err);
r = await putSession('B', S10, JSON.stringify([{ type: 'game_started', payload: { players: {} } }, { type: 'x' }])); check('and updated again', r.ok, r.err);
r = await putSession('B', S11, JSON.stringify([1, 'x', null, { type: 'game_started' }, { type: 'game_started', payload: 3 },
  { type: 'game_started', payload: { players: [{ members: {} }, 'str', 7, { id: 'nope' }, { id: P.A, members: [] }] } }]));
check('journal of odd events accepted', r.ok, r.err);
r = await as('A', 'select id from public.sessions where id in ($1, $2)', [S10, S11]); check('only the odd journal naming A is shared with A', r.rows.length === 1 && r.rows[0].id === S11, JSON.stringify(r.rows));
// a session saved before the friendship is shared at its next change only
r = await as('B', 'select id from public.sessions where id=$1', [S(5)]); check('S5 (saved while not friends) not shared', r.rows.length === 0);
await putSession('A', S(5), ev(pl('A'), pl('B')));
r = await as('B', 'select id from public.sessions where id=$1', [S(5)]); check('same journal re-pushed: still not shared', r.rows.length === 0);
await putSession('A', S(5), ev(pl('A'), pl('B'), pl('A')));
r = await as('B', 'select id from public.sessions where id=$1', [S(5)]); check('changed journal: shared', r.rows.length === 1);
// deletion: A deletes account. S1 shared (B), S2 not shared, S3 alone, S5 shared? S5 created after unfriend: not shared
r = await as('A', 'select public.delete_my_account()'); check('A deletes account', r.ok, r.err);
r = await as('su', 'select id, owner_id from public.sessions order by id'); console.log(JSON.stringify(r.rows));
check('shared S1, S4 (tombstone), S5 stay ownerless; S2, S3, S7 gone', JSON.stringify(r.rows.filter(x => x.owner_id === null).map(x => x.id)) === JSON.stringify([S(1), S(4), S(5)]) && !r.rows.some(x => [S(2), S(3), S(7)].includes(x.id)), JSON.stringify(r.rows));
r = await as('B', 'select deleted_at is not null d from public.sessions where id=$1', [S(4)]); check('B still reads the tombstone of deleted owner', r.rows[0]?.d === true, JSON.stringify(r.rows));
r = await as('B', 'select id, owner_id from public.sessions order by id'); check('B reads ownerless S1', r.rows.some(x => x.id === S(1) && x.owner_id === null));
r = await as('B', 'update public.sessions set events = $2::jsonb where id=$1', [S(1), '[]']); check('B cannot update ownerless', r.ok && r.n === 0);
r = await as('B', 'delete from public.sessions where id=$1', [S(1)]); check('B cannot delete ownerless', r.ok && r.n === 0);
r = await as('B', 'select count(*)::int c from public.players'); check('A players gone', r.rows[0].c === 1);
r = await as('su', 'select count(*)::int c from public.players where owner_id=$1', [U.A]); check('A players and profile deleted together (no cascade from players needed)', r.rows[0].c === 0);
r = await as('su', 'select (select count(*) from public.profiles where user_id=$1)::int p, (select count(*) from public.friend_codes where user_id=$1)::int c, (select count(*) from public.friendships)::int f', [U.A]); check('A profile code friendships gone', r.rows[0].p === 0 && r.rows[0].c === 0 && r.rows[0].f === 0, JSON.stringify(r.rows));
r = await as('B', 'select * from public.my_friends()'); check('B has no friends now', r.rows.length === 0);
// B deletes: orphan dropped
r = await as('B', 'select public.delete_my_account()'); check('B deletes account', r.ok, r.err);
r = await as('su', 'select count(*)::int c from public.sessions where owner_id is null'); check('ownerless sessions and tombstone dropped with last reader', r.rows[0].c === 0, JSON.stringify(r.rows));
// rollback (supabase/rollback/): down then up again on a fresh base; refused whole once friend data exists
{
  const down = fs.readFileSync(root + '../rollback/20261215000000_friends_down.sql', 'utf8');
  const up = fs.readFileSync(root + '20261215000000_friends.sql', 'utf8');
  const fresh = async () => { const d = new PGlite(); await d.exec(`create role anon nologin; create role authenticated nologin; create schema auth;
    create table auth.users (id uuid primary key, raw_user_meta_data jsonb);
    create function auth.uid() returns uuid language sql stable as $$ select null::uuid $$;`);
    await d.exec(fs.readFileSync(root + '20261207000000_accounts.sql', 'utf8'));
    await d.query('insert into auth.users values ($1, null)', [U.A]);
    await d.query("insert into public.players (id, name, owner_id) values ($1, 'A', $2)", [P.A, U.A]);
    await d.exec(up); return d; };
  const tables = "select count(*)::int c from pg_tables where schemaname = 'public'";
  let d = await fresh();
  let res = await d.exec(down).then(() => null, e => e.message);
  check('rollback applies on a base without friend data', res === null, res);
  r = await d.query(tables); check('rollback leaves the two accounts tables', r.rows[0].c === 2, JSON.stringify(r.rows));
  r = await d.query("select count(*)::int c from information_schema.columns where table_name = 'players' and column_name like 'avatar%'"); check('rollback drops the avatar columns', r.rows[0].c === 0);
  res = await d.exec(up).then(() => null, e => e.message); check('migration applies again after rollback', res === null, res);
  d = await fresh();
  await d.query('insert into auth.users values ($1, null)', [U.B]);
  await d.query("insert into public.players (id, name, owner_id) values ($1, 'A', $2)", [P.A, U.B]);
  res = await d.exec(down).then(() => null, e => e.message); await d.exec('rollback').catch(() => {});
  r = await d.query(tables); check('rollback refused whole once two accounts hold one id', res !== null && r.rows[0].c === 8, res + ' ' + JSON.stringify(r.rows));
}
console.log(`${n - fails}/${n}`);
process.exit(fails ? 1 : 0);
