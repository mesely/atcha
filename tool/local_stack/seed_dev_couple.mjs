// DEV ONLY: seeds the local test couple (Selman + Hilal) on the LOCAL stack.
//
//   node tool/local_stack/seed_dev_couple.mjs [env-file]
//   (default env file: tool/.stack/docker/env; docker.sh start runs it)
//
// What it guarantees (idempotent, safe to re-run):
//   * two confirmed accounts, slmnylmz2002@gmail.com (Selman) and
//     hilalsayarr5@gmail.com (Hilal), with the local-only password that the
//     app's debug-only DevSignIn uses (lib/features/auth/data/dev_sign_in.dart);
//   * both onboarded, linked through the real flow (complete_onboarding →
//     create_invite → accept_invite), so the couple is exactly what two real
//     users would have;
//   * the shared relationship_start is 2026-05-31 (couples row, read by both);
//   * profile photos from selman.jpg / hilal.jpg (repository root, or
//     ATCHA_DEV_PHOTOS_DIR), resized to 512 px and stripped of metadata,
//     uploaded to avatars/<uid>/… exactly like the app does.
//
// It refuses any backend that is not on this machine. The service-role key
// is used only to create/confirm the two accounts (GoTrue admin API);
// everything else runs as the users with the anon key, like the app.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const envFile = process.argv[2] ?? path.join(ROOT, 'tool/.stack/docker/env');
const env = Object.fromEntries(
  fs.readFileSync(envFile, 'utf8').split('\n')
    .filter((l) => l.includes('=') && !l.startsWith('#'))
    .map((l) => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1)]),
);
const URL_ = env.SUPABASE_URL;
const ANON = env.SUPABASE_ANON_KEY;
const SERVICE = env.SUPABASE_SERVICE_ROLE_KEY;
const host = new URL(URL_).hostname;
if (!['127.0.0.1', 'localhost', '::1'].includes(host) && !host.endsWith('.localhost')) {
  console.error(`Refusing: ${host} is not a local stack. The dev couple is local only.`);
  process.exit(2);
}

// Must match DevSignIn.localPassword in lib/features/auth/data/dev_sign_in.dart.
const PASSWORD = 'atcha-local-dev-couple-only';
const START = '2026-05-31';
const TZ = 'Europe/Istanbul';
const PEOPLE = [
  { key: 'selman', name: 'Selman', email: 'slmnylmz2002@gmail.com', photo: 'selman.jpg' },
  { key: 'hilal', name: 'Hilal', email: 'hilalsayarr5@gmail.com', photo: 'hilal.jpg' },
];

async function call(p, { method = 'POST', token = ANON, key = ANON, body, raw, contentType } = {}) {
  const res = await fetch(`${URL_}${p}`, {
    method,
    headers: {
      apikey: key,
      Authorization: `Bearer ${token}`,
      'Content-Type': contentType ?? 'application/json',
      ...(raw ? { 'x-upsert': 'true' } : {}),
      Prefer: 'return=minimal',
    },
    body: raw ?? (body === undefined ? undefined : JSON.stringify(body)),
  });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* not json */ }
  return { status: res.status, json, text };
}
const ok = (r, what) => {
  if (r.status >= 300) throw new Error(`${what}: ${r.status} ${r.text}`);
  return r;
};

async function ensureAccount(p) {
  const admin = { token: SERVICE, key: SERVICE };
  let r = await call('/auth/v1/admin/users', {
    ...admin, body: { email: p.email, password: PASSWORD, email_confirm: true },
  });
  if (r.status >= 300) {
    const list = ok(await call('/auth/v1/admin/users?per_page=1000', { ...admin, method: 'GET' }), 'list users');
    const user = (list.json.users ?? []).find((u) => u.email === p.email);
    if (!user) throw new Error(`create ${p.email}: ${r.status} ${r.text}`);
    ok(await call(`/auth/v1/admin/users/${user.id}`, {
      ...admin, method: 'PUT', body: { password: PASSWORD, email_confirm: true },
    }), `update ${p.email}`);
  }
  const s = ok(await call('/auth/v1/token?grant_type=password', {
    body: { email: p.email, password: PASSWORD },
  }), `sign in ${p.email}`);
  return { ...p, id: s.json.user.id, token: s.json.access_token };
}

const rpc = async (u, fn, args = {}) => {
  if (fn === 'complete_onboarding') ok(await call('/rest/v1/rpc/accept_legal', {token:u.token, body:{p_adult:true,p_terms_version:'2026-10-09',p_privacy_version:'2026-10-09'}}), 'legal acceptance');
  return call(`/rest/v1/rpc/${fn}`, { token: u.token, body: args });
};
const state = async (u) => ok(await rpc(u, 'get_session_state'), 'get_session_state').json;

function processedPhoto(file) {
  // 512 px, JPEG, no metadata (what the app's PhotoProcessor does).
  const py = [
    'import io, sys',
    'from PIL import Image, ImageOps',
    'im = ImageOps.exif_transpose(Image.open(sys.argv[1])).convert("RGB")',
    'im.thumbnail((512, 512))',
    'b = io.BytesIO(); im.save(b, "JPEG", quality=88); sys.stdout.buffer.write(b.getvalue())',
  ].join('\n');
  try {
    return execFileSync('python3', ['-c', py, file], { maxBuffer: 1 << 24 });
  } catch {
    console.warn(`  (python3 + Pillow unavailable: uploading ${path.basename(file)} as is)`);
    return fs.readFileSync(file);
  }
}

async function ensureAvatar(u) {
  const dir = process.env.ATCHA_DEV_PHOTOS_DIR ?? ROOT;
  const file = path.join(dir, u.photo);
  if (!fs.existsSync(file)) {
    console.warn(`  no ${u.photo} in ${dir}: ${u.name} keeps the initial avatar`);
    return;
  }
  const s = await state(u);
  if (s.avatar_path && process.env.ATCHA_DEV_FORCE_AVATARS !== '1') return;
  const objectPath = `${u.id}/${crypto.randomBytes(12).toString('hex')}.jpg`;
  ok(await call(`/storage/v1/object/avatars/${objectPath}`, {
    token: u.token, raw: processedPhoto(file), contentType: 'image/jpeg',
  }), `upload ${u.photo}`);
  ok(await call(`/rest/v1/profiles?id=eq.${u.id}`, {
    token: u.token, method: 'PATCH', body: { avatar_path: objectPath },
  }), `set avatar_path for ${u.name}`);
}

const [selman, hilal] = [await ensureAccount(PEOPLE[0]), await ensureAccount(PEOPLE[1])];

let s = await state(selman);
const linked = s.couple?.status === 'active' && s.partner?.id === hilal.id;
if (!linked) {
  for (const u of [selman, hilal]) {
    const st = await state(u);
    if (st.couple?.status === 'active') ok(await rpc(u, 'leave_couple'), `leave_couple ${u.name}`);
  }
  ok(await rpc(selman, 'complete_onboarding', {
    p_display_name: selman.name, p_relationship_start: START, p_long_distance: false, p_timezone: TZ,
  }), 'complete_onboarding Selman');
  const invite = ok(await rpc(selman, 'create_invite'), 'create_invite').json[0].code;
  ok(await rpc(hilal, 'accept_invite', { p_code: invite }), 'accept_invite');
}
for (const u of [selman, hilal]) {
  ok(await rpc(u, 'complete_onboarding', {
    p_display_name: u.name, p_relationship_start: null, p_long_distance: null, p_timezone: TZ,
  }), `complete_onboarding ${u.name}`);
}
s = await state(selman);
ok(await call(`/rest/v1/couples?id=eq.${s.couple.id}`, {
  token: selman.token, method: 'PATCH', body: { relationship_start: START },
}), 'relationship_start');
for (const u of [selman, hilal]) await ensureAvatar(u);
for (const u of [selman, hilal]) await rpc(u, 'get_today', { p_timezone: TZ });

const a = await state(selman);
const b = await state(hilal);
if (a.couple.relationship_start !== START || b.couple.relationship_start !== START
    || a.partner?.id !== hilal.id || b.partner?.id !== selman.id) {
  throw new Error('dev couple is not linked as expected');
}
console.log(`Dev couple ready: ${a.display_name} + ${b.display_name}, together since ${START}` +
  `${a.avatar_path && b.avatar_path ? ', with photos' : ''}. Sign in on the app's email screen (debug build).`);
