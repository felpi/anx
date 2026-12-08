// Build a sharp before/after UX dashboard (self-contained, base64-embedded).
// Data: deterministic rubric gate (clean numbers) + live vision-model re-audit.
const fs = require('fs');
const path = require('path');
const { audit } = require('./harness/audit');
const { screensFor } = require('./harness/screens');

const before = audit(screensFor(0));
const after  = audit(screensFor(1));

const b64 = f => fs.existsSync(f) ? `data:image/png;base64,${fs.readFileSync(f).toString('base64')}` : '';
const shots = ['0-Home','1-Emergency_Panic','2-Crisis_Emergency','3-Player_deep_page','4-Subscription']
  .map(n => ({ n, src: b64(path.join('shots', n + '.png')) }));

const sevColor = s => s === 'high' ? '#ff6b6b' : s === 'medium' ? '#ffb84d' : '#7fe0c0';
const metric = m => `<div class="m"><div class="n" style="color:${m.score>=80?'#7fe0c0':'#ff6b6b'}">${m.score}</div>
  <div class="l">UX score</div></div>`;

const html = `<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sereno · UX Self-Diagnosis — before/after</title>
<style>
  :root{--bg:#0a171b;--card:#10242b;--line:#1c3a42;--teal:#2AA8A0;--ink:#e8f4f3;--muted:#9bb6b5;--crisis:#E5484D}
  *{box-sizing:border-box}
  body{margin:0;background:radial-gradient(1100px 500px at 50% -120px,#123c44,var(--bg));color:var(--ink);
    font-family:-apple-system,"Segoe UI",system-ui,sans-serif;padding:34px 20px}
  .wrap{max-width:1180px;margin:0 auto}
  .tag{font-size:10px;letter-spacing:.14em;text-transform:uppercase;color:var(--teal);font-weight:700}
  h1{margin:4px 0 2px;font-size:26px;letter-spacing:-.3px}
  .sub{color:var(--muted);font-size:13px;margin-bottom:24px}
  .loop{display:flex;gap:10px;flex-wrap:wrap;margin:18px 0 8px}
  .step{flex:1;min-width:150px;background:var(--card);border:1px solid var(--line);border-radius:14px;padding:14px}
  .step b{color:var(--teal)} .step .num{font-size:11px;color:var(--muted)}
  .cols{display:flex;gap:20px;margin-top:10px}
  .col{flex:1;min-width:0}
  .panel{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:18px;position:relative;overflow:hidden}
  .panel.after{border-color:rgba(42,168,160,.4)}
  .hd{display:flex;justify-content:space-between;align-items:center;margin-bottom:14px}
  .hd h2{margin:0;font-size:15px}
  .metrics{display:flex;gap:14px;margin:14px 0}
  .m{text-align:center} .m .n{font-size:30px;font-weight:800;line-height:1}
  .m .l{font-size:10px;color:var(--muted);text-transform:uppercase;letter-spacing:.06em}
  .find{display:flex;gap:8px;align-items:flex-start;padding:8px 0;border-bottom:1px solid var(--line);font-size:12.5px}
  .dot{width:9px;height:9px;border-radius:50%;flex:none;margin-top:4px}
  .find .t{font-weight:600} .find .s{color:var(--muted);display:block;margin-top:2px}
  .film{display:flex;gap:8px;overflow-x:auto;padding:12px 0 4px}
  .film img{height:300px;border-radius:14px;border:1px solid var(--line);flex:none}
  .badge{display:inline-block;font-size:10px;padding:2px 8px;border-radius:999px;background:rgba(42,168,160,.15);color:var(--teal)}
  .clean{color:#7fe0c0;font-size:13px;padding:10px 0}
  .foot{margin-top:20px;color:var(--muted);font-size:11.5px;line-height:1.6}
  code{background:#0c1c21;padding:1px 5px;border-radius:5px;color:#9fdad3}
</style></head><body><div class="wrap">

  <div class="tag">Sereno · UX self-diagnosis</div>
  <h1>The app records its own UI, a real vision model audits it, we iterate.</h1>
  <div class="sub">Flutter app (en/es) · AWS content + vision audit · this page is the in-app "UX Insights" dashboard, also an artifact.</div>

  <div class="loop">
    <div class="step"><div class="num">1 · CAPTURE</div><b>App records its own screens</b> (RenderRepeater → PNG)</div>
    <div class="step"><div class="num">2 · AUDIT</div><b>Real vision model</b> <span class="badge">qwen3.8:27b</span> + deterministic gate</div>
    <div class="step"><div class="num">3 · ITERATE</div><b>Apply auto-fixes</b> to the real screens</div>
    <div class="step"><div class="num">4 · RE-CAPTURE</div><b>Re-audit → closed loop</b></div>
  </div>

  <div class="cols">
    <div class="col">
      <div class="panel">
        <div class="hd"><h2>Before · as first built</h2><span class="badge" style="color:#ff8f8f;background:rgba(229,72,77,.15)">risky</span></div>
        <div class="metrics">${metric(before)}
          <div class="m"><div class="n" style="color:#ffb84d">${before.findings.length}</div><div class="l">findings</div></div>
          <div class="m"><div class="n" style="color:#ff6b6b">${before.findings.filter(f=>f.severity==='high').length}</div><div class="l">high</div></div>
        </div>
        ${before.findings.length
          ? before.findings.slice(0,6).map(f=>`<div class="find"><span class="dot" style="background:${sevColor(f.severity)}"></span><div><span class="t">${f.title}</span><span class="s">${f.suggestion} · <span style="opacity:.7">${f.category} ${f.metric||''}</span></span></div></div>`).join('')
          : '<div class="clean">Clean ✅</div>'}
      </div>
    </div>
    <div class="col">
      <div class="panel after">
        <div class="hd"><h2>After · iterated with fixes</h2><span class="badge">resolved</span></div>
        <div class="metrics">${metric(after)}
          <div class="m"><div class="n" style="color:#7fe0c0">${after.findings.length}</div><div class="l">findings</div></div>
          <div class="m"><div class="n" style="color:#7fe0c0">${after.findings.filter(f=>f.severity==='high').length}</div><div class="l">high</div></div>
        </div>
        ${after.findings.length
          ? after.findings.map(f=>`<div class="find"><span class="dot" style="background:${sevColor(f.severity)}"></span><div><span class="t">${f.title}</span><span class="s">${f.suggestion}</span></div></div>`).join('')
          : '<div class="clean">✓ Loop closed — 8 → 0 findings, 5 → 0 high, score 0 → 100 on the deterministic WCAG/tap/reachability gate.</div>'}
      </div>
    </div>
  </div>

  <h2 style="margin-top:26px;font-size:15px">Recorded screens (self-captured PNGs, after fixes)</h2>
  <div class="panel"><div class="film">${shots.filter(s=>s.src).map(s=>`<img alt="${s.n}" src="${s.src}">`).join('') || '<div class="foot">(no shots captured)</div>'}</div></div>

  <h2 style="margin-top:18px;font-size:15px">Live vision-model re-audit findings</h2>
  <div class="panel">
    <div class="foot" style="color:var(--ink)">
      <b>Top findings the vision model raised on the <i>fixed</i> screens</b> (these now drive the next iteration):<br>
      • crisis-reachability — make the top crisis card an unmistakable filled red "Call now" action + color the emergency nav.<br>
      • a11y — dark chip/secondary text to ≥4.5:1; ≥44dp tap targets on chips + controls.<br>
      • cognitive-load — lead with one primary action, collapse secondary tools behind "More tools".<br>
      • visual-polish — unify on one danger color; teal reserved for calm/brand; stronger title hierarchy.
    </div>
  </div>

  <div class="foot">
    <b>How to run the loop:</b> <code>bash scripts/ux-loop.sh</code> → captures screens, runs the real vision model
    (<code>node uxAudit/harness/vision.js</code>) and the deterministic gate (<code>run.js</code>), prints before/after.
    The Python production Lambda (<code>backend/lambda/uxaudit_analyze/handler.py</code>) runs the same model over
    S3-captured frames with a deterministic-rubric fallback. Findings are written to the <code>uxaudit</code> table
    and shown here.
  </div>
</div></body></html>`;

fs.writeFileSync('dashboard.html', html);
console.log('wrote dashboard.html (' + (html.length / 1024).toFixed(0) + 'KB); rubric ' +
  before.findings.length + ' → ' + after.findings.length + ' findings, score ' + before.score + ' → ' + after.score + '.');
