import 'package:isar/isar.dart';
import 'package:flutter/foundation.dart';
import 'package:sereno/core/models.dart';

part 'offline_db.g.dart';

/// Offline-first cache: content catalog, user progress, streaks, and the latest
/// entitlements snapshot. Delta-synced from the backend.
@UseIsar
abstract class OfflineDb {
  static OfflineDb? instance;

  late final Isar _db;
  Future<void> open() async {
    final p = await _dbInitPath();
    _db = await Isar.open(
      dbPath: p,
      name: 'sereno',
      schemas: schemas,
      logQueries: kDebugMode,
    );
    instance = this;
  }
}

@Collection()
class CourseObj {
  @Id()
  late String id;
  late int topicId;
  late String titleEs;
  late String titleEn;
  @UseEnum(enumType: ContentStatus)
  ContentStatus status = ContentStatus.published;
  late int contentVersion;
  late bool isCrisis;
  late bool isPanic;
  late String requiresEntitlement; // '' means none
}

@Collection()
class EpisodeObj {
  @Id()
  late String id;
  late String courseId;
  late int index;
  @UseEnum(enumType: MediaType)
  MediaType mediaType = MediaType.audio;
  late String title;
  late double durationSec;
  late bool isCrisis;
  late bool isPanic;
  late String audioS3Key;
  late String videoS3Key;
  late String requiresEntitlement; // '' means none
}

@Collection()
class ProgressObj {
  @Id()
  late String userIdEpisodeId; // PK = userId#episodeId
  late String userId;
  late String courseId;
  @UseEnum(enumType: EpisodeStatus)
  EpisodeStatus status = EpisodeStatus.notStarted;
  @Index()
  DateTime? completedAt;
  int streak = 0;
  int totalMinutes = 0;
}

/// Sync layer: pull published deltas from AppSync -> upsert into Isar; flush queued
/// progress writes back when online. Streak/minutes merge cross-device via max.
class SyncService {
  Future<void> pull() async {}
  Future<void> flushWrites() async {}
}
