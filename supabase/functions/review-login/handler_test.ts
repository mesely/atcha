import { assertEquals } from 'jsr:@std/assert@1';
import { captureLogger, envOf } from '../_shared/testing/fakes.ts';
import { createReviewLoginHandler, sha256Hex } from './handler.ts';

const PASS = 'correct horse battery staple';
async function setup(over: Record<string, string | undefined> = {}) {
  const issued: string[] = [];
  const handler = createReviewLoginHandler({
    env: envOf({
      REVIEW_ACCOUNTS: 'a@demo.test, b@demo.test',
      REVIEW_PASSPHRASE_SHA256: await sha256Hex(PASS),
      ...over,
    }),
    issueToken: (email) => {
      issued.push(email);
      return Promise.resolve('hashed-' + email);
    },
    now: () => new Date('2026-10-14T10:00:00Z'),
    log: captureLogger(),
  });
  return { handler, issued };
}
const post = (body: unknown, ip = '1.1.1.1') =>
  new Request('http://localhost/review-login', {
    method: 'POST',
    headers: { 'x-forwarded-for': ip },
    body: JSON.stringify(body),
  });

Deno.test('review-login: the two demo accounts with the passphrase get a token', async () => {
  const { handler, issued } = await setup();
  const res = await handler(post({ email: 'A@demo.test', passphrase: PASS }));
  assertEquals(res.status, 200);
  assertEquals(await res.json(), { token_hash: 'hashed-a@demo.test', type: 'magiclink' });
  assertEquals(issued, ['a@demo.test']);
});

Deno.test('review-login: any other email, or a wrong passphrase, is refused the same way', async () => {
  const { handler, issued } = await setup();
  for (
    const b of [
      { email: 'real@person.test', passphrase: PASS },
      { email: 'a@demo.test', passphrase: 'nope' },
      {},
      { email: 5 },
    ]
  ) {
    const res = await handler(post(b));
    assertEquals(res.status, 401);
    assertEquals(await res.json(), { error: 'unauthorized' });
  }
  assertEquals(issued, []);
});

Deno.test('review-login: without the two secrets it is off', async () => {
  for (
    const over of [{ REVIEW_ACCOUNTS: undefined }, { REVIEW_PASSPHRASE_SHA256: undefined }, {
      REVIEW_PASSPHRASE_SHA256: 'short',
    }]
  ) {
    const { handler, issued } = await setup(over);
    assertEquals((await handler(post({ email: 'a@demo.test', passphrase: PASS }))).status, 503);
    assertEquals(issued, []);
  }
});

Deno.test('review-login: too many tries from one place are throttled', async () => {
  const { handler } = await setup();
  for (let i = 0; i < 8; i++) {
    assertEquals((await handler(post({ email: 'a@demo.test', passphrase: 'x' }, '9.9.9.9'))).status, 401);
  }
  assertEquals((await handler(post({ email: 'a@demo.test', passphrase: PASS }, '9.9.9.9'))).status, 429);
  assertEquals((await handler(post({ email: 'a@demo.test', passphrase: PASS }, '8.8.8.8'))).status, 200);
});
