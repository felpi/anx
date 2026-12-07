import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sereno/app/app.dart';
import 'package:sereno/core/config/app_config.dart';

Future<void> main() async {
  // Offline-first: open the local store before the UI so first-run is instant.
  WidgetsFlutterBinding.ensureInitialized();
  // await OfflineDb().open();
  // final rc = await Purchases.initConfiguration(AppConfig.revenueCatApiKey);
  runApp(
    UncontrolledProviderScope(
      providerContainer: ProviderContainer(),
      child: SerenoApp(),
      locale: AppConfig.defaultLocale,
      supportedLocales: AppConfig.supportedLocales,
    ),
  );
}

// Local wrapper so locale handling stays in one place before the real generated
// AppLocalizations is wired by flutter_gen.
class SerenoApp extends StatelessWidget {
  const SerenoApp(
      {super.key,
      required this.providerContainer,
      required this.locale,
      required this.supportedLocales});

  final ProviderContainer providerContainer;
  final Locale locale;
  final List<Locale> supportedLocales;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sereno',
      theme: SerenoTheme.light,
      darkTheme: SerenoTheme.dark,
      themeMode: ThemeMode.system,
      supportedLocales: supportedLocales,
      locale: locale,
      routerConfig: SerenoRouter.root(),
    );
  }
}
