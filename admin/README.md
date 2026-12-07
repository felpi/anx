# Sereno admin (Next.js).

Author courses/episodes, trigger AI content generation (ElevenLabs voice + AI video/animation),
gate crisis/panic saves through a safety review, and view the UX self-diagnosis findings
that the app generates from its own captured screens.

```
npm i
npm run dev   # http://localhost:3000
```

## Layout
- `app/page.tsx` — dashboard: content in pipeline + top UX fixes (frequency×severity).
- `app/courses/[id]/page.tsx` — episode editor: bilingual fields, ElevenLabs voice
  pick per author, AI video scene script, crisis/panic safety gate.
- `lib/content-types.ts` — shared content types (LocalizableString{en,es}).
- `lib/api.ts` — AppSync mutations + pipeline trigger + safety-review helper.

## Content status
`draft -> generating -> review -> published -> archived`. The AppSync subscription
publishes to clients when a `contentVersion` bumps; the client delta-syncs.

## Safety
A `crisis` or `panic` episode **must** pass a safety review before publish
(asserted in `lib/api.ts` `safetyReview`). Crisis content is never paywalled.
