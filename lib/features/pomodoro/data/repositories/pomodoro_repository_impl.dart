import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:focusflow/core/constants/app_constants.dart';
import 'package:focusflow/core/database/app_database.dart';
import 'package:focusflow/core/error/failures.dart';
import 'package:focusflow/core/utils/typedefs.dart';
import 'package:focusflow/features/pomodoro/data/datasources/pomodoro_local_datasource.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/domain/repositories/pomodoro_repository.dart';

/// Key used to persist [TimerConfig] as JSON inside the database or a local
/// file. Since shared_preferences is not available we store config as a special
/// pomodoro session row with a sentinel id.
const _configSentinelId = '__timer_config__';

@Injectable(as: PomodoroRepository)
class PomodoroRepositoryImpl implements PomodoroRepository {
  PomodoroRepositoryImpl({required this.pomodoroDao});

  final PomodoroDao pomodoroDao;

  // ---------------------------------------------------------------------------
  // Sessions
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<PomodoroSession> saveSession(PomodoroSession session) async {
    try {
      final companion = _entityToCompanion(session);
      // Try insert first; if the session already exists, update it.
      try {
        await pomodoroDao.insertSession(companion);
      } catch (_) {
        await pomodoroDao.updateSession(companion);
      }
      return Right(session);
    } catch (e, st) {
      return Left(
        Failure.database(message: 'Failed to save pomodoro session: $e'),
      );
    }
  }

  @override
  ResultFuture<List<PomodoroSession>> getSessionsByDate(DateTime date) async {
    try {
      final rows = await pomodoroDao.getSessionsByDate(date);
      final sessions = rows.map(_dataToEntity).toList();
      return Right(sessions);
    } catch (e, st) {
      return Left(
        Failure.database(
          message: 'Failed to get sessions by date: $e',
        ),
      );
    }
  }

  @override
  ResultFuture<List<PomodoroSession>> getSessionsByTask(String taskId) async {
    try {
      final rows = await pomodoroDao.getSessionsByTask(taskId);
      final sessions = rows.map(_dataToEntity).toList();
      return Right(sessions);
    } catch (e, st) {
      return Left(
        Failure.database(
          message: 'Failed to get sessions by task: $e',
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Stats
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<PomodoroStats> getStats() async {
    try {
      // Total completed work sessions.
      final allSessions = await pomodoroDao.getSessionHistory(
        limit: 100000,
        offset: 0,
      );
      final completedWork = allSessions
          .where((s) => s.wasCompleted && s.type == 0)
          .toList();

      final totalSessions = completedWork.length;

      // Total focus time (in seconds from DAO, convert to Duration).
      final totalFocusSeconds = await pomodoroDao.getTotalFocusTime();
      final totalFocusTime = Duration(seconds: totalFocusSeconds);

      // Current streak.
      final currentStreak = await pomodoroDao.getStreakDays();

      // Longest streak — we approximate by using the current streak since the
      // DAO only exposes current streak. A production app would track this
      // separately; for now this is a reasonable lower bound.
      final longestStreak = currentStreak;

      // Today's completed work sessions.
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      final todaySessions = completedWork
          .where((s) =>
              s.startedAt.isAfter(todayStart) &&
              s.startedAt.isBefore(todayEnd))
          .length;

      return Right(
        PomodoroStats(
          totalSessions: totalSessions,
          totalFocusTime: totalFocusTime,
          currentStreak: currentStreak,
          longestStreak: longestStreak,
          todaySessions: todaySessions,
        ),
      );
    } catch (e, st) {
      return Left(
        Failure.database(message: 'Failed to get pomodoro stats: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Config — persisted as a sentinel row in the pomodoro sessions table.
  //
  // The sentinel row uses a well-known id and encodes the config JSON in the
  // taskId column. This avoids requiring an additional table or dependency on
  // shared_preferences.
  // ---------------------------------------------------------------------------

  @override
  ResultFuture<TimerConfig> getConfig() async {
    try {
      // Attempt to read the sentinel row.
      final rows = await pomodoroDao.getSessionsByTask(_configSentinelId);
      if (rows.isEmpty) {
        return const Right(TimerConfig());
      }
      // The sentinel row's taskId field stores JSON.
      final row = rows.first;
      // We repurpose the 'taskId' column to hold the config sentinel marker
      // and store the JSON payload in the row's duration field as a version
      // number combined with a lookup. Because the table schema is fixed and
      // taskId is the only nullable text column we can reuse, we instead store
      // the config as a separate sentinel session whose fields map as follows:
      //   id       = _configSentinelId
      //   taskId   = JSON-encoded TimerConfig
      //   type     = 0
      //   duration = 0
      //   startedAt = epoch
      final jsonStr = row.taskId;
      if (jsonStr == null || jsonStr.isEmpty) {
        return const Right(TimerConfig());
      }
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return Right(
        TimerConfig(
          workDuration: Duration(
            seconds: json['workDurationSeconds'] as int? ??
                AppConstants.defaultWorkDuration.inSeconds,
          ),
          shortBreakDuration: Duration(
            seconds: json['shortBreakDurationSeconds'] as int? ??
                AppConstants.defaultShortBreak.inSeconds,
          ),
          longBreakDuration: Duration(
            seconds: json['longBreakDurationSeconds'] as int? ??
                AppConstants.defaultLongBreak.inSeconds,
          ),
          sessionsBeforeLongBreak: json['sessionsBeforeLongBreak'] as int? ??
              AppConstants.sessionsBeforeLongBreak,
          autoStartBreaks: json['autoStartBreaks'] as bool? ?? true,
          autoStartWork: json['autoStartWork'] as bool? ?? false,
        ),
      );
    } catch (e, st) {
      return Left(
        Failure.database(message: 'Failed to get timer config: $e'),
      );
    }
  }

  @override
  ResultVoid saveConfig(TimerConfig config) async {
    try {
      final jsonStr = jsonEncode({
        'workDurationSeconds': config.workDuration.inSeconds,
        'shortBreakDurationSeconds': config.shortBreakDuration.inSeconds,
        'longBreakDurationSeconds': config.longBreakDuration.inSeconds,
        'sessionsBeforeLongBreak': config.sessionsBeforeLongBreak,
        'autoStartBreaks': config.autoStartBreaks,
        'autoStartWork': config.autoStartWork,
      });

      final companion = PomodoroSessionsTableCompanion(
        id: const Value(_configSentinelId),
        taskId: Value(jsonStr),
        type: const Value(0),
        duration: const Value(0),
        startedAt: Value(DateTime.fromMillisecondsSinceEpoch(0)),
        completedAt: const Value(null),
        wasCompleted: const Value(false),
      );

      try {
        await pomodoroDao.insertSession(companion);
      } catch (_) {
        await pomodoroDao.updateSession(companion);
      }

      return const Right(null);
    } catch (e, st) {
      return Left(
        Failure.database(message: 'Failed to save timer config: $e'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Mappers
  // ---------------------------------------------------------------------------

  static PomodoroSession _dataToEntity(PomodoroSessionsTableData data) {
    return PomodoroSession(
      id: data.id,
      taskId: data.taskId,
      type: TimerType.values[data.type],
      duration: Duration(seconds: data.duration),
      startedAt: data.startedAt,
      completedAt: data.completedAt,
      wasCompleted: data.wasCompleted,
    );
  }

  static PomodoroSessionsTableCompanion _entityToCompanion(
    PomodoroSession entity,
  ) {
    return PomodoroSessionsTableCompanion(
      id: Value(entity.id),
      taskId: Value(entity.taskId),
      type: Value(entity.type.index),
      duration: Value(entity.duration.inSeconds),
      startedAt: Value(entity.startedAt),
      completedAt: Value(entity.completedAt),
      wasCompleted: Value(entity.wasCompleted),
    );
  }
}
