// verify-purchase: the app reports a completed store purchase; we validate it
// with Apple / Google server-side, bind it to the caller and return the
// couple's entitlement (my_entitlement). Premium is NEVER granted without a
// successful store verification: there is no fallback or "trust the client"
// path. Missing store credentials -> 503 store_not_configured.
//
// Request:  POST { platform: 'app_store'|'play_store', product_id, receipt }
//   app_store:  receipt = StoreKit 2 signed transaction (JWS) or transactionId
//   play_store: receipt = purchaseToken
// Response: 200 my_entitlement() JSON
// Errors:   400 invalid_request | unknown_product | invalid_receipt
//           401 unauthorized
//           409 receipt_in_use (bound to another account) | purchase_pending
//           502 store_unavailable   503 store_not_configured | server_not_configured

import { authenticate } from '../_shared/auth.ts';
import { preflight } from '../_shared/cors.ts';
import { ConfigError, InvalidReceiptError, UpstreamError } from '../_shared/errors.ts';
import { type EnvGetter, jsonCors, readJsonObject } from '../_shared/http.ts';
import { errorKind, type Logger } from '../_shared/log.ts';
import {
  allowedProductIds,
  bindPurchase,
  type Platform,
  type PurchaseRepo,
  type StoreSnapshot,
  toWrite,
} from '../_shared/purchases.ts';
import type { UserGateway } from '../_shared/repos.ts';
import type { StoreClients } from '../_shared/stores.ts';

export interface VerifyPurchaseDeps {
  env: EnvGetter;
  users: UserGateway;
  /** Service-role purchases repository (may throw ConfigError when unconfigured). */
  purchases: () => PurchaseRepo;
  stores: StoreClients;
  now: () => Date;
  log: Logger;
}

export interface VerifyRequest {
  platform: Platform;
  productId: string;
  receipt: string;
}

export type Validation = { ok: true; value: VerifyRequest } | { ok: false; error: string; field?: string };

const MAX_RECEIPT = 16 * 1024;

export function validateVerifyRequest(body: Record<string, unknown>, allowed: Set<string>): Validation {
  const { platform, product_id: productId, receipt } = body;
  if (platform !== 'app_store' && platform !== 'play_store') {
    return { ok: false, error: 'invalid_request', field: 'platform' };
  }
  if (typeof productId !== 'string' || productId.length === 0 || productId.length > 120) {
    return { ok: false, error: 'invalid_request', field: 'product_id' };
  }
  if (typeof receipt !== 'string' || receipt.trim().length === 0 || receipt.length > MAX_RECEIPT) {
    return { ok: false, error: 'invalid_request', field: 'receipt' };
  }
  if (!allowed.has(productId)) return { ok: false, error: 'unknown_product' };
  return { ok: true, value: { platform, productId, receipt: receipt.trim() } };
}

function storeError(e: unknown, log: Logger, platform: Platform): Response {
  if (e instanceof ConfigError) {
    log.error('store_config_invalid', { platform, reason: e.reason });
    return jsonCors(503, { error: 'store_not_configured' });
  }
  if (e instanceof InvalidReceiptError) {
    log.info('receipt_rejected', { platform, reason: e.reason });
    return jsonCors(400, { error: 'invalid_receipt' });
  }
  if (e instanceof UpstreamError) {
    log.warn('store_upstream_error', { platform, reason: e.reason, http_status: e.status });
    return jsonCors(502, { error: 'store_unavailable' });
  }
  log.error('store_unexpected_error', { platform, kind: errorKind(e) });
  return jsonCors(500, { error: 'internal' });
}

export function createVerifyPurchaseHandler(deps: VerifyPurchaseDeps): (req: Request) => Promise<Response> {
  const { log } = deps;
  return async (req) => {
    if (req.method === 'OPTIONS') return preflight();
    if (req.method !== 'POST') return jsonCors(405, { error: 'method_not_allowed' });

    let user;
    try {
      user = await authenticate(req, deps.users);
    } catch (e) {
      log.error('auth_unavailable', { kind: errorKind(e) });
      return jsonCors(e instanceof ConfigError ? 503 : 500, { error: 'server_not_configured' });
    }
    if (!user) return jsonCors(401, { error: 'unauthorized' });

    const body = await readJsonObject(req);
    if (!body) return jsonCors(400, { error: 'invalid_request' });
    const allowed = allowedProductIds(deps.env);
    const v = validateVerifyRequest(body, allowed);
    if (!v.ok) return jsonCors(400, v.field ? { error: v.error, field: v.field } : { error: v.error });
    const { platform, productId, receipt } = v.value;

    // ── Store verification (authoritative) ──
    let snapshot: StoreSnapshot;
    let ack: (() => Promise<void>) | null = null;
    try {
      if (platform === 'app_store') {
        const apple = deps.stores.apple();
        if (!apple) {
          log.warn('store_not_configured', { platform });
          return jsonCors(503, { error: 'store_not_configured' });
        }
        const transactionId = await apple.transactionIdFromReceipt(receipt);
        snapshot = await apple.resolve(transactionId, allowed);
      } else {
        const google = deps.stores.google();
        if (!google) {
          log.warn('store_not_configured', { platform });
          return jsonCors(503, { error: 'store_not_configured' });
        }
        snapshot = await google.resolve(receipt, allowed);
        if (snapshot.ackPending) {
          const s = snapshot;
          ack = () => google.acknowledge(s.productId, s.storeRef);
        }
      }
    } catch (e) {
      return storeError(e, log, platform);
    }

    if (snapshot.productId !== productId) {
      log.info('store_product_differs', { platform, requested: productId, product_id: snapshot.productId });
    }
    if (snapshot.status === 'pending') return jsonCors(409, { error: 'purchase_pending' });

    // ── Bind to the caller ──
    let repo: PurchaseRepo;
    try {
      repo = deps.purchases();
      const row = toWrite(snapshot, deps.now());
      const bound = await bindPurchase(repo, user.id, row);
      if (!bound.ok) {
        log.warn('receipt_in_use', { platform });
        return jsonCors(409, { error: 'receipt_in_use' });
      }
      if (snapshot.linkedStoreRef) {
        // Google upgrade/downgrade/resubscribe: retire the replaced token if it is ours.
        const prev = await repo.findByRef(platform, snapshot.linkedStoreRef);
        if (prev && prev.user_id === user.id && prev.id !== bound.purchaseId) {
          await repo.updateById(prev.id, {
            status: 'expired',
            auto_renewing: false,
            verified_at: row.verified_at,
          });
        }
      }
    } catch (e) {
      if (e instanceof ConfigError) {
        log.error('server_not_configured', { reason: e.reason });
        return jsonCors(503, { error: 'server_not_configured' });
      }
      if (e instanceof UpstreamError) return storeError(e, log, platform);
      log.error('purchase_write_failed', { platform, kind: errorKind(e) });
      return jsonCors(500, { error: 'internal' });
    }

    if (ack) {
      // Best effort: the app's completePurchase also acknowledges on Android,
      // and store-notifications retries on the next RTDN.
      try {
        await ack();
      } catch (e) {
        log.warn('acknowledge_failed', { platform, kind: errorKind(e) });
      }
    }

    log.info('purchase_verified', {
      platform,
      product_id: snapshot.productId,
      status: snapshot.status,
      environment: snapshot.environment,
    });

    try {
      return jsonCors(200, await deps.users.entitlement(user.jwt));
    } catch (e) {
      log.error('entitlement_failed', { kind: errorKind(e) });
      return jsonCors(500, { error: 'internal' });
    }
  };
}
