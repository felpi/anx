# UX self-diagnosis — the app "records itself" and gets UX feedback

The user's ask: *"take snapshots of the UI and be able to self-diagnose and improve user
experience by providing feedback, analyzing the UX, so you need a way to record yourself
using the app."*

This subsystem lets the app **capture its own UI, analyze it with a vision-LLM, and turn
findings into concrete UX suggestions** — an automated "look at my own screens and get
better" loop.

## Components

1. **Client capture** (`app/lib/features/uxaudit/`)
   - `FrameRecorder`: during a flagged task (a "journey"), use `RenderRepeater` (or the
     `screenshot` package) to grab UI frames. Configurable cadence (e.g. 3fps during the
     journey, or on key events: screen open, error, long-press, back-press).
   - `JourneyTracker`: tags frames with `feature` + `intent` + `locale` + `device` +
     screen name + the user's tap path.
   - `FrameUploader`: batches frames + metadata → S3 `/frames/uxaudit/<runId>/`, then
     calls `submitUxAuditRun` (AppSync) / the `uxaudit_analyze` trigger.
   - **In-app "UX Insights" panel** (developer/preview mode): shows the latest findings,
     screenshots with annotated overlays, and suggested fixes.
   - **Strict consent + opt-in**, an onboarding toggle, and off by default in production.
     Frames are anonymized (no PII in pixels; user id optional + hashable).

2. **Server audit** (`backend/lambda/uxaudit_analyze/`)
   - Reads the run + frames from S3, runs a **vision-LLM audit** with a fixed rubric:
     - Visual: framing/whitespace, contrast, tap-target size (≥44dp), alignment.
     - Readability/cognitive load: text hierarchy, reading length, focus, jargon.
     - Mental-health-app specific: calming tone, breathing/grounding clarity, crisis
       reachability (can the user reach "emergency" in ≤2 taps?), no dark patterns.
     - Accessibility: contrast, color-only signals, font/contrast for low vision.
   - Also ingests the **journey context** (did the user abandon? where? any error frames?).
   - Output: prioritized `findings[]` `{severity, category, title, detail, suggestion,
     target(screen), confidence}` + a `summary`. Writes to the `uxaudit` table, sets
     status=`done`. Optionally raises a CloudWatch metric per severity for trending.

3. **Feedback loop**
   - Admin dashboard aggregates findings across runs → recurring issues, severity trends,
     "top 3 UX fixes" by frequency*severity.
   - Each finding suggests a **concrete change** (e.g. "Emergency button on Home is <44dp
   and below the fold — move to top bar"). Over time this becomes an automated
   self-improvement backlog the team can act on (or wire to auto-PRs later).

## Data (`uxaudit` table)
```
runId, userId?, locale, device, feature, intent, framesS3Prefix, capturedAt,
status: queued|analyzing|done|failed,
findings[{id,severity,category,title,detail,suggestion,target,confidence}],
summary, model, region
```

## Privacy & safety
- Consent-gated; frames anonymized; user can delete their runs (`DELETE` from `uxaudit`).
- Mental-health context never leaves the app without consent; in production, capture is
  opt-in and frames encrypted at rest in S3.
- Crisis-reachability findings are **highest severity always** — safety first.
</content>
</result>
