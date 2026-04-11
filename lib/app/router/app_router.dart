import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:focusflow/app/router/app_shell.dart';
import 'package:focusflow/features/task/presentation/pages/task_list_page.dart';
import 'package:focusflow/features/task/presentation/pages/task_detail_page.dart';
import 'package:focusflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:focusflow/features/pomodoro/presentation/pages/pomodoro_page.dart';
import 'package:focusflow/features/agent_chat/presentation/pages/chat_page.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const tasks = '/tasks';
  static const taskDetail = '/tasks/:id';
  static const calendar = '/calendar';
  static const pomodoro = '/pomodoro';
  static const chat = '/chat';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.tasks,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.tasks,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TaskListPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.calendar,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CalendarPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.pomodoro,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PomodoroPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.chat,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ChatPage(),
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.taskDetail,
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          return TaskDetailPage(taskId: taskId);
        },
      ),
    ],
  );
}
