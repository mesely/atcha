// Supabase Edge Function entrypoint: push-dispatch (verify_jwt = false;
// protected by the x-atcha-cron-secret header).

import { FcmClient, fcmProjectFromEnv, type FcmSender } from '../_shared/fcm.ts';
import { denoEnv } from '../_shared/http.ts';
import { createLogger } from '../_shared/log.ts';
import { createAdminClient, supabaseNotificationRepo } from '../_shared/supabase.ts';
import { createPushDispatchHandler } from './handler.ts';

const env = denoEnv;
let sender: FcmSender | null | undefined;

Deno.serve(createPushDispatchHandler({
  env,
  fcm: () => {
    if (sender === undefined) {
      const cfg = fcmProjectFromEnv(env);
      sender = cfg ? new FcmClient(cfg.projectId, cfg.json, fetch) : null;
    }
    return sender;
  },
  notifications: () => supabaseNotificationRepo(createAdminClient(env)),
  log: createLogger('push-dispatch'),
}));
