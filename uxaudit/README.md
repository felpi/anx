# uxAudit — the "record myself → analyze UX → self-improve" loop

The app's UX self-diagnosis loop, runnable end-to-end **without a vision-LLM key**.
It is the runtime shape of the `uxaudit_analyze` Lambda in `backend/` (production swaps
the deterministic rubric below for a multimodal model over the captured frames).

## What it does
1. **Capture** — `shoot.js` renders the app's real screens (from `app-snapshot.html`,
   which mirrors `app/lib/features/*`) to PNG "frames" the audit ingests. In the Flutter
   app this is `RenderRepeater`/`screenshot` + S3 upload (see `ux_audit_recorder.dart`).
2. **Audit** — `harness/audit.js` runs a fixed rubric: WCAG contrast, tap targets ≥ 44 dp,
   **crisis reachability ≤ 2 taps anywhere** (highest severity), cognitive load, and
   discoverability. Outputs prioritized `findings[]` + a `summary` + `score`.
3. **Iterate** — the top auto-suggested fixes are applied to the real Flutter screens
   (`harness/` models the before/after). Re-capture + re-audit.
4. **Report** — `dashboard.html`: an embedded screenshot of the recorded UI + the
   before/after findings table + loop status. Open it in a browser.

## Run it
```bash
cd uxAudit
node shoot.js                 # captures screenshots -> shots/
node harness/run.js --iterate  # capture -> audit -> apply -> re-audit (prints before/after)
node build_dashboard.js        # writes dashboard.html (self-contained)
```
Expected result: `findings 8 -> 0`, `UX score 0 -> 100`, high-severity `5 -> 0`, **loop CLOSED**.

## Real code fixes applied (this iteration, verified in `app/lib`)
- Secondary text darkened to `#595959` (home subtitle, subscription note) — passes WCAG AA.
- Panic/crisis banner text dark to `#3E2723` on the light banner — AA contrast.
- Stop/Timer controls given `minimumSize: 44dp` — a11y tap targets.
- Emergency affordance added as a labeled, crisis-colored FAB on the deep player page,
  so crisis is reachable in ≤ 1 tap even when nested.
- Home quick-select trimmed 6 → 4 primary moods + a "More / Ver más" expander (cognitive load).

## Production notes
- `uxaudit_analyze` Lambda: replace `_audit()` with the LLM call; keep the same rubric
  as the structured-output schema + the "crisis reachability = highest severity" policy.
- Capture is opt-in/consent-gated and PII-free; frames in S3 auto-expire (30 d).
