// Deterministic UX audit — the "vision-LLM" stage, made reproducible so we can
// verify the loop. Rubric categories: a11y (contrast, tap-target), crisis-reachability,
// cognitive-load, usability/discoverability. Crisis-reachability is highest severity.
const { contrast, NAV } = require('./screens');

const MIN_CONTRAST = 4.5;   // WCAG AA for normal body text
const MIN_TAP_DP = 44;      // Material/a11y recommended min tap target
const CRISIS_MAX_TAPS = 2;  // crisis must be reachable in <=2 taps anywhere
const MAX_DENSITY = 4;      // items in a single quick-select before cognitive-load risk

function bfsTaps(graph, start, target){
  const seen = new Set([start]); const q = [[start,0]];
  while(q.length){ const [n,d] = q.shift(); if(n===target) return d;
    for(const x of Object.keys(graph[n] || {})) if(!seen.has(x)){ seen.add(x); q.push([x,d+1]); } }
  return null;
}

function audit(screens, { locale='en' } = {}) {
  const findings = [];
  let id = 0;
  const add = (o) => findings.push({ id: `F${++id}`, ...o });

  // 1) WCAG contrast on every text/surface pair (size-aware: large text needs 3:1)
  for (const s of screens)
    for (const p of s.pairs){
      const ratio = contrast(p.fg, p.bg);
      const large = (p.size || 12) >= 24 || (p.role==='heading' && (p.size||0) >= 18.66);
      const need = large ? 3.0 : MIN_CONTRAST;
      if (ratio < need)
        add({ severity:'high', category:'a11y', screen:s.id, target:p.text,
          title:`Low contrast ${ratio.toFixed(2)}:1 for "${p.text}"`,
          detail:`Text color ${p.fg} on ${p.bg} fails WCAG ${large?'AA large ':'AA '} (need ${need}:1).`,
          suggestion:`Darken the text to reach ${need}:1 (e.g. ${large?'#1F2933':'#595959'}).`,
          metric:`contrast=${ratio.toFixed(2)}:1 (need ${need})`});
    }

  // 2) Tap targets
  for (const s of screens)
    for (const c of s.controls){
      if (c.dp < MIN_TAP_DP)
        add({ severity: c.danger ? 'high':'medium', category:'a11y', screen:s.id, target:c.id,
          title:`Tap target ${c.dp}dp < ${MIN_TAP_DP}dp${c.label?` "${c.label}"`:''}`,
          detail:`Interactive control is too small to tap reliably (a11y / fat-finger risk).`,
          suggestion:`Increase hit area to >= ${MIN_TAP_DP}dp (expand padding, not just the icon).`,
          metric:`${c.dp}dp`});
    }

  // 3) Crisis reachability from every screen (highest severity when violated)
  for (const s of screens)
    if (s.id!=='panic' && s.id!=='crisis'){
      const taps = bfsTaps(NAV, s.id, 'emergency');
      if (taps===null || taps > CRISIS_MAX_TAPS)
        add({ severity:'high', category:'crisis-reachability', screen:s.id,
          title:`Crisis help not reachable in <=${CRISIS_MAX_TAPS} taps from ${s.id}`,
          detail:`BFS to 'emergency' = ${taps===null?'unreachable':'>'+CRISIS_MAX_TAPS} taps.`,
          suggestion:`Keep a persistent Emergency entry (bottom tab or floating) on every screen.`,
          metric:`taps=${taps}`});
    }

  // 4) Cognitive load / information density
  for (const s of screens)
    if (s.moodChips && s.moodChips > MAX_DENSITY)
      add({ severity:'medium', category:'cognitive-load', screen:s.id,
        title:`${s.moodChips} quick-select items at once`,
        detail:`More than ${MAX_DENSITY} choices increases decision friction (high in anxiety states).`,
        suggestion:`Show ~3-4 primary options + a "more" expander.`,
        metric:`items=${s.moodChips}`});

  // 5) Crisis affordance discoverability (labeled + clearly colord)
  for (const s of screens)
    if (s.crisisAffordance && (!s.crisisAffordance.labeled || !s.crisisAffordance.crisisColor))
      add({ severity:'high', category:'usability', screen:s.id,
        title:`Crisis affordance not clearly labeled/colored on ${s.id}`,
        detail:`An emergency action that is only an unlabeled icon is hard to find under stress.`,
        suggestion:`Give it a text label ("Emergency") + an unmistakable crisis color.`,
        metric:`labeled=${s.crisisAffordance.labeled},crisisColor=${s.crisisAffordance.crisisColor}`});

  findings.sort((a,b)=> sev(b.severity)-sev(a.severity));
  const score = 100 - findings.reduce((n,f)=> n + (f.severity==='high'?20:f.severity==='medium'?8:3), 0);
  return {
    locale, screens: screens.length,
    findings,
    summary: `${findings.length} finding(s) — ${findings.filter(f=>f.severity==='high').length} high; `+
             `top: ${findings[0]?findings[0].title:'clean ✅'} · UX score ${Math.max(0,score)}`,
    score: Math.max(0, score),
    topFixes: findings.slice(0,3).map(f=>f.suggestion),
  };
}

function sev(s){ return s==='high'?3 : s==='medium'?2 : 1; }
module.exports = { audit, sev, MIN_CONTRAST, MIN_TAP_DP, CRISIS_MAX_TAPS };
