import { assertEquals } from 'jsr:@std/assert@1';
import { createLogger, sanitize } from './log.ts';

Deno.test('logger: redacts sensitive keys and token-shaped values', () => {
  const out = sanitize({
    event_count: 3,
    platform: 'play_store',
    receipt: 'abc',
    purchase_token: 'x',
    authorization: 'Bearer y',
    email: 'a@b.c',
    partner_name: 'Hilal',
    user_id: '7b4e…',
    reason: 'eyJhbGciOiJFUzI1NiJ9.eyJ0cmFuc2FjdGlvbklkIjoiMSJ9.c2lnbmF0dXJl',
    opaque: 'a'.repeat(80),
    long_text_field_ok: 'short',
  });
  assertEquals(out.event_count, 3);
  assertEquals(out.platform, 'play_store');
  for (
    const k of [
      'receipt',
      'purchase_token',
      'authorization',
      'email',
      'partner_name',
      'user_id',
      'reason',
      'opaque',
    ]
  ) {
    assertEquals(out[k], '[redacted]', k);
  }
});

Deno.test('logger: emits one JSON line with fn + event', () => {
  const lines: string[] = [];
  createLogger('verify-purchase', (l) => lines.push(l)).info('purchase_verified', {
    status: 'active',
    receipt: 'r',
  });
  const parsed = JSON.parse(lines[0]);
  assertEquals(parsed.fn, 'verify-purchase');
  assertEquals(parsed.event, 'purchase_verified');
  assertEquals(parsed.status, 'active');
  assertEquals(parsed.receipt, '[redacted]');
});
