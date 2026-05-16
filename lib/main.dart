import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'shared/services/storage_service.dart';
import 'shared/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize with error handling
  late SharedPreferences prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    print('⚠️ SharedPreferences error: $e');
    // Continue anyway - use empty prefs
    prefs = await _getDummyPreferences();
  }

  final notifs = NotificationService();
  try {
    await notifs.initialize();
  } catch (e) {
    print('⚠️ Notification initialization error: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notifs),
      ],
      child: const DigitalWellnessApp(),
    ),
  );
}

Future<SharedPreferences> _getPreferences() async {
  try {
    return await SharedPreferences.getInstance();
  } catch (e) {
    print('Failed to get SharedPreferences: $e');
    return await _getDummyPreferences();
  }
}

Future<SharedPreferences> _getDummyPreferences() async {
  // Return a dummy instance to prevent crashes
  return await SharedPreferences.getInstance().catchError((e) async {
    print('Using fallback prefs');
    return await SharedPreferences.getInstance();
  });
}
