import { assertEquals } from 'jsr:@std/assert@1';
import { b64Encode, utf8 } from '../_shared/bytes.ts';
import { toWrite } from '../_shared/purchases.ts';
import { createStoreClients } from '../_shared/stores.ts';
import {
  captureLogger,
  envOf,
  FakeFetch,
  jsonResponse,
  MemoryPurchaseRepo,
  type Route,
} from '../_shared/testing/fakes.ts';
import { oidcFixture, PUSH_AUDIENCE } from '../_shared/testing/oidc_fixture.ts';
import {
  appleFixture,
  BUNDLE_ID,
  DAY,
  googleFixture,
  PACKAGE_NAME,
  PLAY_API,
  playSubscription,
} from '../_shared/testing/store_fixtures.ts';
import { makeTestChain } from '../_shared/testing/x509_builder.ts';
import { createStoreNotificationsHandler } from './handler.ts';

const apple = await appleFixture();
const google = await googleFixture();

async function setup(o: { env?: Record<string, string>; routes?: Route[]; repo?: MemoryPurchaseRepo } = {}) {
  const oidc = await oidcFixture();
  const env = envOf({
    ...apple.env,
    ...google.env,
    GOOGLE_PUBSUB_AUDIENCE: PUSH_AUDIENCE,
    ...(o.env ?? {}),
  });
  const ff = new FakeFetch([...(o.routes ?? [])]);
  const repo = o.repo ?? new MemoryPurchaseRepo();
  const log = captureLogger();
  const handler = createStoreNotificationsHandler({
    env,
    stores: createStoreClients(env, ff.fetch, { appleVerifier: apple.verifier }),
    oidc: oidc.verifier,
    purchases: () => repo,
    now: () => new Date(),
    log,
  });
  return { handler, ff, repo, log, mint: oidc.mint };
}

async function seed(
  repo: MemoryPurchaseRepo,
  platform: 'app_store' | 'play_store',
  storeRef: string,
  userId = 'alice',
) {
  await repo.insert(
    userId,
    toWrite({
      platform,
      storeRef,
      productId: 'atcha_premium_monthly',
      status: 'active',
      autoRenewing: true,
      expiresAt: new Date(Date.now() + DAY).toISOString(),
      environment: 'production',
      summary: {},
    }, new Date()),
  );
}

const post = (body: unknown, headers: Record<string, string> = {}) =>
  new Request('http://localhost/store-notifications', {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers },
    body: JSON.stringify(body),
  });

async function call(handler: (r: Request) => Promise<Response>, req: Request) {
  const res = await handler(req);
  return { status: res.status, body: await res.json() };
}

// ── Apple ───────────────────────────────────────────────────────────────────

async function appleNotification(
  type: string,
  txId: string,
  origId: string,
  extra: Record<string, unknown> = {},
) {
  const signedTransactionInfo = await apple.signTx({
    transactionId: txId,
    originalTransactionId: origId,
    productId: 'atcha_premium_monthly',
  });
  return {
    signedPayload: await apple.chain.sign({
      notificationType: type,
      notificationUUID: crypto.randomUUID(),
      version: '2.0',
      signedDate: Date.now(),
      data: { bundleId: BUNDLE_ID, environment: 'Production', signedTransactionInfo, ...extra },
    }),
  };
}

Deno.test('store-notifications/apple: DID_RENEW re-fetches state and updates the purchase', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'app_store', '900');
  const newExpiry = Date.now() + 31 * DAY;
  const routes = await apple.routes({
    transactionId: '901',
    originalTransactionId: '900',
    status: 1,
    expiresDate: newExpiry,
  });
  const { handler, ff } = await setup({ routes, repo });
  const r = await call(handler, post(await appleNotification('DID_RENEW', '901', '900')));
  assertEquals([r.status, r.body.result], [200, 'updated']);
  assertEquals(repo.rows[0].expires_at, new Date(newExpiry).toISOString());
  assertEquals(ff.callsTo(/inApps\/v1\/subscriptions\/900/).length, 1);
});

Deno.test('store-notifications/apple: REFUND -> refunded (from authoritative revocationDate)', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'app_store', '910');
  const routes = await apple.routes({
    transactionId: '911',
    originalTransactionId: '910',
    status: 2,
    expiresDate: Date.now() + DAY,
    revocationDate: Date.now() - 1000,
  });
  const { handler } = await setup({ routes, repo });
  const r = await call(handler, post(await appleNotification('REFUND', '911', '910')));
  assertEquals(r.status, 200);
  assertEquals(repo.rows[0].status, 'refunded');
});

Deno.test('store-notifications/apple: EXPIRED, GRACE_PERIOD states', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'app_store', '920');
  const grace = Date.now() + 6 * DAY;
  const { handler } = await setup({
    repo,
    routes: await apple.routes({
      transactionId: '921',
      originalTransactionId: '920',
      status: 4,
      expiresDate: Date.now() - DAY,
      gracePeriodExpiresDate: grace,
    }),
  });
  await call(handler, post(await appleNotification('DID_FAIL_TO_RENEW', '921', '920', {})));
  assertEquals(repo.rows[0].status, 'grace');
  assertEquals(repo.rows[0].expires_at, new Date(grace).toISOString());
});

Deno.test('store-notifications/apple: forged signedPayload -> 401, nothing changed', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'app_store', '930');
  const attacker = await makeTestChain();
  const { handler, ff } = await setup({ repo });
  const forged = await attacker.sign({ notificationType: 'REFUND', data: { bundleId: BUNDLE_ID } });
  const r = await call(handler, post({ signedPayload: forged }));
  assertEquals(r.status, 401);
  assertEquals(repo.rows[0].status, 'active');
  assertEquals(ff.calls.length, 0);
});

Deno.test('store-notifications/apple: TEST, other bundle and unknown subscriptions are acknowledged', async () => {
  const { handler } = await setup();
  const test = await apple.chain.sign({ notificationType: 'TEST', data: { bundleId: BUNDLE_ID } });
  assertEquals((await call(handler, post({ signedPayload: test }))).status, 200);
  const other = await apple.chain.sign({ notificationType: 'DID_RENEW', data: { bundleId: 'com.other' } });
  assertEquals((await call(handler, post({ signedPayload: other }))).body.ignored, 'bundle_mismatch');

  const routes = await apple.routes({
    transactionId: '941',
    originalTransactionId: '940',
    status: 1,
    expiresDate: Date.now() + DAY,
  });
  const s2 = await setup({ routes });
  const r = await call(s2.handler, post(await appleNotification('SUBSCRIBED', '941', '940')));
  assertEquals([r.status, r.body.result], [200, 'unknown']);
  assertEquals(s2.repo.rows.length, 0, 'binding only happens through verify-purchase');
});

Deno.test('store-notifications/apple: store outage -> 503 so Apple retries', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'app_store', '950');
  const { handler } = await setup({
    repo,
    routes: [{ match: /storekit/, respond: () => jsonResponse(500, {}) }],
  });
  const r = await call(handler, post(await appleNotification('DID_RENEW', '951', '950')));
  assertEquals(r.status, 503);
});

Deno.test('store-notifications/apple: not configured -> 503', async () => {
  const { handler } = await setup({ env: { APPLE_PRIVATE_KEY: '' } });
  const r = await call(handler, post(await appleNotification('DID_RENEW', '961', '960')));
  assertEquals([r.status, r.body.error], [503, 'store_not_configured']);
});

// ── Google ──────────────────────────────────────────────────────────────────

function rtdn(notification: Record<string, unknown>) {
  const data = b64Encode(
    utf8(
      JSON.stringify({
        version: '1.0',
        packageName: PACKAGE_NAME,
        eventTimeMillis: String(Date.now()),
        ...notification,
      }),
    ),
  );
  return {
    message: { data, messageId: '1', publishTime: new Date().toISOString() },
    subscription: 'projects/p/subscriptions/rtdn',
  };
}

function playRoute(token: string, sub: Record<string, unknown>): Route[] {
  return [
    google.oauthRoute,
    { match: `${PLAY_API}/subscriptionsv2/tokens/${token}`, respond: () => jsonResponse(200, sub) },
  ];
}

Deno.test('store-notifications/google: valid OIDC + SUBSCRIPTION_RENEWED updates the purchase', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'play_store', 'gtok-1');
  const expiry = Date.now() + 365 * DAY;
  const { handler, mint } = await setup({
    repo,
    routes: playRoute('gtok-1', playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', expiry })),
  });
  const r = await call(
    handler,
    post(
      rtdn({
        subscriptionNotification: {
          version: '1.0',
          notificationType: 2,
          purchaseToken: 'gtok-1',
          subscriptionId: 'atcha_premium_yearly',
        },
      }),
      { authorization: `Bearer ${await mint()}` },
    ),
  );
  assertEquals([r.status, r.body.result], [200, 'updated']);
  assertEquals(repo.rows[0].expires_at, new Date(expiry).toISOString());
  assertEquals(repo.rows[0].product_id, 'atcha_premium_yearly');
});

Deno.test('store-notifications/google: missing / invalid / wrong-audience OIDC token -> 401', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'play_store', 'gtok-2');
  const { handler, mint, ff } = await setup({ repo });
  const body = rtdn({ subscriptionNotification: { notificationType: 12, purchaseToken: 'gtok-2' } });
  assertEquals((await call(handler, post(body))).status, 401);
  assertEquals((await call(handler, post(body, { authorization: 'Bearer abc.def.ghi' }))).status, 401);
  assertEquals(
    (await call(handler, post(body, { authorization: `Bearer ${await mint({ aud: 'https://other' })}` })))
      .status,
    401,
  );
  assertEquals(repo.rows[0].status, 'active');
  assertEquals(ff.callsTo(/androidpublisher/).length, 0);
});

Deno.test('store-notifications/google: audience not configured -> 503', async () => {
  const { handler, mint } = await setup({ env: { GOOGLE_PUBSUB_AUDIENCE: '' } });
  const r = await call(
    handler,
    post(rtdn({ testNotification: { version: '1.0' } }), { authorization: `Bearer ${await mint()}` }),
  );
  assertEquals(r.status, 503);
});

Deno.test('store-notifications/google: SUBSCRIPTION_REVOKED -> revoked; voided purchase -> refunded', async () => {
  const repo = new MemoryPurchaseRepo();
  await seed(repo, 'play_store', 'gtok-3');
  await seed(repo, 'play_store', 'gtok-4');
  const { handler, mint } = await setup({
    repo,
    routes: [
      ...playRoute(
        'gtok-3',
        playSubscription({ state: 'SUBSCRIPTION_STATE_EXPIRED', expiry: Date.now() - 1000 }),
      ),
      {
        match: `${PLAY_API}/subscriptionsv2/tokens/gtok-4`,
        respond: () =>
          jsonResponse(
            200,
            playSubscription({ state: 'SUBSCRIPTION_STATE_EXPIRED', expiry: Date.now() - 1000 }),
          ),
      },
    ],
  });
  const auth = { authorization: `Bearer ${await mint()}` };
  await call(
    handler,
    post(rtdn({ subscriptionNotification: { notificationType: 12, purchaseToken: 'gtok-3' } }), auth),
  );
  await call(
    handler,
    post(
      rtdn({
        voidedPurchaseNotification: {
          purchaseToken: 'gtok-4',
          orderId: 'GPA.1',
          productType: 1,
          refundType: 1,
        },
      }),
      auth,
    ),
  );
  assertEquals(repo.rows.find((r) => r.store_ref === 'gtok-3')!.status, 'revoked');
  assertEquals(repo.rows.find((r) => r.store_ref === 'gtok-4')!.status, 'refunded');
});

Deno.test('store-notifications/google: test notification, other package and malformed data are acked', async () => {
  const { handler, mint } = await setup();
  const auth = { authorization: `Bearer ${await mint()}` };
  assertEquals((await call(handler, post(rtdn({ testNotification: { version: '1.0' } }), auth))).status, 200);
  const other = await call(
    handler,
    post(rtdn({ packageName: 'com.other', subscriptionNotification: { purchaseToken: 'x' } }), auth),
  );
  assertEquals(other.body.ignored, 'package_mismatch');
  const bad = await call(handler, post({ message: { data: '!!!' } }, auth));
  assertEquals([bad.status, bad.body.ignored], [200, 'malformed_message']);
});

Deno.test('store-notifications: unknown body shape -> 400; GET -> 405', async () => {
  const { handler } = await setup();
  assertEquals((await call(handler, post({ hello: 1 }))).status, 400);
  assertEquals((await handler(new Request('http://x', { method: 'GET' }))).status, 405);
});
