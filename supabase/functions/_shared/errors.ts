// Error types shared across store integrations. Messages are stable codes and
// never contain receipts, tokens or upstream response bodies.

/** Server misconfiguration (missing/invalid credentials). Maps to 503. */
export class ConfigError extends Error {
  constructor(public readonly reason: string) {
    super(reason);
    this.name = 'ConfigError';
  }
}

/** Store / Google API unavailable or misbehaving. Maps to 502 (retryable). */
export class UpstreamError extends Error {
  constructor(public readonly reason: string, public readonly status = 0) {
    super(reason);
    this.name = 'UpstreamError';
  }
}

/** The receipt is not a valid purchase of this app. Maps to 400 (never retried). */
export class InvalidReceiptError extends Error {
  constructor(public readonly reason: string) {
    super(reason);
    this.name = 'InvalidReceiptError';
  }
}
