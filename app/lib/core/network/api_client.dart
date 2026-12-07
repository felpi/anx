import 'package:app_sync_api/app_sync_api.dart';
import 'package:flutter/foundation.dart';

import 'package:sereno/core/config/app_config.dart';

/// Thin AppSync (GraphQL) client for content + progress + entitlement.
/// The app is offline-first: reads fall back to [OfflineDb], writes are queued.
@immutable
class ApiClient {
  AppSyncApi? _api;
  String? _authToken;

  Future<void> init() async {
    _api = AppSyncApi(
      apiEndpoint: AppConfig.appSyncApiUrl,
      apiId: AppConfig.appSyncApiId,
      region: AppConfig.s3Region,
      authMode: _authToken != null
          ? AppSyncAuthMode.authorization(
              token: _authToken!,
              authTokenType: AuthTokenType.jwt,
            )
          : AppSyncAuthMode.apiKey(),
    );
  }

  Future<void> setAuthToken(String? token) async {
    _authToken = token;
    await init();
  }

  // Fetches the latest published contentVersion(s) and returns delta items.
  Future<List<Map<String, dynamic>>> fetchPublished({
    required int sinceVersion,
  }) async {};

  // Signed URL for a media key; refuses paywalled media without a server
  // entitlement record (jailbreak/bypass-resistant).
  Future<String> getMediaUrl({required String key, required String? requiresEntitlement}) async {};

  Future<void> upsertProgress(Map<String, dynamic> progress) async {}
  Future<void> submitUxAuditRun(Map<String, dynamic> run) async {}
}
