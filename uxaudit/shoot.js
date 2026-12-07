// uxAudit "record myself" step: render the captured screens and screenshot them to PNG.
// This is what the app does at runtime via RenderRepeater/screenshot; here we use
// headless Chromium to produce real snapshot images for the UX Insights + artifacts.
const { chromium } = require('playwright');
const path = require('path');

(async () => {
  const outDir = path.join(__dirname, 'shots');
  require('fs').mkdirSync(outDir, { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ deviceScaleFactor: 2 });
  await page.goto('file://' + path.join(__dirname, 'app-snapshot.html'));
  await page.waitForTimeout(400);

  // Per-screen snapshots = the "frames" the audit ingests.
  const phones = await page.$$('.phone');
  for (let i = 0; i < phones.length; i++) {
    let name = `screen_${i}`;
    try {
      const t = await phones[i].$eval('.lbl', el => el.textContent);
      name = t.replace(/[^\w-]+/g, '_').replace(/_+/g, '_').replace(/^_|_$/g, '');
    } catch (_) {}
    await phones[i].screenshot({ path: path.join(outDir, `${i}-${name}.png`) });
    console.log('snapshot:', name);
  }
  // Full page = the complete recorded session for the vision-LLM context.
  await page.screenshot({ path: path.join(outDir, '00-full-session.png'), fullPage: true });
  await browser.close();
  console.log('wrote', phones.length + 1, 'snapshots to', outDir);
})().catch(e => { console.error('shoot failed:', e); process.exit(1); });
