import { assert, assertEquals } from 'jsr:@std/assert@1';
import { APPLE_PRODUCTION_URL, APPLE_SANDBOX_URL } from '../_shared/apple.ts';
import { createStoreClients } from '../_shared/stores.ts';
import {
  captureLogger,
  envOf,
  FakeFetch,
  FakeUsers,
  jsonResponse,
  MemoryPurchaseRepo,
} from '../_shared/testing/fakes.ts';
import {
  type AppleFixture,
  appleFixture,
  DAY,
  type GoogleFixture,
  googleFixture,
  PLAY_API,
  playSubscription,
} from '../_shared/testing/store_fixtures.ts';
import { createVerifyPurchaseHandler } from './handler.ts';

const SUPABASE = { SUPABASE_URL: 'http://db', SUPABASE_ANON_KEY: 'anon', SUPABASE_SERVICE_ROLE_KEY: 'svc' };

let apple: AppleFixture;
let google: GoogleFixture;
async function fixtures() {
  apple ??= await appleFixture();
  google ??= await googleFixture();
  return { apple, google };
}

function setup(o: { env?: Record<string, string>; ff?: FakeFetch; repo?: MemoryPurchaseRepo } = {}) {
  const env = envOf({ ...SUPABASE, ...(o.env ?? {}) });
  const ff = o.ff ?? new FakeFetch();
  const repo = o.repo ?? new MemoryPurchaseRepo();
  const users = new FakeUsers({ 'jwt-alice': 'alice', 'jwt-bob': 'bob' }, (uid) => {
    const mine = repo.rows.find((r) =>
      r.user_id === uid && ['active', 'grace', 'cancelled'].includes(r.status)
    );
    return {
      is_premium: Boolean(mine),
      purchased_by_me: Boolean(mine),
      purchased_by_partner: false,
      product_id: mine?.product_id ?? null,
      platform: mine?.platform ?? null,
      status: mine?.status ?? null,
      expires_at: mine?.expires_at ?? null,
      will_renew: mine?.auto_renewing ?? false,
    };
  });
  const log = captureLogger();
  const handler = createVerifyPurchaseHandler({
    env,
    users,
    purchases: () => repo,
    stores: createStoreClients(env, ff.fetch, { appleVerifier: apple?.verifier }),
    now: () => new Date(),
    log,
  });
  return { handler, ff, repo, log };
}

const post = (body: unknown, jwt: string | null = 'jwt-alice', method = 'POST') =>
  new Request('http://localhost/verify-purchase', {
    method,
    headers: { 'content-type': 'application/json', ...(jwt ? { authorization: `Bearer ${jwt}` } : {}) },
    body: method === 'POST' ? (typeof body === 'string' ? body : JSON.stringify(body)) : undefined,
  });

async function call(handler: (r: Request) => Promise<Response>, req: Request) {
  const res = await handler(req);
  return { status: res.status, body: await res.json().catch(() => null), headers: res.headers };
}

// ── Request validation ──────────────────────────────────────────────────────

Deno.test('verify-purchase: CORS preflight and method guard', async () => {
  const { handler } = setup();
  const pre = await handler(new Request('http://x', { method: 'OPTIONS' }));
  assertEquals(pre.status, 204);
  assertEquals(pre.headers.get('access-control-allow-origin'), '*');
  assertEquals((await call(handler, post(null, 'jwt-alice', 'GET'))).status, 405);
});

Deno.test('verify-purchase: unauthenticated -> 401', async () => {
  const { handler } = setup();
  const body = { platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '1' };
  assertEquals((await call(handler, post(body, null))).status, 401);
  assertEquals((await call(handler, post(body, 'jwt-forged'))).status, 401);
});

Deno.test('verify-purchase: missing / malformed fields -> 400', async () => {
  const { handler } = setup();
  const cases: [unknown, string | undefined][] = [
    ['not json', undefined],
    [[], undefined],
    [{}, 'platform'],
    [{ platform: 'web', product_id: 'atcha_plus_monthly', receipt: 'r' }, 'platform'],
    [{ platform: 'app_store', receipt: 'r' }, 'product_id'],
    [{ platform: 'app_store', product_id: 'atcha_plus_monthly' }, 'receipt'],
    [{ platform: 'play_store', product_id: 'atcha_plus_monthly', receipt: '   ' }, 'receipt'],
    [{ platform: 'play_store', product_id: 'atcha_plus_monthly', receipt: 'x'.repeat(20_000) }, 'receipt'],
  ];
  for (const [body, field] of cases) {
    const r = await call(handler, post(body));
    assertEquals(r.status, 400, JSON.stringify(body)?.slice(0, 60));
    assertEquals(r.body.error, 'invalid_request');
    assertEquals(r.body.field, field);
  }
});

Deno.test('verify-purchase: unknown product -> 400 unknown_product (env-configurable list)', async () => {
  const { handler } = setup();
  const r = await call(handler, post({ platform: 'app_store', product_id: 'atcha_lifetime', receipt: '1' }));
  assertEquals([r.status, r.body.error], [400, 'unknown_product']);
  const custom = setup({ env: { ATCHA_PRODUCT_IDS: 'atcha_lifetime' } });
  const r2 = await call(
    custom.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '1' }),
  );
  assertEquals([r2.status, r2.body.error], [400, 'unknown_product']);
});

Deno.test('verify-purchase: the default list is Atcha+ plus the pre-1.0.2 ids, nothing else', async () => {
  const { handler } = setup();
  // Accepted ids get past the product check and stop at the missing store keys.
  for (
    const id of ['atcha_plus_monthly', 'atcha_plus_yearly', 'atcha_premium_monthly', 'atcha_premium_yearly']
  ) {
    const r = await call(handler, post({ platform: 'play_store', product_id: id, receipt: 'tok' }));
    assertEquals([r.status, r.body.error], [503, 'store_not_configured'], id);
  }
  for (
    const id of ['atcha_plus_weekly', 'atcha_plus_lifetime', 'ATCHA_PLUS_MONTHLY', 'atcha_plus_monthly ']
  ) {
    const r = await call(handler, post({ platform: 'play_store', product_id: id, receipt: 'tok' }));
    assertEquals([r.status, r.body.error], [400, 'unknown_product'], id);
  }
});

Deno.test('verify-purchase: missing store credentials -> 503 store_not_configured, nothing written', async () => {
  const { handler, repo, ff } = setup();
  for (const platform of ['app_store', 'play_store']) {
    const r = await call(
      handler,
      post({ platform, product_id: 'atcha_plus_monthly', receipt: '2000000000000001' }),
    );
    assertEquals([r.status, r.body.error], [503, 'store_not_configured'], platform);
  }
  assertEquals(repo.rows.length, 0);
  assertEquals(ff.calls.length, 0);
  // Partially configured is still not configured.
  const partial = setup({ env: { APPLE_ISSUER_ID: 'x', APPLE_KEY_ID: 'y' } });
  const r = await call(
    partial.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '1' }),
  );
  assertEquals(r.status, 503);
  // Invalid Google JSON is reported as not configured, never as success.
  const bad = setup({ env: { GOOGLE_SERVICE_ACCOUNT_JSON: '{', GOOGLE_PACKAGE_NAME: 'app.atcha.android' } });
  const r2 = await call(
    bad.handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_monthly', receipt: 'tok' }),
  );
  assertEquals([r2.status, r2.body.error], [503, 'store_not_configured']);
});

// ── Apple ───────────────────────────────────────────────────────────────────

Deno.test('verify-purchase/apple: signed transaction JWS -> verified, bound, entitlement returned', async () => {
  const { apple } = await fixtures();
  const ff = new FakeFetch(
    await apple.routes({
      transactionId: '2000000000000002',
      originalTransactionId: '2000000000000001',
      status: 1,
      expiresDate: Date.now() + 30 * DAY,
    }),
  );
  const { handler, repo } = setup({ env: apple.env, ff });
  const receipt = await apple.signTx({
    transactionId: '2000000000000002',
    originalTransactionId: '2000000000000001',
    productId: 'atcha_plus_monthly',
  });
  const r = await call(
    handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt }),
  );
  assertEquals(r.status, 200);
  assertEquals(r.body.is_premium, true);
  assertEquals(r.body.status, 'active');
  assertEquals(repo.rows.length, 1);
  assertEquals(repo.rows[0].store_ref, '2000000000000001');
  assertEquals(repo.rows[0].user_id, 'alice');
  assertEquals(repo.rows[0].environment, 'production');
  // Server API was called with an ES256 bearer token.
  const auth = ff.calls[0].headers.get('authorization') ?? '';
  assert(auth.startsWith('Bearer ey'));
  // The stored payload never contains the receipt / JWS.
  assert(!JSON.stringify(repo.rows[0].store_payload).includes('.'));
});

Deno.test('verify-purchase/apple: production 404 falls back to sandbox', async () => {
  const { apple } = await fixtures();
  const routes = await apple.routes({
    transactionId: '2000000000000012',
    originalTransactionId: '2000000000000011',
    status: 1,
    expiresDate: Date.now() + DAY,
    environment: 'sandbox',
  });
  const ff = new FakeFetch([
    {
      match: `${APPLE_PRODUCTION_URL}/inApps/v1/transactions/2000000000000012`,
      respond: () => jsonResponse(404, { errorCode: 4040010, errorMessage: 'Transaction id not found.' }),
    },
    ...routes,
  ]);
  const { handler, repo } = setup({ env: apple.env, ff });
  const r = await call(
    handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '2000000000000012' }),
  );
  assertEquals(r.status, 200);
  assertEquals(repo.rows[0].environment, 'sandbox');
  assertEquals(ff.callsTo(/storekit-sandbox/).length, 2);
});

Deno.test('verify-purchase/apple: sandbox disabled -> not found in production is invalid', async () => {
  const { apple } = await fixtures();
  const ff = new FakeFetch([{
    match: /storekit\.itunes\.apple\.com/,
    respond: () => jsonResponse(404, { errorCode: 4040010 }),
  }]);
  const { handler } = setup({ env: { ...apple.env, APPLE_ALLOW_SANDBOX: 'false' }, ff });
  const r = await call(
    handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '2000000000000099' }),
  );
  assertEquals([r.status, r.body.error], [400, 'invalid_receipt']);
  assertEquals(ff.callsTo(new RegExp(APPLE_SANDBOX_URL.replace(/\./g, '\\.'))).length, 0);
});

Deno.test('verify-purchase/apple: forged receipt JWS (wrong root) -> 400, store never trusted', async () => {
  const { apple } = await fixtures();
  const { makeTestChain } = await import('../_shared/testing/x509_builder.ts');
  const attacker = await makeTestChain();
  const forged = await attacker.sign({ transactionId: '2000000000000002', bundleId: 'app.atcha.ios' });
  const ff = new FakeFetch();
  const { handler, repo } = setup({ env: apple.env, ff });
  const r = await call(
    handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: forged }),
  );
  assertEquals([r.status, r.body.error], [400, 'invalid_receipt']);
  assertEquals(repo.rows.length, 0);
  assertEquals(ff.calls.length, 0);
});

Deno.test('verify-purchase/apple: receipt already bound to another account -> 409', async () => {
  const { apple } = await fixtures();
  const routes = await apple.routes({
    transactionId: '2000000000000022',
    originalTransactionId: '2000000000000021',
    status: 1,
    expiresDate: Date.now() + DAY,
  });
  const { handler, repo } = setup({ env: apple.env, ff: new FakeFetch(routes) });
  const body = { platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '2000000000000022' };
  assertEquals((await call(handler, post(body, 'jwt-alice'))).status, 200);
  const r = await call(handler, post(body, 'jwt-bob'));
  assertEquals([r.status, r.body.error], [409, 'receipt_in_use']);
  assertEquals(repo.rows.length, 1);
  assertEquals(repo.rows[0].user_id, 'alice');
});

Deno.test('verify-purchase/apple: auto-renew off -> cancelled (still premium until expiry); refund -> refunded', async () => {
  const { apple } = await fixtures();
  const a = setup({
    env: apple.env,
    ff: new FakeFetch(
      await apple.routes({
        transactionId: '31',
        originalTransactionId: '30',
        status: 1,
        autoRenewStatus: 0,
        expiresDate: Date.now() + DAY,
      }),
    ),
  });
  const r = await call(
    a.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '31' }),
  );
  assertEquals([r.status, r.body.status, r.body.will_renew], [200, 'cancelled', false]);

  const b = setup({
    env: apple.env,
    ff: new FakeFetch(
      await apple.routes({
        transactionId: '41',
        originalTransactionId: '40',
        status: 5,
        expiresDate: Date.now() + DAY,
        revocationDate: Date.now() - 1000,
      }),
    ),
  });
  const r2 = await call(
    b.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '41' }),
  );
  assertEquals([r2.status, r2.body.is_premium], [200, false]);
  assertEquals(b.repo.rows[0].status, 'refunded');
});

Deno.test('verify-purchase/apple: wrong bundle or disallowed product -> 400', async () => {
  const { apple } = await fixtures();
  const wrongBundle = setup({
    env: apple.env,
    ff: new FakeFetch(
      await apple.routes({
        transactionId: '51',
        originalTransactionId: '50',
        status: 1,
        expiresDate: Date.now() + DAY,
        bundleId: 'com.other.app',
      }),
    ),
  });
  const r = await call(
    wrongBundle.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '51' }),
  );
  assertEquals([r.status, r.body.error], [400, 'invalid_receipt']);
  const otherProduct = setup({
    env: apple.env,
    ff: new FakeFetch(
      await apple.routes({
        transactionId: '61',
        originalTransactionId: '60',
        status: 1,
        expiresDate: Date.now() + DAY,
        productId: 'some_other_sku',
      }),
    ),
  });
  const r2 = await call(
    otherProduct.handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '61' }),
  );
  assertEquals([r2.status, r2.body.error], [400, 'invalid_receipt']);
  assertEquals(otherProduct.repo.rows.length, 0);
});

Deno.test('verify-purchase/apple: store outage -> 502, nothing granted', async () => {
  const { apple } = await fixtures();
  const ff = new FakeFetch([{ match: /storekit/, respond: () => jsonResponse(503, {}) }]);
  const { handler, repo } = setup({ env: apple.env, ff });
  const r = await call(
    handler,
    post({ platform: 'app_store', product_id: 'atcha_plus_monthly', receipt: '71' }),
  );
  assertEquals([r.status, r.body.error], [502, 'store_unavailable']);
  assertEquals(repo.rows.length, 0);
});

// ── Google ──────────────────────────────────────────────────────────────────

function playRoutes(token: string, sub: Record<string, unknown> | number, ackStatus = 204) {
  return [
    google.oauthRoute,
    {
      match: `${PLAY_API}/subscriptionsv2/tokens/${token}`,
      respond: () =>
        typeof sub === 'number' ? jsonResponse(sub, { error: { code: sub } }) : jsonResponse(200, sub),
    },
    {
      method: 'POST',
      match: new RegExp(`/purchases/subscriptions/[^/]+/tokens/${token}:acknowledge$`),
      respond: () => new Response(null, { status: ackStatus }),
    },
  ];
}

Deno.test('verify-purchase/google: active purchase -> acknowledged, bound, entitlement', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(
    playRoutes(
      'tok-1',
      playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', ack: 'ACKNOWLEDGEMENT_STATE_PENDING' }),
    ),
  );
  const { handler, repo } = setup({ env: google.env, ff });
  const r = await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-1' }),
  );
  assertEquals(r.status, 200);
  assertEquals(r.body.is_premium, true);
  assertEquals(repo.rows[0].store_ref, 'tok-1');
  assertEquals(repo.rows[0].status, 'active');
  assertEquals(ff.callsTo(/:acknowledge$/).length, 1);
  assertEquals(
    ff.callsTo(/:acknowledge$/)[0].url.includes('/subscriptions/atcha_plus_yearly/tokens/tok-1'),
    true,
  );
  assertEquals(ff.callsTo(/subscriptionsv2/)[0].headers.get('authorization'), 'Bearer ya29.test-access');
});

Deno.test('verify-purchase/google: a pre-1.0.2 atcha_premium_* subscription still verifies (restore)', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(
    playRoutes(
      'tok-legacy',
      playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', productId: 'atcha_premium_yearly' }),
    ),
  );
  const { handler, repo } = setup({ env: google.env, ff });
  const r = await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_premium_yearly', receipt: 'tok-legacy' }),
  );
  assertEquals(r.status, 200);
  assertEquals(r.body.is_premium, true);
  assertEquals(repo.rows[0].product_id, 'atcha_premium_yearly');
});

Deno.test('verify-purchase/google: the same token sent twice by its owner is one purchase', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(playRoutes('tok-twice', playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE' })));
  const { handler, repo } = setup({ env: google.env, ff });
  const body = { platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-twice' };
  assertEquals((await call(handler, post(body))).status, 200);
  const again = await call(handler, post(body));
  assertEquals([again.status, again.body.is_premium], [200, true]);
  assertEquals(repo.rows.length, 1);
  assertEquals(repo.rows[0].user_id, 'alice');
});

Deno.test('verify-purchase/google: already acknowledged -> no ack call; test purchase stored as sandbox', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(
    playRoutes('tok-2', playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', test: true })),
  );
  const { handler, repo } = setup({ env: google.env, ff });
  assertEquals(
    (await call(
      handler,
      post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-2' }),
    )).status,
    200,
  );
  assertEquals(ff.callsTo(/:acknowledge$/).length, 0);
  assertEquals(repo.rows[0].environment, 'sandbox');
});

Deno.test('verify-purchase/google: pending payment -> 409 purchase_pending, nothing written or acked', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(
    playRoutes(
      'tok-3',
      playSubscription({ state: 'SUBSCRIPTION_STATE_PENDING', ack: 'ACKNOWLEDGEMENT_STATE_PENDING' }),
    ),
  );
  const { handler, repo } = setup({ env: google.env, ff });
  const r = await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-3' }),
  );
  assertEquals([r.status, r.body.error], [409, 'purchase_pending']);
  assertEquals(repo.rows.length, 0);
  assertEquals(ff.callsTo(/:acknowledge$/).length, 0);
});

Deno.test('verify-purchase/google: unknown/expired token (404/410) -> 400 invalid_receipt', async () => {
  const { google } = await fixtures();
  for (const code of [404, 410]) {
    const { handler, repo } = setup({ env: google.env, ff: new FakeFetch(playRoutes('tok-x', code)) });
    const r = await call(
      handler,
      post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-x' }),
    );
    assertEquals([r.status, r.body.error], [400, 'invalid_receipt']);
    assertEquals(repo.rows.length, 0);
  }
});

Deno.test('verify-purchase/google: token bound to another user -> 409 and not acknowledged for them', async () => {
  const { google } = await fixtures();
  const repo = new MemoryPurchaseRepo();
  const ff = new FakeFetch(playRoutes('tok-4', playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE' })));
  const first = setup({ env: google.env, ff, repo });
  assertEquals(
    (await call(
      first.handler,
      post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-4' }, 'jwt-bob'),
    )).status,
    200,
  );
  const r = await call(
    first.handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-4' }, 'jwt-alice'),
  );
  assertEquals([r.status, r.body.error], [409, 'receipt_in_use']);
  assertEquals(repo.rows.map((x) => x.user_id), ['bob']);
});

Deno.test('verify-purchase/google: upgrade retires the linked token of the same user', async () => {
  const { google } = await fixtures();
  const repo = new MemoryPurchaseRepo();
  const ff = new FakeFetch([
    ...playRoutes(
      'tok-old',
      playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', productId: 'atcha_plus_monthly' }),
    ),
    ...playRoutes(
      'tok-new',
      playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE', linkedPurchaseToken: 'tok-old' }),
    ).slice(1),
  ]);
  const { handler } = setup({ env: google.env, ff, repo });
  await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_monthly', receipt: 'tok-old' }),
  );
  const r = await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-new' }),
  );
  assertEquals(r.status, 200);
  assertEquals(repo.rows.find((x) => x.store_ref === 'tok-old')!.status, 'expired');
  assertEquals(repo.rows.find((x) => x.store_ref === 'tok-new')!.status, 'active');
});

Deno.test('verify-purchase: logs never contain receipts or tokens', async () => {
  const { google } = await fixtures();
  const ff = new FakeFetch(
    playRoutes('tok-secret-value', playSubscription({ state: 'SUBSCRIPTION_STATE_ACTIVE' })),
  );
  const { handler, log } = setup({ env: google.env, ff });
  await call(
    handler,
    post({ platform: 'play_store', product_id: 'atcha_plus_yearly', receipt: 'tok-secret-value' }),
  );
  const dump = JSON.stringify(log.lines);
  assert(!dump.includes('tok-secret-value'));
  assert(!dump.includes('ya29'));
  assert(log.lines.some((l) => l.event === 'purchase_verified'));
});
