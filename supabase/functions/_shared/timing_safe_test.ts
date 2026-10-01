import { assertEquals } from 'jsr:@std/assert@1';
import { checkCronRequest, CRON_HEADER } from './cron.ts';
import { envOf } from './testing/fakes.ts';
import { timingSafeEqual } from './timing_safe.ts';

Deno.test('timingSafeEqual: equality semantics', () => {
  assertEquals(timingSafeEqual('s3cret-value-123456', 's3cret-value-123456'), true);
  assertEquals(timingSafeEqual('s3cret-value-123456', 's3cret-value-123457'), false);
  assertEquals(timingSafeEqual('abc', 'abcd'), false, 'prefix is not equal');
  assertEquals(timingSafeEqual('abcd', 'abc'), false);
  assertEquals(timingSafeEqual('', 'x'), false);
  assertEquals(timingSafeEqual('', ''), true);
  assertEquals(timingSafeEqual('ğüşiöç', 'ğüşiöç'), true, 'utf-8');
  assertEquals(timingSafeEqual('ğ', 'g'), false);
});

Deno.test('timingSafeEqual: examines every byte (no early exit on first mismatch)', () => {
  // Differences only at the last byte must still be detected.
  const a = 'x'.repeat(4096) + 'a';
  const b = 'x'.repeat(4096) + 'b';
  assertEquals(timingSafeEqual(a, b), false);
});

const SECRET = 'cron-secret-0123456789abcdef';
const req = (headers: Record<string, string>, method = 'POST') =>
  new Request('http://x/fn', { method, headers });

Deno.test('cron guard: secret header required, constant-time compared, refuses when unconfigured', () => {
  const env = envOf({ CRON_SECRET: SECRET });
  assertEquals(checkCronRequest(req({ [CRON_HEADER]: SECRET }), env), null);
  assertEquals(checkCronRequest(req({ [CRON_HEADER]: SECRET + 'x' }), env)?.status, 401);
  assertEquals(checkCronRequest(req({}), env)?.status, 401);
  assertEquals(checkCronRequest(req({ authorization: `Bearer ${SECRET}` }), env)?.status, 401);
  assertEquals(checkCronRequest(req({ [CRON_HEADER]: SECRET }, 'GET'), env)?.status, 405);
  assertEquals(checkCronRequest(req({ [CRON_HEADER]: '' }), envOf({}))?.status, 503);
  assertEquals(
    checkCronRequest(req({ [CRON_HEADER]: 'short' }), envOf({ CRON_SECRET: 'short' }))?.status,
    503,
  );
});
