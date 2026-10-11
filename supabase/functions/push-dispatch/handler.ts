// push-dispatch: drains public.notification_outbox every minute (pg_cron +
// pg_net, header x-atcha-cron-secret). Copy is rendered here from `kind` and
// the partner's first name only; FCM receives the body text plus data
// {kind, ref_id}. Dead tokens are deleted. If FCM is not configured the
// function returns 503 BEFORE claiming, so the outbox is left untouched.

import { checkCronRequest } from '../_shared/cron.ts';
import { ConfigError, UpstreamError } from '../_shared/errors.ts';
import type { FcmResult, FcmSender } from '../_shared/fcm.ts';
import { type EnvGetter, json } from '../_shared/http.ts';
import { errorKind, type Logger } from '../_shared/log.ts';
import { isPushKind, normalizeLocale, renderPushCopy } from '../_shared/push_copy.ts';
import type { ClaimedNotification, NotificationRepo } from '../_shared/repos.ts';

export interface PushDispatchDeps {
  env: EnvGetter;
  /** null when FCM_SERVICE_ACCOUNT_JSON is not set; throws ConfigError if invalid. */
  fcm: () => FcmSender | null;
  notifications: () => NotificationRepo;
  log: Logger;
  nowMs?: () => number;
  batchSize?: number;
  maxBatches?: number;
  /** Stop claiming new batches after this many ms (pg_cron fires every minute). */
  budgetMs?: number;
}

export interface DispatchStats {
  claimed: number;
  sent: number;
  deferred: number;
  skipped: number;
  tokens_removed: number;
}

async function mapLimit<T, R>(items: T[], limit: number, fn: (t: T) => Promise<R>): Promise<R[]> {
  const out = new Array<R>(items.length);
  let next = 0;
  const workers = Array.from({ length: Math.min(limit, items.length) }, async () => {
    while (next < items.length) {
      const i = next++;
      out[i] = await fn(items[i]);
    }
  });
  await Promise.all(workers);
  return out;
}

/** Delivers one outbox row to all of the recipient's devices. */
async function deliver(
  row: ClaimedNotification,
  fcm: FcmSender,
): Promise<{ outcome: 'sent' | 'deferred' | 'skipped'; deadTokens: string[]; status?: string }> {
  if (!isPushKind(row.kind)) return { outcome: 'skipped', deadTokens: [], status: 'skipped_stale' };
  const kind = row.kind;
  const tokens = Array.isArray(row.tokens) ? row.tokens : [];
  if (tokens.length === 0) return { outcome: 'skipped', deadTokens: [], status: 'skipped_no_tokens' };

  const results: FcmResult[] = [];
  const dead: string[] = [];
  for (const t of tokens) {
    const count = row.bundle_count ?? 1;
    const body = renderPushCopy(kind, row.partner_name, normalizeLocale(t.locale), count);
    const r = await fcm.send({
      token: t.token,
      body,
      kind,
      refId: row.ref_id,
      nid: row.id,
      targetType: row.target_type ?? null,
      targetId: row.target_id ?? null,
      groupKey: row.group_key ?? null,
      count,
      coupleId: row.couple_id,
      eventAt: row.event_at,
      activityId: row.activity_id,
      questionId: row.question_id,
      coupleDay: row.couple_day,
      resourceType: row.resource_type,
      resourceId: row.resource_id,
      weekStats: row.week_stats,
    });
    results.push(r);
    if (r === 'invalid') dead.push(t.token);
  }
  // Delivered to at least one device, or nothing left worth retrying.
  if (results.includes('ok')) return { outcome: 'sent', deadTokens: dead, status: 'sent' };
  if (!results.includes('retry')) {
    return {
      outcome: 'skipped',
      deadTokens: dead,
      status: results.every((r) => r === 'invalid') ? 'invalid_token' : 'failed',
    };
  }
  return { outcome: 'deferred', deadTokens: dead };
}

export function createPushDispatchHandler(deps: PushDispatchDeps): (req: Request) => Promise<Response> {
  const { log } = deps;
  const nowMs = deps.nowMs ?? Date.now;
  const batchSize = deps.batchSize ?? 100;
  const maxBatches = deps.maxBatches ?? 5;
  const budgetMs = deps.budgetMs ?? 40_000;

  return async (req) => {
    const denied = checkCronRequest(req, deps.env);
    if (denied) return denied;

    let fcm: FcmSender | null;
    let repo: NotificationRepo;
    try {
      fcm = deps.fcm();
      if (!fcm) {
        log.warn('fcm_not_configured');
        return json(503, { error: 'fcm_not_configured' });
      }
      repo = deps.notifications();
    } catch (e) {
      log.error('not_configured', { reason: e instanceof ConfigError ? e.reason : errorKind(e) });
      return json(503, {
        error: e instanceof ConfigError && e.reason.startsWith('supabase')
          ? 'server_not_configured'
          : 'fcm_not_configured',
      });
    }
    const sender = fcm;

    const stats: DispatchStats = { claimed: 0, sent: 0, deferred: 0, skipped: 0, tokens_removed: 0 };
    const started = nowMs();
    try {
      for (let b = 0; b < maxBatches && nowMs() - started < budgetMs; b++) {
        const rows = await repo.claim(batchSize);
        stats.claimed += rows.length;
        const outcomes = await mapLimit(rows, 8, async (row) => {
          const r = await deliver(row, sender);
          if (r.outcome !== 'deferred') await repo.markSent(row.id, r.status);
          return r;
        });
        const dead = [...new Set(outcomes.flatMap((o) => o.deadTokens))];
        if (dead.length) {
          await repo.deleteTokens(dead);
          stats.tokens_removed += dead.length;
        }
        for (const o of outcomes) stats[o.outcome]++;
        if (rows.length < batchSize) break;
      }
    } catch (e) {
      // Claimed-but-unsent rows keep sent_at NULL and are retried next minute
      // (claim_notifications caps attempts at 5).
      if (e instanceof UpstreamError) {
        log.error('fcm_upstream_error', { reason: e.reason, http_status: e.status, ...stats });
        return json(502, { error: 'fcm_unavailable', ...stats });
      }
      log.error('dispatch_failed', { kind: errorKind(e), ...stats });
      return json(500, { error: 'internal', ...stats });
    }
    log.info('dispatch_done', { ...stats });
    return json(200, stats);
  };
}
