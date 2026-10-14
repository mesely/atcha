import { checkCronRequest } from '../_shared/cron.ts';
import { denoEnv, json } from '../_shared/http.ts';
// Compatibility tombstone: old cron callers must not send answer text to a provider.
// The 028 migration removes that job; the mobile app performs local BERT inference.
Deno.serve((req) =>
  checkCronRequest(req, denoEnv) ??
    json(410, { error: 'analysis_moved_to_device' })
);
