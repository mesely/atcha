// Web smoke run: drives the Flutter web build (build/web) in Chromium
// against the local stack, through the accessibility tree Flutter exposes.
//
//   welcome → Başla → email → Kodu gönder → code from the mail catcher →
//   onboarding (name, date skipped) → invite code → Şimdilik geç → Today
//
// Usage (see tool/local_stack/README.md):
//   APP_URL=http://127.0.0.1:8080 node tool/e2e_web/smoke.mjs
// Env:
//   APP_URL            where build/web is served (default http://127.0.0.1:8080)
//   SUPABASE_URL       backend origin to check for failed requests
//   MAIL_URL           mail catcher HTTP API (default http://127.0.0.1:54324)
//   SHOTS_DIR          screenshots (default /tmp/atcha-e2e-web)
//   PLAYWRIGHT_MODULES a node_modules directory holding `playwright`, when it
//                      is not installed next to this script
//   CHROMIUM_PATH      a Chromium binary (default: Playwright's own)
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
const MAIL_URL = process.env.MAIL_URL ?? 'http://127.0.0.1:54324';
const BACKEND_ORIGIN = new URL(process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321').origin;
const SHOTS = process.env.SHOTS_DIR ?? '/tmp/atcha-e2e-web';
fs.mkdirSync(SHOTS, { recursive: true });

const email = `web_${Date.now().toString(36)}@atcha.test`;
const problems = [];
let step = 0;

const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH || undefined,
  args: ['--no-sandbox'],
});
const page = await browser.newPage({
  viewport: { width: 393, height: 852 },
  deviceScaleFactor: 2,
  locale: 'tr-TR',
});
page.on('console', (m) => {
  if (m.type() === 'error') problems.push(`console: ${m.text()}`);
});
page.on('pageerror', (e) => problems.push(`pageerror: ${e.message}`));
page.on('requestfailed', (r) => {
  const url = r.url();
  // Flutter probes optional assets; only backend failures matter here.
  if (new URL(url).origin === BACKEND_ORIGIN) problems.push(`requestfailed: ${url} ${r.failure()?.errorText}`);
});

// Semantics appears before a route animation has finished. Capture the
// settled page, rather than a filename attached to an intermediate frame.
async function shot(name) {
  await page.waitForTimeout(650);
  const file = path.join(SHOTS, `${String(++step).padStart(2, '0')}_${name}.png`);
  await page.screenshot({ path: file });
  console.log(`  screenshot ${file}`);
}

/** Flutter renders to a canvas; its semantics tree is opt-in. */
async function enableSemantics() {
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  await page.waitForSelector('flt-semantics', { state: 'attached', timeout: 20000 });
}

/** Waits for an accessible node whose label/text contains [text]. */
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

/** Types into the visible text field (earlier routes may keep theirs). */
async function typeInto(text) {
  const field = page.getByRole('textbox').filter({ visible: true }).last();
  await field.waitFor({ timeout: 30000 });
  await page.waitForTimeout(600); // let the route transition finish
  await field.click();
  await page.waitForTimeout(200);
  await page.keyboard.type(text, { delay: 25 });
  await page.waitForTimeout(300);
  if (process.env.DEBUG_SMOKE) {
    const info = await page.evaluate(() => {
      const a = document.activeElement;
      const inputs = [...document.querySelectorAll('input,textarea')].map(
        (i) => `${i.tagName}[${i.type}] value=${JSON.stringify(i.value)}`,
      );
      return `active=${a?.tagName} ${a?.getAttribute('role') ?? ''} inputs=${inputs.join('; ')}`;
    });
    console.log(`  ${info}`);
  }
}

async function latestCode(to) {
  for (let i = 0; i < 60; i++) {
    const res = await fetch(`${MAIL_URL}/code?to=${encodeURIComponent(to)}`);
    if (res.ok) return (await res.text()).trim();
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error(`no code for ${to} in the mail catcher`);
}

try {
  console.log(`ATCHA web smoke: ${APP_URL} as ${email}`);
  await page.goto(APP_URL, { waitUntil: 'load' });
  await enableSemantics();

  await waitForText('Her gün biraz daha yakın.');
  await page.waitForTimeout(2000); // the opening sequence
  await shot('welcome');

  await tapButton('Başla');
  await waitForText('E-postanla başlayalım.');
  await typeInto(email);
  await shot('email');
  await tapButton('Kodu gönder');

  await waitForText('E-postanı kontrol et.');
  const code = await latestCode(email);
  console.log(`  code from the mail catcher: ${code}`);
  await shot('code_screen');
  await typeInto(code);

  await waitForText('Sana nasıl seslenelim?');
  await shot('onboarding_name');
  await typeInto('Web');
  if (await page.getByRole('button', { name: 'Devam et' }).last().isDisabled()) {
    // Known web issue (reported): with the semantics tree on, the name
    // field right after the code screen ignores input until the page
    // reloads. Reloading also proves the session survives a reload.
    problems.push('name field ignored input after the code screen (semantics on); reloaded');
    await page.reload({ waitUntil: 'load' });
    await enableSemantics();
    await waitForText('Sana nasıl seslenelim?');
    const field = page.getByLabel('Adın');
    await field.waitFor({ timeout: 30000 });
    await field.click();
    await page.keyboard.type('Web', { delay: 25 });
  }
  await tapButton('Devam et');
  await waitForText('Ne zamandır birliktesiniz?');
  await tapButton('Sonra');
  await waitForText('Şimdi ikinizi bağlayalım.');
  await waitForText('Davet kodu');
  await shot('onboarding_invite');
  await tapButton('Şimdilik geç');
  await waitForText('Cevapla');
  await page.waitForTimeout(1000);
  await shot('today');

  if (problems.length) {
    console.log('Problems seen in the browser:');
    for (const p of problems) console.log(`  ${p}`);
  }
  const failures = problems.filter((p) => !p.startsWith('name field ignored input'));
  if (failures.length) throw new Error(`browser errors: ${failures.join('; ')}`);
  console.log('PASS: welcome → email code → onboarding → Today on the web build');
} catch (e) {
  await shot('failure').catch(() => {});
  console.error(`FAIL: ${e.message}`);
  for (const p of problems) console.error(`  ${p}`);
  process.exitCode = 1;
} finally {
  await browser.close();
}
