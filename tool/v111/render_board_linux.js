#!/usr/bin/env node
// Linux twin of render_board.sh: renders every frame of the Atölye board with Playwright's Chromium.
//
//   node tool/v111/render_board_linux.js            # all frames
//   node tool/v111/render_board_linux.js kesfet-top # one frame
//
// Writes /tmp/atolye_board/<key>.png at 780 x 1688 (390 x 844 at 2x), the size render_board.sh
// makes, so tool/v111/compare_board.py works unchanged.
const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('playwright');

const root = path.resolve(__dirname, '..', '..');
const out = '/tmp/atolye_board';
const src = fs.readFileSync(path.join(root, 'docs/release-1.1/design-v2/src/build_board.py'), 'utf8');
const keys = process.argv.length > 2 ? process.argv.slice(2) : [...src.matchAll(/fr\('([a-z0-9-]+)'/g)].map((m) => m[1]);
const types = { '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.svg': 'image/svg+xml', '.webp': 'image/webp', '.png': 'image/png', '.woff2': 'font/woff2', '.ttf': 'font/ttf' };

const server = http.createServer((req, res) => {
  const file = path.join(root, decodeURIComponent(req.url.split('?')[0]));
  if (!file.startsWith(root) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); return res.end(); }
  res.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
});

(async () => {
  fs.mkdirSync(out, { recursive: true });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${server.address().port}/docs/release-1.1/design-v2/ATCHA_1.1_DESIGN_BOARD.html`;
  const browser = await chromium.launch();
  const page = await (await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 })).newPage();
  for (const k of keys) {
    await page.goto(`${base}?only=${k}`, { waitUntil: 'networkidle' });
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(400);
    await page.screenshot({ path: `${out}/${k}.png` });
  }
  await browser.close();
  server.close();
  console.log(fs.readdirSync(out).length, 'frames in', out);
})();
