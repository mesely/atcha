// Google service-account OAuth (JWT bearer grant, RFC 7523) on WebCrypto.
// Used for the Play Developer API and FCM HTTP v1.

import { ConfigError, UpstreamError } from './errors.ts';
import type { FetchFn } from './http.ts';
import { importPrivateKeyPem, isObject, signJwt } from './jwt.ts';

export const GOOGLE_TOKEN_URL = 'https://oauth2.googleapis.com/token';
export const SCOPE_ANDROID_PUBLISHER = 'https://www.googleapis.com/auth/androidpublisher';
export const SCOPE_FCM = 'https://www.googleapis.com/auth/firebase.messaging';

export interface ServiceAccount {
  client_email: string;
  private_key: string;
  private_key_id?: string;
  project_id?: string;
}

/** Parses a service-account JSON from env. Throws ConfigError (never echoes the content). */
export function parseServiceAccount(raw: string | undefined): ServiceAccount {
  if (!raw) throw new ConfigError('service_account_missing');
  let v: unknown;
  try {
    v = JSON.parse(raw);
  } catch {
    throw new ConfigError('service_account_invalid_json');
  }
  if (
    !isObject(v) || typeof v.client_email !== 'string' || typeof v.private_key !== 'string' ||
    !v.private_key.includes('PRIVATE KEY')
  ) {
    throw new ConfigError('service_account_incomplete');
  }
  return {
    client_email: v.client_email,
    private_key: v.private_key,
    private_key_id: typeof v.private_key_id === 'string' ? v.private_key_id : undefined,
    project_id: typeof v.project_id === 'string' ? v.project_id : undefined,
  };
}

/** Builds the signed RS256 assertion for the token exchange. Exposed for tests. */
export async function buildAssertion(sa: ServiceAccount, scope: string, nowSec: number): Promise<string> {
  const key = await importPrivateKeyPem(sa.private_key, 'RS256');
  const header: Record<string, unknown> = { typ: 'JWT' };
  if (sa.private_key_id) header.kid = sa.private_key_id;
  return signJwt(
    header,
    { iss: sa.client_email, scope, aud: GOOGLE_TOKEN_URL, iat: nowSec, exp: nowSec + 3600 },
    key,
    'RS256',
  );
}

/** Caches one access token per (account, scope) until shortly before expiry. */
export class GoogleTokenProvider {
  private cached: { token: string; expiresAt: number } | null = null;

  constructor(
    private readonly sa: ServiceAccount,
    private readonly scope: string,
    private readonly fetchFn: FetchFn,
    private readonly now: () => number = Date.now,
  ) {}

  async token(): Promise<string> {
    const t = this.now();
    if (this.cached && this.cached.expiresAt - 60_000 > t) return this.cached.token;
    let assertion: string;
    try {
      assertion = await buildAssertion(this.sa, this.scope, Math.floor(t / 1000));
    } catch {
      throw new ConfigError('google_private_key_invalid');
    }
    let res: Response;
    try {
      res = await this.fetchFn(GOOGLE_TOKEN_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion }),
      });
    } catch {
      throw new UpstreamError('google_oauth_unreachable');
    }
    if (!res.ok) {
      await res.body?.cancel();
      throw new UpstreamError('google_oauth_rejected', res.status);
    }
    const body = await res.json().catch(() => null);
    if (!isObject(body) || typeof body.access_token !== 'string') {
      throw new UpstreamError('google_oauth_bad_response');
    }
    const ttl = typeof body.expires_in === 'number' ? body.expires_in : 3600;
    this.cached = { token: body.access_token, expiresAt: t + ttl * 1000 };
    return body.access_token;
  }
}
