// Local mail catcher for the test stack (the role Inbucket plays in the
// Supabase CLI). No dependencies.
//
//   SMTP  127.0.0.1:${MAIL_SMTP_PORT:-54325}  GoTrue delivers here (no auth, no TLS)
//   HTTP  127.0.0.1:${MAIL_HTTP_PORT:-54324}
//     GET /templates/<name>.html   supabase/templates/<name>.html, so GoTrue
//                                  renders the real email templates
//     GET /messages?to=<email>     caught messages, newest first (JSON)
//     GET /code?to=<email>         the 6-digit code in the newest message (text)
//
// Every message is also written to tool/.stack/mail/<n>.json (to, subject,
// html, text, code) so tests can read them straight from disk.
import fs from 'node:fs';
import http from 'node:http';
import net from 'node:net';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '../..');
const mailDir = process.env.MAIL_DIR ?? path.join(root, 'tool/.stack/mail');
const templatesDir = path.join(root, 'supabase/templates');
const smtpPort = Number(process.env.MAIL_SMTP_PORT ?? 54325);
const httpPort = Number(process.env.MAIL_HTTP_PORT ?? 54324);
const bindHost = process.env.MAIL_BIND_HOST ?? '127.0.0.1';

fs.mkdirSync(mailDir, { recursive: true });
let seq = fs.readdirSync(mailDir).filter((f) => f.endsWith('.json')).length;

// ── MIME decoding (just what GoTrue's mailer produces) ─────────────────────
function decodeQuotedPrintable(s) {
  const bytes = [];
  const soft = s.replace(/=\r?\n/g, '');
  for (let i = 0; i < soft.length; i++) {
    const c = soft[i];
    if (c === '=' && /^[0-9A-Fa-f]{2}$/.test(soft.slice(i + 1, i + 3))) {
      bytes.push(parseInt(soft.slice(i + 1, i + 3), 16));
      i += 2;
    } else {
      bytes.push(...Buffer.from(c, 'utf8'));
    }
  }
  return Buffer.from(bytes).toString('utf8');
}

function decodeHeaderWord(v) {
  // =?UTF-8?q?...?= / =?UTF-8?b?...?=
  return v.replace(/=\?([^?]+)\?([bBqQ])\?([^?]*)\?=/g, (_, _cs, enc, data) =>
    enc.toLowerCase() === 'b'
      ? Buffer.from(data, 'base64').toString('utf8')
      : decodeQuotedPrintable(data.replace(/_/g, ' ')),
  );
}

function parseHeaders(block) {
  const headers = {};
  const unfolded = block.replace(/\r?\n[ \t]+/g, ' ');
  for (const line of unfolded.split(/\r?\n/)) {
    const i = line.indexOf(':');
    if (i > 0) headers[line.slice(0, i).trim().toLowerCase()] = line.slice(i + 1).trim();
  }
  return headers;
}

function splitMessage(raw) {
  const m = raw.match(/\r?\n\r?\n/);
  if (!m) return { headers: parseHeaders(raw), body: '' };
  return { headers: parseHeaders(raw.slice(0, m.index)), body: raw.slice(m.index + m[0].length) };
}

function decodeBody(headers, body) {
  const enc = (headers['content-transfer-encoding'] ?? '').toLowerCase();
  if (enc === 'quoted-printable') return decodeQuotedPrintable(body);
  if (enc === 'base64') return Buffer.from(body.replace(/\s+/g, ''), 'base64').toString('utf8');
  return body;
}

/// Returns {html, text} from a (possibly multipart) message.
function extractParts(headers, body) {
  const type = headers['content-type'] ?? 'text/plain';
  const boundary = type.match(/boundary="?([^";]+)"?/i)?.[1];
  if (/^multipart\//i.test(type) && boundary) {
    const out = { html: '', text: '' };
    for (const part of body.split(`--${boundary}`).slice(1)) {
      if (part.startsWith('--')) break;
      const p = splitMessage(part.replace(/^\r?\n/, ''));
      const sub = extractParts(p.headers, p.body);
      out.html ||= sub.html;
      out.text ||= sub.text;
    }
    return out;
  }
  const decoded = decodeBody(headers, body);
  return /text\/html/i.test(type) ? { html: decoded, text: '' } : { html: '', text: decoded };
}

function htmlToText(html) {
  return html
    .replace(/<style[\s\S]*?<\/style>/gi, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function store(envelope, raw) {
  const { headers, body } = splitMessage(raw);
  const { html, text } = extractParts(headers, body);
  const plain = text || htmlToText(html);
  const code = plain.match(/(?<!\d)(\d{6})(?!\d)/)?.[1] ?? null;
  const to = envelope.to.map((t) => t.toLowerCase());
  const message = {
    id: ++seq,
    receivedAt: new Date().toISOString(),
    from: envelope.from,
    to,
    subject: decodeHeaderWord(headers.subject ?? ''),
    code,
    text: plain,
    html,
  };
  const name = String(message.id).padStart(6, '0');
  fs.writeFileSync(path.join(mailDir, `${name}.eml`), raw);
  fs.writeFileSync(path.join(mailDir, `${name}.json`), JSON.stringify(message, null, 2));
  console.log(`mail #${message.id} to=${to.join(',')} subject=${JSON.stringify(message.subject)} code=${code ? 'yes' : 'no'}`);
}

function messages(to) {
  const wanted = to?.toLowerCase();
  return fs
    .readdirSync(mailDir)
    .filter((f) => f.endsWith('.json'))
    .sort()
    .reverse()
    .map((f) => JSON.parse(fs.readFileSync(path.join(mailDir, f), 'utf8')))
    .filter((m) => !wanted || m.to.includes(wanted));
}

// ── SMTP ───────────────────────────────────────────────────────────────────
net
  .createServer((socket) => {
    socket.setEncoding('utf8');
    let buffer = '';
    let inData = false;
    let data = [];
    let envelope = { from: '', to: [] };
    const reply = (line) => socket.write(`${line}\r\n`);
    reply('220 atcha-local-mail ESMTP');

    socket.on('data', (chunk) => {
      buffer += chunk;
      let i;
      while ((i = buffer.indexOf('\r\n')) >= 0) {
        const line = buffer.slice(0, i);
        buffer = buffer.slice(i + 2);
        if (inData) {
          if (line === '.') {
            inData = false;
            try {
              store(envelope, data.join('\r\n'));
              reply('250 2.0.0 Ok: queued');
            } catch (e) {
              console.error(e);
              reply('451 4.3.0 Could not store message');
            }
            data = [];
            envelope = { from: '', to: [] };
          } else {
            data.push(line.startsWith('..') ? line.slice(1) : line);
          }
          continue;
        }
        const verb = line.slice(0, 4).toUpperCase();
        if (verb === 'EHLO') {
          reply('250-atcha-local-mail');
          reply('250-8BITMIME');
          reply('250 SMTPUTF8');
        } else if (verb === 'HELO') {
          reply('250 atcha-local-mail');
        } else if (verb === 'MAIL') {
          envelope.from = line.match(/<([^>]*)>/)?.[1] ?? '';
          reply('250 2.1.0 Ok');
        } else if (verb === 'RCPT') {
          envelope.to.push(line.match(/<([^>]*)>/)?.[1] ?? '');
          reply('250 2.1.5 Ok');
        } else if (verb === 'DATA') {
          inData = true;
          reply('354 End data with <CR><LF>.<CR><LF>');
        } else if (verb === 'RSET') {
          envelope = { from: '', to: [] };
          reply('250 2.0.0 Ok');
        } else if (verb === 'QUIT') {
          reply('221 2.0.0 Bye');
          socket.end();
        } else {
          reply('250 2.0.0 Ok');
        }
      }
    });
    socket.on('error', () => {});
  })
  .listen(smtpPort, bindHost);

// ── HTTP ───────────────────────────────────────────────────────────────────
http
  .createServer((req, res) => {
    const url = new URL(req.url, 'http://localhost');
    const template = url.pathname.match(/^\/templates\/([a-z_]+\.html)$/);
    if (template) {
      const file = path.join(templatesDir, template[1]);
      if (!fs.existsSync(file)) return res.writeHead(404).end();
      res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
      return res.end(fs.readFileSync(file));
    }
    if (url.pathname === '/messages') {
      res.writeHead(200, { 'content-type': 'application/json' });
      return res.end(JSON.stringify(messages(url.searchParams.get('to'))));
    }
    if (url.pathname === '/code') {
      const latest = messages(url.searchParams.get('to')).find((m) => m.code);
      if (!latest) return res.writeHead(404).end();
      res.writeHead(200, { 'content-type': 'text/plain' });
      return res.end(latest.code);
    }
    if (url.pathname === '/health') return res.writeHead(200).end('ok');
    res.writeHead(404).end();
  })
  .listen(httpPort, bindHost);
