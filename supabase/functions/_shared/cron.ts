// Guard for cron-invoked functions (push-dispatch, media-janitor).
//
// pg_cron + pg_net call these with header `x-atcha-cron-secret: <CRON_SECRET>`.
// The comparison is constant-time. If CRON_SECRET is not configured the
// function refuses to run (503) rather than running unauthenticated.

import { type EnvGetter, json } from './http.ts';
import { timingSafeEqual } from './timing_safe.ts';

export const CRON_HEADER = 'x-atcha-cron-secret';

/** Returns an error Response if the request is not an authorized cron call, else null. */
export function checkCronRequest(req: Request, env: EnvGetter): Response | null {
  if (req.method !== 'POST') return json(405, { error: 'method_not_allowed' });
  const expected = env('CRON_SECRET');
  if (!expected || expected.length < 16) return json(503, { error: 'cron_not_configured' });
  const given = req.headers.get(CRON_HEADER) ?? '';
  if (!timingSafeEqual(given, expected)) return json(401, { error: 'unauthorized' });
  return null;
}
