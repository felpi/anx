# Sereno app (Flutter, Android + iOS)

Headspace-style mental-health companion. Offline-first content cache, bilingual
(en/es), RevenueCat subscriptions, ElevenLabs-narrated audio + AI video, panic/crisis
surfaces, and an in-app UX self-diagnosis panel.

## Quick start
1. Install Flutter (stable). `flutter doctor`.
2. `cd app && flutter pub get`.
3. `flutter run` on device/emulator (iOS needs Xcode + a signing profile).
4. Content syncs from AppSync; local `Isar` store keeps you working offline.
   Panic + crisis content is always available without a connection or subscription.

## Notes
- Secrets live in `secret.g.dart` (generated, git-ignored). Configure from
  `backend/cognito/app-config.json` via build flavours.
- Subscriptions are validated **server-side** (entitlement_check); the client never
  grants itself access. Crisis/panic content is never paywalled.
- UX self-diagnosis is opt-in and captured only when you opt in; frames are anonymized.
  See `docs/UX_SELF_DIAGNOSIS.md`.
