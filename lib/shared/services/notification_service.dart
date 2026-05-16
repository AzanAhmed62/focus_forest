
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true);
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));
  }

  Future<void> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  Future<void> showSessionCompleteNotification({required int pointsEarned}) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails('session_complete','Session Complete',
        channelDescription:'Focus session notifications',importance:Importance.high,priority:Priority.high),
      iOS: DarwinNotificationDetails());
    await _plugin.show(1,'🎉 Session Complete!','Amazing work! You earned $pointsEarned points.',details);
  }

  Future<void> showStreakDangerNotification(int streak) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails('streak_danger','Streak Alert',
        channelDescription:'Streak risk alerts',importance:Importance.high,priority:Priority.high),
      iOS: DarwinNotificationDetails());
    await _plugin.show(2,"🔥 Don't break your streak!",
        'You\'re on a $streak-day streak. Start a session today!', details);
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
