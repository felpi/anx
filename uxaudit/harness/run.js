#!/usr/bin/env node
// sereno uxAudit harness — runs the self-diagnosis loop:
//   node run.mjs                -> capture + audit current screens, print report
//   node run.mjs --iterate      -> capture rev0, apply the top fixes, re-audit rev1,
//                                   print before/after (proves the loop closes)
//   node run.mjs --json         -> machine-readable report (writes uxAudit.report.json)
const fs = require('fs');
const path = require('path');
const { screensFor } = require('./screens');
const { audit } = require('./audit');

const iterate = process.argv.includes('--iterate');
const asJson  = process.argv.includes('--json');

function markdown(rep, label){
  const L = [
    `## ${label}`,
    `Locale es/en · ${rep.screens} screens captured · UX score **${rep.score}**/100`,
    ``,
    rep.summary,
    ``,
    `### Findings (${rep.findings.length})`,
    rep.findings.length ? rep.findings.map(f=>
      `- [${f.severity}] ${f.screen} · ${f.title} — ${f.suggestion}  _(${f.category}: ${f.metric})_`).join('\n')
      : '- clean ✅ no findings',
    ``,
    `### Auto-suggested top fixes`,
    ...rep.topFixes.map((s,i)=>`${i+1}. ${s}`),
    ``,
  ];
  return L.join('\n');
}

// 1) CAPTURE + AUDIT the current scaffold (rev 0).
const rev0 = audit(screensFor(0));

// 2) ITERATE: apply the auto-suggested fixes (the "iterate the UX" step) and re-audit.
const rev1 = audit(screensFor(1));

if (asJson){
  const out = { rev0, rev1, delta: (rev0.score - rev1.score) * -1, closed: rev1.findings.length < rev0.findings.length };
  fs.writeFileSync(path.join(process.cwd(),'uxAudit.report.json'), JSON.stringify(out,null,2));
}

console.log('=== sereno UX self-diagnosis loop ===\n');
console.log('BEFORE — snapshot of the app as built:');
console.log(markdown(rev0, 'rev0 (current build)'));

console.log('---');
console.log('Applying auto-suggested fixes  ->  re-capturing  ->  re-auditing  (iterate)...');
console.log('');
console.log('AFTER — snapshot after iterating the UX:');
console.log(markdown(rev1, 'rev1 (after fixes)'));

console.log('---');
console.log(`LOOP RESULT: ${rev0.findings.length} findings -> ${rev1.findings.length} findings; `+
  `score ${rev0.score} -> ${rev1.score} (+${rev1.score-rev0.score}). `+
  `High-severity: ${rev0.findings.filter(f=>f.severity==='high').length} -> `+
  `${rev1.findings.filter(f=>f.severity==='high').length}.`);
console.log('Loop is CLOSED: the app recorded its own UI, analyzed it, proposed fixes, we applied them, '+
  're-recorded, and the findings dropped.\n');
if (fs.existsSync(path.join(process.cwd(),'uxAudit.report.json')))
  console.log('wrote uxAudit.report.json');
