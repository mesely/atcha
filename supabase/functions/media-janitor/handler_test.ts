import { assertEquals } from 'jsr:@std/assert@1';
import { CRON_HEADER } from '../_shared/cron.ts';
import { captureLogger, envOf, MemoryMediaRepo } from '../_shared/testing/fakes.ts';
import { createMediaJanitorHandler, isSafeObjectPath } from './handler.ts';

const SECRET = 'cron-secret-0123456789abcdef';
const req = (secret = SECRET) =>
  new Request('http://localhost/media-janitor', { method: 'POST', headers: { [CRON_HEADER]: secret } });

function setup(repo: MemoryMediaRepo) {
  return createMediaJanitorHandler({
    env: envOf({ CRON_SECRET: SECRET }),
    media: () => repo,
    log: captureLogger(),
  });
}

const C = '11111111-1111-4111-8111-111111111111';
const M = '22222222-2222-4222-8222-222222222222';

Deno.test('media-janitor: requires the cron secret', async () => {
  const repo = new MemoryMediaRepo([{ storage_path: `${C}/${M}/a1b2c3d4e5.jpg`, bucket: 'couple-media' }]);
  assertEquals((await setup(repo)(req('nope-nope-nope-nope'))).status, 401);
  assertEquals(repo.queue.length, 1);
});

Deno.test('media-janitor: deletes objects per bucket, then removes queue rows', async () => {
  const repo = new MemoryMediaRepo([
    { storage_path: `${C}/${M}/a1b2c3d4e5.jpg`, bucket: 'couple-media' },
    { storage_path: `${C}/${M}/f6g7h8i9j0.jpg`, bucket: 'couple-media' },
    { storage_path: `33333333-3333-4333-8333-333333333333/avatar1234.jpg`, bucket: 'avatars' },
  ]);
  const res = await setup(repo)(req());
  assertEquals(res.status, 200);
  assertEquals(await res.json(), { claimed: 3, removed: 3, failed: 0, dropped: 0 });
  assertEquals(repo.removed.map((r) => [r.bucket, r.paths.length]), [['couple-media', 2], ['avatars', 1]]);
  assertEquals(repo.completed.length, 3);
});

Deno.test('media-janitor: storage failure keeps rows queued for retry', async () => {
  const repo = new MemoryMediaRepo([
    { storage_path: `${C}/${M}/a1b2c3d4e5.jpg`, bucket: 'couple-media' },
    { storage_path: `44444444-4444-4444-8444-444444444444/avatar1234.jpg`, bucket: 'avatars' },
  ]);
  repo.failBuckets.add('couple-media');
  const stats = await (await setup(repo)(req())).json();
  assertEquals([stats.removed, stats.failed], [1, 1]);
  assertEquals(repo.completed, ['44444444-4444-4444-8444-444444444444/avatar1234.jpg']);
});

Deno.test('media-janitor: unknown buckets and unsafe paths are dropped without touching storage', async () => {
  const repo = new MemoryMediaRepo([
    { storage_path: 'x/y.jpg', bucket: 'public-assets' },
    { storage_path: '../etc/passwd', bucket: 'couple-media' },
  ]);
  const stats = await (await setup(repo)(req())).json();
  assertEquals(stats.dropped, 2);
  assertEquals(repo.removed.length, 0);
  assertEquals(isSafeObjectPath(`${C}/${M}/a.jpg`), true);
  for (const p of ['', '/abs', 'a//b', 'a/./b', 'a/../b', 'a\u0000b']) {
    assertEquals(isSafeObjectPath(p), false, p);
  }
});
