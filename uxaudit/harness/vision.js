// Real vision-model UX audit — OpenAI-compatible chat completion with an image.
// Uses OPENAI_BASE_URL / OPENAI_API_KEY / OPENAI_MODEL (a local Ollama vision model by
// default). We analyze ONE screen per request (Ollama rejects >1 image/request) and
// aggregate. Falls back to the deterministic rubric if the model is unreachable, so the
// self-diagnosis loop ALWAYS closes (online: real model; offline: rubric).
const fs = require('fs');
const path = require('path');
const { audit: rubricAudit } = require('./audit');
const { screensFor } = require('./screens');

const BASE = (process.env.OPENAI_BASE_URL || 'http://127.0.0.1:11434').replace(/\/+$/, '');
const MODEL = process.env.OPENAI_MODEL || 'qwen3.8:27b';
const APIKEY = process.env.OPENAI_API_KEY || 'local';

const RUBRIC_PROMPT = `You are a senior UX/accessibility auditor for a mental-health "panic/crisis/sleep"
mobile app called Sereno. Analyze the attached screen snapshot.
Find real, concrete problems. Priority order (highest first):
 1) crisis-reachability — can the user reach "Emergency/Crisis" in <=2 taps from every screen,
    and is it obvious and colored? (highest severity always)
 2) a11y — text contrast (WCAG AA 4.5:1 for body, 3:1 for large), tap targets >= 44 logical dp.
 3) cognitive-load — too many choices at once.
 4) visual-polish — hierarchy, spacing, color-system consistency, brand cohesion.
For each finding: id (F1..), severity (high|medium|low), category (one of the above),
screen (the screen name), title (short), detail (what is wrong + measured value where possible),
suggestion (a concrete fix), target (the widget/element), confidence (0..1).
Return STRICT JSON only, no prose: {"findings":[...],"summary":"one sentence","mode":"vision"}.`;

// Robustly pull the first JSON object that has a "findings" key.
function extractFindings(raw) {
  if (!raw) return { findings: [], summary: 'empty output' };
  const start = raw.indexOf('{');
  if (start === -1) return { findings: [], summary: 'no JSON in output' };
  let depth = 0, end = -1;
  for (let i = start; i < raw.length; i++) {
    if (raw[i] === '{') depth++;
    else if (raw[i] === '}') { depth--; if (depth === 0) { end = i; break; } }
  }
  if (end === -1) return { findings: [], summary: 'unterminated JSON' };
  try {
    const o = JSON.parse(raw.slice(start, end + 1));
    return { findings: Array.isArray(o.findings) ? o.findings : [], summary: o.summary || 'ok' };
  } catch (_) {
    return { findings: [], summary: 'invalid JSON: ' + raw.slice(start, start + 60) };
  }
}

// This Ollama build's OpenAI-compat /v1 image route is flaky; use Ollama's NATIVE
// /api/* vision endpoint (keep_alive + format:json + load-to-residency + retries).
const NATIVE = (process.env.OLLAMA_HOST || BASE).replace(/\/(v1|\/)+$/, '');
async function callVision({ images, screenModel }) {
  const text = RUBRIC_PROMPT + '\n\nSCREEN MODEL (JSON):\n' + JSON.stringify(screenModel)
    + '\n\nSCREENSHOT: ' + images.map(i => path.basename(i)).join(', ')
    + '. Analyze each screenshot. Return STRICT JSON only: {"findings":[...],"summary":"one sentence"}. Max ~4 findings.';
  const all = [];
  const summaries = [];
  let idn = 0;

  const sleep = ms => new Promise(r => setTimeout(r, ms));

  // Load the (memory-heavy) vision model and wait until it is resident, so we don't 404.
  const ensureLoaded = async () => {
    try {
      await fetch(`${NATIVE}/api/generate`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ model: MODEL, prompt: 'hi', keep_alive: '30m', stream: false }),
      });
    } catch (_) {}
    for (let i = 0; i < 10; i++) {
      const ps = await fetch(`${NATIVE}/api/ps`).then(x => x.json()).catch(() => ({ models: [] }));
      if ((ps.models || []).some(x => x.name.startsWith(MODEL))) return;
      await sleep(3000);
    }
  };

  const chat = async (prompt, imgB64) => {
    for (let attempt = 1; attempt <= 5; attempt++) {
      try {
        const res = await fetch(`${NATIVE}/api/chat`, {
          method: 'POST', headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            model: MODEL, stream: false, format: 'json', keep_alive: '30m',
            options: { temperature: 0.2, reasoning: false },
            messages: [{ role: 'user', content: prompt, images: imgB64 ? [imgB64] : undefined }],
          }),
        });
        const buf = await res.text();
        if (res.status === 404) { await sleep(2500 * attempt); continue; }
        if (res.status !== 200) { await sleep(1500); continue; }
        const d = JSON.parse(buf);
        const out = extractFindings(d.message?.content || d.response || '');
        return out.findings.map(f => ({
          id: f.id || `F${++idn}`,
          severity: f.severity || 'medium',
          category: f.category || 'a11y',
          screen: f.screen || 'unknown',
          title: f.title || '(untitled)',
          detail: f.detail || f.suggestion || '',
          suggestion: f.suggestion || f.detail || '',
          target: f.target || '',
          confidence: typeof f.confidence === 'number' ? f.confidence : 0.5,
        }));
      } catch (e) {
        await sleep(1500 * attempt);
      }
    }
    return null; // exhausted retries
  };

  await ensureLoaded();
  for (const img of images) {
    const b64 = fs.existsSync(img) ? fs.readFileSync(img).toString('base64') : null;
    const perImg = await chat(text, b64);
    if (!perImg) { summaries.push(`(${path.basename(img)}: skipped-unavailable)`); continue; }
    perImg.forEach(f => { f.screen = f.screen || path.basename(img, '.png'); all.push(f); });
    summaries.push(path.basename(img) + (perImg.length ? ': audited' : ': clean'));
  }
  return { findings: all, summary: summaries.join(' ') };
}

function score(findings) {
  return Math.max(0, 100 - findings.reduce((n, f) => n + ({ high: 20, medium: 8, low: 3 }[f.severity] || 3), 0));
}

// Top-level: audit captured screenshots via the real model, with rubric fallback.
async function audit({ imagePaths, rev = 0 }) {
  const screenModel = screensFor(rev); // iterable, used by both the prompt and the fallback
  try {
    const r = await callVision({ images: imagePaths, screenModel });
    if (r.findings.length) { r.score = score(r.findings); return { ...r, ok: true, provider: MODEL, mode: 'vision' }; }
    const fb = rubricAudit(screenModel);
    return { ...fb, mode: `vision-empty->rubric(rev${rev})`, provider: MODEL, modelSummary: r.summary };
  } catch (e) {
    const fb = rubricAudit(screenModel);
    return { ...fb, mode: `offline->rubric(rev${rev})`, error: String(e.message || e) };
  }
}

module.exports = { audit, callVision, extractFindings, RUBRIC_PROMPT, MODEL, BASE, score };

// CLI: node vision.js --rev 0|1 --shot <dir>
if (require.main === module) {
  const rev = process.argv.includes('--rev') ? Number(process.argv[process.argv.indexOf('--rev') + 1]) : 0;
  const dirArg = process.argv.includes('--shot') ? process.argv[process.argv.indexOf('--shot') + 1] : null;
  const dir = path.resolve(dirArg || path.join(__dirname, '..', 'shots_small'));
  const shots = fs.existsSync(dir)
    ? fs.readdirSync(dir).filter(f => f.endsWith('.png') && !f.startsWith('00-')).map(f => path.join(dir, f))
    : [];
  console.log(`VISION AUDIT (rev ${rev}) — ${shots.length} screenshot(s)`);
  audit({ imagePaths: shots, rev })
    .then(r => {
      console.log(`  mode: ${r.mode} | model: ${r.provider || r.model || MODEL} | findings: ${r.findings.length} | UX score ${r.score}`);
      for (const f of r.findings.slice(0, 12)) {
        console.log(`  [${f.severity}] ${f.category} · ${f.screen}: ${f.title} → ${f.suggestion}`);
      }
      console.log('  summary:', r.summary || r.modelSummary || '—');
    })
    .catch(e => { console.error('vision audit failed:', e.message || e); process.exit(1); });
}
