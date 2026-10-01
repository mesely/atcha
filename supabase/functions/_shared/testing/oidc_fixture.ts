// TEST-ONLY: a fake Google JWKS endpoint and OIDC token minting.

import { GOOGLE_JWKS_URL, GoogleOidcVerifier } from '../google_oidc.ts';
import { signJwt } from '../jwt.ts';
import { FakeFetch, jsonResponse } from './fakes.ts';
import { rsaKeyPair } from './x509_builder.ts';

export const PUSH_AUDIENCE = 'https://example.supabase.co/functions/v1/store-notifications';
export const PUSH_SA = 'rtdn-push@atcha-test.iam.gserviceaccount.com';

export async function oidcFixture() {
  const kp = await rsaKeyPair();
  const jwk = await crypto.subtle.exportKey('jwk', kp.publicKey);
  const ff = new FakeFetch([{
    match: GOOGLE_JWKS_URL,
    respond: () => jsonResponse(200, { keys: [{ ...jwk, kid: 'g1', alg: 'RS256', use: 'sig' }] }),
  }]);
  const now = 1_790_000_000_000;
  const mint = (
    claims: Record<string, unknown> = {},
    header: Record<string, unknown> = { kid: 'g1', typ: 'JWT' },
    key = kp.privateKey,
  ) =>
    signJwt(
      header,
      {
        iss: 'https://accounts.google.com',
        aud: PUSH_AUDIENCE,
        email: PUSH_SA,
        email_verified: true,
        iat: now / 1000 - 10,
        exp: now / 1000 + 3590,
        sub: '1234567890',
        ...claims,
      },
      key,
      'RS256',
    );
  return { ff, now, mint, verifier: new GoogleOidcVerifier(ff.fetch, () => now) };
}
