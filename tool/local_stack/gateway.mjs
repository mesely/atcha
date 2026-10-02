// Minimal API gateway for the local test stack. Plays the role Kong plays in a
// Supabase deployment: routes /auth/v1 to GoTrue, /rest/v1 to PostgREST and
// /storage/v1 to the Storage API (when installed),
// and answers CORS for browser clients (the Flutter web build) the way
// Kong's cors plugin does. GoTrue alone rejects the `apikey` header in
// preflights, so without this the web app cannot sign in.
import http from 'node:http';

const routes = [
  ['/auth/v1', Number(process.env.AUTH_PORT ?? 9999)],
  ['/rest/v1', Number(process.env.REST_PORT ?? 3000)],
  ['/storage/v1', Number(process.env.STORAGE_PORT ?? 5000)],
  ['/functions/v1', Number(process.env.FUNCTIONS_PORT ?? 8000)],
];
const port = Number(process.env.GATEWAY_PORT ?? 54321);

http
  .createServer((req, res) => {
    const origin = req.headers.origin;
    const cors = origin
      ? {
          'access-control-allow-origin': '*',
          'access-control-allow-methods': 'GET, HEAD, PUT, PATCH, POST, DELETE, OPTIONS',
          'access-control-allow-headers': req.headers['access-control-request-headers'] ?? '*',
          'access-control-expose-headers': 'content-range, x-supabase-api-version',
          'access-control-max-age': '3600',
        }
      : {};
    if (origin && req.method === 'OPTIONS') {
      res.writeHead(200, cors).end();
      return;
    }
    const route = routes.find(([prefix]) => req.url.startsWith(prefix));
    if (!route) {
      res.writeHead(404, cors).end();
      return;
    }
    const [prefix, target] = route;
    const headers = { ...req.headers, host: `127.0.0.1:${target}` };
    const upstream = http.request(
      { host: '127.0.0.1', port: target, method: req.method, path: req.url.slice(prefix.length) || '/', headers },
      (up) => {
        const headers = { ...up.headers };
        for (const k of Object.keys(headers)) if (k.startsWith('access-control-')) delete headers[k];
        res.writeHead(up.statusCode ?? 502, { ...headers, ...cors });
        up.pipe(res);
      },
    );
    upstream.on('error', () => res.writeHead(502, cors).end());
    req.pipe(upstream);
  })
  .listen(port, '127.0.0.1');
