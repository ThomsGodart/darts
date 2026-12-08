// Shared helpers. Run: NODE_PATH=<dir with playwright-core> node flows.cjs [fr|en|all]
// Needs the app served on E2E_URL (default http://localhost:8765) and system Chrome.
const { chromium } = require('playwright-core');
const path = require('path');
const URL = process.env.E2E_URL || 'http://localhost:8765';
const SCREENS = path.join(__dirname, '..', 'screens');
const SIZES = { '360x640': [360, 640], '412x915': [412, 915], '1280x800': [1280, 800] };

async function open(browser, loc, size) {
  const [w, h] = SIZES[size];
  const ctx = await browser.newContext({ viewport: { width: w, height: h }, locale: loc === 'fr' ? 'fr-FR' : 'en-US' });
  const page = await ctx.newPage();
  const logs = [];
  page.on('console', (m) => { if (m.type() === 'error') logs.push('console.error: ' + m.text()); });
  page.on('pageerror', (e) => logs.push('pageerror: ' + e.message));
  page.on('requestfailed', (r) => logs.push('requestfailed: ' + r.url()));
  page.on('response', (r) => { if (r.status() >= 400) logs.push('http ' + r.status() + ': ' + r.url()); });
  await page.goto(URL);
  await page.waitForSelector('flt-semantics-placeholder', { state: 'attached' });
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  await page.waitForSelector('flt-semantics-host *', { state: 'attached' });
  await page.waitForTimeout(1200);
  return { ctx, page, logs };
}
const host = (p) => p.locator('flt-semantics-host');
async function tree(p) { return host(p).ariaSnapshot(); }
async function has(p, text) { return (await tree(p)).includes(text); }
const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
async function click(p, name) {
  // Flutter sometimes doubles the label ("Ajouter Ajouter"), so accept "X" or "X X".
  const re = new RegExp('^' + esc(name) + '( ' + esc(name) + ')?$');
  const h = host(p);
  const l = h.getByRole('button', { name: re }).or(h.getByRole('tab', { name: re })).or(h.getByRole('radio', { name: re })).or(h.getByRole('checkbox', { name: re })).or(h.getByRole('switch', { name: new RegExp('^' + esc(name) + '( |$)') })).first();
  for (let i = 0; ; i++) { try { await l.click({ force: true, timeout: 4000 }); break; } catch (e) { if (i >= 2) throw e; await p.waitForTimeout(500); } }
  await p.waitForTimeout(600);
}
async function type(p, label, text) { await host(p).getByRole('textbox', { name: label }).fill(text); await p.waitForTimeout(300); }
async function expect(p, text, what) {
  for (let i = 0; i < 10; i++) { if (await has(p, text)) return; await p.waitForTimeout(300); }
  throw new Error(`expected "${text}" (${what || ''}); got:\n` + (await tree(p)).slice(0, 800));
}
async function shot(p, name, size, loc) { await p.screenshot({ path: path.join(SCREENS, `${name}_${size}_${loc}.png`) }); }
module.exports = { chromium, open, host, tree, has, click, type, expect, shot, SIZES, SCREENS };
// click a button/radio whose accessible name matches a regex (lists, long labels)
async function clickRe(p, re) {
  const h = host(p);
  await h.getByRole('button', { name: re }).or(h.getByRole('radio', { name: re })).or(h.getByRole('checkbox', { name: re })).first().click({ force: true, timeout: 5000 });
  await p.waitForTimeout(600);
}
module.exports.clickRe = clickRe;
