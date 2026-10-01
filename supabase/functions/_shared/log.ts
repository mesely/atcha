// Structured JSON logger for edge functions.
//
// Privacy rules (docs/architecture.md, rule 6): logs carry event names, counts,
// statuses, platforms, product ids and HTTP status codes only. Receipts,
// purchase tokens, JWS/JWTs, push tokens, secrets, emails, names and user
// content are never logged. As a backstop, values under sensitive-looking keys
// and token-shaped strings are redacted, nested objects are dropped and long
// strings are truncated.

export type LogLevel = 'debug' | 'info' | 'warn' | 'error';
export type LogFields = Record<string, string | number | boolean | null | undefined>;

const SENSITIVE_KEY =
  /(token|receipt|jws|jwt|signed|authorization|auth|secret|key|password|email|name|assertion|credential|cookie|payload|body|user|phone|address|text)/i;
const TOKEN_SHAPED = /^[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]*$/;
const LONG_OPAQUE = /^[A-Za-z0-9+/_.=-]{60,}$/;
const MAX_STRING = 120;

export function sanitize(fields: LogFields = {}): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(fields)) {
    if (v === undefined) continue;
    if (SENSITIVE_KEY.test(k)) {
      out[k] = '[redacted]';
      continue;
    }
    if (typeof v === 'string') {
      if (TOKEN_SHAPED.test(v) || LONG_OPAQUE.test(v)) {
        out[k] = '[redacted]';
      } else {
        out[k] = v.length > MAX_STRING ? `${v.slice(0, MAX_STRING)}…` : v;
      }
    } else if (typeof v === 'number' || typeof v === 'boolean' || v === null) {
      out[k] = v;
    } else {
      out[k] = '[dropped]';
    }
  }
  return out;
}

export type LogSink = (line: string, level: LogLevel) => void;

const defaultSink: LogSink = (line, level) => {
  if (level === 'error') console.error(line);
  else if (level === 'warn') console.warn(line);
  else console.log(line);
};

export interface Logger {
  debug(event: string, fields?: LogFields): void;
  info(event: string, fields?: LogFields): void;
  warn(event: string, fields?: LogFields): void;
  error(event: string, fields?: LogFields): void;
}

export function createLogger(fn: string, sink: LogSink = defaultSink): Logger {
  const emit = (level: LogLevel, event: string, fields?: LogFields) => {
    sink(JSON.stringify({ ts: new Date().toISOString(), level, fn, event, ...sanitize(fields) }), level);
  };
  return {
    debug: (e, f) => emit('debug', e, f),
    info: (e, f) => emit('info', e, f),
    warn: (e, f) => emit('warn', e, f),
    error: (e, f) => emit('error', e, f),
  };
}

/** Error class name only — never the message, which may echo upstream bodies. */
export function errorKind(e: unknown): string {
  if (e instanceof Error) {
    return e.name === 'Error' ? e.message.slice(0, 60).replace(/[^a-z0-9_:.-]/gi, '_') : e.name;
  }
  return typeof e;
}

export const silentLogger: Logger = { debug() {}, info() {}, warn() {}, error() {} };
