import { assertEquals } from 'jsr:@std/assert@1';
import { buildFcmPayload, classifyFcmError, FcmClient } from './fcm.ts';
import { FakeFetch, jsonResponse } from './testing/fakes.ts';
import { googleFixture } from './testing/store_fixtures.ts';

const fcmError = (status: number, grpc: string, errorCode?: string, message = 'x') => ({
  error: {
    code: status,
    status: grpc,
    message,
    details: errorCode ? [{ '@type': 'type.googleapis.com/google.firebase.fcm.v1.FcmError', errorCode }] : [],
  },
});

Deno.test('fcm: payload carries body + data {kind, ref_id, nid, target} only', () => {
  const p = buildFcmPayload({
    token: 'tok',
    body: 'Bugünün sorusu hazır.',
    kind: 'daily_ready',
    refId: null,
    nid: 42,
  });
  const m = p.message as Record<string, Record<string, unknown>>;
  assertEquals(m.data, {
    kind: 'daily_ready',
    event_type: 'daily_ready',
    payload_version: '2',
    couple_id: '',
    event_at: '',
    activity_id: '',
    question_id: '',
    couple_day: '',
    thread_id: '',
    resource_type: '',
    resource_id: '',
    ref_id: '',
    nid: '42',
    target_type: '',
    target_id: '',
  });
  assertEquals(m.android.ttl, '0s');
  assertEquals(m.android.priority, 'normal', 'reminders are not urgent');
  assertEquals(m.notification, { body: 'Bugünün sorusu hazır.' });
  assertEquals(Object.keys(m).sort(), ['android', 'apns', 'data', 'notification', 'token']);
});

Deno.test('fcm: partner events are high priority with a short life; messages last a day', () => {
  const answered = buildFcmPayload({ token: 't', body: 'b', kind: 'partner_answered', refId: 'r' })
    .message as Record<string, Record<string, unknown>>;
  assertEquals(answered.android.priority, 'high');
  assertEquals(answered.android.ttl, '21600s');
  assertEquals((answered.apns.headers as Record<string, string>)['apns-priority'], '10');
  const message = buildFcmPayload({ token: 't', body: 'b', kind: 'discussion_message', refId: 'r' })
    .message as Record<string, Record<string, unknown>>;
  assertEquals(message.android.ttl, '86400s');
  const evening = buildFcmPayload({ token: 't', body: 'b', kind: 'daily_urgent', refId: null })
    .message as Record<string, Record<string, unknown>>;
  assertEquals(evening.android.priority, 'normal');
  assertEquals(evening.android.ttl, '0s');
});

Deno.test('fcm: two primary Android cards retain exact targets; iOS activities have resource children', () => {
  type M = Record<string, Record<string, unknown>>;
  const msg = (i: number) =>
    buildFcmPayload({
      token: 't',
      body: 'b',
      kind: 'discussion_message',
      refId: `thread-${i}`,
      groupKey: 'messages',
      count: i,
      targetType: 'thread',
      targetId: `thread-${i}`,
    }).message as M;
  // Seven messages: the same tag every time, so the phone keeps ONE card.
  const tags = new Set(
    [1, 2, 3, 4, 5, 6, 7].map((i) => (msg(i).android.notification as Record<string, unknown>).tag),
  );
  assertEquals([...tags], ['atcha-messages']);
  assertEquals((msg(7).android.notification as Record<string, unknown>).notification_count, 7);
  assertEquals((msg(7).apns.payload as { aps: Record<string, unknown> }).aps['thread-id'], 'atcha-messages');
  assertEquals((msg(7).apns.headers as Record<string, string>)['apns-collapse-id'], 'atcha-messages');
  // The tapped card still opens the latest thread exactly.
  assertEquals(msg(7).data.target_type, 'thread');
  assertEquals(msg(7).data.target_id, 'thread-7');

  const act = (kind: string, group: string) =>
    buildFcmPayload({ token: 't', body: 'b', kind, refId: 'r', groupKey: group }).message as M;
  const answered = act('partner_answered', 'act:A');
  const revealed = act('reveal_ready', 'act:A');
  const otherGame = act('game_turn', 'act:B');
  assertEquals((answered.android.notification as Record<string, unknown>).tag, 'atcha-activity');
  assertEquals(
    (revealed.android.notification as Record<string, unknown>).tag,
    'atcha-activity',
    'newest state replaces',
  );
  assertEquals(
    (otherGame.android.notification as Record<string, unknown>).tag,
    'atcha-activity',
    'latest activity replaces the card with its exact target',
  );
  assertEquals(
    (revealed.apns.payload as { aps: Record<string, unknown> }).aps['thread-id'],
    'atcha-activity',
  );

  assertEquals((otherGame.apns.headers as Record<string, string>)['apns-collapse-id'], 'act:B');
  const exact = buildFcmPayload({
    token: 't',
    body: 'b',
    kind: 'game_turn',
    refId: 'B',
    groupKey: 'act:B',
    targetType: 'session',
    targetId: 'B',
  }).message as M;
  assertEquals(exact.data.target_id, 'B');

  // Low-frequency kinds keep their own card.
  const plan = buildFcmPayload({ token: 't', body: 'b', kind: 'date_plan_reminder', refId: 'p' })
    .message as M;
  assertEquals(plan.android.notification, { icon: 'ic_notification', color: '#9C3F5E' });
});

Deno.test('fcm: error classification', () => {
  assertEquals(classifyFcmError(404, fcmError(404, 'NOT_FOUND', 'UNREGISTERED')), 'invalid');
  assertEquals(
    classifyFcmError(
      400,
      fcmError(
        400,
        'INVALID_ARGUMENT',
        'INVALID_ARGUMENT',
        'The registration token is not a valid FCM registration token',
      ),
    ),
    'invalid',
  );
  // INVALID_ARGUMENT about the payload must not delete tokens.
  assertEquals(
    classifyFcmError(400, fcmError(400, 'INVALID_ARGUMENT', 'INVALID_ARGUMENT', 'Invalid JSON payload')),
    'failed',
  );
  // A bare 404 (e.g. wrong project id) must not delete tokens.
  assertEquals(
    classifyFcmError(404, {
      error: { code: 404, status: 'NOT_FOUND', message: 'Requested entity was not found.' },
    }),
    'failed',
  );
  assertEquals(classifyFcmError(403, fcmError(403, 'PERMISSION_DENIED', 'SENDER_ID_MISMATCH')), 'invalid');
  assertEquals(classifyFcmError(429, fcmError(429, 'RESOURCE_EXHAUSTED', 'QUOTA_EXCEEDED')), 'retry');
  assertEquals(classifyFcmError(503, fcmError(503, 'UNAVAILABLE', 'UNAVAILABLE')), 'retry');
  assertEquals(classifyFcmError(500, null), 'retry');
});

Deno.test('fcm: client authenticates with the FCM scope and posts to the v1 endpoint', async () => {
  const fx = await googleFixture('atcha-push');
  const ff = new FakeFetch([
    fx.oauthRoute,
    {
      method: 'POST',
      match: 'https://fcm.googleapis.com/v1/projects/atcha-push/messages:send',
      respond: () => jsonResponse(200, { name: 'm/1' }),
    },
  ]);
  const client = new FcmClient('atcha-push', fx.saJson, ff.fetch);
  assertEquals(await client.send({ token: 't1', body: 'b', kind: 'milestone', refId: 'r' }), 'ok');
  const send = ff.callsTo(/fcm\.googleapis\.com/)[0];
  assertEquals(send.headers.get('authorization'), 'Bearer ya29.test-access');
  const assertion = new URLSearchParams(ff.calls[0].body).get('assertion')!;
  const claims = JSON.parse(atob(assertion.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')));
  assertEquals(claims.scope, 'https://www.googleapis.com/auth/firebase.messaging');
});

Deno.test('fcm: weekly widget field rejects private text and extra properties', () => {
  const message = buildFcmPayload({
    token: 't',
    body: 'b',
    kind: 'weekly_report',
    refId: 'r',
    weekStats: {
      start: '2026-10-05',
      end_at: '2026-10-11T21:00:00Z',
      answers: 24,
      games: 4,
      same: 14,
      different: 6,
      text: 'PRIVATE ANSWER',
      name: 'PRIVATE NAME',
    },
  }).message as { data: Record<string, string> };
  assertEquals(JSON.parse(message.data.week_stats), {
    start: '2026-10-05',
    end_at: '2026-10-11T21:00:00Z',
    answers: 24,
    games: 4,
    same: 14,
    different: 6,
  });
});
