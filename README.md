# Sereno — Mental Health & Anxiety Companion (Headspace-style, en + es)

A Headspace-like mobile app for anxiety, panic-attack management, crisis support,
sleep and daily mindfulness practice. Content is curated by you **and** auto-generated
with **ElevenLabs** (voice narration) + **AI video/animation**. One codebase ships to
**Android + iOS** (Flutter), content lives in **AWS**, and a **web admin** authors and
publishes courses. Subscriptions are sold on the **app stores** via **RevenueCat**.

The app also **records its own UI** (session replay + screenshot snapshots), sends frames
to a server that runs a **vision-LLM UX audit** and surfaces feedback in-app and on an
admin dashboard — an automated "look at my own UX and get better at it" loop.

## Monorepo layout

```
anxietyapp/
├── docs/            Architecture, data model, content pipeline, subscription, i18n, UX self-diagnosis
├── app/             Flutter app (Android + iOS) — offline-first, bilingual, RevenueCat, UX capture
├── backend/         Custom AWS: AppSync + DynamoDB + S3 + Cognito + Lambda content pipeline
│   ├── terraform/   Infrastructure as code (one click per environment)
│   ├── lambda/      elevenlabs_generate, video_generate, uxaudit_analyze, revenuecat_webhook, entitlement_check
│   ├── appsync/     GraphQL schema + resolvers
│   ├── dynamodb/    Table + GSI design + seed
│   └── s3/, cognito/ Bucket policies + app client config
├── admin/           Next.js course/episode CMS + AI generation UI + UX-insights dashboard
├── l10n/            English + Spanish ARB files (UI strings)
└── scripts/         Dev helpers (seed content, trigger pipeline, etc.)
```

## Design decisions (defaults — change in `docs/` if you disagree)

| Concern | Choice | Why |
|---|---|---|
| Mobile framework | **Flutter** | One codebase for Android+iOS; best for full-screen immersive meditation UI, audio + rich animation/video. |
| Backend/data | **Custom AWS** — AppSync (GraphQL) + DynamoDB (content catalog) + S3 (media) + Cognito (auth) + Lambda (generation) | Cheap at scale, full control over the content pipeline and sync. |
| Subscriptions | **RevenueCat** (iOS + Android) with an entitlement-service abstraction | Cross-store subscription management, trials/restoration, server-side entitlement checks that can't be bypassed. |
| Offline | **Isar** local DB, delta-synced to AppSync | Meditation/sleep content must work without network; streaks must survive offline. |
| i18n | **en + es** from day one: UI strings in ARB via `flutter_gen`, content fields `LocalizableString{en,es}` in DynamoDB | Both locales first-class, not an afterthought. |
| Content pipeline | **Next.js admin** + serverless **ElevenLabs TTS** + **AI video/animation** → S3 + DB, gated by a human review step | You author; AI drafts; you approve. |
| UX self-diagnosis | App captures its **own UI frames** (`RenderRepeater`/screenshot) → S3 → **vision-LLM Lambda audit** → in-app "UX Insights" + admin dashboard | Automated "record myself → analyze UX → propose fixes" loop. |

## Mental-health safety (non-negotiable)

Anxiety/panic/crisis content carries real responsibility. The scaffold wires in:
- A prominent **Crisis & Emergency** entry with **localized (en/es, by-country) hotlines**.
- **Panic-attack** tools: box-breathing, 5-4-3-2-1 grounding, "in the moment" emergency protocol.
- A **medical disclaimer** and "if you are in danger, call local emergency services" copy.
- Crisis/panic content is **not paywalled** and is tagged `isCrisis`/`isPanic` in the data model.

> This product provides general wellness support, **not** diagnosis or treatment.
> Confirm any clinical claims and crisis resources with a mental-health professional.

## Quick start (per component)

See each folder's `README`/`Makefile`. In short:
1. `cd app && flutter pub get && flutter run` (needs Flutter SDK; iOS needs Xcode).
2. `cd backend && make apply ENV=dev` (Terraform: AppSync, DynamoDB, S3, Cognito, Lambdas).
3. `cd admin && npm i && npm run dev` (CMS + UX dashboard).
4. `cd scripts && ./seed.sh` (sample courses incl. panic & crisis tracks).

## Roadmap (suggested sequence)

1. Auth + offline content library + a course with an ElevenLabs-narrated audio episode (the vertical slice).
2. Audio + video player, streaks, daily practice.
3. Panic management + crisis support (high priority, safety-critical).
4. RevenueCat subscriptions + entitlement-gating.
5. AI video/animation pipeline.
6. UX self-diagnosis closed loop → first automated feedback.
7. es + polish, store submission (StoreKit/Billing, privacy manifest, crisis disclaimers).
