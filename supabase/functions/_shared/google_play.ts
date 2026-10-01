// Google Play Developer API client for subscriptions.
//
//   GET  purchases.subscriptionsv2.get   (authoritative state)
//   POST purchases.subscriptions.acknowledge (within 3 days or Google refunds)
//
// Auth: service-account OAuth (androidpublisher scope). The service account
// must be granted "View financial data" + "Manage orders and subscriptions"
// in Play Console -> Users and permissions.

import { ConfigError, InvalidReceiptError, UpstreamError } from './errors.ts';
import {
  GoogleTokenProvider,
  parseServiceAccount,
  SCOPE_ANDROID_PUBLISHER,
  type ServiceAccount,
} from './google_auth.ts';
import type { EnvGetter, FetchFn } from './http.ts';
import { isObject } from './jwt.ts';
import type { PurchaseStatus, StoreSnapshot } from './purchases.ts';

const API = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications';

export interface GooglePlayConfig {
  serviceAccount: ServiceAccount;
  packageName: string;
}

/** Returns null when not configured; throws ConfigError when configured but invalid. */
export function googlePlayConfigFromEnv(env: EnvGetter): GooglePlayConfig | null {
  const raw = env('GOOGLE_SERVICE_ACCOUNT_JSON');
  const packageName = env('GOOGLE_PACKAGE_NAME');
  if (!raw || !packageName) return null;
  if (!/^[a-zA-Z][\w]*(\.[a-zA-Z][\w]*)+$/.test(packageName)) {
    throw new ConfigError('google_package_name_invalid');
  }
  return { serviceAccount: parseServiceAccount(raw), packageName };
}

// ─── State mapping ───────────────────────────────────────────────────────────

export type GoogleHint = 'revoked' | 'refunded';

/**
 * subscriptionsv2 `subscriptionState` -> purchase_status.
 *   ACTIVE            -> active
 *   IN_GRACE_PERIOD   -> grace          (access continues until expiryTime)
 *   ON_HOLD           -> billing_retry  (account hold: no access)
 *   PAUSED            -> expired        (no access while paused; resumes via RTDN)
 *   CANCELED          -> cancelled      (auto-renew off: access until expiryTime)
 *   EXPIRED           -> expired
 *   PENDING           -> pending        (deferred payment; never grants access)
 *   PENDING_PURCHASE_CANCELED, UNSPECIFIED, unknown -> expired (fail closed)
 * Hints from RTDN: SUBSCRIPTION_REVOKED -> revoked; a voided purchase ->
 * refunded unless Google still grants access.
 */
export function mapGoogleState(state: string, hint?: GoogleHint): PurchaseStatus | 'pending' {
  const base = baseGoogleState(state);
  if (hint === 'revoked') return 'revoked';
  // A voided purchase (refund/chargeback) only overrides when Google no longer
  // grants access: a refund issued without revoking keeps the store's state.
  if (hint === 'refunded') {
    return base === 'active' || base === 'grace' || base === 'cancelled' ? base : 'refunded';
  }
  return base;
}

function baseGoogleState(state: string): PurchaseStatus | 'pending' {
  switch (state) {
    case 'SUBSCRIPTION_STATE_ACTIVE':
      return 'active';
    case 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD':
      return 'grace';
    case 'SUBSCRIPTION_STATE_ON_HOLD':
      return 'billing_retry';
    case 'SUBSCRIPTION_STATE_PAUSED':
      return 'expired';
    case 'SUBSCRIPTION_STATE_CANCELED':
      return 'cancelled';
    case 'SUBSCRIPTION_STATE_EXPIRED':
      return 'expired';
    case 'SUBSCRIPTION_STATE_PENDING':
      return 'pending';
    default:
      return 'expired';
  }
}

// ─── Client ──────────────────────────────────────────────────────────────────

export class GooglePlayClient {
  private readonly tokens: GoogleTokenProvider;

  constructor(
    private readonly cfg: GooglePlayConfig,
    private readonly fetchFn: FetchFn,
    now: () => number = Date.now,
  ) {
    this.tokens = new GoogleTokenProvider(cfg.serviceAccount, SCOPE_ANDROID_PUBLISHER, fetchFn, now);
  }

  private base(): string {
    return `${API}/${encodeURIComponent(this.cfg.packageName)}/purchases`;
  }

  private async call(url: string, init: RequestInit = {}): Promise<Response> {
    const token = await this.tokens.token();
    try {
      return await this.fetchFn(url, {
        ...init,
        headers: { ...(init.headers ?? {}), Authorization: `Bearer ${token}` },
      });
    } catch {
      throw new UpstreamError('google_play_unreachable');
    }
  }

  async getSubscription(purchaseToken: string): Promise<Record<string, unknown>> {
    const res = await this.call(`${this.base()}/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`);
    if (res.status === 400 || res.status === 404 || res.status === 410) {
      await res.body?.cancel();
      throw new InvalidReceiptError('purchase_token_not_found');
    }
    if (res.status === 401 || res.status === 403) {
      await res.body?.cancel();
      throw new UpstreamError('google_play_auth_rejected', res.status);
    }
    if (!res.ok) {
      await res.body?.cancel();
      throw new UpstreamError('google_play_unavailable', res.status);
    }
    const body = await res.json().catch(() => null);
    if (!isObject(body)) throw new UpstreamError('google_play_bad_response');
    return body;
  }

  async acknowledge(productId: string, purchaseToken: string): Promise<void> {
    const res = await this.call(
      `${this.base()}/subscriptions/${encodeURIComponent(productId)}/tokens/${
        encodeURIComponent(purchaseToken)
      }:acknowledge`,
      { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' },
    );
    await res.body?.cancel();
    if (!res.ok) throw new UpstreamError('google_play_ack_failed', res.status);
  }

  /**
   * Authoritative state for a purchase token. Does not acknowledge: callers
   * acknowledge (see `ackPending`) only after the purchase is bound to a user.
   */
  async resolve(
    purchaseToken: string,
    allowed: Set<string>,
    opts: { hint?: GoogleHint } = {},
  ): Promise<StoreSnapshot> {
    const sub = await this.getSubscription(purchaseToken);
    const items = (Array.isArray(sub.lineItems) ? sub.lineItems : []).filter(isObject);
    const allowedItems = items.filter((li) => typeof li.productId === 'string' && allowed.has(li.productId));
    if (allowedItems.length === 0) throw new InvalidReceiptError('product_not_allowed');
    // The line item with the latest expiry is the one that currently grants access.
    const item = allowedItems.reduce((best, li) =>
      Date.parse(String(li.expiryTime ?? 0)) > Date.parse(String(best.expiryTime ?? 0)) ? li : best
    );
    const productId = String(item.productId);
    const state = typeof sub.subscriptionState === 'string'
      ? sub.subscriptionState
      : 'SUBSCRIPTION_STATE_UNSPECIFIED';
    const status = mapGoogleState(state, opts.hint);
    const expiryMs = Date.parse(String(item.expiryTime ?? ''));
    const autoRenewEnabled = isObject(item.autoRenewingPlan) &&
      item.autoRenewingPlan.autoRenewEnabled === true;

    return {
      platform: 'play_store',
      storeRef: purchaseToken,
      productId,
      status,
      autoRenewing: autoRenewEnabled &&
        (status === 'active' || status === 'grace' || status === 'billing_retry'),
      expiresAt: Number.isFinite(expiryMs) ? new Date(expiryMs).toISOString() : null,
      environment: isObject(sub.testPurchase) ? 'sandbox' : 'production',
      summary: {
        google_state: state,
        acknowledged: sub.acknowledgementState === 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED',
        region: typeof sub.regionCode === 'string' ? sub.regionCode : null,
      },
      linkedStoreRef: typeof sub.linkedPurchaseToken === 'string' ? sub.linkedPurchaseToken : undefined,
      ackPending: sub.acknowledgementState === 'ACKNOWLEDGEMENT_STATE_PENDING' &&
        (status === 'active' || status === 'grace'),
    };
  }
}
