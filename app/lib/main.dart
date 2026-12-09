import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sereno/app/app.dart';
import 'package:sereno/core/config/app_config.dart';
Future<void> main() async {
  // Offline-first: open the local store before the UI so first-run is instant.
  WidgetsFlutterBinding.ensureInitialized();
  // await OfflineDb.open();
  runApp(
    // Riverpod wraps the app; the real app passes a configured ProviderContainer
    // and initial locale/locale-resolver after Cognito + RevenueCat init.
    const ProviderScope(
      child: SerenoApp(),
    ),
  );
}
/// Entry widget. Holds locale handling in one place; the real generated
/// AppLocalizations is wired when flutter_gen is enabled.
class SerenoApp extends StatelessWidget {
  const SerenoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sereno',
      theme: SerenoTheme.light,
      darkTheme: SerenoTheme.dark,
      themeMode: ThemeMode.system,
      supportedLocales: AppConfig.supportedLocales,
      locale: AppConfig.defaultLocale,
      routerConfig: SerenoRouter.root(),
    );
  }
}
