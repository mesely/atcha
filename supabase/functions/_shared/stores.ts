// Lazily-built, memoized store clients (warm Edge Function instances reuse
// OAuth / App Store tokens across requests).

import { appleConfigFromEnv, AppleStoreClient } from './apple.ts';
import { GooglePlayClient, googlePlayConfigFromEnv } from './google_play.ts';
import type { EnvGetter, FetchFn } from './http.ts';
import { APPLE_X5C_POLICY, type JwsVerifier, x5cVerifier } from './x5c.ts';

export interface StoreClients {
  /** null when Apple credentials are not configured. */
  apple(): AppleStoreClient | null;
  /** null when Google Play credentials are not configured; throws ConfigError if invalid. */
  google(): GooglePlayClient | null;
  /** Verifier for Apple-signed JWS (pinned to Apple Root CA - G3 in production). */
  appleVerifier: JwsVerifier;
}

export function createStoreClients(
  env: EnvGetter,
  fetchFn: FetchFn,
  opts: { appleVerifier?: JwsVerifier; now?: () => number } = {},
): StoreClients {
  const verifier = opts.appleVerifier ?? x5cVerifier(APPLE_X5C_POLICY);
  const now = opts.now ?? Date.now;
  let apple: AppleStoreClient | null | undefined;
  let google: GooglePlayClient | null | undefined;
  return {
    appleVerifier: verifier,
    apple() {
      if (apple === undefined) {
        const cfg = appleConfigFromEnv(env);
        apple = cfg ? new AppleStoreClient(cfg, fetchFn, verifier, now) : null;
      }
      return apple;
    },
    google() {
      if (google === undefined) {
        const cfg = googlePlayConfigFromEnv(env);
        google = cfg ? new GooglePlayClient(cfg, fetchFn, now) : null;
      }
      return google;
    },
  };
}
