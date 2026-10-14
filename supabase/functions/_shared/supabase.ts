// Supabase client factories and the service-role repositories used by the
// edge functions. Handlers depend on the small interfaces declared next to
// their logic; this file is the only place that talks to supabase-js.

import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2.117.2';
import { ConfigError } from './errors.ts';
import type { EnvGetter } from './http.ts';
import type { Platform, PurchaseRef, PurchaseRepo, PurchaseWrite } from './purchases.ts';
import type {
  ClaimedNotification,
  MediaDeletion,
  MediaRepo,
  NotificationRepo,
  UserGateway,
} from './repos.ts';

const CLIENT_OPTS = { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } };

function need(env: EnvGetter, name: string): string {
  const v = env(name);
  if (!v) throw new ConfigError(`${name.toLowerCase()}_missing`);
  return v;
}

/** Service-role client. Bypasses RLS: use only for the narrow operations below. */
export function createAdminClient(env: EnvGetter): SupabaseClient {
  return createClient(need(env, 'SUPABASE_URL'), need(env, 'SUPABASE_SERVICE_ROLE_KEY'), CLIENT_OPTS);
}

/** Client acting as the calling user (RLS + auth.uid() apply). */
export function createUserClient(env: EnvGetter, jwt: string): SupabaseClient {
  return createClient(need(env, 'SUPABASE_URL'), need(env, 'SUPABASE_ANON_KEY'), {
    ...CLIENT_OPTS,
    global: { headers: { Authorization: `Bearer ${jwt}` } },
  });
}

// ─── Users ───────────────────────────────────────────────────────────────────

export function supabaseUserGateway(env: EnvGetter): UserGateway {
  return {
    async getUserId(jwt) {
      const { data, error } = await createUserClient(env, jwt).auth.getUser(jwt);
      if (error || !data?.user?.id) return null;
      return data.user.id;
    },
    async entitlement(jwt) {
      const { data, error } = await createUserClient(env, jwt).rpc('my_entitlement');
      if (error) throw new Error('entitlement_rpc_failed');
      return data;
    },
  };
}

// ─── Purchases ───────────────────────────────────────────────────────────────

export function supabasePurchaseRepo(admin: SupabaseClient): PurchaseRepo {
  return {
    async findByRef(platform: Platform, storeRef: string): Promise<PurchaseRef | null> {
      const { data, error } = await admin.from('purchases').select('id, user_id')
        .eq('platform', platform).eq('store_ref', storeRef).maybeSingle();
      if (error) throw new Error('purchases_select_failed');
      return data ? { id: String(data.id), user_id: String(data.user_id) } : null;
    },
    async insert(userId: string, row: PurchaseWrite) {
      const { error } = await admin.from('purchases').insert({ ...row, user_id: userId });
      if (!error) return 'inserted';
      if (error.code === '23505') return 'conflict';
      throw new Error('purchases_insert_failed');
    },
    async updateById(id: string, row: Partial<PurchaseWrite>) {
      const { error } = await admin.from('purchases').update(row).eq('id', id);
      if (error) throw new Error('purchases_update_failed');
    },
  };
}

// ─── Notifications ───────────────────────────────────────────────────────────

export function supabaseNotificationRepo(admin: SupabaseClient): NotificationRepo {
  return {
    async claim(limit) {
      const { data, error } = await admin.rpc('claim_notifications', { p_limit: limit });
      if (error) throw new Error('claim_notifications_failed');
      const rows = (data ?? []) as ClaimedNotification[];
      const weeks = new Map<string, PromiseLike<Record<string, unknown> | undefined>>();
      for (const row of rows) {
        if (!row.couple_id) continue;
        if (!weeks.has(row.couple_id)) {
          weeks.set(
            row.couple_id,
            admin.rpc('widget_week_stats', { p_couple: row.couple_id })
              .then(({ data, error }) => error ? undefined : data as Record<string, unknown>),
          );
        }
        row.week_stats = await weeks.get(row.couple_id);
      }
      return rows;
    },
    async markSent(id, status = 'sent') {
      const { error } = await admin.rpc('mark_notification_outcome', { p_id: id, p_status: status });
      if (error) throw new Error('mark_notification_sent_failed');
    },
    async deleteTokens(tokens) {
      if (!tokens.length) return;
      const { error } = await admin.from('device_tokens').delete().in('token', tokens);
      if (error) throw new Error('device_tokens_delete_failed');
    },
  };
}

// ─── Media deletion ──────────────────────────────────────────────────────────

export function supabaseMediaRepo(admin: SupabaseClient): MediaRepo {
  return {
    async claim(limit) {
      const { data, error } = await admin.rpc('claim_media_deletions', { p_limit: limit });
      if (error) throw new Error('claim_media_deletions_failed');
      return (data ?? []) as MediaDeletion[];
    },
    async removeObjects(bucket, paths) {
      // Missing objects are not an error for Storage; they simply aren't listed.
      const { error } = await admin.storage.from(bucket).remove(paths);
      if (error) throw new Error('storage_remove_failed');
    },
    async complete(paths) {
      const { error } = await admin.rpc('complete_media_deletions', { p_paths: paths });
      if (error) throw new Error('complete_media_deletions_failed');
    },
  };
}
