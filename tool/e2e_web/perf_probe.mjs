// Performance probe for the web build: signs in as the local dev couple's
// first account (email code from the mail catcher), then measures, per step,
// the backend requests made, the time until the network settles and the
// frame pacing (rAF intervals) while the step runs.
//
//   APP_URL=http://127.0.0.1:8080 TABS="Bugün,Keşfet,Konuş,Anılar,Biz" \
//     MAIL_URL=http://127.0.0.1:55324 SUPABASE_URL=http://127.0.0.1:55321 \
//     node tool/e2e_web/perf_probe.mjs > perf.json
//
// Env: APP_URL, MAIL_URL, SUPABASE_URL, TABS (nav labels, in order),
// EMAIL (default the dev couple's first account), OUT (JSON path),
// CHROMIUM_PATH or BROWSER_CHANNEL (e.g. `chrome`) for the browser,
// TRACE_STEP (a step label substring) + TRACE_OUT to record a Chrome trace.
// Measures only; never changes anything but the signed-in session.
import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';

const require = createRequire(
  process.env.PLAYWRIGHT_MODULES
    ? path.join(process.env.PLAYWRIGHT_MODULES, 'noop.js')
    : import.meta.url,
);
const { chromium } = require('playwright');

const APP_URL = process.env.APP_URL ?? 'http://127.0.0.1:8080';
const MAIL_URL = process.env.MAIL_URL ?? 'http://127.0.0.1:55324';
const BACKEND = new URL(process.env.SUPABASE_URL ?? 'http://127.0.0.1:55321').origin;
const TABS = (process.env.TABS ?? 'Bugün,Oyna,Biz').split(',');
const EMAIL = process.env.EMAIL ?? 'slmnylmz2002@gmail.com';
const OUT = process.env.OUT;

const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH || undefined,
  channel: process.env.CHROMIUM_PATH ? undefined : process.env.BROWSER_CHANNEL,
  args: ['--no-sandbox'],
});
const page = await browser.newPage({
  viewport: { width: 393, height: 852 },
  deviceScaleFactor: 2,
  locale: 'tr-TR',
});

let requests = [];
page.on('request', (r) => {
  const url = new URL(r.url());
  if (url.origin !== BACKEND) return;
  let name = url.pathname.replace(/^\/(rest|auth|storage|functions)\/v1/, '$1');
  name = name.replace(/\/object\/sign\/.*/, '/object/sign/…').replace(/\/object\/.*/, '/object/…');
  requests.push({ name, at: Date.now() });
});

async function enableSemantics() {
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  await page.waitForSelector('flt-semantics', { state: 'attached', timeout: 20000 });
}

async function waitForText(text, timeout = 30000) {
  await page.waitForFunction(
    (t) =>
      [...document.querySelectorAll('flt-semantics, flt-semantics *')].some(
        (n) => (n.getAttribute('aria-label') ?? '').includes(t) || (n.textContent ?? '').includes(t),
      ),
    text,
    { timeout },
  );
}

async function tapButton(name) {
  const button = page.getByRole('button', { name, exact: false }).last();
  await button.waitFor({ timeout: 30000 });
  await button.click();
}

async function typeInto(text) {
  const field = page.getByRole('textbox').filter({ visible: true }).last();
  await field.waitFor({ timeout: 30000 });
  await page.waitForTimeout(600);
  await field.click();
  await page.waitForTimeout(200);
  await page.keyboard.type(text, { delay: 20 });
}

async function latestCode(to) {
  for (let i = 0; i < 80; i++) {
    const res = await fetch(`${MAIL_URL}/code?to=${encodeURIComponent(to)}`);
    if (res.ok) return (await res.text()).trim();
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error(`no code for ${to}`);
}

/** Starts sampling rAF intervals in the page. */
async function startFrames() {
  await page.evaluate(() => {
    window.__frames = [];
    let last = performance.now();
    window.__frameStop = false;
    const tick = (t) => {
      window.__frames.push(t - last);
      last = t;
      if (!window.__frameStop) requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  });
}

async function stopFrames() {
  return page.evaluate(() => {
    window.__frameStop = true;
    const f = (window.__frames ?? []).slice(1);
    const sorted = [...f].sort((a, b) => a - b);
    const pct = (p) => (sorted.length ? sorted[Math.min(sorted.length - 1, Math.floor(p * sorted.length))] : 0);
    return {
      frames: f.length,
      p50_ms: +pct(0.5).toFixed(1),
      p95_ms: +pct(0.95).toFixed(1),
      max_ms: +(sorted.at(-1) ?? 0).toFixed(1),
      janky_over_50ms: f.filter((x) => x > 50).length,
    };
  });
}

/** Waits until no backend request started for [quiet] ms (max [cap]). */
async function settle(quiet = 1200, cap = 15000) {
  const start = Date.now();
  while (Date.now() - start < cap) {
    const lastAt = requests.length ? requests.at(-1).at : 0;
    if (Date.now() - Math.max(lastAt, start) >= quiet) break;
    await page.waitForTimeout(100);
  }
  const lastAt = requests.length ? requests.at(-1).at : start;
  return Math.max(0, lastAt - start);
}

const results = [];
async function step(label, action, { waitText, navigates = false } = {}) {
  requests = [];
  // A navigation drops the page's sampler: start it once the page is back.
  if (!navigates) await startFrames();
  const tracing = process.env.TRACE_STEP && label.includes(process.env.TRACE_STEP);
  if (tracing) {
    await browser.startTracing(page, {
      path: process.env.TRACE_OUT ?? '/tmp/atcha_trace.json',
      screenshots: false,
      categories: ['devtools.timeline', 'disabled-by-default-devtools.timeline', 'v8.execute', 'blink', 'gpu', 'cc'],
    });
  }
  const t0 = Date.now();
  await action();
  if (navigates) await startFrames();
  let visibleMs = null;
  if (waitText) {
    await waitForText(waitText, 30000);
    visibleMs = Date.now() - t0;
  }
  const networkMs = await settle();
  const frames = await stopFrames();
  if (tracing) await browser.stopTracing();
  const counts = {};
  for (const r of requests) counts[r.name] = (counts[r.name] ?? 0) + 1;
  const entry = { step: label, requests: requests.length, visibleMs, networkMs, byEndpoint: counts, frames };
  results.push(entry);
  console.error(`${label}: ${requests.length} requests, visible ${visibleMs ?? '-'} ms, frames p95 ${frames.p95_ms} ms, janky ${frames.janky_over_50ms}`);
}

async function tab(label) {
  const t = page.getByRole('tab', { name: label }).or(page.getByRole('button', { name: label, exact: true }));
  await t.last().click();
}

try {
  await page.goto(APP_URL, { waitUntil: 'load' });
  await enableSemantics();
  await waitForText('Her gün biraz daha yakın.');
  await tapButton('Başla');
  await waitForText('E-postanla başlayalım.');
  await typeInto(EMAIL);
  // A loaded local stack can time out sending the code: try again.
  for (let attempt = 1; ; attempt++) {
    await tapButton('Kodu gönder');
    try {
      await waitForText('E-postanı kontrol et.', 20000);
      break;
    } catch (e) {
      if (attempt >= 4) throw e;
      await page.waitForTimeout(3000);
    }
  }
  const code = await latestCode(EMAIL);
  await step('sign-in → Today', () => typeInto(code), { waitText: process.env.TODAY_TEXT ?? 'Günaydın' }).catch(async () => {
    await step('sign-in → Today (no greeting)', () => page.waitForTimeout(100));
  });
  await page.waitForTimeout(1500);
  await step('cold reload → Today', () => page.reload({ waitUntil: 'load' }).then(enableSemantics), {
    navigates: true,
  });
  await page.waitForTimeout(1000);
  for (const label of TABS.slice(1)) {
    await step(`tab → ${label} (first)`, () => tab(label));
  }
  await step(`tab → ${TABS[0]} (revisit)`, () => tab(TABS[0]));
  for (const label of TABS.slice(1)) {
    await step(`tab → ${label} (revisit)`, () => tab(label));
  }
  await step(`tab → ${TABS[0]} (again)`, () => tab(TABS[0]));
  await step('scroll Today', async () => {
    for (let i = 0; i < 8; i++) {
      await page.mouse.wheel(0, 300);
      await page.waitForTimeout(120);
    }
    for (let i = 0; i < 8; i++) {
      await page.mouse.wheel(0, -300);
      await page.waitForTimeout(120);
    }
  });
  const report = { app: APP_URL, tabs: TABS, at: new Date().toISOString(), results };
  const json = JSON.stringify(report, null, 2);
  if (OUT) fs.writeFileSync(OUT, json);
  console.log(json);
} catch (e) {
  console.error(`FAIL: ${e.message}`);
  await page.screenshot({ path: '/tmp/perf_probe_failure.png' }).catch(() => {});
  process.exitCode = 1;
} finally {
  await browser.close();
}
