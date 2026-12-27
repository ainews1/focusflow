import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';

/// Tells the user a timer has ended, even when the app is closed.
final timerAlarmProvider = Provider<TimerAlarm>((ref) => TimerAlarm());

class TimerAlarm {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  Future<void> _queue = Future.value();

  /// Desktop has no scheduled notifications here; the beep covers it.
  bool get _supported => Platform.isAndroid || Platform.isIOS;

  /// Hands the alert to the system, which shows it at [endsAt].
  Future<void> schedule(TimerType type, DateTime endsAt) => _enqueue(() async {
        final l10n = currentL10n;
        final details = NotificationDetails(
          android: AndroidNotificationDetails(
            'timer_end',
            l10n.navFocus,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
          ),
          iOS: const DarwinNotificationDetails(),
        );
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await android?.requestNotificationsPermission();
        final exact = await android?.canScheduleExactNotifications() ?? true;

        await _plugin.zonedSchedule(
          id: _id(type),
          title: type == TimerType.work
              ? l10n.timerFocusDone
              : l10n.timerBreakDone,
          scheduledDate: tz.TZDateTime.from(endsAt, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      });

  /// For a timer the user stopped. Also clears alerts already on screen.
  Future<void> cancel() => _enqueue(() async {
        for (final type in TimerType.values) {
          await _plugin.cancel(id: _id(type));
        }
      });

  // One id per type, so starting a break keeps the "focus done" alert.
  int _id(TimerType type) => 10 + type.index;

  // One at a time: a quick start-pause must not leave an alert behind.
  Future<void> _enqueue(Future<void> Function() action) {
    if (!_supported) return Future.value();
    return _queue = _queue.then((_) async {
      try {
        await (_ready ??= _init());
        await action();
      } catch (e) {
        // A missing alert must not break the timer.
        debugPrint('Timer alarm failed: $e');
      }
    });
  }

  Future<void> _init() => _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_timer'),
          iOS: DarwinInitializationSettings(),
        ),
      );
}
