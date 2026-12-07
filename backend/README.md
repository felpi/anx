# Sereno backend

Custom AWS stack: AppSync (GraphQL content API) + DynamoDB (content, progress,
entitlement, uxaudit) + S3 (ElevenLabs audio, AI video, UX frames) + Cognito (auth)
+ Lambdas (content pipeline via Step Functions, entitlement_check, uxaudit vision
audit, RevenueCat webhook).

## Quick start
- `make apply ENV=dev` — create per-env infra.
- `make secrets` — set SSM secure params (ElevenLabs key, vision-LLM key, RevenueCat webhook secret).
- `make zip` — package each Lambda handler into `handler.zip`.
- `make lint` — terraform fmt + validate.
- `cd .. && python -m pytest` (optional) — run lambda unit tests.
- `cd ../scripts && ENV=dev ./seed.sh` — load sample content (panic + crisis tracks).

## Safety
Crisis/panic content is **never billed** (asserted in `seed.sh` and in the AppSync
resolver for `course`/`episode` writes). The webhook is the only author of the
`entitlement` table; the client never grants itself access.

## Layout
- `terraform/` infrastructure per env
- `lambda/<name>/` one handler per stage: `content-pipeline/elevenlabs_generate`,
  `content-pipeline/video_generate`, `uxaudit_analyze`, `revenuecat_webhook`,
  `entitlement_check`
- `lambda/lambda-shared/common.py` imports shared into every handler via the same
  deployment directory (zip with handler + common.py).
- `appsync/schema.graphql` GraphQL schema (content + progress + server-only
  entitlement + uxaudit queries).
- `dynamodb/tables.json` table + GSI design; `dynamodb/seed.json` sample content.
- `s3/bucket-policy.json` least-privilege + HTTPS + UX-frame expiry.
- `cognito/app-config.json` client config per env (no secrets).
- `revenuecat_webhook/plans.json` single source of truth for plan SKUs.

## UX audit
The `uxaudit_analyze` Lambda receives `UxAuditRun` from the client via AppSync
`submitUxAuditRun`, reads frames + journey context from S3, runs a fixed rubric with
a multimodal model, and writes prioritized `findings[] + summary` back to the
`uxaudit` table. The app reads these in its "UX Insights" panel; the Admin shows
the aggregate "top fixes" backlog. See `docs/UX_SELF_DIAGNOSIS.md`.
