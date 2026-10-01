import { assert, assertEquals, assertRejects } from 'jsr:@std/assert@1';
import { AppleStoreClient } from './apple.ts';
import { b64urlDecode, fromUtf8 } from './bytes.ts';
import { ConfigError } from './errors.ts';
import {
  buildAssertion,
  GOOGLE_TOKEN_URL,
  GoogleTokenProvider,
  parseServiceAccount,
  SCOPE_FCM,
} from './google_auth.ts';
import { decodeJws, importPrivateKeyPem, JwsError, signJwt, verifyJwsSignature } from './jwt.ts';
import { FakeFetch, jsonResponse } from './testing/fakes.ts';
import { appleFixture, BUNDLE_ID, googleFixture } from './testing/store_fixtures.ts';
import { ecKeyPair, pkcs8Pem } from './testing/x509_builder.ts';

const part = (jwt: string, i: number) => JSON.parse(fromUtf8(b64urlDecode(jwt.split('.')[i])));

Deno.test('jwt: ES256 compact format — 3 base64url parts, raw 64-byte r||s signature, verifiable', async () => {
  const kp = await ecKeyPair('P-256');
  const key = await importPrivateKeyPem(await pkcs8Pem(kp.privateKey), 'ES256');
  const jwt = await signJwt({ kid: 'K1', typ: 'JWT' }, { hello: 'world' }, key, 'ES256');
  const parts = jwt.split('.');
  assertEquals(parts.length, 3);
  for (const p of parts) assert(/^[A-Za-z0-9_-]+$/.test(p), 'base64url without padding');
  assertEquals(part(jwt, 0), { kid: 'K1', typ: 'JWT', alg: 'ES256' });
  assertEquals(b64urlDecode(parts[2]).length, 64);
  const d = decodeJws(jwt);
  await verifyJwsSignature(d, kp.publicKey, 'ES256');
  await assertRejects(() => verifyJwsSignature(d, kp.publicKey, 'RS256'), JwsError);
});

Deno.test('jwt: PEM with literal \\n sequences (env var style) imports', async () => {
  const kp = await ecKeyPair('P-256');
  const pem = (await pkcs8Pem(kp.privateKey)).replace(/\n/g, '\\n');
  await importPrivateKeyPem(pem, 'ES256');
  await assertRejects(() => importPrivateKeyPem('garbage', 'ES256'), JwsError);
});

Deno.test('jwt: App Store Server API token has the required header and claims', async () => {
  const fx = await appleFixture();
  const now = 1_790_000_000_000;
  const client = new AppleStoreClient(
    {
      issuerId: fx.env.APPLE_ISSUER_ID,
      keyId: fx.env.APPLE_KEY_ID,
      privateKey: fx.env.APPLE_PRIVATE_KEY,
      bundleId: BUNDLE_ID,
      allowSandbox: true,
    },
    new FakeFetch().fetch,
    fx.verifier,
    () => now,
  );
  const token = await client.apiToken();
  assertEquals(part(token, 0), { kid: 'TESTKEY123', typ: 'JWT', alg: 'ES256' });
  const claims = part(token, 1);
  assertEquals(claims.iss, fx.env.APPLE_ISSUER_ID);
  assertEquals(claims.aud, 'appstoreconnect-v1');
  assertEquals(claims.bid, BUNDLE_ID);
  assertEquals(claims.iat, now / 1000);
  assert(claims.exp - claims.iat <= 3600, 'Apple rejects tokens living longer than 60 minutes');
  await verifyJwsSignature(decodeJws(token), fx.apiPublicKey, 'ES256');
  assertEquals(await client.apiToken(), token, 'cached while valid');
});

Deno.test('jwt: Google service-account assertion is RS256 with iss/scope/aud/iat/exp', async () => {
  const fx = await googleFixture();
  const sa = parseServiceAccount(fx.saJson);
  const jwt = await buildAssertion(sa, SCOPE_FCM, 1_790_000_000);
  assertEquals(part(jwt, 0), { typ: 'JWT', kid: 'kid-123', alg: 'RS256' });
  assertEquals(part(jwt, 1), {
    iss: sa.client_email,
    scope: SCOPE_FCM,
    aud: GOOGLE_TOKEN_URL,
    iat: 1_790_000_000,
    exp: 1_790_003_600,
  });
  await verifyJwsSignature(decodeJws(jwt), fx.publicKey, 'RS256');
});

Deno.test('jwt: Google token exchange posts a jwt-bearer grant and caches the token', async () => {
  const fx = await googleFixture();
  const ff = new FakeFetch([fx.oauthRoute]);
  let now = 1_790_000_000_000;
  const p = new GoogleTokenProvider(parseServiceAccount(fx.saJson), SCOPE_FCM, ff.fetch, () => now);
  assertEquals(await p.token(), 'ya29.test-access');
  assertEquals(await p.token(), 'ya29.test-access');
  assertEquals(ff.calls.length, 1);
  const form = new URLSearchParams(ff.calls[0].body);
  assertEquals(form.get('grant_type'), 'urn:ietf:params:oauth:grant-type:jwt-bearer');
  await verifyJwsSignature(decodeJws(form.get('assertion')!), fx.publicKey, 'RS256');
  now += 3600_000;
  await p.token();
  assertEquals(ff.calls.length, 2, 'refreshes after expiry');
});

Deno.test('jwt: service-account parsing never accepts incomplete JSON', () => {
  for (
    const raw of [
      undefined,
      '{',
      '{"client_email":"x"}',
      JSON.stringify({ client_email: 'a', private_key: 'nope' }),
    ]
  ) {
    let threw = false;
    try {
      parseServiceAccount(raw);
    } catch (e) {
      threw = e instanceof ConfigError;
    }
    assert(threw);
  }
});

Deno.test('jwt: Google token endpoint failure is an upstream error, not a token', async () => {
  const fx = await googleFixture();
  const ff = new FakeFetch([{
    method: 'POST',
    match: GOOGLE_TOKEN_URL,
    respond: () => jsonResponse(400, { error: 'invalid_grant' }),
  }]);
  const p = new GoogleTokenProvider(parseServiceAccount(fx.saJson), SCOPE_FCM, ff.fetch);
  await assertRejects(() => p.token());
});
