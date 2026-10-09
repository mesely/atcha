// Purchase domain shared by verify-purchase and store-notifications.
//
// Business rule: ONE partner purchases -> the COUPLE is premium. That rule
// lives in SQL (couple_is_premium / my_entitlement). This module only records
// store-verified purchase state for the purchasing user.

import { UpstreamError } from './errors.ts';
import type { EnvGetter } from './http.ts';

export type Platform = 'app_store' | 'play_store';
export type PurchaseStatus =
  | 'active'
  | 'grace'
  | 'billing_retry'
  | 'expired'
  | 'cancelled'
  | 'refunded'
  | 'revoked';
export type StoreEnvironment = 'production' | 'sandbox';

/** Statuses that public.user_has_active_purchase() counts while unexpired. */
export const GRANTING: ReadonlySet<PurchaseStatus> = new Set([
  'active',
  'grace',
  'billing_retry',
  'cancelled',
]);

// Atcha+ (1.0.2) plus the earlier ids, so older purchases keep verifying.
export const DEFAULT_PRODUCT_IDS = [
  'atcha_plus_monthly',
  'atcha_plus_yearly',
  'atcha_premium_monthly',
  'atcha_premium_yearly',
];

export function allowedProductIds(env: EnvGetter): Set<string> {
  const raw = env('ATCHA_PRODUCT_IDS');
  const ids = (raw ? raw.split(',') : DEFAULT_PRODUCT_IDS).map((s) => s.trim()).filter(Boolean);
  return new Set(ids.length ? ids : DEFAULT_PRODUCT_IDS);
}

/** Normalized, store-verified state of one subscription. */
export interface StoreSnapshot {
  platform: Platform;
  /** Apple originalTransactionId / Google purchase token. */
  storeRef: string;
  productId: string;
  /** 'pending' = payment not completed (Google deferred payments); never grants access. */
  status: PurchaseStatus | 'pending';
  autoRenewing: boolean;
  expiresAt: string | null;
  environment: StoreEnvironment;
  /** Small, non-secret summary kept for support (no receipts, no tokens). */
  summary: Record<string, string | number | boolean | null>;
  /** Google: previous token this purchase replaces (upgrade/downgrade/resubscribe). */
  linkedStoreRef?: string;
  /** Google: purchase grants access but is not acknowledged yet. */
  ackPending?: boolean;
}

export interface PurchaseWrite {
  platform: Platform;
  product_id: string;
  store_ref: string;
  status: PurchaseStatus;
  auto_renewing: boolean;
  expires_at: string | null;
  environment: StoreEnvironment;
  store_payload: Record<string, unknown>;
  verified_at: string;
}

export interface PurchaseRef {
  id: string;
  user_id: string;
}

/** Service-role access to public.purchases. */
export interface PurchaseRepo {
  findByRef(platform: Platform, storeRef: string): Promise<PurchaseRef | null>;
  /** Inserts; returns 'conflict' on the (platform, store_ref) unique violation. */
  insert(userId: string, row: PurchaseWrite): Promise<'inserted' | 'conflict'>;
  updateById(id: string, row: Partial<PurchaseWrite>): Promise<void>;
}

export function toWrite(s: StoreSnapshot, now: Date): PurchaseWrite {
  if (s.status === 'pending') throw new Error('pending_not_writable');
  // public.user_has_active_purchase treats a NULL expiry as "never expires";
  // a subscription without an expiry from the store must never grant that.
  if (s.expiresAt === null && GRANTING.has(s.status)) throw new UpstreamError('store_expiry_missing');
  return {
    platform: s.platform,
    product_id: s.productId,
    store_ref: s.storeRef,
    status: s.status,
    auto_renewing: s.autoRenewing,
    expires_at: s.expiresAt,
    environment: s.environment,
    store_payload: s.summary,
    verified_at: now.toISOString(),
  };
}

export type BindResult = { ok: true; purchaseId: string } | { ok: false; error: 'receipt_in_use' };

/**
 * Records a verified purchase for `userId`. A store reference can belong to
 * exactly one ATCHA account: if it is already bound to someone else the call
 * is refused (prevents sharing one receipt across accounts).
 */
export async function bindPurchase(
  repo: PurchaseRepo,
  userId: string,
  row: PurchaseWrite,
): Promise<BindResult> {
  for (let attempt = 0; attempt < 2; attempt++) {
    const existing = await repo.findByRef(row.platform, row.store_ref);
    if (existing) {
      if (existing.user_id !== userId) return { ok: false, error: 'receipt_in_use' };
      await repo.updateById(existing.id, row);
      return { ok: true, purchaseId: existing.id };
    }
    if ((await repo.insert(userId, row)) === 'inserted') {
      const created = await repo.findByRef(row.platform, row.store_ref);
      if (created && created.user_id === userId) return { ok: true, purchaseId: created.id };
      return { ok: false, error: 'receipt_in_use' };
    }
    // Lost an insert race: re-read and apply the ownership rule.
  }
  return { ok: false, error: 'receipt_in_use' };
}

/**
 * Applies authoritative store state from a server notification. Only updates
 * purchases already bound to an account (binding happens in verify-purchase).
 * For Google upgrades the new token inherits the owner of the linked token.
 */
export async function applyStoreUpdate(
  repo: PurchaseRepo,
  snapshot: StoreSnapshot,
  now: Date,
): Promise<'updated' | 'linked' | 'unknown' | 'pending'> {
  if (snapshot.status === 'pending') return 'pending';
  const row = toWrite(snapshot, now);
  const existing = await repo.findByRef(snapshot.platform, snapshot.storeRef);
  if (existing) {
    await repo.updateById(existing.id, row);
    return 'updated';
  }
  if (snapshot.linkedStoreRef) {
    const previous = await repo.findByRef(snapshot.platform, snapshot.linkedStoreRef);
    if (previous) {
      const result = await bindPurchase(repo, previous.user_id, row);
      if (result.ok) {
        await repo.updateById(previous.id, {
          status: 'expired',
          auto_renewing: false,
          verified_at: row.verified_at,
        });
        return 'linked';
      }
    }
  }
  return 'unknown';
}
