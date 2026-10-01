import { assertEquals, assertRejects } from 'jsr:@std/assert@1';
import { JwsError } from './jwt.ts';
import { oidcFixture, PUSH_AUDIENCE, PUSH_SA } from './testing/oidc_fixture.ts';
import { rsaKeyPair } from './testing/x509_builder.ts';

async function rejects(p: Promise<unknown>, reason: string) {
  const e = await assertRejects(() => p, JwsError);
  assertEquals((e as JwsError).reason, reason);
}

Deno.test('pubsub oidc: a valid Google token verifies', async () => {
  const { verifier, mint } = await oidcFixture();
  const claims = await verifier.verify(await mint(), { audience: PUSH_AUDIENCE, email: PUSH_SA });
  assertEquals(claims.email, PUSH_SA);
  await verifier.verify(await mint({ iss: 'accounts.google.com' }), { audience: PUSH_AUDIENCE });
});

Deno.test('pubsub oidc: wrong audience / issuer / email / expired are rejected', async () => {
  const { verifier, mint } = await oidcFixture();
  const exp = { audience: PUSH_AUDIENCE, email: PUSH_SA };
  await rejects(verifier.verify(await mint({ aud: 'https://evil.example' }), exp), 'bad_audience');
  await rejects(verifier.verify(await mint({ iss: 'https://evil.example' }), exp), 'bad_issuer');
  await rejects(verifier.verify(await mint({ email: 'someone@else.com' }), exp), 'bad_email');
  await rejects(verifier.verify(await mint({ email_verified: false }), exp), 'bad_email');
  await rejects(verifier.verify(await mint({ exp: 1_789_000_000 }), exp), 'expired');
  await rejects(verifier.verify(await mint(), { audience: '' }), 'audience_not_configured');
});

Deno.test('pubsub oidc: forged signature, unknown kid and non-RS256 are rejected', async () => {
  const { verifier, mint } = await oidcFixture();
  const other = await rsaKeyPair();
  await rejects(
    verifier.verify(await mint({}, { kid: 'g1' }, other.privateKey), { audience: PUSH_AUDIENCE }),
    'bad_signature',
  );
  await rejects(verifier.verify(await mint({}, { kid: 'nope' }), { audience: PUSH_AUDIENCE }), 'unknown_kid');
  const t = await mint();
  const [, p, s] = t.split('.');
  const noneHeader = btoa(JSON.stringify({ alg: 'none', kid: 'g1' })).replace(/=+$/, '');
  await rejects(verifier.verify(`${noneHeader}.${p}.${s}`, { audience: PUSH_AUDIENCE }), 'alg_not_allowed');
});
