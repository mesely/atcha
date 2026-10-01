import { assertEquals } from 'jsr:@std/assert@1';
import { type AppleStatusInput, mapAppleStatus } from './apple.ts';
import { type GoogleHint, mapGoogleState } from './google_play.ts';

const EXP = Date.UTC(2026, 10, 1);
const GRACE = Date.UTC(2026, 10, 17);
const iso = (ms: number) => new Date(ms).toISOString();

Deno.test('Apple status -> purchase_status table', () => {
  const cases: [string, AppleStatusInput, string, boolean, string | null][] = [
    ['active, renewing', { status: 1, autoRenewStatus: 1, expiresDate: EXP }, 'active', true, iso(EXP)],
    [
      'active, auto-renew off',
      { status: 1, autoRenewStatus: 0, expiresDate: EXP },
      'cancelled',
      false,
      iso(EXP),
    ],
    ['expired', { status: 2, autoRenewStatus: 0, expiresDate: EXP }, 'expired', false, iso(EXP)],
    ['billing retry', { status: 3, autoRenewStatus: 1, expiresDate: EXP }, 'billing_retry', true, iso(EXP)],
    [
      'grace uses grace expiry',
      { status: 4, autoRenewStatus: 1, expiresDate: EXP, gracePeriodExpiresDate: GRACE },
      'grace',
      true,
      iso(GRACE),
    ],
    ['revoked (family sharing)', { status: 5, expiresDate: EXP }, 'revoked', false, iso(EXP)],
    [
      'refund on latest transaction',
      { status: 1, autoRenewStatus: 1, expiresDate: EXP, revocationDate: EXP - 1 },
      'refunded',
      false,
      iso(EXP),
    ],
    [
      'refund with status 5',
      { status: 5, expiresDate: EXP, revocationDate: EXP - 1 },
      'refunded',
      false,
      iso(EXP),
    ],
    [
      'unknown status fails closed',
      { status: 99, autoRenewStatus: 1, expiresDate: EXP },
      'expired',
      false,
      iso(EXP),
    ],
  ];
  for (const [label, input, status, renewing, expires] of cases) {
    const m = mapAppleStatus(input);
    assertEquals([m.status, m.autoRenewing, m.expiresAt], [status, renewing, expires], label);
  }
});

Deno.test('Google subscriptionState -> purchase_status table', () => {
  const cases: [string, GoogleHint | undefined, string][] = [
    ['SUBSCRIPTION_STATE_ACTIVE', undefined, 'active'],
    ['SUBSCRIPTION_STATE_IN_GRACE_PERIOD', undefined, 'grace'],
    ['SUBSCRIPTION_STATE_ON_HOLD', undefined, 'billing_retry'],
    ['SUBSCRIPTION_STATE_PAUSED', undefined, 'expired'],
    ['SUBSCRIPTION_STATE_CANCELED', undefined, 'cancelled'],
    ['SUBSCRIPTION_STATE_EXPIRED', undefined, 'expired'],
    ['SUBSCRIPTION_STATE_PENDING', undefined, 'pending'],
    ['SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED', undefined, 'expired'],
    ['SUBSCRIPTION_STATE_UNSPECIFIED', undefined, 'expired'],
    ['SOMETHING_NEW', undefined, 'expired'],
    // RTDN hints
    ['SUBSCRIPTION_STATE_EXPIRED', 'revoked', 'revoked'],
    ['SUBSCRIPTION_STATE_ACTIVE', 'revoked', 'revoked'],
    ['SUBSCRIPTION_STATE_EXPIRED', 'refunded', 'refunded'],
    ['SUBSCRIPTION_STATE_ON_HOLD', 'refunded', 'refunded'],
    // Refund without revocation: Google still grants access, keep its state.
    ['SUBSCRIPTION_STATE_CANCELED', 'refunded', 'cancelled'],
    ['SUBSCRIPTION_STATE_ACTIVE', 'refunded', 'active'],
  ];
  for (const [state, hint, expected] of cases) {
    assertEquals(mapGoogleState(state, hint), expected, `${state} + ${hint ?? 'no hint'}`);
  }
});
