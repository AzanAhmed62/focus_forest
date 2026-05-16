import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/router/app_router.dart';
import 'shared/providers/shop_provider.dart';
import 'shared/widgets/badge_unlock_overlay.dart';

class DigitalWellnessApp extends ConsumerWidget {
  const DigitalWellnessApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    try {
      final router = ref.watch(appRouterProvider);
      final activeTheme = ref.watch(activeThemeProvider);
      final base = GoogleFonts.poppinsTextTheme();
      return BadgeUnlockListener(
        child: MaterialApp.router(
          title: 'Focus Forest',
          theme: activeTheme.buildLightTheme(base),
          darkTheme: activeTheme.buildDarkTheme(base),
          themeMode: ThemeMode.system,
          routerConfig: router,
          debugShowCheckedModeBanner: false,
        ),
      );
    } catch (e) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.red[700],
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.white),
                const SizedBox(height: 20),
                const Text(
                  'Error',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    '$e',
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
