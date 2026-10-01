// store-notifications: server-to-server subscription lifecycle webhooks.
//
//   Apple  App Store Server Notifications V2: POST { signedPayload }
//          signedPayload is verified against the pinned Apple Root CA - G3 chain.
//   Google Real-time developer notifications via Pub/Sub push:
//          POST { message: { data: base64(DeveloperNotification), ... }, subscription }
//          with `Authorization: Bearer <Google OIDC token>` (push auth enabled);
//          aud must equal GOOGLE_PUBSUB_AUDIENCE.
//
// Notifications are only a trigger: state is always re-fetched from the store
// API and written for purchases already bound to an account by verify-purchase.
//
// Status codes: 2xx = handled/ignored (no retry); 401 = unauthenticated sender;
// 5xx = transient (Apple and Pub/Sub retry with backoff); 503 = not configured.

import { b64Decode, fromUtf8 } from '../_shared/bytes.ts';
import { ConfigError, InvalidReceiptError, UpstreamError } from '../_shared/errors.ts';
import type { GoogleOidcVerifier } from '../_shared/google_oidc.ts';
import { bearerToken, type EnvGetter, json, readJsonObject } from '../_shared/http.ts';
import { isObject } from '../_shared/jwt.ts';
import { errorKind, type Logger } from '../_shared/log.ts';
import {
  allowedProductIds,
  applyStoreUpdate,
  type PurchaseRepo,
  type StoreEnvironment,
  type StoreSnapshot,
} from '../_shared/purchases.ts';
import type { StoreClients } from '../_shared/stores.ts';

export interface StoreNotificationsDeps {
  env: EnvGetter;
  stores: StoreClients;
  oidc: GoogleOidcVerifier;
  purchases: () => PurchaseRepo;
  now: () => Date;
  log: Logger;
}

// Google RTDN SubscriptionNotification.notificationType
export const GOOGLE_SUBSCRIPTION_REVOKED = 12;

export function createStoreNotificationsHandler(
  deps: StoreNotificationsDeps,
): (req: Request) => Promise<Response> {
  const { log } = deps;

  function failure(e: unknown, source: string): Response {
    if (e instanceof ConfigError) {
      log.error('not_configured', { source, reason: e.reason });
      return json(503, { error: 'store_not_configured' });
    }
    if (e instanceof InvalidReceiptError) {
      // Not ours / not a subscription we sell: acknowledge so it is not retried.
      log.info('notification_ignored', { source, reason: e.reason });
      return json(200, { ok: true, ignored: e.reason });
    }
    if (e instanceof UpstreamError) {
      log.warn('store_upstream_error', { source, reason: e.reason, http_status: e.status });
      return json(503, { error: 'store_unavailable' });
    }
    log.error('notification_failed', { source, kind: errorKind(e) });
    return json(500, { error: 'internal' });
  }

  async function persist(snapshot: StoreSnapshot, source: string, type: string): Promise<string> {
    const result = await applyStoreUpdate(deps.purchases(), snapshot, deps.now());
    log.info('notification_applied', {
      source,
      notification_type: type,
      result,
      status: snapshot.status,
      product_id: snapshot.productId,
      environment: snapshot.environment,
    });
    return result;
  }

  async function handleApple(signedPayload: string): Promise<Response> {
    const apple = deps.stores.apple();
    if (!apple) {
      log.warn('store_not_configured', { source: 'apple' });
      return json(503, { error: 'store_not_configured' });
    }
    let payload: Record<string, unknown>;
    try {
      payload = await deps.stores.appleVerifier(signedPayload);
    } catch {
      log.warn('apple_signature_invalid');
      return json(401, { error: 'invalid_signature' });
    }
    const type = String(payload.notificationType ?? '');
    const data = isObject(payload.data) ? payload.data : null;
    if (type === 'TEST') {
      log.info('apple_test_notification');
      return json(200, { ok: true });
    }
    if (!data || data.bundleId !== apple.cfg.bundleId) {
      log.warn('notification_ignored', {
        source: 'apple',
        reason: 'bundle_mismatch',
        notification_type: type,
      });
      return json(200, { ok: true, ignored: 'bundle_mismatch' });
    }
    if (typeof data.signedTransactionInfo !== 'string') {
      // e.g. summary-only notifications (RENEWAL_EXTENSION summary): nothing per-user to refresh.
      log.info('notification_ignored', {
        source: 'apple',
        reason: 'no_transaction',
        notification_type: type,
      });
      return json(200, { ok: true, ignored: 'no_transaction' });
    }
    try {
      const tx = await deps.stores.appleVerifier(data.signedTransactionInfo);
      const transactionId = String(tx.transactionId ?? tx.originalTransactionId ?? '');
      const env: StoreEnvironment = data.environment === 'Sandbox' ? 'sandbox' : 'production';
      const snapshot = await apple.resolve(transactionId, allowedProductIds(deps.env), { env });
      const result = await persist(snapshot, 'apple', type);
      return json(200, { ok: true, result });
    } catch (e) {
      return failure(e, 'apple');
    }
  }

  async function handleGoogle(req: Request, message: Record<string, unknown>): Promise<Response> {
    const audience = deps.env('GOOGLE_PUBSUB_AUDIENCE');
    if (!audience) {
      log.error('not_configured', { source: 'google', reason: 'pubsub_audience_missing' });
      return json(503, { error: 'store_not_configured' });
    }
    const token = bearerToken(req);
    if (!token) return json(401, { error: 'unauthorized' });
    try {
      await deps.oidc.verify(token, { audience, email: deps.env('GOOGLE_PUBSUB_SERVICE_ACCOUNT') });
    } catch (e) {
      log.warn('pubsub_token_invalid', { kind: errorKind(e) });
      return json(401, { error: 'unauthorized' });
    }

    let google;
    try {
      google = deps.stores.google();
    } catch (e) {
      return failure(e, 'google');
    }
    if (!google) {
      log.warn('store_not_configured', { source: 'google' });
      return json(503, { error: 'store_not_configured' });
    }

    let note: Record<string, unknown>;
    try {
      const decoded = JSON.parse(fromUtf8(b64Decode(String(message.data ?? ''))));
      if (!isObject(decoded)) throw new Error('not_object');
      note = decoded;
    } catch {
      log.warn('notification_ignored', { source: 'google', reason: 'malformed_message' });
      return json(200, { ok: true, ignored: 'malformed_message' });
    }
    const packageName = deps.env('GOOGLE_PACKAGE_NAME');
    if (note.packageName !== packageName) {
      log.warn('notification_ignored', { source: 'google', reason: 'package_mismatch' });
      return json(200, { ok: true, ignored: 'package_mismatch' });
    }
    if (isObject(note.testNotification)) {
      log.info('google_test_notification');
      return json(200, { ok: true });
    }

    const allowed = allowedProductIds(deps.env);
    try {
      if (isObject(note.subscriptionNotification)) {
        const sn = note.subscriptionNotification;
        const purchaseToken = sn.purchaseToken;
        if (typeof purchaseToken !== 'string' || !purchaseToken) {
          return json(200, { ok: true, ignored: 'no_token' });
        }
        const type = Number(sn.notificationType);
        const snapshot = await google.resolve(purchaseToken, allowed, {
          hint: type === GOOGLE_SUBSCRIPTION_REVOKED ? 'revoked' : undefined,
        });
        const result = await persist(snapshot, 'google', `subscription_${type}`);
        if (snapshot.ackPending && (result === 'updated' || result === 'linked')) {
          try {
            await google.acknowledge(snapshot.productId, snapshot.storeRef);
          } catch (e) {
            log.warn('acknowledge_failed', { source: 'google', kind: errorKind(e) });
          }
        }
        return json(200, { ok: true, result });
      }
      if (isObject(note.voidedPurchaseNotification)) {
        const vn = note.voidedPurchaseNotification;
        // productType 1 = subscription; one-time products are not sold.
        if (Number(vn.productType) !== 1 || typeof vn.purchaseToken !== 'string') {
          return json(200, { ok: true, ignored: 'not_subscription' });
        }
        const snapshot = await google.resolve(vn.purchaseToken, allowed, { hint: 'refunded' });
        const result = await persist(snapshot, 'google', 'voided');
        return json(200, { ok: true, result });
      }
    } catch (e) {
      return failure(e, 'google');
    }
    log.info('notification_ignored', { source: 'google', reason: 'unsupported_type' });
    return json(200, { ok: true, ignored: 'unsupported_type' });
  }

  return async (req) => {
    if (req.method !== 'POST') return json(405, { error: 'method_not_allowed' });
    const body = await readJsonObject(req);
    if (!body) return json(400, { error: 'invalid_request' });
    try {
      if (typeof body.signedPayload === 'string') return await handleApple(body.signedPayload);
      if (isObject(body.message)) return await handleGoogle(req, body.message);
    } catch (e) {
      return failure(e, 'unknown');
    }
    return json(400, { error: 'invalid_request' });
  };
}
