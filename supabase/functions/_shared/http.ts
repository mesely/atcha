// Response helpers and request parsing shared by all functions.

import { corsHeaders } from './cors.ts';

export function json(status: number, body: unknown, extra: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', ...extra },
  });
}

export function jsonCors(status: number, body: unknown): Response {
  return json(status, body, corsHeaders);
}

export function bearerToken(req: Request): string | null {
  const h = req.headers.get('authorization') ?? '';
  const m = h.match(/^Bearer\s+(\S+)$/i);
  return m ? m[1] : null;
}

const MAX_BODY_BYTES = 64 * 1024;

/** Reads a JSON object body with a size cap; returns null on any parse problem. */
export async function readJsonObject(req: Request): Promise<Record<string, unknown> | null> {
  const declared = Number(req.headers.get('content-length') ?? '0');
  if (declared > MAX_BODY_BYTES) return null;
  let text: string;
  try {
    text = await req.text();
  } catch {
    return null;
  }
  if (text.length > MAX_BODY_BYTES) return null;
  try {
    const v = JSON.parse(text);
    return typeof v === 'object' && v !== null && !Array.isArray(v) ? v : null;
  } catch {
    return null;
  }
}

export type EnvGetter = (name: string) => string | undefined;

export const denoEnv: EnvGetter = (name) => {
  const v = Deno.env.get(name);
  return v === undefined || v.trim() === '' ? undefined : v;
};

export type FetchFn = (input: string | URL | Request, init?: RequestInit) => Promise<Response>;
