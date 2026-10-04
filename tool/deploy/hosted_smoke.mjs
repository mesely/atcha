// Smoke test of a hosted Atcha backend: two throwaway users go through the
// invite flow and the shared start date, then are deleted.
//
//   SUPABASE_SERVICE_ROLE_KEY=<service role> node tool/deploy/hosted_smoke.mjs tool/deploy/client.env
//
// client.env holds SUPABASE_URL and SUPABASE_ANON_KEY. The service-role key
// is read from the environment only (never from a file in the repository)
// and is used for two things: creating the two confirmed test users and
// deleting them afterwards. Everything else runs as those users with the
// anon key, exactly like the app. Prints outcomes, never keys.
import fs from 'node:fs';
import assert from 'node:assert/strict';
import crypto from 'node:crypto';

const file = process.argv[2] ?? 'tool/deploy/client.env';
const env = Object.fromEntries(
  fs.readFileSync(file, 'utf8').split('\n')
    .map((l) => l.trim()).filter((l) => l && !l.startsWith('#') && l.includes('='))
    .map((l) => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1)]),
);
const url = env.SUPABASE_URL;
const anon = env.SUPABASE_ANON_KEY;
const service = process.env.SUPABASE_SERVICE_ROLE_KEY;
// ATCHA_SMOKE_ALLOW_HTTP=1 runs it against the local stack (to test this script).
assert.ok(url?.startsWith('https://') || process.env.ATCHA_SMOKE_ALLOW_HTTP === '1',
  'SUPABASE_URL must be the hosted https URL');
assert.ok(anon, 'SUPABASE_ANON_KEY missing');
assert.ok(service, 'Set SUPABASE_SERVICE_ROLE_KEY in the environment for this run');
assert.notEqual(anon, service, 'client.env must hold the anon key, not the service role');

async function call(path, { method = 'POST', token = anon, key = anon, body } = {}) {
  const res = await fetch(`${url}${path}`, {
    method,
    headers: { apikey: key, Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* not json */ }
  return { status: res.status, json, text };
}

const run = crypto.randomBytes(4).toString('hex');
const users = [];
async function user(name) {
  const email = `atcha-smoke-${run}-${name}@example.com`;
  const password = crypto.randomBytes(18).toString('base64url');
  const made = await call('/auth/v1/admin/users', {
    token: service, key: service, body: { email, password, email_confirm: true },
  });
  assert.equal(made.status, 200, `create ${name}: ${made.status} ${made.text}`);
  users.push(made.json.id);
  const s = await call('/auth/v1/token?grant_type=password', { body: { email, password } });
  assert.equal(s.status, 200, `sign in ${name}: ${s.status}`);
  const token = s.json.access_token;
  return { name, rpc: (fn, args = {}) => call(`/rest/v1/rpc/${fn}`, { token, body: args }) };
}

const ok = (label) => console.log(`ok  ${label}`);
try {
  const anonState = await call('/rest/v1/rpc/get_session_state', { body: {} });
  assert.ok(anonState.status >= 400, 'anon must not call get_session_state');
  ok('anon cannot call RPCs');

  const a = await user('a');
  const b = await user('b');
  ok('two confirmed users signed in');

  const fresh = await a.rpc('get_session_state');
  assert.equal(fresh.status, 200, fresh.text);
  assert.equal(fresh.json.onboarded, false);
  ok('get_session_state');

  let r = await a.rpc('save_onboarding_couple', {
    p_relationship_start: '2021-06-12', p_long_distance: false, p_timezone: 'Europe/Istanbul',
  });
  assert.equal(r.status, 204, `save_onboarding_couple: ${r.status} ${r.text}`);
  const inv = await a.rpc('create_invite');
  assert.equal(inv.status, 200, inv.text);
  const code = inv.json[0].code;
  ok('A saved the start date and created an invite');

  const preview = await b.rpc('preview_invite', { p_code: code });
  assert.equal(preview.status, 200, preview.text);
  r = await b.rpc('accept_invite', { p_code: code });
  assert.equal(r.status, 200, `accept_invite: ${r.text}`);
  r = await b.rpc('complete_onboarding', {
    p_display_name: 'Smoke B', p_relationship_start: null, p_long_distance: false, p_timezone: 'Europe/Istanbul',
  });
  assert.equal(r.status, 204, r.text);
  r = await a.rpc('complete_onboarding', {
    p_display_name: 'Smoke A', p_relationship_start: '2021-06-12', p_long_distance: false, p_timezone: 'Europe/Istanbul',
  });
  assert.equal(r.status, 204, r.text);
  ok('B joined with the code; both onboarded');

  for (const u of [a, b]) {
    const s = await u.rpc('get_session_state');
    assert.equal(s.json.couple.status, 'active');
    assert.equal(s.json.couple.relationship_start, '2021-06-12', `${u.name} sees the shared date`);
  }
  ok('both see the same shared relationship_start');

  const ta = await a.rpc('get_today', { p_timezone: 'Europe/Istanbul' });
  const tb = await b.rpc('get_today', { p_timezone: 'Europe/Istanbul' });
  assert.equal(ta.status, 200, ta.text);
  assert.ok(ta.json.item?.id, 'a daily question exists (content seed applied)');
  assert.equal(ta.json.item.id, tb.json.item.id);
  ok('Today: one shared daily question');

  const store = await call('/functions/v1/verify-purchase', { body: {} });
  console.log(`info verify-purchase answered ${store.status} (401/503 without a user/store credentials is expected)`);
  console.log('\nHosted smoke test PASSED');
} finally {
  for (const id of users) {
    await call(`/auth/v1/admin/users/${id}`, { method: 'DELETE', token: service, key: service });
  }
}
