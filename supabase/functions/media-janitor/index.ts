// Supabase Edge Function entrypoint: media-janitor (verify_jwt = false;
// protected by the x-atcha-cron-secret header).

import { denoEnv } from '../_shared/http.ts';
import { createLogger } from '../_shared/log.ts';
import { createAdminClient, supabaseMediaRepo } from '../_shared/supabase.ts';
import { createMediaJanitorHandler } from './handler.ts';

const env = denoEnv;

Deno.serve(createMediaJanitorHandler({
  env,
  media: () => supabaseMediaRepo(createAdminClient(env)),
  log: createLogger('media-janitor'),
}));
