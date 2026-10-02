// Verify actual services; report only outcomes, never credentials or mail codes.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const file = process.argv[2] ?? process.env.ATCHA_STACK_ENV ?? path.join(root, 'tool/.stack/docker/env');
const env = Object.fromEntries(fs.readFileSync(file, 'utf8').trim().split('\n').map((line) => {
  const i = line.indexOf('=');
  return [line.slice(0, i), line.slice(i + 1)];
}));
assert.ok(['127.0.0.1', 'localhost', '::1'].includes(new URL(env.SUPABASE_URL).hostname),
  'Verification is restricted to a local stack');
const headers = { apikey: env.SUPABASE_ANON_KEY, 'content-type': 'application/json' };
const request = (route, body, token) => fetch(`${env.SUPABASE_URL}${route}`, {
  method: body === undefined ? 'GET' : 'POST',
  headers: { ...headers, ...(token ? { authorization: `Bearer ${token}` } : {}) },
  ...(body === undefined ? {} : { body: JSON.stringify(body) }),
  signal: AbortSignal.timeout(15000),
});
const health = await request('/auth/v1/health');
assert.equal(health.status, 200, 'Auth must be healthy');
const email = `stack_check_${Date.now()}@atcha.test`;
const otp = await request('/auth/v1/otp', { email });
assert.equal(otp.status, 200, 'Auth must deliver a real OTP email');
let message;
for (let i = 0; i < 40; i++) {
  message = fs.readdirSync(env.MAIL_DIR).filter((name) => name.endsWith('.json')).map((name) =>
    JSON.parse(fs.readFileSync(path.join(env.MAIL_DIR, name), 'utf8'))
  ).find((mail) => mail.to.includes(email) && mail.code);
  if (message) break;
  await new Promise((resolve) => setTimeout(resolve, 100));
}
assert.ok(message, 'Mail catcher must persist the OTP');
assert.ok(message.html.includes(message.code), 'The real HTML template must contain the code');
const verified = await request('/auth/v1/verify', { email, token: message.code, type: 'email' });
assert.equal(verified.status, 200, 'The emailed code must create a real session');
const session = await verified.json();
assert.ok(session.access_token, 'OTP verification must return a user JWT');
const storage = await request('/storage/v1/bucket', undefined, env.SUPABASE_SERVICE_ROLE_KEY);
assert.equal(storage.status, 200, 'The real Storage API must serve bucket metadata');
const edge = await request('/functions/v1/verify-purchase', {
  platform: 'app_store', product_id: 'atcha_premium_monthly', receipt: 'not-a-real-transaction',
}, session.access_token);
assert.equal(edge.status, 503, 'Without store credentials, authenticated verification must refuse');
assert.equal((await edge.json()).error, 'store_not_configured');
console.log('Live stack verified: Auth, OTP delivery/template/session, Storage API, purchase refusal (503).');
