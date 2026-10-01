// App Store Server API client (StoreKit 2).
//
//   GET /inApps/v1/transactions/{transactionId}          -> signedTransactionInfo
//   GET /inApps/v1/subscriptions/{originalTransactionId} -> statuses + signed renewal info
//
// Auth: ES256 JWT signed with the In-App Purchase key (.p8) from App Store
// Connect. Production first, sandbox fallback on 404 (TestFlight / App Review
// purchases live in the sandbox). Every signed payload is verified against the
// pinned Apple Root CA - G3 chain before use (see x5c.ts).

import { ConfigError, InvalidReceiptError, UpstreamError } from './errors.ts';
import type { EnvGetter, FetchFn } from './http.ts';
import { importPrivateKeyPem, isObject, JwsError, signJwt } from './jwt.ts';
import type { PurchaseStatus, StoreEnvironment, StoreSnapshot } from './purchases.ts';
import type { JwsVerifier } from './x5c.ts';

export const APPLE_PRODUCTION_URL = 'https://api.storekit.itunes.apple.com';
export const APPLE_SANDBOX_URL = 'https://api.storekit-sandbox.itunes.apple.com';

export interface AppleConfig {
  issuerId: string;
  keyId: string;
  privateKey: string;
  bundleId: string;
  allowSandbox: boolean;
}

export function appleConfigFromEnv(env: EnvGetter): AppleConfig | null {
  const issuerId = env('APPLE_ISSUER_ID');
  const keyId = env('APPLE_KEY_ID');
  const privateKey = env('APPLE_PRIVATE_KEY');
  const bundleId = env('APPLE_BUNDLE_ID');
  if (!issuerId || !keyId || !privateKey || !bundleId) return null;
  return { issuerId, keyId, privateKey, bundleId, allowSandbox: env('APPLE_ALLOW_SANDBOX') !== 'false' };
}

// ─── Status mapping ──────────────────────────────────────────────────────────
// Apple subscription status (GET /subscriptions):
//   1 active, 2 expired, 3 billing retry, 4 billing grace period, 5 revoked.

export interface AppleStatusInput {
  status: number;
  /** renewal info autoRenewStatus: 1 = will renew, 0 = turned off. */
  autoRenewStatus?: number;
  expiresDate?: number;
  gracePeriodExpiresDate?: number;
  /** Set on the latest transaction when Apple refunded / revoked it. */
  revocationDate?: number;
}

export interface MappedState {
  status: PurchaseStatus;
  autoRenewing: boolean;
  expiresAt: string | null;
}

const iso = (
  ms: number | undefined,
): string | null => (typeof ms === 'number' ? new Date(ms).toISOString() : null);

export function mapAppleStatus(i: AppleStatusInput): MappedState {
  const willRenew = i.autoRenewStatus === 1;
  let status: PurchaseStatus;
  let expires = i.expiresDate;
  if (typeof i.revocationDate === 'number') {
    status = 'refunded';
  } else {
    switch (i.status) {
      case 1:
        // Auto-renew turned off: access continues until expiry ('cancelled').
        status = willRenew ? 'active' : 'cancelled';
        break;
      case 2:
        status = 'expired';
        break;
      case 3:
        // Billing retry without grace: no access (expiresDate is in the past).
        status = 'billing_retry';
        break;
      case 4:
        status = 'grace';
        expires = i.gracePeriodExpiresDate ?? i.expiresDate;
        break;
      case 5:
        status = 'revoked';
        break;
      default:
        // Unknown future status: fail closed.
        status = 'expired';
    }
  }
  const renewing = willRenew && (status === 'active' || status === 'grace' || status === 'billing_retry');
  return { status, autoRenewing: renewing, expiresAt: iso(expires) };
}

// ─── Client ──────────────────────────────────────────────────────────────────

export class AppleStoreClient {
  private token: { value: string; exp: number } | null = null;

  constructor(
    readonly cfg: AppleConfig,
    private readonly fetchFn: FetchFn,
    private readonly verify: JwsVerifier,
    private readonly now: () => number = Date.now,
  ) {}

  /** App Store Server API bearer token (ES256, ≤ 60 min lifetime; we use 20). */
  async apiToken(): Promise<string> {
    const t = Math.floor(this.now() / 1000);
    if (this.token && this.token.exp - 60 > t) return this.token.value;
    let key: CryptoKey;
    try {
      key = await importPrivateKeyPem(this.cfg.privateKey, 'ES256');
    } catch {
      throw new ConfigError('apple_private_key_invalid');
    }
    const exp = t + 20 * 60;
    const value = await signJwt(
      { kid: this.cfg.keyId, typ: 'JWT' },
      { iss: this.cfg.issuerId, iat: t, exp, aud: 'appstoreconnect-v1', bid: this.cfg.bundleId },
      key,
      'ES256',
    );
    this.token = { value, exp };
    return value;
  }

  private async get(
    base: string,
    path: string,
  ): Promise<{ status: number; body: Record<string, unknown> | null }> {
    let res: Response;
    try {
      res = await this.fetchFn(base + path, {
        headers: { Authorization: `Bearer ${await this.apiToken()}` },
      });
    } catch {
      throw new UpstreamError('apple_unreachable');
    }
    const body = await res.json().catch(() => null);
    return { status: res.status, body: isObject(body) ? body : null };
  }

  /** GET with production -> sandbox fallback on 404. */
  private async getWithFallback(
    path: string,
    env?: StoreEnvironment,
  ): Promise<{ env: StoreEnvironment; body: Record<string, unknown> }> {
    const order: StoreEnvironment[] = env
      ? [env]
      : this.cfg.allowSandbox
      ? ['production', 'sandbox']
      : ['production'];
    for (const e of order) {
      if (e === 'sandbox' && !this.cfg.allowSandbox) throw new InvalidReceiptError('sandbox_not_allowed');
      const r = await this.get(e === 'production' ? APPLE_PRODUCTION_URL : APPLE_SANDBOX_URL, path);
      if (r.status === 200 && r.body) return { env: e, body: r.body };
      if (r.status === 404) continue; // 4040010 TransactionIdNotFound / 4040005 OriginalTransactionIdNotFound
      if (r.status === 400) throw new InvalidReceiptError('apple_bad_request');
      if (r.status === 401 || r.status === 403) throw new UpstreamError('apple_auth_rejected', r.status);
      throw new UpstreamError('apple_unavailable', r.status);
    }
    throw new InvalidReceiptError('transaction_not_found');
  }

  private async verifySigned(jws: unknown, what: string): Promise<Record<string, unknown>> {
    if (typeof jws !== 'string') throw new UpstreamError(`apple_missing_${what}`);
    try {
      return await this.verify(jws);
    } catch (e) {
      // Apple's own API returned something we cannot verify: treat as upstream failure.
      throw new UpstreamError(`apple_${what}_unverified:${e instanceof JwsError ? e.reason : 'error'}`);
    }
  }

  /**
   * Extracts the transaction id from what the app sent: a StoreKit 2 signed
   * transaction (JWS, verified here) or a bare numeric transactionId.
   */
  async transactionIdFromReceipt(receipt: string): Promise<string> {
    if (/^\d{1,40}$/.test(receipt)) return receipt;
    let payload: Record<string, unknown>;
    try {
      payload = await this.verify(receipt);
    } catch {
      throw new InvalidReceiptError('receipt_signature_invalid');
    }
    if (payload.bundleId !== this.cfg.bundleId) throw new InvalidReceiptError('bundle_mismatch');
    const id = payload.transactionId;
    if (typeof id !== 'string' || !/^\d{1,40}$/.test(id)) {
      throw new InvalidReceiptError('transaction_id_missing');
    }
    return id;
  }

  /**
   * Authoritative subscription state for a transaction (or original transaction).
   * `allowed` restricts which product ids may grant premium.
   */
  async resolve(
    transactionId: string,
    allowed: Set<string>,
    opts: { env?: StoreEnvironment } = {},
  ): Promise<StoreSnapshot> {
    const txRes = await this.getWithFallback(
      `/inApps/v1/transactions/${encodeURIComponent(transactionId)}`,
      opts.env,
    );
    const tx = await this.verifySigned(txRes.body.signedTransactionInfo, 'transaction');
    if (tx.bundleId !== this.cfg.bundleId) throw new InvalidReceiptError('bundle_mismatch');
    if (tx.type !== 'Auto-Renewable Subscription') throw new InvalidReceiptError('not_a_subscription');
    const originalId = String(tx.originalTransactionId ?? '');
    if (!/^\d{1,40}$/.test(originalId)) throw new InvalidReceiptError('original_transaction_missing');

    const subRes = await this.getWithFallback(`/inApps/v1/subscriptions/${originalId}`, txRes.env);
    if (subRes.body.bundleId !== undefined && subRes.body.bundleId !== this.cfg.bundleId) {
      throw new InvalidReceiptError('bundle_mismatch');
    }
    let last: Record<string, unknown> | null = null;
    for (const group of Array.isArray(subRes.body.data) ? subRes.body.data : []) {
      if (!isObject(group) || !Array.isArray(group.lastTransactions)) continue;
      for (const lt of group.lastTransactions) {
        if (isObject(lt) && String(lt.originalTransactionId) === originalId) last = lt;
      }
    }
    if (!last || typeof last.status !== 'number') throw new UpstreamError('apple_status_missing');

    const latest = await this.verifySigned(last.signedTransactionInfo, 'transaction');
    if (latest.bundleId !== this.cfg.bundleId || String(latest.originalTransactionId) !== originalId) {
      throw new UpstreamError('apple_status_inconsistent');
    }
    const renewal = last.signedRenewalInfo === undefined
      ? {}
      : await this.verifySigned(last.signedRenewalInfo, 'renewal');

    const productId = String(latest.productId ?? '');
    if (!allowed.has(productId)) throw new InvalidReceiptError('product_not_allowed');

    const mapped = mapAppleStatus({
      status: last.status,
      autoRenewStatus: typeof renewal.autoRenewStatus === 'number' ? renewal.autoRenewStatus : undefined,
      expiresDate: typeof latest.expiresDate === 'number' ? latest.expiresDate : undefined,
      gracePeriodExpiresDate: typeof renewal.gracePeriodExpiresDate === 'number'
        ? renewal.gracePeriodExpiresDate
        : undefined,
      revocationDate: typeof latest.revocationDate === 'number' ? latest.revocationDate : undefined,
    });

    return {
      platform: 'app_store',
      storeRef: originalId,
      productId,
      status: mapped.status,
      autoRenewing: mapped.autoRenewing,
      expiresAt: mapped.expiresAt,
      environment: txRes.env,
      summary: {
        apple_status: last.status,
        auto_renew_product_id: typeof renewal.autoRenewProductId === 'string'
          ? renewal.autoRenewProductId
          : null,
        expiration_intent: typeof renewal.expirationIntent === 'number' ? renewal.expirationIntent : null,
        revocation_reason: typeof latest.revocationReason === 'number' ? latest.revocationReason : null,
        offer_type: typeof latest.offerType === 'number' ? latest.offerType : null,
      },
    };
  }
}
