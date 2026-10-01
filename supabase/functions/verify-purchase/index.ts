// Supabase Edge Function entrypoint: verify-purchase (verify_jwt = true).

import { denoEnv } from '../_shared/http.ts';
import { createLogger } from '../_shared/log.ts';
import { createAdminClient, supabasePurchaseRepo, supabaseUserGateway } from '../_shared/supabase.ts';
import { createStoreClients } from '../_shared/stores.ts';
import { createVerifyPurchaseHandler } from './handler.ts';

const env = denoEnv;
const stores = createStoreClients(env, fetch);

Deno.serve(createVerifyPurchaseHandler({
  env,
  users: supabaseUserGateway(env),
  purchases: () => supabasePurchaseRepo(createAdminClient(env)),
  stores,
  now: () => new Date(),
  log: createLogger('verify-purchase'),
}));
