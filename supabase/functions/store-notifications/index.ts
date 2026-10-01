// Supabase Edge Function entrypoint: store-notifications (verify_jwt = false;
// authenticity is established by Apple JWS chain / Google OIDC verification).

import { GoogleOidcVerifier } from '../_shared/google_oidc.ts';
import { denoEnv } from '../_shared/http.ts';
import { createLogger } from '../_shared/log.ts';
import { createStoreClients } from '../_shared/stores.ts';
import { createAdminClient, supabasePurchaseRepo } from '../_shared/supabase.ts';
import { createStoreNotificationsHandler } from './handler.ts';

const env = denoEnv;

Deno.serve(createStoreNotificationsHandler({
  env,
  stores: createStoreClients(env, fetch),
  oidc: new GoogleOidcVerifier(fetch),
  purchases: () => supabasePurchaseRepo(createAdminClient(env)),
  now: () => new Date(),
  log: createLogger('store-notifications'),
}));
