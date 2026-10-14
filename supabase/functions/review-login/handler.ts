// review-login: a sign-in for the store reviewers' two demo accounts only.
//
// Google/Apple reviewers cannot receive an email code, so for exactly the
// accounts named in REVIEW_ACCOUNTS (comma-separated emails, two disposable
// demo accounts) and only with the passphrase whose SHA-256 is in
// REVIEW_PASSPHRASE_SHA256, this returns a one-time sign-in token. It is not a
// back door: any other email, a wrong passphrase, or a project without the
// two secrets gets the same refusal, and removing the secrets turns it off.
//
// Request:  POST { email, passphrase }
// Response: 200 { token_hash, type: 'magiclink' } -> the app calls verifyOTP
//           401 { error: 'unauthorized' } (any mismatch)   503 not configured
//           429 after too many tries from one place in a short time

import { preflight } from '../_shared/cors.ts';
import { utf8 } from '../_shared/bytes.ts';
import { type EnvGetter, jsonCors, readJsonObject } from '../_shared/http.ts';
import { errorKind, type Logger } from '../_shared/log.ts';
import { timingSafeEqual } from '../_shared/timing_safe.ts';

export interface ReviewLoginDeps {
  env: EnvGetter;
  /** Creates a magic-link token for an existing account; null if there is none. */
  issueToken: (email: string) => Promise<string | null>;
  now: () => Date;
  log: Logger;
}

const WINDOW_MS = 10 * 60 * 1000;
const MAX_TRIES = 8;

export async function sha256Hex(text: string): Promise<string> {
  const d = new Uint8Array(await crypto.subtle.digest('SHA-256', utf8(text)));
  return [...d].map((b) => b.toString(16).padStart(2, '0')).join('');
}

export function createReviewLoginHandler(deps: ReviewLoginDeps): (req: Request) => Promise<Response> {
  const tries = new Map<string, number[]>();
  return async (req) => {
    if (req.method === 'OPTIONS') return preflight();
    if (req.method !== 'POST') return jsonCors(405, { error: 'method_not_allowed' });
    const accounts = (deps.env('REVIEW_ACCOUNTS') ?? '').split(',').map((s) => s.trim().toLowerCase()).filter(
      Boolean,
    );
    const want = (deps.env('REVIEW_PASSPHRASE_SHA256') ?? '').trim().toLowerCase();
    if (accounts.length === 0 || accounts.length > 4 || !/^[0-9a-f]{64}$/.test(want)) {
      return jsonCors(503, { error: 'not_configured' });
    }
    const who = req.headers.get('x-forwarded-for')?.split(',')[0]?.trim() ?? 'unknown';
    const now = deps.now().getTime();
    const recent = (tries.get(who) ?? []).filter((t) => now - t < WINDOW_MS);
    if (recent.length >= MAX_TRIES) return jsonCors(429, { error: 'rate_limited' });
    tries.set(who, [...recent, now]);

    const body = await readJsonObject(req);
    const email = typeof body?.email === 'string' ? body.email.trim().toLowerCase() : '';
    const pass = typeof body?.passphrase === 'string' ? body.passphrase : '';
    // Both checks always run, so timing does not say which one failed.
    const passOk = timingSafeEqual(await sha256Hex(pass), want);
    const emailOk = accounts.includes(email);
    if (!(passOk && emailOk)) {
      deps.log.warn('review_login_refused', {});
      return jsonCors(401, { error: 'unauthorized' });
    }
    try {
      const token = await deps.issueToken(email);
      if (!token) return jsonCors(401, { error: 'unauthorized' });
      deps.log.info('review_login_issued', {});
      return jsonCors(200, { token_hash: token, type: 'magiclink' });
    } catch (e) {
      deps.log.error('review_login_failed', { kind: errorKind(e) });
      return jsonCors(500, { error: 'internal' });
    }
  };
}
