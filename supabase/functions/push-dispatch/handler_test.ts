import { assert, assertEquals } from 'jsr:@std/assert@1';
import { CRON_HEADER } from '../_shared/cron.ts';
import { FcmClient, type FcmMessage, type FcmResult, type FcmSender } from '../_shared/fcm.ts';
import type { ClaimedNotification } from '../_shared/repos.ts';
import {
  captureLogger,
  envOf,
  FakeFetch,
  jsonResponse,
  MemoryNotificationRepo,
} from '../_shared/testing/fakes.ts';
import { googleFixture } from '../_shared/testing/store_fixtures.ts';
import { createPushDispatchHandler } from './handler.ts';

const SECRET = 'cron-secret-0123456789abcdef';
const env = envOf({ CRON_SECRET: SECRET });
const cronReq = (secret: string | null = SECRET) =>
  new Request('http://localhost/push-dispatch', {
    method: 'POST',
    headers: secret === null ? {} : { [CRON_HEADER]: secret },
    body: '{}',
  });

class ScriptedSender implements FcmSender {
  sent: FcmMessage[] = [];
  constructor(private readonly results: Record<string, FcmResult> = {}) {}
  send(msg: FcmMessage): Promise<FcmResult> {
    this.sent.push(msg);
    return Promise.resolve(this.results[msg.token] ?? 'ok');
  }
}

const row = (o: Partial<ClaimedNotification> = {}): ClaimedNotification => ({
  id: 1,
  user_id: 'u1',
  kind: 'partner_answered',
  ref_id: '6f1c7d1e-0000-4000-8000-000000000001',
  partner_name: 'Hilal Yılmaz',
  tokens: [{ token: 'tok-tr', platform: 'ios', locale: 'tr' }],
  ...o,
});

function setup(rows: ClaimedNotification[], sender: FcmSender | null = new ScriptedSender()) {
  const repo = new MemoryNotificationRepo(rows);
  const log = captureLogger();
  const handler = createPushDispatchHandler({ env, fcm: () => sender, notifications: () => repo, log });
  return { handler, repo, log };
}

Deno.test('push-dispatch: requires the cron secret', async () => {
  const { handler, repo } = setup([row()]);
  assertEquals((await handler(cronReq(null))).status, 401);
  assertEquals((await handler(cronReq('wrong-secret-0123456789'))).status, 401);
  assertEquals(repo.claimCalls, 0);
  const unconfigured = createPushDispatchHandler({
    env: envOf({}),
    fcm: () => new ScriptedSender(),
    notifications: () => repo,
    log: captureLogger(),
  });
  assertEquals((await unconfigured(cronReq())).status, 503);
});

Deno.test('push-dispatch: FCM not configured -> 503 and the outbox is untouched', async () => {
  const { handler, repo } = setup([row()], null);
  const res = await handler(cronReq());
  assertEquals(res.status, 503);
  assertEquals((await res.json()).error, 'fcm_not_configured');
  assertEquals(repo.claimCalls, 0);
  assertEquals(repo.pending.length, 1);
});

Deno.test('push-dispatch: renders localized copy from kind + first name; data is kind, ids and target only', async () => {
  const sender = new ScriptedSender();
  const { handler, repo } = setup([
    row({
      tokens: [{ token: 'tok-tr', platform: 'ios', locale: 'tr' }, {
        token: 'tok-en',
        platform: 'android',
        locale: 'en',
      }],
    }),
    row({
      id: 2,
      kind: 'daily_ready',
      ref_id: null,
      partner_name: null,
      tokens: [{ token: 'tok-2', platform: 'ios', locale: 'tr' }],
    }),
  ], sender);
  const res = await handler(cronReq());
  assertEquals(res.status, 200);
  const stats = await res.json();
  assertEquals([stats.claimed, stats.sent], [2, 2]);
  const byToken = Object.fromEntries(sender.sent.map((m) => [m.token, m]));
  assertEquals(
    byToken['tok-tr'].body,
    'Hilal cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
  );
  assertEquals(byToken['tok-en'].body, 'Hilal left their answer. Answer too and both open together.');
  assertEquals(sender.sent.filter((m) => m.kind === 'daily_ready').map((m) => m.body), [
    'Bugünün sorusu hazır.',
  ]);
  assertEquals(byToken['tok-tr'].kind, 'partner_answered');
  assertEquals(byToken['tok-tr'].refId, '6f1c7d1e-0000-4000-8000-000000000001');
  // Only kind, ids, the routing target, grouping and the rendered body
  // ever reach the sender: no names beyond the body, no content.
  assertEquals(Object.keys(byToken['tok-tr']).sort(), [
    'activityId',
    'body',
    'count',
    'coupleDay',
    'coupleId',
    'eventAt',
    'groupKey',
    'kind',
    'nid',
    'questionId',
    'refId',
    'resourceId',
    'resourceType',
    'targetId',
    'targetType',
    'token',
    'weekStats',
  ]);
  assertEquals(repo.sent.sort(), [1, 2]);
});

Deno.test('push-dispatch: dead tokens are removed; transient failures leave the row unsent', async () => {
  const sender = new ScriptedSender({ dead: 'invalid', flaky: 'retry' });
  const { handler, repo } = setup([
    row({
      id: 10,
      tokens: [{ token: 'dead', platform: 'ios', locale: 'tr' }, {
        token: 'good',
        platform: 'ios',
        locale: 'tr',
      }],
    }),
    row({ id: 11, tokens: [{ token: 'flaky', platform: 'android', locale: 'tr' }] }),
    row({ id: 12, tokens: [{ token: 'dead', platform: 'ios', locale: 'tr' }] }),
    row({ id: 13, tokens: [] }),
  ], sender);
  const stats = await (await handler(cronReq())).json();
  assertEquals(repo.deleted, ['dead']);
  assertEquals(
    repo.sent.sort(),
    [10, 12, 13],
    'delivered, permanently undeliverable and token-less rows are closed',
  );
  assertEquals(stats.deferred, 1);
  assertEquals(stats.tokens_removed, 1);
  assertEquals(repo.statuses[10], 'sent');
  assertEquals(repo.statuses[12], 'invalid_token');
  assertEquals(repo.statuses[13], 'skipped_no_tokens');
});

Deno.test('push-dispatch: unknown kinds are never sent', async () => {
  const sender = new ScriptedSender();
  const { handler, repo } = setup([row({ id: 20, kind: 'answer_text_leak' })], sender);
  await handler(cronReq());
  assertEquals(sender.sent.length, 0);
  assertEquals(repo.sent, [20]);
});

Deno.test('push-dispatch: end-to-end with the FCM v1 client (OAuth + UNREGISTERED cleanup)', async () => {
  const fx = await googleFixture('atcha-push');
  const ff = new FakeFetch([
    fx.oauthRoute,
    {
      method: 'POST',
      match: 'https://fcm.googleapis.com/v1/projects/atcha-push/messages:send',
      respond: (c) =>
        JSON.parse(c.body).message.token === 'gone'
          ? jsonResponse(404, {
            error: {
              code: 404,
              status: 'NOT_FOUND',
              message: 'Requested entity was not found.',
              details: [{
                '@type': 'type.googleapis.com/google.firebase.fcm.v1.FcmError',
                errorCode: 'UNREGISTERED',
              }],
            },
          })
          : jsonResponse(200, { name: 'projects/atcha-push/messages/1' }),
    },
  ]);
  const { handler, repo, log } = setup(
    [row({
      tokens: [{ token: 'gone', platform: 'ios', locale: 'tr' }, {
        token: 'live',
        platform: 'android',
        locale: 'tr',
      }],
    })],
    new FcmClient('atcha-push', fx.saJson, ff.fetch),
  );
  assertEquals((await handler(cronReq())).status, 200);
  assertEquals(repo.deleted, ['gone']);
  assertEquals(repo.sent, [1]);
  const sends = ff.callsTo(/messages:send/).map((c) => JSON.parse(c.body).message);
  assertEquals(sends[1].data, {
    kind: 'partner_answered',
    event_type: 'partner_answered',
    payload_version: '2',
    couple_id: '',
    event_at: '',
    activity_id: '',
    question_id: '',
    couple_day: '',
    thread_id: '',
    resource_type: '',
    resource_id: '',
    ref_id: '6f1c7d1e-0000-4000-8000-000000000001',
    nid: '1',
    target_type: '',
    target_id: '',
  });
  assertEquals(sends[1].notification, {
    body: 'Hilal cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
  });
  const dump = JSON.stringify(log.lines);
  assert(!dump.includes('live') && !dump.includes('Hilal'), 'no tokens or names in logs');
});
