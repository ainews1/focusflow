import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:workmanager/workmanager.dart';

import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/shared/services/notification_service.dart';
import 'package:focusflow/shared/services/timer_snapshot.dart';
import 'package:focusflow/shared/services/timer_state_persistence.dart';

/// Unique task name for the workmanager periodic check.
const backgroundTimerTaskName = 'com.focusflow.backgroundTimerCheck';

/// Unique task name for a one-shot completion notification.
const timerCompletionTaskName = 'com.focusflow.timerCompletion';

@lazySingleton
class BackgroundTimerService {
  BackgroundTimerService(
    this._persistence,
    this._notificationService,
  );

  final TimerStatePersistence _persistence;
  final NotificationService _notificationService;

  Future<void> initialise() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  Future<void> onAppBackgrounded({
    required TimerType timerType,
    required Duration remaining,
    required int currentSession,
    required int totalSessions,
    String? selectedTaskId,
  }) async {
    final now = DateTime.now();

    final snapshot = TimerSnapshot(
      isRunning: true,
      timerType: timerType,
      remainingDuration: remaining,
      backgroundedAt: now,
      currentSession: currentSession,
      totalSessions: totalSessions,
      selectedTaskId: selectedTaskId,
    );

    await _persistence.save(snapshot);

    await Workmanager().registerOneOffTask(
      timerCompletionTaskName,
      timerCompletionTaskName,
      initialDelay: remaining,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.notRequired,
      ),
    );

    await _scheduleCompletionNotification(
      completionTime: now.add(remaining),
      timerType: timerType,
    );
  }

  Future<void> onAppBackgroundedIdle() async {
    await _persistence.clear();
    await Workmanager().cancelByUniqueName(timerCompletionTaskName);
    await _notificationService.cancelTimerNotification();
  }

  Future<TimerSnapshot?> onAppForegrounded() async {
    final snapshot = _persistence.restore();
    if (snapshot == null) return null;

    await Workmanager().cancelByUniqueName(timerCompletionTaskName);
    await _cancelScheduledNotification();

    if (!snapshot.isRunning) {
      await _persistence.clear();
      return snapshot;
    }

    final elapsed = DateTime.now().difference(snapshot.backgroundedAt);
    final adjustedRemaining = snapshot.remainingDuration - elapsed;

    final adjusted = snapshot.copyWith(
      remainingDuration:
          adjustedRemaining.isNegative ? Duration.zero : adjustedRemaining,
    );

    await _persistence.clear();
    return adjusted;
  }

  Future<void> _scheduleCompletionNotification({
    required DateTime completionTime,
    required TimerType timerType,
  }) async {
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

    final plugin = FlutterLocalNotificationsPlugin();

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
  }

  Future<void> _cancelScheduledNotification() async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.cancel(id: 2);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == timerCompletionTaskName) {
      await _fireCompletionNotification();
    }
    return true;
  });
}

Future<void> _fireCompletionNotification() async {
  final plugin = FlutterLocalNotificationsPlugin();

  const androidSettings = AndroidInitializationSettings(
    '@mipmap/ic_launcher',
  );
  const settings = InitializationSettings(android: androidSettings);
  await plugin.initialize(settings: settings);

  const androidDetails = AndroidNotificationDetails(
    'pomodoro_channel',
    'Pomodoro Timer',
    channelDescription: 'Notifications for Pomodoro timer events',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
  );
  const notificationDetails = NotificationDetails(android: androidDetails);

  await plugin.show(
    id: 2,
    title: 'Timer complete!',
    body: 'Your Pomodoro session has finished.',
    notificationDetails: notificationDetails,
  );
}
