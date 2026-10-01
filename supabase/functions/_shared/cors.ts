// CORS for the app-facing function (verify-purchase). Native apps do not need
// it, but it keeps the function callable from Flutter web builds and tooling.
// Server-to-server and cron functions do not send CORS headers.

export const corsHeaders: Record<string, string> = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Max-Age': '86400',
};

export function preflight(): Response {
  return new Response(null, { status: 204, headers: corsHeaders });
}
