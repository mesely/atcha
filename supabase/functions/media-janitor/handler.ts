// media-janitor: deletes storage objects queued in public.media_deletion_queue
// (photos of deleted memories, purged couples, avatars of deleted accounts).
// Cron-invoked with the x-atcha-cron-secret header.
//
// claim_media_deletions() leases rows for 5 minutes; rows are removed from the
// queue only after Storage confirms the delete, so failures are retried on a
// later run.

import { checkCronRequest } from '../_shared/cron.ts';
import { ConfigError } from '../_shared/errors.ts';
import { type EnvGetter, json } from '../_shared/http.ts';
import { errorKind, type Logger } from '../_shared/log.ts';
import type { MediaDeletion, MediaRepo } from '../_shared/repos.ts';

export const MEDIA_BUCKETS = new Set(['couple-media', 'avatars']);

export interface MediaJanitorDeps {
  env: EnvGetter;
  media: () => MediaRepo;
  log: Logger;
  batchSize?: number;
  maxBatches?: number;
}

const CHUNK = 100;

export function isSafeObjectPath(p: string): boolean {
  return p.length > 0 && p.length <= 1024 && !p.startsWith('/') && !/\p{Cc}/u.test(p) &&
    !p.split('/').some((s) => s === '' || s === '.' || s === '..');
}

export function createMediaJanitorHandler(deps: MediaJanitorDeps): (req: Request) => Promise<Response> {
  const { log } = deps;
  const batchSize = deps.batchSize ?? 500;
  const maxBatches = deps.maxBatches ?? 10;

  return async (req) => {
    const denied = checkCronRequest(req, deps.env);
    if (denied) return denied;

    let repo: MediaRepo;
    try {
      repo = deps.media();
    } catch (e) {
      log.error('not_configured', { reason: e instanceof ConfigError ? e.reason : errorKind(e) });
      return json(503, { error: 'server_not_configured' });
    }

    const stats = { claimed: 0, removed: 0, failed: 0, dropped: 0 };
    try {
      for (let b = 0; b < maxBatches; b++) {
        const rows: MediaDeletion[] = await repo.claim(batchSize);
        stats.claimed += rows.length;

        const byBucket = new Map<string, string[]>();
        const invalid: string[] = [];
        for (const r of rows) {
          if (!MEDIA_BUCKETS.has(r.bucket) || !isSafeObjectPath(r.storage_path)) {
            invalid.push(r.storage_path);
            continue;
          }
          byBucket.set(r.bucket, [...(byBucket.get(r.bucket) ?? []), r.storage_path]);
        }
        if (invalid.length) {
          // Never touch unknown buckets or odd paths; drop them from the queue.
          await repo.complete(invalid);
          stats.dropped += invalid.length;
          log.warn('invalid_queue_rows_dropped', { count: invalid.length });
        }

        for (const [bucket, paths] of byBucket) {
          for (let i = 0; i < paths.length; i += CHUNK) {
            const chunk = paths.slice(i, i + CHUNK);
            try {
              await repo.removeObjects(bucket, chunk);
              await repo.complete(chunk);
              stats.removed += chunk.length;
            } catch (e) {
              stats.failed += chunk.length;
              log.warn('storage_remove_failed', { bucket, count: chunk.length, kind: errorKind(e) });
            }
          }
        }
        if (rows.length < batchSize) break;
      }
    } catch (e) {
      log.error('janitor_failed', { kind: errorKind(e), ...stats });
      return json(500, { error: 'internal', ...stats });
    }
    log.info('janitor_done', stats);
    return json(200, stats);
  };
}
