import 'package:flutter/material.dart';

/// A string that exists in two locales with a fallback. Mirrors the `LocalizableString`
/// shape stored in DynamoDB and used by the Admin CMS so content syncs 1:1.
class LocalizableString {
  final String? en;
  final String? es;
  const LocalizableString({this.en, this.es});

  /// Resolve for an active [locale], falling back to [fallback] then the first present.
  String resolve(Locale locale, {String fallback = 'en'}) {
    final lang = locale.languageCode;
    if (lang == 'es') return es ?? en ?? '';
    if (lang == 'en') return en ?? es ?? '';
    return en ?? es ?? '';
  }
}

enum MediaType { audio, video, article, interactive }

enum EpisodeStatus { notStarted, inProgress, completed }
enum ContentStatus { draft, generating, review, published, archived }
enum CrisisType { hotline, guide, emergency }

/// A multi-session program. Example: "Managing Panic Attacks", "Crisis Support Now".
class Course {
  final String id;
  final String topId;
  final LocalizableString title;
  final LocalizableString description;
  final int durationMin;
  final List<LocalizableString> tags;
  final bool isFree;
  final String? requiresEntitlement; // "Premium" | "Starter" | null
  final bool isCrisis;
  final bool isPanic;
  final int contentVersion;
  final String thumbnailS3Key;

  const Course({
    required this.id,
    required this.topId,
    required this.title,
    required this.description,
    required this.durationMin,
    this.tags = const [],
    this.isFree = false,
    this.requiresEntitlement,
    this.isCrisis = false,
    this.isPanic = false,
    this.contentVersion = 1,
    this.thumbnailS3Key = '',
  });
}

/// One unit inside a course. audio (ElevenLabs narration), video (AI-generated),
/// article, or interactive (breathing grounder, etc).
class Episode {
  final String id;
  final String courseId;
  final int index;
  final MediaType mediaType;
  final LocalizableString title;
  final LocalizableString summary;
  final double durationSec;
  final String? audioS3Key;
  final String? videoS3Key;
  final String? videoPosterS3Key;
  final LocalizableString? transcript;
  final bool isCrisis;
  final bool isPanic;
  final String? groundingType; // "box-breathing" | "5-4-3-2-1" | ...
  final bool free;
  final String? requiresEntitlement;

  const Episode({
    required this.id,
    required this.courseId,
    required this.index,
    required this.mediaType,
    required this.title,
    required this.summary,
    required this.durationSec,
    this.audioS3Key,
    this.videoS3Key,
    this.videoPosterS3Key,
    this.transcript,
    this.isCrisis = false,
    this.isPanic = false,
    this.groundingType,
    this.free = false,
    this.requiresEntitlement,
  });

  /// Crisis + panic content and `free` episodes are never paywalled.
  bool isGated(this Entitlements e) =>
      !free && !isCrisis && !isPanic && (requiresEntitlement != null);
}

/// Local user entitlements, sourced ONLY from the server (entitlement_check), never
/// derived from the store SDK client-side.
class Entitlements {
  final Set<String> names;       // {"Premium","Starter"}
  final bool hasActiveTrial;
  const Entitlements({this.names = const {}, this.hasActiveTrial = false});

  bool has(String? required) =>
      required == null || names.contains(required) || hasActiveTrial;
}

/// Crisis resource — hotline/guide/emergency, localized per country + language.
class CrisisResource {
  final String id;
  final CrisisType type;
  final String countryCode; // ISO3166-1 (e.g. "ES","US","MX") or "GLOBAL"
  final LocalizableString name;
  final LocalizableString phone;
  final String? url;
  final String? hours;
  final bool isEmergency;
  final LocalizableString? notes;

  const CrisisResource({
    required this.id,
    required this.type,
    required this.countryCode,
    required this.name,
    required this.phone,
    this.url,
    this.hours,
    this.isEmergency = false,
    this.notes,
  });
}
