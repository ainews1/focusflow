import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/shared/services/background_timer_service.dart';

@pragma('vm:entry-point')
void workmanagerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    switch (taskName) {
      case timerCompletionTaskName:
        await _handleTimerCompletion();
        return true;

      case backgroundTimerTaskName:
        await _handlePeriodicTimerCheck();
        return true;

      default:
        return true;
    }
  });
}

Future<void> _handleTimerCompletion() async {
  final plugin = FlutterLocalNotificationsPlugin();

  const androidSettings = AndroidInitializationSettings(
    '@mipmap/ic_launcher',
  );
  const iosSettings = DarwinInitializationSettings();
  const settings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );
  await plugin.initialize(settings: settings);

  final prefs = await SharedPreferences.getInstance();
  final timerTypeIndex = prefs.getInt('timer_type');
  final timerType =
      timerTypeIndex != null && timerTypeIndex < TimerType.values.length
          ? TimerType.values[timerTypeIndex]
          : TimerType.work;

  final title = switch (timerType) {
    TimerType.work => 'Focus session complete!',
    TimerType.shortBreak => 'Short break is over!',
    TimerType.longBreak => 'Long break is over!',
  };

  final body = switch (timerType) {
    TimerType.work => 'Great work! Time for a break.',
    TimerType.shortBreak => 'Ready to focus again?',
    TimerType.longBreak => 'Feeling refreshed? Let\'s get back to it.',
  };

  const androidDetails = AndroidNotificationDetails(
    'pomodoro_channel',
    'Pomodoro Timer',
    channelDescription: 'Notifications for Pomodoro timer events',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
  );
  const notificationDetails = NotificationDetails(
    android: androidDetails,
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    ),
  );

  await plugin.show(
    id: 2,
    title: title,
    body: body,
    notificationDetails: notificationDetails,
  );

  await prefs.setBool('timer_is_running', false);
}

Future<void> _handlePeriodicTimerCheck() async {
  final prefs = await SharedPreferences.getInstance();
  final isRunning = prefs.getBool('timer_is_running') ?? false;
  if (!isRunning) return;

  final remainingSeconds = prefs.getInt('timer_remaining_seconds') ?? 0;
  final backgroundedAtStr = prefs.getString('timer_backgrounded_at');
  if (backgroundedAtStr == null) return;

  final backgroundedAt = DateTime.tryParse(backgroundedAtStr);
  if (backgroundedAt == null) return;

  final elapsed = DateTime.now().difference(backgroundedAt);
  final remaining = Duration(seconds: remainingSeconds) - elapsed;

  if (remaining.isNegative || remaining == Duration.zero) {
    await _handleTimerCompletion();
  }
}
