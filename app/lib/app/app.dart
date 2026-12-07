import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:sereno/features/home/home_page.dart';
import 'package:sereno/features/courses/courses_page.dart';
import 'package:sereno/features/panic/panic_emergency_page.dart';
import 'package:sereno/features/subscription/subscription_page.dart';

/// Calming, high-contrast theme. Crisis/emergency surfaces use an urgent-but-not-
/// alarming accent so "in-the-moment" actions are reachable in <=2 taps.
class SerenoTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3FA0B0), // calming teal
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3FA0B0),
          brightness: Brightness.dark,
        ),
      );
}

class SerenoRouter {
  static GoRouter root() {
    return GoRouter(
      initialLocation: '/home',
      routes: [
        ShellRouter(
          builder: (context, state, shell) => const _ShellScaffold(),
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomePage()),
            GoRoute(path: '/courses', builder: (_, __) => const CoursesPage()),
            GoRoute(path: '/emergency', builder: (_, __) => const PanicEmergencyPage()),
            GoRoute(path: '/account', builder: (_, __) => const SubscriptionPage()),
          ],
        ),
      ],
    );
  }
}

/// Bottom-nav shell. Emergency is a dedicated tab so panic help is always 1 tap away.
class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: const Placeholder(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.explore), label: 'Practice'),
            // Emergency is deliberately prominent and color-accented.
            NavigationDestination(icon: Icon(Icons.favorite), label: 'Emergency'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
          ],
          onDestinationSelected: (i) {
            context.go(['/home', '/courses', '/emergency', '/account'][i]);
          },
        ),
      );
}
