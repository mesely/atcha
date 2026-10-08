// TEST-ONLY fakes: a scripted fetch and in-memory repositories.

import type { FetchFn } from '../http.ts';
import type { Logger } from '../log.ts';
import type { Platform, PurchaseRef, PurchaseRepo, PurchaseWrite } from '../purchases.ts';
import type {
  ClaimedNotification,
  MediaDeletion,
  MediaRepo,
  NotificationRepo,
  UserGateway,
} from '../repos.ts';

export interface RecordedCall {
  method: string;
  url: string;
  headers: Headers;
  body: string;
}

export interface Route {
  method?: string;
  match: string | RegExp;
  respond: (call: RecordedCall) => Response | Promise<Response>;
  /** Remove the route after it is used once. */
  once?: boolean;
}

export class FakeFetch {
  readonly calls: RecordedCall[] = [];
  constructor(public routes: Route[] = []) {}

  readonly fetch: FetchFn = async (input, init) => {
    const req = input instanceof Request ? input : new Request(input, init);
    const call: RecordedCall = {
      method: req.method,
      url: req.url,
      headers: req.headers,
      body: req.body ? await req.text() : '',
    };
    this.calls.push(call);
    const i = this.routes.findIndex((r) =>
      (r.method ?? 'GET') === call.method &&
      (typeof r.match === 'string' ? call.url === r.match : r.match.test(call.url))
    );
    if (i < 0) throw new Error(`FakeFetch: unexpected ${call.method} ${call.url}`);
    const route = this.routes[i];
    if (route.once) this.routes.splice(i, 1);
    return await route.respond(call);
  };

  callsTo(re: RegExp): RecordedCall[] {
    return this.calls.filter((c) => re.test(c.url));
  }
}

export const jsonResponse = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

export class MemoryPurchaseRepo implements PurchaseRepo {
  rows: (PurchaseWrite & { id: string; user_id: string })[] = [];
  private seq = 0;

  findByRef(platform: Platform, storeRef: string): Promise<PurchaseRef | null> {
    const r = this.rows.find((x) => x.platform === platform && x.store_ref === storeRef);
    return Promise.resolve(r ? { id: r.id, user_id: r.user_id } : null);
  }
  insert(userId: string, row: PurchaseWrite): Promise<'inserted' | 'conflict'> {
    if (this.rows.some((x) => x.platform === row.platform && x.store_ref === row.store_ref)) {
      return Promise.resolve('conflict');
    }
    this.rows.push({ ...row, id: `p${++this.seq}`, user_id: userId });
    return Promise.resolve('inserted');
  }
  updateById(id: string, row: Partial<PurchaseWrite>): Promise<void> {
    const r = this.rows.find((x) => x.id === id);
    if (r) Object.assign(r, row);
    return Promise.resolve();
  }
}

export class FakeUsers implements UserGateway {
  constructor(
    public tokens: Record<string, string>,
    public entitlementFor: (uid: string) => unknown = () => ({}),
  ) {}
  getUserId(jwt: string): Promise<string | null> {
    return Promise.resolve(this.tokens[jwt] ?? null);
  }
  entitlement(jwt: string): Promise<unknown> {
    return Promise.resolve(this.entitlementFor(this.tokens[jwt]));
  }
}

export class MemoryNotificationRepo implements NotificationRepo {
  claimCalls = 0;
  sent: number[] = [];
  statuses: Record<number, string> = {};
  deleted: string[] = [];
  constructor(public pending: ClaimedNotification[] = []) {}
  claim(limit: number): Promise<ClaimedNotification[]> {
    this.claimCalls++;
    return Promise.resolve(this.pending.splice(0, limit));
  }
  markSent(id: number, status = 'sent'): Promise<void> {
    this.sent.push(id);
    this.statuses[id] = status;
    return Promise.resolve();
  }
  deleteTokens(tokens: string[]): Promise<void> {
    this.deleted.push(...tokens);
    return Promise.resolve();
  }
}

export class MemoryMediaRepo implements MediaRepo {
  removed: { bucket: string; paths: string[] }[] = [];
  completed: string[] = [];
  failBuckets = new Set<string>();
  constructor(public queue: MediaDeletion[] = []) {}
  claim(limit: number): Promise<MediaDeletion[]> {
    return Promise.resolve(this.queue.splice(0, limit));
  }
  removeObjects(bucket: string, paths: string[]): Promise<void> {
    if (this.failBuckets.has(bucket)) return Promise.reject(new Error('storage_remove_failed'));
    this.removed.push({ bucket, paths });
    return Promise.resolve();
  }
  complete(paths: string[]): Promise<void> {
    this.completed.push(...paths);
    return Promise.resolve();
  }
}

export interface CapturedLogger extends Logger {
  lines: { level: string; event: string; fields?: Record<string, unknown> }[];
}

export function captureLogger(): CapturedLogger {
  const lines: CapturedLogger['lines'] = [];
  const at = (level: string) => (event: string, fields?: Record<string, unknown>) =>
    lines.push({ level, event, fields });
  return { lines, debug: at('debug'), info: at('info'), warn: at('warn'), error: at('error') };
}

export function envOf(vars: Record<string, string | undefined>) {
  return (name: string) => {
    const v = vars[name];
    return v === undefined || v === '' ? undefined : v;
  };
}
