// Firebase Cloud Messaging HTTP v1 sender. APNs delivery goes through FCM
// (upload the APNs auth key in Firebase project settings).
//
// Payload contract: a localized notification body plus data `{kind, ref_id, nid}`
// (nid = outbox row, so the app can report the open). Nothing else — no
// content, no names in data.
//
// Priority and lifetime follow docs/research/deep-research-2026-10 report 3:
// reminders are normal priority and expire at once (a stale reminder is worse
// than none); what the partner just did is high priority with a short life.

import { ConfigError, UpstreamError } from './errors.ts';
import { GoogleTokenProvider, parseServiceAccount, SCOPE_FCM } from './google_auth.ts';
import type { EnvGetter, FetchFn } from './http.ts';
import { isObject } from './jwt.ts';

export interface FcmMessage {
  token: string;
  body: string;
  kind: string;
  refId: string | null;
  /** The outbox row id, echoed back by the app when the push is opened. */
  nid?: number;
}

const REMINDERS = ['daily_ready', 'gentle_reminder', 'daily_urgent'];

/** Seconds a push may wait for a device that is offline. */
export function pushTtlSeconds(kind: string): number {
  if (REMINDERS.includes(kind)) return 0;
  if (kind === 'partner_answered' || kind === 'reveal_ready') return 6 * 3600;
  return 24 * 3600;
}

/**
 * ok          delivered to FCM
 * invalid     token is dead (UNREGISTERED / INVALID_ARGUMENT about the token): delete it
 * retry       transient (429/5xx/network): leave the outbox row for the next run
 * failed      permanent non-token error (e.g. our payload or credentials)
 */
export type FcmResult = 'ok' | 'invalid' | 'retry' | 'failed';

export interface FcmSender {
  send(msg: FcmMessage): Promise<FcmResult>;
}

export function fcmProjectFromEnv(env: EnvGetter): { projectId: string; json: string } | null {
  const json = env('FCM_SERVICE_ACCOUNT_JSON');
  if (!json) return null;
  const sa = parseServiceAccount(json);
  if (!sa.project_id || !/^[a-z0-9-]{4,64}$/.test(sa.project_id)) {
    throw new ConfigError('fcm_project_id_missing');
  }
  return { projectId: sa.project_id, json };
}

export function buildFcmPayload(msg: FcmMessage): Record<string, unknown> {
  const reminder = REMINDERS.includes(msg.kind);
  const ttl = pushTtlSeconds(msg.kind);
  return {
    message: {
      token: msg.token,
      notification: { body: msg.body },
      data: { kind: msg.kind, ref_id: msg.refId ?? '', nid: msg.nid == null ? '' : String(msg.nid) },
      android: {
        // High priority only for something the partner just did; FCM demotes
        // apps whose high-priority pushes are not user-visible social events.
        priority: reminder ? 'normal' : 'high',
        ttl: `${ttl}s`,
        ...(reminder ? { collapse_key: 'daily-reminder', notification: { tag: 'daily-reminder' } } : {}),
      },
      apns: {
        headers: {
          'apns-priority': reminder ? '5' : '10',
          ...(reminder
            ? { 'apns-expiration': '0', 'apns-collapse-id': 'daily-reminder' }
            : { 'apns-expiration': String(Math.floor(Date.now() / 1000) + ttl) }),
        },
        payload: { aps: { sound: 'default' } },
      },
    },
  };
}

/** Classifies an FCM v1 error response. */
export function classifyFcmError(status: number, body: unknown): FcmResult {
  const err = isObject(body) && isObject(body.error) ? body.error : {};
  const details = Array.isArray(err.details) ? err.details.filter(isObject) : [];
  const codes = details.map((d) => d.errorCode).filter((c): c is string => typeof c === 'string');
  const message = typeof err.message === 'string' ? err.message : '';
  // Only FCM's explicit error codes (never a bare 404, which a wrong project id
  // would also produce) mark a token as dead.
  if (codes.includes('UNREGISTERED')) return 'invalid';
  if (codes.includes('INVALID_ARGUMENT') || err.status === 'INVALID_ARGUMENT') {
    // INVALID_ARGUMENT also covers malformed payloads; only drop the token when
    // FCM says the token itself is bad, so a bug on our side can't wipe tokens.
    const aboutToken = /registration token|message\.token/i.test(message) ||
      details.some((d) =>
        Array.isArray(d.fieldViolations) &&
        d.fieldViolations.some((v) => isObject(v) && v.field === 'message.token')
      );
    return aboutToken ? 'invalid' : 'failed';
  }
  if (codes.includes('SENDER_ID_MISMATCH')) return 'invalid';
  if (status === 429 || status >= 500) return 'retry';
  return 'failed';
}

export class FcmClient implements FcmSender {
  private readonly tokens: GoogleTokenProvider;

  constructor(
    private readonly projectId: string,
    saJson: string,
    private readonly fetchFn: FetchFn,
    now = Date.now,
  ) {
    this.tokens = new GoogleTokenProvider(parseServiceAccount(saJson), SCOPE_FCM, fetchFn, now);
  }

  async send(msg: FcmMessage): Promise<FcmResult> {
    const access = await this.tokens.token();
    let res: Response;
    try {
      res = await this.fetchFn(`https://fcm.googleapis.com/v1/projects/${this.projectId}/messages:send`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${access}` },
        body: JSON.stringify(buildFcmPayload(msg)),
      });
    } catch {
      return 'retry';
    }
    if (res.ok) {
      await res.body?.cancel();
      return 'ok';
    }
    const body = await res.json().catch(() => null);
    const result = classifyFcmError(res.status, body);
    if ((res.status === 401 || res.status === 403) && result !== 'invalid') {
      throw new UpstreamError('fcm_auth_rejected', res.status);
    }
    return result;
  }
}
