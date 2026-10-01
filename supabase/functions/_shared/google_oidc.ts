// Verification of Google-signed OIDC ID tokens, as attached by Pub/Sub push
// subscriptions with authentication enabled (`Authorization: Bearer <jwt>`).
//
// Checks: RS256 signature against Google's JWKS (kid lookup), iss is
// accounts.google.com, aud equals the configured push audience, exp/iat are
// sane, email_verified, and optionally the push service-account email.

import type { FetchFn } from './http.ts';
import { decodeJws, isObject, JwsError, verifyJwsSignature } from './jwt.ts';

export const GOOGLE_JWKS_URL = 'https://www.googleapis.com/oauth2/v3/certs';
const ISSUERS = new Set(['accounts.google.com', 'https://accounts.google.com']);
const SKEW_SEC = 60;

export interface OidcExpectations {
  audience: string;
  /** If set, the token's `email` claim must equal this service account. */
  email?: string;
}

export class GoogleOidcVerifier {
  private keys = new Map<string, CryptoKey>();
  private fetchedAt = 0;

  constructor(
    private readonly fetchFn: FetchFn,
    private readonly now: () => number = Date.now,
    private readonly jwksUrl = GOOGLE_JWKS_URL,
  ) {}

  private async refresh(): Promise<void> {
    const res = await this.fetchFn(this.jwksUrl);
    if (!res.ok) {
      await res.body?.cancel();
      throw new JwsError('jwks_unavailable');
    }
    const body = await res.json().catch(() => null);
    if (!isObject(body) || !Array.isArray(body.keys)) throw new JwsError('jwks_invalid');
    const next = new Map<string, CryptoKey>();
    for (const jwk of body.keys) {
      if (!isObject(jwk) || jwk.kty !== 'RSA' || typeof jwk.kid !== 'string') continue;
      if (jwk.alg !== undefined && jwk.alg !== 'RS256') continue;
      try {
        const key = await crypto.subtle.importKey(
          'jwk',
          { kty: 'RSA', n: String(jwk.n), e: String(jwk.e), alg: 'RS256', ext: true },
          { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
          false,
          ['verify'],
        );
        next.set(jwk.kid, key);
      } catch {
        // skip malformed keys
      }
    }
    this.keys = next;
    this.fetchedAt = this.now();
  }

  private async keyFor(kid: string): Promise<CryptoKey> {
    const stale = this.now() - this.fetchedAt > 3600_000;
    if (stale || (!this.keys.has(kid) && this.now() - this.fetchedAt > 30_000)) await this.refresh();
    const key = this.keys.get(kid);
    if (!key) throw new JwsError('unknown_kid');
    return key;
  }

  async verify(token: string, exp: OidcExpectations): Promise<Record<string, unknown>> {
    if (!exp.audience) throw new JwsError('audience_not_configured');
    const decoded = decodeJws(token);
    const kid = decoded.header.kid;
    if (decoded.header.alg !== 'RS256' || typeof kid !== 'string') throw new JwsError('alg_not_allowed');
    const key = await this.keyFor(kid);
    await verifyJwsSignature(decoded, key, 'RS256');

    const c = decoded.payload;
    const nowSec = Math.floor(this.now() / 1000);
    if (typeof c.iss !== 'string' || !ISSUERS.has(c.iss)) throw new JwsError('bad_issuer');
    const auds = Array.isArray(c.aud) ? c.aud : [c.aud];
    if (!auds.includes(exp.audience)) throw new JwsError('bad_audience');
    if (typeof c.exp !== 'number' || c.exp + SKEW_SEC < nowSec) throw new JwsError('expired');
    if (typeof c.iat !== 'number' || c.iat - SKEW_SEC > nowSec) throw new JwsError('not_yet_valid');
    if (exp.email !== undefined) {
      if (c.email !== exp.email || c.email_verified !== true) throw new JwsError('bad_email');
    }
    return c;
  }
}
