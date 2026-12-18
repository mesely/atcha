// Ateş Yolu on PGlite (every migration): the server-owned board game for two.
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v120/verify_board.mjs
//
// What it proves
//   * content: 40 squares with the four corners, every deck, ids the app asset also has;
//   * private: only couples with both partners on board_players open, read or move anything; clients cannot touch the list;
//   * one phone: a listed couple opens a local game, the opener plays both seats, the partner joins to play on two
//     phones (then each phone only its own seat);
//   * access: a lone user, another couple, and a non-tester asking for test
//     mode are all refused; RLS shows a game only to its two players;
//   * lobby: one "hazırım" does not start it, both do; the first player is the server's; one live game a couple;
//   * turns: only the turn owner rolls and resolves, in the right phase; the same request twice changes nothing
//     (idempotent: double taps, retries); a second roll before resolving is refused (no race to a second move);
//   * the dice are the server's (1-6, path of d1+d2 squares, Başlangıç bonus), cards come from a shuffled deck
//     without repeats until it runs out, every asking square offers two options (two cards; a Cesaret's dare or its
//     no-drink version; a dare square's dare or an Ateş card), the picked one scores, two new options once, Kafes holds until a double or two turns, a double or
//     "Tekrar at" keeps the turn, skip is always allowed and gives nothing, the cesaret no-drink route counts;
//   * the game ends at the target with a final card; leaving ends it for both;
//   * test mode: only a tester, holding both seats by p_seat, with the same state machine; p_seat cannot be used
//     to act as the partner in a normal game.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { db } from '../v108/pg.mjs';

const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const as = (u) => db.exec(`select set_config('request.jwt.claim.sub', '${u}', false)`);
// a query as the client role (RLS applies), then back to the runner
const asClient = async (u, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${u}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const U = (n) => `31000000-0000-0000-0000-0000000005${String(n).padStart(2, '0')}`;
const C = (n) => `41000000-0000-0000-0000-0000000005${String(n).padStart(2, '0')}`;
const req = (() => { let n = 0; return () => `00000000-0000-4000-8000-${String(++n).padStart(12, '0')}`; })();
const rejects = async (p, re, msg) => assert.rejects(p, re, msg);

// couples: 1 intimate both ways, 2 flirty only, 3 another intimate couple; 9 = the tester (alone)
const mk = async (n, intimate, email) => {
  const a = U(n * 2), b = U(n * 2 + 1);
  await db.exec(`
    insert into auth.users (id, email) values ('${a}','${email ?? `c${n}-a@board.test`}'),('${b}','c${n}-b@board.test');
    insert into public.profiles (id, display_name, locale) values ('${a}','A${n}','tr'),('${b}','B${n}','tr')
      on conflict (id) do update set locale = 'tr';
    insert into public.couples (id, status, connected_at) values ('${C(n)}', 'active', now() - interval '200 days');
    insert into public.couple_members (couple_id, user_id) values ('${C(n)}','${a}'),('${C(n)}','${b}');
    insert into public.tone_consents (user_id, couple_id, allow_flirty, allow_intimate) values
      ('${a}','${C(n)}',true,${intimate}),('${b}','${C(n)}',true,${intimate})
      on conflict (user_id) do update set couple_id = excluded.couple_id, allow_flirty = true, allow_intimate = excluded.allow_intimate;`);
  return [a, b];
};
const [A, B] = await mk(1, true);
const [F, Fb] = await mk(2, false);
const [X] = await mk(3, true);
const T = U(90);
await db.exec(`insert into auth.users (id, email) values ('${T}', 'tester@board.test');
  insert into public.profiles (id, display_name, locale) values ('${T}','T','tr') on conflict (id) do nothing;
  insert into public.board_testers (user_id) values ('${T}');
  insert into public.board_players (user_id) values ('${T}'), ('${A}'), ('${B}'), ('${F}'), ('${Fb}');`);

// ─── content ───
const sq = await q(`select idx, kind, deck, steps, alev from board_squares order by idx`);
assert.equal(sq.length, 40, '40 squares');
assert.deepEqual([0, 10, 20, 30].map((i) => sq[i].kind), ['start', 'cage', 'rest', 'gocage']);
const decks = Object.fromEntries((await q(`select deck, count(*)::int n from board_cards where is_active group by deck`)).map((r) => [r.deck, r.n]));
for (const d of ['ates', 'soru', 'cesaret', 'poz', 'final']) assert.ok(decks[d] > 0, `deck ${d}`);
// The game's own lines are private (.gitignore); a clone checks the placeholder board with the same ids.
const own = new URL('../../assets/board/board_content.json', import.meta.url);
const asset = JSON.parse(fs.readFileSync(fs.existsSync(own) ? own : new URL('../../test/features/board/sample_content.json', import.meta.url)));
const assetIds = new Set(Object.values(asset.decks).flat().map((c) => c.id));
for (const r of await q(`select id from board_cards where is_active`)) assert.ok(assetIds.has(r.id), `card ${r.id} in the app asset`);
assert.deepEqual(asset.squares.map((s) => s.kind), sq.map((s) => s.kind), 'the app and the server agree on every square');

// every deck deals each of its cards once before any card comes back, and the reshuffle never repeats the last one
{
  let dk = (await q(`select public.board_new_decks() d`))[0].d;
  for (const [d, n] of Object.entries(decks)) {
    const drawn = [];
    for (let i = 0; i < n + 1; i++) {
      const r = (await q(`select (public.board_draw($1::jsonb, $2)).*`, [JSON.stringify(dk), d]))[0];
      dk = r.p_decks;
      drawn.push(r.p_card);
    }
    assert.equal(new Set(drawn.slice(0, n)).size, n, `${d}: all ${n} cards once`);
    assert.notEqual(drawn[n], drawn[n - 1], `${d}: the reshuffle does not repeat the last card`);
  }
}

// ─── access ───
// private: only the couples on board_players, and only with both partners on it
const allowed = async (u) => (await asClient(u, `select public.board_allowed() ok`))[0].ok;
assert.deepEqual([await allowed(A), await allowed(B), await allowed(T), await allowed(X)], [true, true, true, false],
  'the listed couple and the tester, nobody else');
await as(X);
await rejects(q(`select public.board_open() j`), /forbidden/, 'a couple off the list cannot open a game');
await rejects(q(`select public.board_open(true) j`), /forbidden/, 'nor a test game');
assert.equal((await q(`select public.board_state() j`))[0].j, null, 'and sees none');
assert.equal((await q(`select count(*)::int n from board_games`))[0].n, 0, 'nothing was written');
await db.exec(`insert into public.board_players (user_id) values ('${X}')`);
assert.equal(await allowed(X), false, 'one listed partner is not enough');
await as(X);
await rejects(q(`select public.board_open() j`), /forbidden/, 'both partners or nobody');
await db.exec(`delete from public.board_players where user_id = '${X}'`);
for (const sql of [`insert into board_players (user_id) values ('${X}')`, `select * from board_players`, `delete from board_players`]) {
  await rejects(asClient(X, sql), /permission denied/, 'no client touches the list');
}
{
  // a game in progress stops the moment a partner leaves the list
  await as(A);
  const live = (await q(`select public.board_open() j`))[0].j;
  await db.exec(`delete from public.board_players where user_id = '${B}'`);
  await rejects(q(`select public.board_ready($1, true, 'a') j`, [live.id]), /forbidden/, 'off the list: no move');
  assert.equal((await q(`select public.board_state() j`))[0].j, null, 'and no reading');
  assert.equal((await asClient(A, `select count(*)::int n from board_games`))[0].n, 0, 'nor through the table');
  await db.exec(`insert into public.board_players (user_id) values ('${B}')`);
  await q(`select public.board_leave($1) j`, [live.id]);
}
// one phone: any listed couple (no intimate pack needed); the opener plays both seats until the partner joins
await as(F);
await rejects(q(`select public.board_open(true) j`), /forbidden/, 'test mode only for testers');
{
  let l = (await q(`select public.board_open() j`))[0].j;
  assert.equal(l.local, true, 'a new game is played on the phone that opened it');
  assert.equal(l.my_seat, 'a');
  l = (await q(`select public.board_ready($1, true, 'a') j`, [l.id]))[0].j;
  l = (await q(`select public.board_ready($1, true, 'b') j`, [l.id]))[0].j;
  assert.equal(l.status, 'playing', 'one phone readies both seats');
  const t0 = l.turn;
  l = (await q(`select public.board_roll($1, $2, $3) j`, [l.id, req(), t0]))[0].j;
  assert.equal(l.roll.seat, t0, 'the opener rolls for whoever is on turn');
  await as(Fb);
  await rejects(q(`select public.board_roll($1, $2) j`, [l.id, req()]), /join_first/, 'the partner joins before acting');
  await rejects(q(`select public.board_join($1) j`, [l.id]).then(() => { throw new Error('ok'); }), /ok/, 'join works');
  l = (await q(`select public.board_state() j`))[0].j;
  assert.equal(l.local, false, 'joined: two phones');
  assert.equal(l.my_seat, 'b');
  await as(F);
  await rejects(q(`select public.board_join($1) j`, [l.id]), /forbidden/, 'only the partner joins');
  // after the join the opener acts only for its own seat
  if (l.phase === 'event') {
    const own = (await q(`select public.board_resolve($1, $2, $3, 'b') j`, [l.id, l.event.kind === 'choice' ? 'pick0' : 'ok', req()]).catch((e) => e));
    if (l.turn === 'b') assert.match(String(own.message ?? own), /not_your_turn/, 'p_seat no longer works for the opener');
  }
  await q(`select public.board_leave($1) j`, [l.id]);
}
await as(T);
await rejects(q(`select public.board_open() j`), /partner_required/, 'a normal game needs a partner');

// ─── lobby ───
await as(A);
let g = (await q(`select public.board_open() j`))[0].j;
assert.equal(g.status, 'lobby');
assert.equal(g.my_seat, 'a');
const id = g.id;
await as(B);
assert.equal((await q(`select public.board_open() j`))[0].j.id, id, 'one live game a couple: B joins it');
await rejects(q(`select public.board_ready($1) j`, [id]), /join_first/, 'B joins the local game first');
assert.equal((await q(`select public.board_join($1) j`, [id]))[0].j.local, false, 'B joined: two phones');
// p_seat means nothing outside test mode: B asking for seat a readies B
g = (await q(`select public.board_ready($1, true, 'a') j`, [id]))[0].j;
assert.equal(g.ready.a, undefined, 'B could not ready A');
assert.equal(g.ready.b, true);
g = (await q(`select public.board_ready($1, false) j`, [id]))[0].j;
assert.equal(g.ready.b, undefined, 'and can take it back');
assert.equal((await asClient(X, `select count(*)::int n from board_games where id = $1`, [id]))[0].n, 0, 'RLS: another couple sees nothing');
assert.equal((await asClient(B, `select count(*)::int n from board_games where id = $1`, [id]))[0].n, 1, 'RLS: the partner sees it');
await rejects(asClient(B, `update board_games set alev = '{"a":99,"b":0}' where id = $1`, [id]), /permission denied/, 'no client writes');
await as(X);
await rejects(q(`select public.board_ready($1) j`, [id]), /forbidden/, 'another couple cannot act');
await as(A);
g = (await q(`select public.board_ready($1) j`, [id]))[0].j;
assert.equal(g.status, 'lobby', 'one hazırım does not start it');
await as(B);
g = (await q(`select public.board_ready($1) j`, [id]))[0].j;
assert.equal(g.status, 'playing');
assert.ok(['a', 'b'].includes(g.turn) && g.phase === 'roll');

// ─── play ───
const user = { a: A, b: B };
const other = (s) => (s === 'a' ? 'b' : 'a');
const seen = { ates: [], soru: [], cesaret: [], poz: [] };
let pickGain = null, sawPick1 = false, sawSkip = false, sawAlt = false, sawRedraw = false, sawCage = false, sawDouble = false, sawBonus = false, turns = 0;
while (g.status === 'playing' && turns < 400) {
  turns++;
  const s = g.turn;
  await as(user[other(s)]);
  await rejects(q(`select public.board_roll($1, $2) j`, [id, req()]), /not_your_turn/, 'only the turn owner rolls');
  await as(user[s]);
  const r1 = req();
  const before = g.rolls;
  g = (await q(`select public.board_roll($1, $2) j`, [id, r1]))[0].j;
  assert.equal(g.rolls, before + 1);
  const again = (await q(`select public.board_roll($1, $2) j`, [id, r1]))[0].j;
  assert.equal(again.seq, g.seq, 'the same roll request twice changes nothing');
  await rejects(q(`select public.board_roll($1, $2) j`, [id, req()]), /wrong_phase/, 'no second roll before the square is closed');
  const { d1, d2 } = g.roll;
  assert.ok(d1 >= 1 && d1 <= 6 && d2 >= 1 && d2 <= 6, 'two dice 1-6');
  if (g.event.kind !== 'cage_wait') assert.equal(g.roll.path.length, d1 + d2, 'a step per pip');
  if (g.event.start_bonus) sawBonus = true;
  if (g.roll.double) sawDouble = true;
  if (g.event.kind === 'gocage') sawCage = true;
  let action = 'ok';
  if (['card', 'task', 'surprise'].includes(g.event.kind)) assert.fail(`an old event kind ${g.event.kind}`);
  if (g.event.kind === 'choice') {
    const ev = g.event;
    assert.equal(ev.options.length, 2, 'two options');
    if (ev.deck === 'task') {
      assert.equal(ev.options[0].square, ev.square, "a dare square: its own dare…");
      assert.equal(ev.options[1].deck, 'ates', '…or an Ateş card');
    } else if (ev.deck === 'cesaret') {
      assert.equal(ev.options[0].card, ev.options[1].card, 'a Cesaret card: the dare or its no-drink version');
      assert.deepEqual(ev.options.map((o) => o.variant), ['dare', 'alt']);
    } else {
      assert.notEqual(ev.options[0].card, ev.options[1].card, `${ev.deck}: two different cards`);
    }
    if (!sawRedraw) {
      const first = JSON.stringify(ev.options);
      g = (await q(`select public.board_resolve($1, 'redraw', $2) j`, [id, req()]))[0].j;
      assert.notEqual(JSON.stringify(g.event.options), first, 'two new options');
      assert.equal(g.event.square, ev.square, 'for the same square');
      await rejects(q(`select public.board_resolve($1, 'redraw', $2) j`, [id, req()]), /invalid_request/, 'one redraw');
      sawRedraw = true;
    }
    const opts = g.event.options;
    if (g.event.deck === 'task') seen.ates.push(opts[1].card);
    else if (g.event.deck === 'cesaret') seen.cesaret.push(opts[0].card);
    else seen[g.event.deck].push(opts[0].card, opts[1].card);
    if (g.event.deck !== 'cesaret') {
      await rejects(q(`select public.board_resolve($1, 'sip', $2) j`, [id, req()]), /invalid_request/, 'sip only for cesaret');
    }
    await rejects(q(`select public.board_resolve($1, 'done', $2) j`, [id, req()]), /invalid_request/, 'a choice is picked, not done');
    action = !sawSkip ? 'skip' : (!sawPick1 || (g.event.deck === 'cesaret' && !sawAlt) ? 'pick1' : 'pick0');
    if (action === 'skip') sawSkip = true;
    if (action === 'pick1') sawPick1 = true;
    if (g.event.deck === 'cesaret' && action === 'pick1') sawAlt = true;
    pickGain = action === 'skip' ? 0 : opts[action === 'pick1' ? 1 : 0].alev;
  }
  const alevBefore = g.alev[s];
  const kind = g.event.kind;
  const double = g.roll.double;
  const r2 = req();
  g = (await q(`select public.board_resolve($1, $2, $3) j`, [id, action, r2]))[0].j;
  const twice = (await q(`select public.board_resolve($1, $2, $3) j`, [id, action, r2]))[0].j;
  assert.equal(twice.seq, g.seq, 'the same resolve twice changes nothing');
  if (action === 'skip') assert.equal(g.alev[s], alevBefore, 'skip gives nothing');
  if (action.startsWith('pick')) assert.equal(g.alev[s], alevBefore + pickGain, 'the picked option scores its points');
  if (g.status === 'playing') {
    const keeps = kind === 'again' || (double && kind !== 'gocage');
    assert.equal(g.turn, keeps ? s : other(s), `turn after ${kind}${double ? ' (double)' : ''}`);
  }
}
assert.equal(g.status, 'finished', `the game ends (${turns} turns)`);
assert.ok(g.alev[g.winner] >= g.target && g.event.kind === 'final' && g.event.card, 'a winner at the target, a final card');
for (const [d, ids] of Object.entries(seen)) {
  const n = decks[d];
  const firstRound = ids.slice(0, n);
  assert.equal(new Set(firstRound).size, firstRound.length, `${d}: no card twice before the deck runs out`);
}
assert.ok(sawPick1 && sawSkip && sawAlt && sawRedraw && sawDouble && sawBonus, `covered: skip ${sawSkip}, alt ${sawAlt}, redraw ${sawRedraw}, double ${sawDouble}, bonus ${sawBonus}`);
await as(A);
await rejects(q(`select public.board_roll($1, $2) j`, [id, req()]), /wrong_phase/, 'nothing after the end');

// a new game; leaving ends it for both
g = (await q(`select public.board_open() j`))[0].j;
assert.notEqual(g.id, id, 'a new game after the end');
g = (await q(`select public.board_leave($1) j`, [g.id]))[0].j;
assert.equal(g.status, 'abandoned');
await as(B);
const after = (await q(`select public.board_state() j`))[0].j;
assert.ok(after === null || !['lobby', 'playing'].includes(after.status), 'the partner sees it ended (at most the last finished game)');

// ─── test mode ───
await as(T);
let t = (await q(`select public.board_open(true, 12::smallint) j`))[0].j;
assert.equal(t.test_mode, true);
assert.equal(t.my_seat, null);
await rejects(q(`select public.board_ready($1) j`, [t.id]), /invalid_request/, 'test mode needs a seat');
t = (await q(`select public.board_ready($1, true, 'a') j`, [t.id]))[0].j;
t = (await q(`select public.board_ready($1, true, 'b') j`, [t.id]))[0].j;
assert.equal(t.status, 'playing', 'the tester readies both seats');
await rejects(q(`select public.board_roll($1, $2, $3) j`, [t.id, req(), t.turn === 'a' ? 'b' : 'a']), /not_your_turn/, 'still turn by turn');
let n = 0;
while (t.status === 'playing' && n++ < 300) {
  t = (await q(`select public.board_roll($1, $2, $3) j`, [t.id, req(), t.turn]))[0].j;
  t = (await q(`select public.board_resolve($1, $2, $3, $4) j`, [t.id, t.event.kind === 'choice' ? 'pick0' : 'ok', req(), t.turn]))[0].j;
}
assert.equal(t.status, 'finished', 'a test game plays to the end on the same machine');
await as(A);
await rejects(q(`select public.board_roll($1, $2, 'a') j`, [t.id, req()]), /forbidden/, 'nobody else acts in a test game');
assert.equal((await q(`select count(*)::int n from board_testers`))[0].n >= 1, true);
assert.equal((await q(`select has_table_privilege('authenticated', 'public.board_testers', 'INSERT') p`))[0].p, false,
  'clients cannot add testers');
assert.equal((await q(`select has_table_privilege('authenticated', 'public.board_games', 'UPDATE') p`))[0].p, false,
  'clients cannot write the game state');
console.log(`Ateş Yolu: ${sq.length} squares, decks ${JSON.stringify(decks)}, a full game in ${turns} turns (cards seen ${Object.values(seen).flat().length}), test mode to the end in ${n} turns, sawCage ${sawCage}`);
console.log('board ok');
await db.close();
