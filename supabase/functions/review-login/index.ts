// Supabase Edge Function entrypoint: review-login (verify_jwt = false).

import { denoEnv } from '../_shared/http.ts';
import { createLogger } from '../_shared/log.ts';
import { createAdminClient } from '../_shared/supabase.ts';
import { createReviewLoginHandler } from './handler.ts';

const env = denoEnv;

Deno.serve(createReviewLoginHandler({
  env,
  issueToken: async (email) => {
    const { data, error } = await createAdminClient(env).auth.admin.generateLink({
      type: 'magiclink',
      email,
    });
    if (error) return null;
    return data?.properties?.hashed_token ?? null;
  },
  now: () => new Date(),
  log: createLogger('review-login'),
}));
