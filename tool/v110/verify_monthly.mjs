// Atcha 1.1 backend check on PGlite: Bu Ay Biz (the monthly review).
//   ATCHA_PGLITE=<path to node_modules/@electric-sql/pglite> node tool/v110/verify_monthly.mjs
//
// Covers: the window (Turkey time, month lengths, year change), the plan fixed
// by the first starter, sealed answers (RLS + RPC), the reveal only when both
// submitted and only for items both answered and shared, skips and private
// items that leave no trace, "done" independence and the half/full seal,
// couple isolation, idempotent re-submit, the item list and KVKK export.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { db, repo } from '../v108/pg.mjs';

const A = '30000000-0000-0000-0000-00000000000a';
const B = '30000000-0000-0000-0000-00000000000b';
const C = '30000000-0000-0000-0000-00000000000c';
const D = '30000000-0000-0000-0000-00000000000d';
const E = '30000000-0000-0000-0000-00000000000e';
const c1 = '40000000-0000-0000-0000-000000000001';
const c2 = '40000000-0000-0000-0000-000000000002';
await db.exec(`
insert into auth.users (id, email) values ('${A}','a@x.test'),('${B}','b@x.test'),('${C}','c@x.test'),('${D}','d@x.test'),('${E}','e@x.test');
insert into public.profiles (id, display_name) values ('${A}','Ada'),('${B}','Bora'),('${C}','Cem'),('${D}','Deniz'),('${E}','Ece')
  on conflict (id) do update set display_name = excluded.display_name;
insert into public.couples (id, status, connected_at) values ('${c1}', 'active', now()), ('${c2}', 'active', now());
insert into public.couple_members (couple_id, user_id) values ('${c1}','${A}'),('${c1}','${B}'),('${c2}','${C}'),('${c2}','${D}');
grant usage on schema public to authenticated;`);

const setNow = (iso) => db.exec(`select set_config('atcha.monthly_now', '${iso}', false)`);
const as = async (uid, sql, params = []) => {
  await db.exec(`reset role; set role authenticated; select set_config('request.jwt.claim.sub', '${uid}', false);`);
  try { return (await db.query(sql, params)).rows; } finally { await db.exec('reset role'); }
};
const rpc = async (uid, fn, ...args) => {
  const ph = args.map((_, i) => `$${i + 1}`).join(', ');
  const row = (await as(uid, `select public.${fn}(${ph}) as r`, args))[0];
  return row.r;
};
const rejects = async (uid, fn, code, ...args) => {
  const ph = args.map((_, i) => `$${i + 1}`).join(', ');
  await assert.rejects(as(uid, `select public.${fn}(${ph}) as r`, args), (e) => String(e.message).includes(code),
    `${fn} should raise ${code}`);
};

// ─── 1. The window, in Turkey's time ─────────────────────────────────────────
const win = async (iso) => (await db.query(`select public.monthly_review_window_at('${iso}'::timestamptz) w`)).rows[0].w;
assert.equal((await win('2026-10-26T12:00:00+03:00')).phase, 'none');
let w = await win('2026-10-27T00:00:00+03:00');
assert.deepEqual([w.phase, w.month, w.days_left], ['open', '2026-10-01', 5], '31-day month opens on the 27th');
assert.equal((await win('2026-10-31T23:59:00+03:00')).days_left, 1);
assert.equal((await win('2026-11-25T12:00:00+03:00')).phase, 'none', '30-day month: 25th is not yet');
assert.equal((await win('2026-11-26T12:00:00+03:00')).phase, 'open', '30-day month opens on the 26th');
assert.equal((await win('2027-02-23T12:00:00+03:00')).phase, 'none', 'Feb 2027 has 28 days');
assert.equal((await win('2027-02-24T12:00:00+03:00')).phase, 'open');
assert.equal((await win('2028-02-24T12:00:00+03:00')).phase, 'none', 'leap year: 29 days');
assert.equal((await win('2028-02-25T12:00:00+03:00')).phase, 'open');
w = await win('2026-11-01T09:00:00+03:00');
assert.deepEqual([w.phase, w.month, w.days_left], ['grace', '2026-10-01', 2], 'grace: 1 and 2 of next month');
assert.equal((await win('2026-11-02T23:00:00+03:00')).days_left, 1);
assert.equal((await win('2026-11-03T00:00:00+03:00')).phase, 'none');
w = await win('2027-01-01T01:00:00+03:00');
assert.deepEqual([w.phase, w.month], ['grace', '2026-12-01'], 'year change: December reviewed on 1 January');
// Europe/Istanbul: 21:30 UTC on the 26th is already the 27th in Turkey.
assert.equal((await win('2026-10-26T21:30:00Z')).phase, 'open');
assert.equal((await win('2026-10-26T20:59:00Z')).phase, 'none');
// 21:01 UTC on the 31st is 1 November in Turkey: grace for October.
w = await win('2026-10-31T21:01:00Z');
assert.deepEqual([w.phase, w.month], ['grace', '2026-10-01']);

// ─── 2. Direct access is closed ──────────────────────────────────────────────
for (const t of ['monthly_reviews', 'monthly_review_answers', 'monthly_review_members', 'monthly_cards', 'monthly_review_items']) {
  await assert.rejects(as(A, `select * from public.${t}`), (e) => String(e.message).includes('permission denied'), `${t} is RPC-only`);
  await assert.rejects(as(A, `delete from public.${t}`), (e) => String(e.message).includes('permission denied'));
}
for (const call of [`monthly_review_now()`, `monthly_review_json('${c1}', '${A}', '2026-10-01')`,
  `monthly_card_json('${c1}', '${A}')`, `monthly_review_window_at(now())`, `monthly_review_actor()`]) {
  await assert.rejects(as(A, `select public.${call}`), (e) => String(e.message).includes('permission denied'),
    `${call} is not callable by clients`);
}

// ─── 3. The item list ────────────────────────────────────────────────────────
const items = (await db.query(`select key, kind, options, phase, max_chars from public.monthly_review_items order by key`)).rows;
assert.equal(items.length, 37, 'the canonical pool is 37 items');
assert.equal(items.filter((i) => i.kind === 'heart').length, 18);
assert.equal(items.filter((i) => i.kind === 'choice').length, 7);
assert.equal(items.filter((i) => i.phase === 'after').length, 2);
// The Dart list is the source: its keys are exactly these.
const dartFile = `${repo}/lib/features/monthly_review/domain/review_items.dart`;
if (fs.existsSync(dartFile)) {
  const dartKeys = [...fs.readFileSync(dartFile, 'utf8').matchAll(/^\s*'([a-z]{3}_\d{2})':/gm)].map((m) => m[1]).sort();
  assert.deepEqual(dartKeys, items.map((i) => i.key).sort(), 'Dart item keys == SQL item keys');
}

// ─── 4. Starting: the window, the plan ───────────────────────────────────────
const OCT = '2026-10-01';
const plan = ['rsp_02', 'tme_01', 'sup_01', 'apr_03', 'opn_02', 'sup_04', 'lod_01', 'opn_01'];
await setNow('2026-10-20T12:00:00+03:00');
await rejects(A, 'monthly_review_start', 'not_today', OCT, plan);
await setNow('2026-10-28T12:00:00+03:00');
await rejects(A, 'monthly_review_start', 'invalid_request', '2026-10-15', plan);
await rejects(A, 'monthly_review_start', 'invalid_request', OCT, ['rsp_02', 'rsp_02', 'tme_01']);
await rejects(A, 'monthly_review_start', 'invalid_request', OCT, ['rsp_02', 'tme_01']);
await rejects(A, 'monthly_review_start', 'invalid_request', OCT, ['rsp_02', 'tme_01', 'nope_01']);
await rejects(A, 'monthly_review_start', 'invalid_request', OCT, ['rsp_02', 'tme_01', 'opn_12']);
await rejects(E, 'monthly_review_start', 'partner_required', OCT, plan);
let sa = await rpc(A, 'monthly_review_start', OCT, plan);
assert.deepEqual(sa.plan, plan);
assert.equal(sa.exists, true);
assert.equal(sa.me.submitted, false);
assert.equal(sa.partner, null, 'no partner information before you have submitted');
// B starts with a different plan: the first writer wins.
let sb = await rpc(B, 'monthly_review_start', OCT, ['opn_01', 'rsp_02', 'tme_01']);
assert.deepEqual(sb.plan, plan, 'the plan is fixed by the first starter');
// Another couple does not see it, and gets its own.
const sc = await rpc(C, 'monthly_review_state', OCT);
assert.equal(sc.exists, false, 'couple isolation');

// ─── 5. Answers: validation, drafts, sealed ──────────────────────────────────
const save = (uid, key, o = {}) => rpc(uid, 'monthly_review_save', OCT, key, o.heart ?? null, o.body ?? null,
  o.choice ?? null, o.skipped ?? false, o.shared ?? true, o.starred ?? false);
await rejects(A, 'monthly_review_save', 'invalid_request', OCT, 'rsp_04', 3, null, null, false, true, false); // not in the plan
await rejects(A, 'monthly_review_save', 'invalid_request', OCT, 'nope_99', 3, null, null, false, true, false);
await rejects(A, 'monthly_review_save', 'invalid_answer', OCT, 'rsp_02', null, null, null, false, true, false); // heart needs a heart
await rejects(A, 'monthly_review_save', 'invalid_answer', OCT, 'rsp_02', 6, null, null, false, true, false);
await rejects(A, 'monthly_review_save', 'invalid_answer', OCT, 'opn_01', null, 'x'.repeat(41), null, false, true, false); // a word is short
await rejects(A, 'monthly_review_save', 'invalid_answer', OCT, 'apr_03', null, 'x'.repeat(501), null, false, true, false);
await rejects(A, 'monthly_review_save', 'not_revealed', OCT, 'opn_12', null, 'bir şey', null, false, true, false); // after-items wait
await rejects(E, 'monthly_review_save', 'partner_required', OCT, 'rsp_02', 3, null, null, false, true, false);

await save(A, 'rsp_02', { heart: 4, starred: true });
await save(A, 'tme_01', { heart: 2 });
await save(A, 'rsp_02', { heart: 5, starred: true }); // changing your mind is fine until you submit
await save(A, 'sup_01', { heart: 1, shared: false }); // answered, kept private
await save(A, 'apr_03', { body: '  Sabah çayımı hazırlaması.  ' });
await save(A, 'opn_02', { body: 'Pazar günü Bursa.' });
await save(A, 'sup_04', { skipped: true });
await save(A, 'lod_01', { heart: 2, starred: true });
await save(A, 'opn_01', { body: 'Yoğun' });
let st = await rpc(A, 'monthly_review_state', OCT);
const mine = Object.fromEntries(st.mine.map((r) => [r.key, r]));
assert.equal(mine.rsp_02.heart, 5);
assert.equal(mine.apr_03.body, 'Sabah çayımı hazırlaması.', 'trimmed');
assert.equal(mine.sup_04.skipped, true);
assert.equal(mine.sup_01.shared, false);
assert.equal(st.theirs, null, 'nothing of the partner while the answers are sealed');
assert.equal(st.partner, null, 'and no partner progress before you submitted');
// Sealed: B sees nothing of A, neither through the tables nor the RPC.
sb = await rpc(B, 'monthly_review_state', OCT);
assert.deepEqual(sb.mine, [], 'B has answered nothing');
assert.equal(sb.theirs, null);
assert.equal(sb.partner, null);
assert.equal(JSON.stringify(sb).includes('Yoğun'), false, 'A\'s word is nowhere in B\'s payload');

// A submits with a missing step: it counts as a skip, the answers lock.
await rejects(A, 'monthly_review_submit', 'invalid_request', OCT, JSON.stringify([{ key: 'opn_12', body: 'x' }]));
st = await rpc(A, 'monthly_review_submit', OCT);
assert.equal(st.me.submitted, true);
assert.equal(st.revealed_at, null, 'not opened until both submit');
assert.deepEqual(st.partner, { progress: 0 }, 'after submitting you may see how far the partner is, nothing more');
assert.equal(st.mine.length, plan.length, 'every step has a row (answered or skipped)');
assert.equal(st.mine.find((r) => r.key === 'tme_01').heart, 2);
assert.equal(st.mine.find((r) => r.key === 'sup_04').skipped, true);
await rejects(A, 'monthly_review_save', 'already_answered', OCT, 'rsp_02', 1, null, null, false, true, false);
const again = await rpc(A, 'monthly_review_submit', OCT, JSON.stringify([{ key: 'rsp_02', heart: 1 }]));
assert.equal(again.mine.find((r) => r.key === 'rsp_02').heart, 5, 'idempotent re-submit changes nothing');

// B is mid-way: A may see steps passed, never what.
await save(B, 'rsp_02', { heart: 4 });
await save(B, 'tme_01', { heart: 4 });
await save(B, 'sup_01', { heart: 5 });
st = await rpc(A, 'monthly_review_state', OCT);
assert.deepEqual(st.partner, { progress: 3 }, 'progress is a count of steps passed');
assert.equal(st.theirs, null);

// ─── 6. B submits all at once (spotty connection): the answers open ──────────
const batch = [
  { key: 'rsp_02', heart: 4 }, { key: 'tme_01', heart: 4 }, { key: 'sup_01', heart: 5 },
  { key: 'apr_03', body: 'Her sabah beni güldürmesi.' },
  { key: 'opn_02', body: 'Mutfakta makarna.', shared: false }, // kept private
  { key: 'sup_04', body: 'İş yoğunluğu.' },
  { key: 'lod_01', heart: 5, starred: true },
  { key: 'opn_01', body: 'Tatlı' },
];
sb = await rpc(B, 'monthly_review_submit', OCT, JSON.stringify(batch));
assert.ok(sb.revealed_at, 'both submitted: opened');
assert.equal(sb.partner, null, 'no more progress once open');
const theirs = Object.fromEntries(sb.theirs.map((r) => [r.key, r]));
assert.equal(theirs.rsp_02.heart, 5, 'A\'s shared heart');
assert.equal(theirs.apr_03.body, 'Sabah çayımı hazırlaması.');
assert.equal(theirs.opn_01.body, 'Yoğun');
assert.equal(theirs.lod_01.starred, true);
assert.equal(theirs.sup_01, undefined, 'A kept sup_01 private: not returned');
assert.equal(theirs.sup_04, undefined, 'A skipped sup_04: B\'s own answer does not make A\'s skip visible, nor A\'s absence');
assert.equal(sb.theirs.some((r) => r.key === 'opn_02'), false, 'reciprocal: B shared nothing for opn_02');
// A sees B's, with the same rules.
st = await rpc(A, 'monthly_review_state', OCT);
const theirsA = Object.fromEntries(st.theirs.map((r) => [r.key, r]));
assert.equal(theirsA.opn_01.body, 'Tatlı');
assert.equal(theirsA.apr_03.body, 'Her sabah beni güldürmesi.');
assert.equal(theirsA.opn_02, undefined, 'B\'s private opn_02 is not returned');
assert.equal(theirsA.sup_04, undefined, 'A skipped sup_04, so B\'s sup_04 is not returned');
assert.equal(theirsA.sup_01, undefined, 'A kept sup_01 private');
assert.equal(JSON.stringify(st.theirs).includes('Mutfakta'), false, 'B\'s private text is nowhere');
// The card exists, empty seal for both.
assert.equal(st.card.seal, 0);
assert.equal(st.card.scene, 'lying', 'October\'s scene');
assert.equal(sb.card.id, st.card.id);
assert.equal(st.card.sealed_at, null);

// ─── 7. Topic: either can choose, the second can switch ──────────────────────
await rejects(A, 'monthly_review_choose_topic', 'invalid_request', OCT, 'rsp_04'); // not in the plan
await rejects(A, 'monthly_review_choose_topic', 'invalid_request', OCT, null);
st = await rpc(A, 'monthly_review_choose_topic', OCT, 'lod_01');
assert.deepEqual(st.topic, { key: 'lod_01', mine: true });
sb = await rpc(B, 'monthly_review_choose_topic', OCT, 'sup_01');
assert.deepEqual(sb.topic, { key: 'sup_01', mine: true }, 'the one who chooses second can change it');
st = await rpc(A, 'monthly_review_state', OCT);
assert.deepEqual(st.topic, { key: 'sup_01', mine: false });
st = await rpc(A, 'monthly_review_choose_topic', OCT, 'none');
assert.equal(st.topic.key, 'none', 'the right to choose none');
st = await rpc(A, 'monthly_review_choose_topic', OCT, 'lod_01');

// ─── 8. Done is yours alone; the seal fills half, then fully ─────────────────
await save(A, 'opn_12', { body: 'Eğer pazar akşamı olursa hafta planını birlikte yapalım.' });
await save(A, 'opn_13', { body: 'Perşembe akşamı yemeği ben yapayım.', shared: false });
await rejects(A, 'monthly_review_save', 'invalid_answer', OCT, 'opn_12', null, 'x'.repeat(161), null, false, true, false);
st = await rpc(A, 'monthly_review_done', OCT);
assert.equal(st.me.done, true);
assert.equal(st.card.seal, 1, 'half: your tap');
assert.equal(st.card.sealed_at, null);
assert.equal(st.theirs.some((r) => r.key === 'opn_12'), false, 'no promises until sealed');
// B has not tapped: nothing about A's tap leaks into B's payload.
sb = await rpc(B, 'monthly_review_state', OCT);
assert.equal(sb.me.done, false);
assert.equal(sb.card.seal, 0, 'B\'s seal is empty until B taps');
assert.equal(JSON.stringify(sb).includes('done_at":"2'), false, 'no timestamp of A\'s tap');
assert.equal(sb.card.sealed_at, null);
assert.equal(Object.keys(sb.me).sort().join(), 'done,done_at,started,submitted,submitted_at');
let cards = await rpc(B, 'monthly_review_cards');
assert.equal(cards.length, 1);
assert.equal(cards[0].seal, 0, 'the collection follows the same rule');
cards = await rpc(A, 'monthly_review_cards');
assert.equal(cards[0].seal, 1);
assert.deepEqual(cards[0].words.map((x) => x.text), ['Yoğun', 'Tatlı'], 'mine first, both words');
assert.deepEqual(cards[0].promises.map((p) => p.key), ['opn_12'], 'only my own promise while half sealed');
// Idempotent.
st = await rpc(A, 'monthly_review_done', OCT);
assert.equal(st.card.seal, 1);
// B taps: sealed for both.
await save(B, 'opn_13', { body: 'Alışveriş listesini ben tutayım.' });
sb = await rpc(B, 'monthly_review_done', OCT);
assert.equal(sb.card.seal, 2);
assert.ok(sb.card.sealed_at);
assert.ok(sb.theirs.find((r) => r.key === 'opn_12'), 'A\'s promise opens for B once sealed');
assert.equal(sb.theirs.find((r) => r.key === 'opn_13'), undefined, 'A kept opn_13 private');
st = await rpc(A, 'monthly_review_state', OCT);
assert.equal(st.card.seal, 2);
assert.ok(st.theirs.find((r) => r.key === 'opn_13'));
cards = await rpc(A, 'monthly_review_cards');
assert.deepEqual(cards[0].promises.map((p) => `${p.mine ? 'a' : 'b'}:${p.key}`), ['a:opn_12', 'b:opn_13']);
assert.equal(cards[0].topic, 'lod_01');
// Another couple has no card.
assert.deepEqual(await rpc(C, 'monthly_review_cards'), []);

// ─── 9. Not time-limited after the window; the window gates private answers ─
await setNow('2026-11-02T20:00:00+03:00'); // grace
st = await rpc(A, 'monthly_review_done', OCT);
assert.equal(st.card.seal, 2);
await setNow('2026-12-10T12:00:00+03:00');
st = await rpc(A, 'monthly_review_state', OCT);
assert.equal(st.card.seal, 2, 'readable any time');
await save(A, 'opn_12', { body: 'Sonradan yazdım.' });
await rejects(A, 'monthly_review_start', 'not_today', '2026-11-01', plan);

// ─── 10. A second month in the grace tail, and the late partner ──────────────
await setNow('2026-11-30T09:00:00+03:00');
const NOV = '2026-11-01';
const plan2 = ['rsp_02', 'tme_01', 'sup_01'];
await rpc(C, 'monthly_review_start', NOV, plan2);
await setNow('2026-12-02T09:00:00+03:00'); // grace for November
await rpc(D, 'monthly_review_start', NOV, plan2);
const sd = await rpc(D, 'monthly_review_submit', NOV, JSON.stringify([{ key: 'rsp_02', heart: 3 }]));
assert.equal(sd.me.submitted, true);
await setNow('2026-12-03T09:00:00+03:00'); // the window closed
await rejects(C, 'monthly_review_submit', 'not_today', NOV);
st = await rpc(C, 'monthly_review_state', NOV);
assert.equal(st.me.submitted, false, 'C can no longer submit; D\'s answers stay sealed');
assert.equal(st.theirs, null);
// A review nobody joined cannot be started after the window.
await rejects(A, 'monthly_review_start', 'not_today', NOV, plan2);

// ─── 11. KVKK export ─────────────────────────────────────────────────────────
const exp = await rpc(A, 'export_my_data');
assert.ok(Array.isArray(exp.monthly_reviews), 'export includes monthly_reviews');
assert.equal(exp.monthly_reviews.length, 1);
const m0 = exp.monthly_reviews[0];
assert.equal(m0.month, OCT);
assert.ok(m0.mine.some((r) => r.item === 'opn_01' && r.text === 'Yoğun'));
assert.ok(m0.mine.some((r) => r.item === 'sup_01' && r.shared === false), 'my private answer is mine to export');
assert.ok(m0.partner.some((r) => r.item === 'opn_01' && r.text === 'Tatlı'));
assert.equal(m0.partner.some((r) => r.text === 'Mutfakta makarna.'), false, 'the partner\'s private answer is not in my export');
assert.ok(exp.profile !== undefined && exp.answers !== undefined, 'the earlier export is intact');
const expC = await rpc(C, 'export_my_data');
assert.equal(expC.monthly_reviews.length, 1);
assert.equal(expC.monthly_reviews[0].partner.length, 0, 'no partner answers before the answers opened');
await assert.rejects(as(A, 'select public.export_my_data_before_monthly()'), (e) => String(e.message).includes('permission denied'));

console.log('monthly review ok');
process.exit(0);
