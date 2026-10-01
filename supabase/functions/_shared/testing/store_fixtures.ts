// TEST-ONLY: Apple / Google credentials and API response builders.

import { APPLE_PRODUCTION_URL, APPLE_SANDBOX_URL } from '../apple.ts';
import { GOOGLE_TOKEN_URL } from '../google_auth.ts';
import {
  APPLE_INTERMEDIATE_MARKER_OID,
  APPLE_LEAF_MARKER_OID,
  type JwsVerifier,
  x5cVerifier,
} from '../x5c.ts';
import { jsonResponse, type Route } from './fakes.ts';
import { ecKeyPair, makeTestChain, pkcs8Pem, rsaKeyPair, type TestChain } from './x509_builder.ts';

export const BUNDLE_ID = 'app.atcha.ios';
export const PACKAGE_NAME = 'app.atcha.android';
export const DAY = 86400_000;

export interface AppleFixture {
  chain: TestChain;
  verifier: JwsVerifier;
  apiPublicKey: CryptoKey;
  env: Record<string, string>;
  signTx(fields: Record<string, unknown>): Promise<string>;
  signRenewal(fields: Record<string, unknown>): Promise<string>;
  /** Routes answering /transactions and /subscriptions for one subscription. */
  routes(o: {
    transactionId: string;
    originalTransactionId: string;
    productId?: string;
    status: number;
    expiresDate?: number;
    autoRenewStatus?: number;
    revocationDate?: number;
    gracePeriodExpiresDate?: number;
    environment?: 'production' | 'sandbox';
    bundleId?: string;
  }): Promise<Route[]>;
}

export async function appleFixture(): Promise<AppleFixture> {
  const chain = await makeTestChain();
  const apiKey = await ecKeyPair('P-256');
  const verifier = x5cVerifier({
    rootSha256: chain.rootSha256,
    leafOid: APPLE_LEAF_MARKER_OID,
    intermediateOid: APPLE_INTERMEDIATE_MARKER_OID,
  });
  const env = {
    APPLE_ISSUER_ID: '57246542-96fe-1a63-e053-0824d011072a',
    APPLE_KEY_ID: 'TESTKEY123',
    APPLE_PRIVATE_KEY: await pkcs8Pem(apiKey.privateKey),
    APPLE_BUNDLE_ID: BUNDLE_ID,
  };
  const signTx = (f: Record<string, unknown>) =>
    chain.sign({ bundleId: BUNDLE_ID, type: 'Auto-Renewable Subscription', signedDate: Date.now(), ...f });
  const signRenewal = (f: Record<string, unknown>) => chain.sign({ signedDate: Date.now(), ...f });
  return {
    chain,
    verifier,
    apiPublicKey: apiKey.publicKey,
    env,
    signTx,
    signRenewal,
    async routes(o) {
      const base = (o.environment ?? 'production') === 'production'
        ? APPLE_PRODUCTION_URL
        : APPLE_SANDBOX_URL;
      const tx = await signTx({
        transactionId: o.transactionId,
        originalTransactionId: o.originalTransactionId,
        productId: o.productId ?? 'atcha_premium_monthly',
        expiresDate: o.expiresDate,
        revocationDate: o.revocationDate,
        bundleId: o.bundleId ?? BUNDLE_ID,
      });
      const renewal = await signRenewal({
        originalTransactionId: o.originalTransactionId,
        autoRenewStatus: o.autoRenewStatus ?? 1,
        autoRenewProductId: o.productId ?? 'atcha_premium_monthly',
        gracePeriodExpiresDate: o.gracePeriodExpiresDate,
      });
      return [
        {
          match: `${base}/inApps/v1/transactions/${o.transactionId}`,
          respond: () => jsonResponse(200, { signedTransactionInfo: tx }),
        },
        {
          match: `${base}/inApps/v1/subscriptions/${o.originalTransactionId}`,
          respond: () =>
            jsonResponse(200, {
              environment: o.environment === 'sandbox' ? 'Sandbox' : 'Production',
              bundleId: o.bundleId ?? BUNDLE_ID,
              data: [{
                subscriptionGroupIdentifier: '21000000',
                lastTransactions: [{
                  originalTransactionId: o.originalTransactionId,
                  status: o.status,
                  signedTransactionInfo: tx,
                  signedRenewalInfo: renewal,
                }],
              }],
            }),
        },
      ];
    },
  };
}

export interface GoogleFixture {
  saJson: string;
  publicKey: CryptoKey;
  oauthRoute: Route;
  env: Record<string, string>;
}

export async function googleFixture(projectId = 'atcha-test'): Promise<GoogleFixture> {
  const kp = await rsaKeyPair();
  const saJson = JSON.stringify({
    type: 'service_account',
    project_id: projectId,
    private_key_id: 'kid-123',
    private_key: await pkcs8Pem(kp.privateKey),
    client_email: `svc@${projectId}.iam.gserviceaccount.com`,
    token_uri: GOOGLE_TOKEN_URL,
  });
  return {
    saJson,
    publicKey: kp.publicKey,
    oauthRoute: {
      method: 'POST',
      match: GOOGLE_TOKEN_URL,
      respond: () =>
        jsonResponse(200, { access_token: 'ya29.test-access', expires_in: 3599, token_type: 'Bearer' }),
    },
    env: { GOOGLE_SERVICE_ACCOUNT_JSON: saJson, GOOGLE_PACKAGE_NAME: PACKAGE_NAME },
  };
}

export const PLAY_API =
  `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${PACKAGE_NAME}/purchases`;

export function playSubscription(o: {
  state: string;
  productId?: string;
  expiry?: number;
  autoRenew?: boolean;
  ack?: 'ACKNOWLEDGEMENT_STATE_PENDING' | 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED';
  linkedPurchaseToken?: string;
  test?: boolean;
}): Record<string, unknown> {
  return {
    kind: 'androidpublisher#subscriptionPurchaseV2',
    regionCode: 'TR',
    startTime: new Date(Date.now() - DAY).toISOString(),
    subscriptionState: o.state,
    acknowledgementState: o.ack ?? 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED',
    linkedPurchaseToken: o.linkedPurchaseToken,
    testPurchase: o.test ? {} : undefined,
    lineItems: [{
      productId: o.productId ?? 'atcha_premium_yearly',
      expiryTime: new Date(o.expiry ?? Date.now() + 30 * DAY).toISOString(),
      autoRenewingPlan: { autoRenewEnabled: o.autoRenew ?? true },
    }],
  };
}
