// Save the real vision-model findings as JSON (re-run the live audit + persist).
const { audit } = require('./vision.js');
const fs = require('fs');
const path = require('path');

(async () => {
  // Use a single downscaled per-screen audit for speed; here we audit the 5 real
  // screenshots captured from app-snapshot.html.
  const dir = path.join(__dirname, 'shots');
  const shots = fs.readdirSync(dir).filter(f => f.endsWith('.png') && !f.startsWith('00-')).map(f => path.join(dir, f));
  console.log('Auditing', shots.length, 'screens with', process.env.OPENAI_MODEL || 'qwen', '...');
  const rev0 = shots.length ? { source: 'vision-model', run: 'before-fix', findings: [], summary: '' } : null;
  const r = await audit({ imagePaths: shots, rev: 0 });
  fs.writeFileSync('vision_rev0.json', JSON.stringify({ model: process.env.OPENAI_MODEL, findings: r.findings, summary: r.summary }, null, 2));
  console.log('wrote vision_rev0.json —', r.findings.length, 'findings');
})().catch(e => { console.error('failed:', e.message); process.exit(1); });
