// Zeichnet mit jedem Werkzeug, kopiert, löscht, exportiert und lädt ein Projekt wieder.
// Aufruf: node test/smoke.js (braucht playwright; BROWSER_CHANNEL=chrome nutzt das installierte Chrome)
const { chromium } = require('playwright');
const assert = require('assert');
const fs = require('fs'), os = require('os'), path = require('path');
const FILE = require('url').pathToFileURL(path.join(__dirname, '..', 'pixel-bitmap-designer.html')).href;
const TMP = fs.mkdtempSync(path.join(os.tmpdir(), 'smoke-')) + path.sep;
(async () => {
  const browser = await chromium.launch({ channel: process.env.BROWSER_CHANNEL || undefined });
  const errors = [];
  const results = {};
  // --- Pass 1: File System Access path (capture blobs via stubbed picker)
  const ctx = await browser.newContext({ viewport: { width: 1400, height: 900 } });
  await ctx.addInitScript(() => {
    window.__saved = [];
    window.showSaveFilePicker = async (opts) => ({
      createWritable: async () => ({
        write: async (blob) => { const b = new Uint8Array(await blob.arrayBuffer()); window.__saved.push({ name: opts.suggestedName, bytes: Array.from(b) }); },
        close: async () => {}
      })
    });
  });
  const page = await ctx.newPage();
  page.on('pageerror', e => errors.push('pageerror: ' + e.message));
  page.on('console', m => { if (m.type() === 'error' || m.type() === 'warning') errors.push(m.type() + ': ' + m.text()); });
  page.on('dialog', d => d.accept());   // „Neu“ fragt nach
  await page.goto(FILE);
  await page.waitForTimeout(500);
  if(await page.isVisible('#proj')) await page.click('#projTop button[data-a="close"]');
  await page.click('#langEN');
  results.exportLabel = (await page.textContent('#btnExport')).trim();

  const canvas = await page.$('#drawCanvas');
  const box = await canvas.boundingBox();
  results.canvasBox = box;
  const P = (fx, fy) => [box.x + box.width * fx, box.y + box.height * fy];
  async function drag(tool, a, b) {
    await page.click(`button[data-tool="${tool}"]`);
    await page.mouse.move(...P(...a)); await page.mouse.down();
    await page.mouse.move(...P(...b), { steps: 5 }); await page.mouse.up();
  }
  await drag('rect', [0.1, 0.1], [0.4, 0.4]);
  await drag('circle', [0.6, 0.2], [0.8, 0.4]);
  await drag('line', [0.1, 0.8], [0.4, 0.9]);
  await drag('arrow', [0.5, 0.8], [0.9, 0.6]);
  await page.click('button[data-tool="text"]');
  await page.mouse.click(...P(0.5, 0.5));
  await page.waitForTimeout(200);
  results.elementCount = await page.textContent('#elCount');

  // select tool + box select all + group
  await page.click('button[data-tool="select"]');
  await page.keyboard.press('Escape');
  await page.mouse.click(...P(0.25, 0.25));
  results.propsVisibleAfterSelect = await page.isVisible('#propsBox');
  await page.keyboard.press('Control+c'); await page.keyboard.press('Control+v');
  results.elementCountAfterPaste = await page.textContent('#elCount');
  await page.keyboard.press('Delete');
  results.elementCountAfterDelete = await page.textContent('#elCount');

  await page.click('#btnExport'); await page.waitForTimeout(300);
  await page.click('#btnSave'); await page.waitForTimeout(300);
  const saved = await page.evaluate(() => window.__saved);
  for (const s of saved) fs.writeFileSync(TMP + 'out_' + s.name, Buffer.from(s.bytes));
  results.saved = saved.map(s => [s.name, s.bytes.length]);
  await page.screenshot({ path: TMP + 'screen.png' });

  // project reload roundtrip
  const proj = saved.find(s => s.name.endsWith('.json'));
  if (proj) {
    await page.click('#btnNewCanvas'); await page.waitForTimeout(200);
    results.countAfterNew = await page.textContent('#elCount');
    await page.setInputFiles('#fileLoad', TMP + 'out_' + proj.name);
    await page.waitForTimeout(300);
    results.countAfterLoad = await page.textContent('#elCount');
  }
  await ctx.close();

  // --- Pass 2: fallback (no File System Access API) download path
  const ctx2 = await browser.newContext({ acceptDownloads: true });
  await ctx2.addInitScript(() => { delete window.showSaveFilePicker; });
  const p2 = await ctx2.newPage();
  p2.on('pageerror', e => errors.push('p2 pageerror: ' + e.message));
  p2.on('dialog', d => d.accept());
  await p2.goto(FILE);
  await p2.waitForTimeout(400);
  if(await p2.isVisible('#proj')) await p2.click('#projTop button[data-a="close"]');
  const [dl] = await Promise.all([p2.waitForEvent('download', { timeout: 5000 }).catch(() => null), p2.click('#btnExport')]);
  if (dl) { await dl.saveAs(TMP + 'fallback.bmp'); results.fallbackDownload = dl.suggestedFilename(); } else results.fallbackDownload = 'none';
  await browser.close();
  console.log(JSON.stringify({ results, errors }, null, 2));

  assert.deepStrictEqual(errors, []);
  assert.strictEqual(results.elementCount, '5');
  assert.strictEqual(results.propsVisibleAfterSelect, true);
  assert.strictEqual(results.elementCountAfterPaste, '6');
  assert.strictEqual(results.elementCountAfterDelete, '5');
  const bmp = saved.find(s => s.name.endsWith('.bmp'));
  assert.deepStrictEqual(bmp && bmp.bytes.slice(0, 2), [0x42, 0x4d], 'BMP exportiert');
  assert.strictEqual(bmp.bytes.length, 66 + 320 * 240 * 2);
  assert.strictEqual(results.countAfterNew, '0');
  assert.strictEqual(results.countAfterLoad, '5');
  assert.strictEqual(results.fallbackDownload, 'bitmap_320x240.bmp');
  console.log('ok');
})().catch(e => { console.error(e); process.exit(1); });
