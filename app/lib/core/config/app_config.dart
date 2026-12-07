import 'package:flutter/material.dart';

/// Environment-configured at build (local | dev | prod). Values come from a generated
/// `secret.g.dart` (kept out of source) — never hardcode secrets in the client.
class AppConfig {
  // From build flavour (local/dev/prod). Never commit a populated secret.g.dart
  static String get appSyncApiUrl => const String.fromEnvironment(
      'APPSYNC_API_URL',
      defaultValue: 'https://example.appsync-api.example.com/graphql');
  static String get appSyncApiId =>
      const String.fromEnvironment('APPSYNC_API_ID', defaultValue: 'x');

  static String get revenueCatApiKey =>
      const String.fromEnvironment('REVENUECAT_API_KEY', defaultValue: 'app_exampleKey');

  static String get s3Region => 'us-east-1';
  static String get contentBucket => 'sereno-content-media';
  static String get uxauditFramesPrefix => 'frames/uxaudit/';

  // Supported UI locales; device locale is used when available.
  static const List<Locale> supportedLocales = [Locale('en'), Locale('es')];
  static Locale get defaultLocale => const Locale('en');
}
