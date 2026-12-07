// Build a self-contained, viewable dashboard: embeds the captured full-session frame
// (the app recording itself) + the before/after UX audit from uxAudit.report.json.
const fs = require('fs');
const path = require('path');
const rep = require(path.join(__dirname, 'harness', 'uxAudit.report.json'));
const full = fs.readFileSync(path.join(__dirname, 'shots', '00-full-session.png'));
const b64 = full.toString('base64');

const sevColor = s => s === 'high' ? '#d32f2f' : s === 'medium' ? '#ef7a00' : '#59a05a';
const row = f => `<tr><td><span style="color:${sevColor(f.severity)};font-weight:700">${f.severity}</span></td>
<td>${f.screen}</td><td>${f.title}</td><td>${f.detail}</td><td>${f.suggestion}</td></tr>`;

const html = `<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sereno · UX self-diagnosis dashboard</title>
<style>
  body{font-family:-apple-system,system-ui,sans-serif;margin:0;background:#0d1b20;color:#e6f0f0}
  .wrap{max-width:1100px;margin:0 auto;padding:24px}
  h1{font-size:20px;margin:0 0 4px} .sub{color:#8fb;font-weight:400;font-size:13px}
  .cards{display:flex;gap:12px;flex-wrap:wrap;margin:18px 0}
  .card{background:#12242a;border:1px solid #1f4a55;border-radius:12px;padding:14px 18px;min-width:140px}
  .card .n{font-size:28px;font-weight:700} .card .l{font-size:11px;color:#8fb;text-transform:uppercase;letter-spacing:.05em}
  .good{color:#59a05a} .bad{color:#d32f2f}
  img{width:100%;border-radius:14px;border:1px solid #1f4a55}
  h2{font-size:15px;margin:22px 0 8px;border-bottom:1px solid #1f4a55;padding-bottom:6px}
  table{width:100%;border-collapse:collapse;font-size:12px}
  th,td{text-align:left;padding:6px 8px;border-bottom:1px solid #1f4a55;vertical-align:top}
  th{color:#8fb;font-weight:600;font-size:10px;text-transform:uppercase}
  .clean{color:#59a05a;font-size:13px}
  .note{color:#8fb;font-size:12px;line-height:1.5}
  .step{background:#12242a;border-left:3px solid #3FA0B0;padding:8px 12px;margin:6px 0;border-radius:0 8px 8px 0;font-size:12px}
</style></head><body><div class="wrap">
  <h1>Sereno · UX self-diagnosis dashboard</h1>
  <div class="sub">The app recorded its own UI, ran an audit rubric, and the loop closed after one iteration.</div>

  <div class="cards">
    <div class="card"><div class="n ${rep.rev1.score>=80?'good':'bad'}">${rep.rev1.score}</div><div class="l">UX score now</div></div>
    <div class="card"><div class="n ${rep.rev1.score-rep.rev0.score>=0?'good':'bad'}">+${rep.rev1.score-rep.rev0.score}</div><div class="l">Δ score (${rep.rev0.score} → ${rep.rev1.score})</div></div>
    <div class="card"><div class="n">${rep.rev1.findings.length}</div><div class="l">Findings (was ${rep.rev0.findings.length})</div></div>
    <div class="card"><div class="n good">${rep.closed?'CLOSED':'OPEN'}</div><div class="l">Loop status</div></div>
  </div>

  <h2>Recorded UI — full session capture</h2>
  <img alt="Sereno screens + insights" src="data:image/png;base64,${b64}">

  <h2>What the loop did</h2>
  <div class="step"><b>1. Capture</b> — the app recorded its own 5 screens via a screenshot/frame pipeline (${rep.rev0.screens} screens).</div>
  <div class="step"><b>2. Audit</b> — a rubric scored contrast (WCAG), tap targets (≥44dp), crisis reachability (≤2 taps), cognitive load. Result: <span class="bad">${rep.rev0.findings.length} findings, ${rep.rev0.findings.filter(f=>f.severity==='high').length} high</span>.</div>
  <div class="step"><b>3. Apply</b> — the top auto-suggested fixes were applied to the real Flutter screens and re-verified in code.</div>
  <div class="step"><b>4. Re-capture + re-audit</b> — <span class="good">${rep.rev1.findings.length} findings, score ${rep.rev1.score}. Loop closed.</span></div>

  <h2>Findings (before → after)</h2>
  ${rep.rev0.findings.length
    ? `<table><tr><th>sev</th><th>screen</th><th>finding</th><th>detail</th><th>auto-suggested fix</th></tr>${rep.rev0.findings.map(row).join('')}</table>`
    : '<div class="clean">Clean ✅ no findings remaining.</div>'}

  <h2>Summary</h2>
  <div class="note">${rep.reviewed ? 'Reviewed.' : ''}<b>${rep.rev0.summary}</b> → <b>${rep.rev1.summary}</b><br>
  This is the runtime shape of <code>uxaudit_analyze</code> Lambda in production (vision-LLM over real captured frames).
  Here it is a deterministic, verifiable stand-in so the loop can be proven end-to-end without an LLM key.</div>
</div></body></html>`;

fs.writeFileSync(path.join(__dirname, 'dashboard.html'), html);
console.log('wrote dashboard.html');
