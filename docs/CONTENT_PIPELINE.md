# Content pipeline — author → AI-generate → review → publish → sync

Goal: you **author a little**; AI **drafts a lot** (ElevenLabs voice, AI video/animation);
you **approve**; apps **sync** the published catalog.

## Flow (Step Functions: `content-pipeline`)

```
Admin save (Next.js) ─► DynamoDB item, status=draft ─► EventBridge/S3 trigger
   1. elevenlabs_generate
        - For each episode with mediaType in {audio, video}: synthesize narration
          using narrationVoiceEn / narrationVoiceEs (ElevenLabs TTS /104/text-to-speech),
          write audio to S3 /audio/<course>/<episode>/ and record durationSec, language.
        - idempotent; reuses existing media if already present.
   2. video_generate
        - For mediaType=video (or "with-animation" episodes): render sceneScript via the
          configured provider, upload to S3 /video/.../ with a poster, record durationSec.
        - Skipped for pure-audio episodes.
   3. finalize
        - Upsert episode.media + duration; set course/episode status=review, bump contentVersion.
   4. Human review in Admin
        - Approve -> status=published (bump contentVersion). Reject -> status=draft.
   5. Sync
        - Published items are queryable via AppSync by clients; clients pull new
          contentVersion on next delta sync.
```

## Failure handling
- Each `Lambda` state has **Retry** policy; on ultimate failure `status=stuck` +
  CloudWatch Alarm + notify Admin.
- `finalize` keeps the **previous published version** so a failed/new item never takes
  down existing content (version per item, not all-or-nothing).

## ElevenLabs integration
- `elevenlabs_generate` Lambda: reads episode `transcript{en,es}` + `narrationVoice`,
  calls ElevenLabs `POST /v1/text-to-speech/{voiceId}`, streams binary to S3.
- Secrets in SSM (ElevenLabs API key, S3 creds). Voices chosen per author/course so a
  "Dr. X" track always sounds like the same person, and es episodes can use an
  `es_*` voice.
- Audio format: MP3/AAC, mono, 16/44.1k. Loudness-normalized to -16 LUFS for consistency.

## AI video/animation
- `sceneScript` = ordered scenes (visual description, narration cue, duration).
- Provider is **pluggable** (`video_generate/provider.py`): can wrap an image-gen +
  motion service, a text-to-video model, or hand-authored animation. Output + poster → S3.
- Audio narration from step 1 can be muxed over the video.

## Governance
- Crisis/panic content (`isCrisis`/`isPanic`) is **free + unpaywalled** and gets an
  extra **safety review gate** in Admin before publish.
- All generated audio/video is tagged `aiGenerated: true` (transparency + to flag for
  editorial review of clinical claims).
- Every episode version is retained for rollback.
</content>
</result>
