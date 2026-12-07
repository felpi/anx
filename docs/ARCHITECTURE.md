# Architecture — Sereno

Mental-health companion (Anxiety/Panic/Crisis/Sleep/Mindfulness). Headspace-style.
Client: **Flutter** (Android+iOS). Backend: **custom AWS**. Auth: **Cognito**.
Subscriptions: **RevenueCat**. Media: **ElevenLabs TTS + AI video/animation → S3**.
CMS: **Next.js admin**. Observability: **UX self-diagnosis** (vision-LLM audit of the app's own UI).

---

## 1. System overview

```
                    ┌──────────────────────────────┐
                    │        Flutter App            │
                    │  (offline-first, Isar local)   │
                    │  en/es · subscriptions · UXcap  │
                    └───────────────┬────────────────┘
           GraphQL/REST             │            webhooks/entitlements
   ┌───────────────────┐  v         │  v     ┌──────────────────────┐
   │  Next.js Admin    │            │         │  Store (App Store /   │
   │  CMS + UX dash    │            │         │  Play) via RevenueCat │
   └───┬───────────┬───┘            │         └───────────┬──────────┘
       │ publish    │ audit          │                     │
   ┌───▼────────────▼──────────────────────────────────────▼─────────┐
   │                        AWS region (us-east-1, configurable)      │
   │  ┌──────────┐  ┌───────────┐  ┌──────────┐  ┌───────────────┐   │
   │  │ AppSync  │  │ DynamoDB  │  │ S3       │  │ Cognito         │   │
   │  │ (GQL API)│◄─┤ Content   │──┤ Media    │  │ (auth, users)  │   │
   │  │          │  │ tables+GSI │  │ (audio/  │  └─────────────────┘   │
   │  │          │  │ (catalog)  │  │  video/  │                         │
   │  └────┬─────┘  └────────────┘  │ frames) │  ┌────────────────────┐ │
   │       │ resolvers/Lambda        └────┬────┘  │  Lambdas           │ │
   │  ┌────▼───────────────────────────────▼─────┐│  - revenuecat wbk │ │
   │  │ Lambda: entitlement_check · uxaudit_analyze││  - elevenlabs    │ │
   │  │         elevenlabs_generate · video_generate│ │  - video_gen    │ │
   │  └────┬───────────┬──────────────┬─────────────┘  │  - uxaudit     │ │
   │        │           │              │                 │  - entitlement │ │
   │   Step Functions (content pipeline)  EventBridge/S3 events          │
   │   triggers: admin save → generate → review → publish → sync          │
   └──────────────────────────────────────────────────────────────────────┘
```

---

## 2. Client (Flutter app/)

- **State:** Riverpod (providers). Routing: `go_router` with a top-level `ShellRoute`
  (4 tabs → Home, Practice/Courses, Emergency, Profile) and nested routes.
- **Offline store:** `Isar` for the synced content catalog + user progress/streaks.
  Sync layer pulls deltas from AppSync on connect and writes progress locally, flushing
  to backend when online (queue-based, conflict-free on streak counters via max-merge).
- **Media:** `audio_service` (foreground service, playback controls, sleep timer for
  sleep content) + `video_player`/`video_player_plus` for video episodes.
- **Auth:** `aws_cognito_auth` (or Amplify Auth) token passed to AppSync & to a
  server-side entitlement check. No secret client-side entitlement logic.
- **Subscriptions:** `purchases_flutter` (RevenueCat SDK). The client only *reads*
  entitlements from its own **entitlement_check** call to a trusted server, never from
  the store directly, so a jailbroken/bypassed store can't grant access.
- **i18n:** `flutter_gen` ARB (`l10n/l10n.yaml`) for UI labels; content fields are
  `LocalizableString` resolved from the selected locale.
- **UX self-diagnosis client** (`features/uxaudit`): `RenderRepeater` frame capture
  (or `screenshot`), upload to S3, and an in-app **UX Insights** surface. See
  `docs/UX_SELF_DIAGNOSIS.md`.
- **Localization files live at repo top-level `l10n/`** and are copied into the app at
  build via the app's `l10n` config.

### Client feature map

| Feature folder | Responsibility |
|---|---|
| `home` | Landing, daily-practice prompt, "What's on your mind" quick-select, streak |
| `courses` | Browsable catalog by topic (anxiety, sleep, focus…), course detail, episode list |
| `player` | Audio player (with sleep timer) + video player + transcript + grounding overlays |
| `panic` | Emergency panic toolkit: box-breathing, 5-4-3-2-1 grounding, "in the moment" |
| `crisis` | Crisis & emergency: localized hotlines (en/es, by country), safety, disclaimer |
| `streaks` | Daily practice, streaks, progress, check-ins/mood |
| `subscription` | Paywall, plans, restore, cancel link |
| `auth` | Sign up/in, session restore, guest mode |
| `uxaudit` | UI capture + UX Insights panel (client side of the self-diagnosis loop) |

---

## 3. Backend (backend/)

### 3.1 Data (DynamoDB)
Tables:
- `content` (PK `type#id`): `course`, `episode`, `topic`, `resource` (hotline/guide).
  Episodic content carries `isCrisis`/`isPanic`, `mediaType` (audio/video/article/
  interactive), `narrationVoice` (ElevenLabs), bilingual `title`/`description`/`transcript`,
  and S3 media keys.
- `progress` (PK `userId#episodeId` / GSIs `byUser`, `byCourse`): per-user completion,
  streak, check-ins.
- `entitlement` (PK `userId`): subscription status, active entitlements, plan, status,
  written **only** by the `revenuecat_webhook` Lambda (trust the store's server signal).
- `uxaudit` (PK `runId`): audit runs, frames, vision-LLM findings, status.

Full schemas in `backend/dynamodb/`. All content has a `status`
`draft → generating → review → published → archived` and a `contentVersion` for
delta sync + rollback.

### 3.2 API (AppSync GraphQL)
`backend/appsync/schema.graphql`: queries (`catalog`, `course(id)`, `topics`,
`crisisResources`), mutations (`upsertProgress`, `submitUxAuditRun`), and a **private**
`entitlementStatus` resolver that calls the `entitlement_check` Lambda. Public query
resolvers read `content` (published only). Writes are authed (Cognito user or webhook
identity).

### 3.3 Media (S3)
- `media` bucket: `/audio/{course}/{episode}/`, `/video/...`, `/frames/uxaudit/...`.
  Signed URLs issued by AppSync resolvers / a `getMediaUrl` Lambda for private content.
- Lifecycle: generated frames auto-expire (e.g., 30 days). Media is versioned.

### 3.4 Auth (Cognito)
User pool + App client. Sign-up/in, optional email, MFA. Guest sessions for first-run
(anonyms up to a content cap, then prompt to create account or subscribe).

---

## 4. Content pipeline (backend/lambda/content-pipeline + Step Functions)

```
Admin (Next.js) saves Course/Episode  ──►  Step Functions "content-pipeline"
   ──► 1. elevenlabs_generate Lambda  (TTS narration, es+en, voice per voice_id)
   ──► 2. video_generate Lambda       (AI video/animation from scene script; or
                                        skip for audio-only episodes)
   ──► 3. upload media to S3, write media keys + duration to DynamoDB, status=review
   ──► 4. Human review in Admin (approve/reject) ──► status=published, bump contentVersion
   ──► 5. AppSync emits a sync event; clients pull the new version on next delta sync
Failure paths: generation retries, a "stuck in review" alert, rollback to previous
published version.
```

ElevenLabs: see `backend/lambda/content-pipeline/elevenlabs_generate`. Configurable
voice per course/author; supports es (`es_*` voices) and `en_*`. Video generation
integrates a configurable provider (e.g. an image/vid gen API) and is pluggable.

See `docs/CONTENT_PIPELINE.md`.

---

## 5. Subscriptions (docs/SUBSCRIPTION.md)

- **RevenueCat** products on both stores; entitlements named `Premium`,
  `PremiumFamily`, `Starter`. Plans defined in RevenueCat dashboard + a `plans.json`
  contract shared by Admin + client + `revenuecat_webhook`.
- `revenuecat_webhook` Lambda (public, signature-verified) upserts `entitlement` in
  DynamoDB on `subscription_changed`, `customer.deleted`, `promotion.applied`.
- Client entitlements come **only** from `entitlement_check` (trusts the server record),
  never from the store SDK — prevents client-side bypass.
- Crisis + panic content is **never** gated.
- Trials + restore handled by RevenueCat; store handles HSA/FSA and gifting.
- Store review notes: crisis disclaimers, privacy manifest, restore-purchases button,
  age-rating.

---

## 6. i18n — en + es (docs/I18N.md)

- UI strings: ARB `l10n/en.arb`, `l10n/es.arb`, `app/lib/l10n/` (or repo `l10n/`).
  `flutter_gen` generates `AppLocalizations`. Use ICU plurals for "X days / X días".
- Content: every user-facing `LocalizableString{en,es}`. A missing locale falls back
  to a configured default (`en`), logs a lint for the Admin to fill.
- Hotlines/guides are **localized per country** in `crisis_resources`.
- Date/time/number via `flutter_localizations` + the selected locale.

---

## 7. UX self-diagnosis (docs/UX_SELF_DIAGNOSIS.md)

The app "records itself": `features/uxaudit` captures its own UI frames
(RenderRepeater/`screenshot`) during a task, uploads to S3 `/frames/uxaudit`, and the
`uxaudit_analyze` Lambda runs a **vision-LLM audit** (framing, contrast, tap-target,
readability, cognitive-load, accessibility) plus the **user journey** context
(`feature`, `locale`, `device`, `intent`). Findings + a prioritized `suggestion` and
`severity` are written to `uxaudit` table and shown:
- in-app **UX Insights** panel (developer/preview mode), and
- Admin dashboard for cross-session trends.
Fully **consent-gated** + opt-in + anonymized; off in production by default. This is the
automated "look at my own UI, get UX feedback, propose improvements" loop.

---

## 8. Security & compliance
- Secrets via **SSM Parameter Store / S3/Secrets Manager** (ElevenLabs key, LLM key,
  RevenueCat secret key, video provider key). Never in client.
- Least-privilege IAM + KMS-encrypted S3 (media incl. user-uploaded frames).
- PII: minimal. Mental-health data is sensitive → encrypt at rest, restrict who can view
  `progress`/`uxaudit`, support user deletion / data export for privacy laws.
- Crisis safety: disclaimers, no diagnosis/treatment claims, "not a substitute for
  professional care"; route genuine emergencies to local services.

## 9. Observability
CloudWatch + X-Ray for server; `sentry`/Cocoa (client + flutter) crashes; a lightweight
**client analytics** event stream (framed as anonymized UX events). The UX audit loop
itself is an analytics product.
