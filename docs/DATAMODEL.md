# Data model (DynamoDB)

All tables use string partition keys. Bilingual strings are `LocalizableString`.

## content
Partition key `PK = type#<id>` (type ∈ `course | episode | topic | resource`). Common:
```
type, id, title{en,es}, description{en,es}, thumbnailS3Key,
status: draft|generating|review|published|archived,
contentVersion: int, updatedAt: ISO8601,
tags[], localeFallback: "en"
```

### course
```
topicId, durationMin, episodeOrder: [episodeId...],
isFree: bool, requiresEntitlement: "Premium"|null,
isCrisis: bool, isPanic: bool,          # NEVER paywall when true
audience: "adult"|"teen"|"child",
narrationVoiceEn, narrationVoiceEs,      # ElevenLabs voice ids
sceneScript: [...],                      # for video generation
```

### episode
```
courseId, index, durationSec, mediaType: "audio"|"video"|"article"|"interactive",
title, summary, transcript{en,es},
media: { audio: { s3Key, voice, language, durationSec },
         video: { s3Key, posterKey, durationSec, provider } },
isCrisis, isPanic, groundingType: "box-breathing"|"5-4-3-2-1"|...,
free, requiresEntitlement
```

### topic
```
name{en,es}, icon, colorTheme, ordering, parentTopicId?
```

### resource (crisis hotlines / guides)
```
kind: "hotline"|"guide"|"emergency",
countryCode (ISO3166, or "GLOBAL"),
name{en,es}, phone{en,es}, url, hours, notes{en,es},
isEmergency: bool
```

GSIs: `byTopic (topicId, status)`, `byStatus (status, updatedAt)` for the sync cursor.

## progress
PK `userId#episodeId`; GSIs `byUser (userId, updatedAt)`, `byCourse (userId#courseId)`.
```
userId, courseId, episodeId, status: "not_started"|"in_progress"|"completed",
completedAt, lastResumedAt, checkins: [{date, mood, note{en,es}}],
streak: int, totalMinutes, device
```
Streak merges across devices via **max-merge** / `max(completedAt)` — conflict-free.

## entitlement
PK `userId`. Written **only** by `revenuecat_webhook` (and admin override).
```
userId, planId, entitlements: ["Premium"|"PremiumFamily"|"Starter"],
status: "active"|"in_trial"|"past_due"|"expired"|"canceled",
currentPeriodEnd, lastTransaction, updatedAt, store: "app_store"|"play_store"
```
`entitlement_check` Lambda reads this; clients must never derive entitlement locally.

## uxaudit
PK `runId`.
```
runId, userId(optional), locale, device, feature, intent,
framesS3Prefix, capturedAt, status: "queued"|"analyzing"|"done"|"failed",
findings: [{id, severity, category, title, detail, suggestion, target, confidence}],
summary, model, region
```
Frames live in S3 `/frames/uxaudit/<runId>/` and expire per lifecycle rule.
</content>
</result>
