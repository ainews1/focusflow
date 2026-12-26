import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/core/extensions/date_extensions.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/presentation/ask_agent.dart';
import 'package:focusflow/features/pomodoro/presentation/states/pomodoro_state.dart';
import 'package:focusflow/features/pomodoro/presentation/viewmodels/pomodoro_viewmodel.dart';

/// Greeting plus the two things most days start with: focus and a plan.
class TodayHeader extends ConsumerWidget {
  const TodayHeader({super.key});

  static String _greeting(AppLocalizations l10n, int hour) {
    if (hour < 5) return l10n.greetingNight;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final timer = ref.watch(pomodoroViewModelProvider);

    final (focusTitle, focusSubtitle) = switch (timer) {
      PomodoroRunning(:final remaining) => (
          remaining.formatted,
          l10n.focusing,
        ),
      PomodoroPaused(:final remaining) => (
          remaining.formatted,
          l10n.paused,
        ),
      PomodoroBreakTime(:final remaining) => (
          remaining.formatted,
          l10n.breakLabel,
        ),
      PomodoroIdle(:final config, :final stats) => (
          l10n.startFocus,
          stats.todaySessions > 0
              ? l10n.doneToday(stats.todaySessions)
              : l10n.minutesShort(config.workDuration.inMinutes),
        ),
      PomodoroCompleted() => (l10n.statusDone, l10n.niceWork),
    };

    final focus = _ActionTile(
      icon: Icons.timer_outlined,
      color: scheme.secondary,
      title: focusTitle,
      subtitle: focusSubtitle,
      onTap: () => context.go(AppRoutes.pomodoro),
    );
    final plan = _ActionTile(
      icon: Icons.auto_awesome,
      color: scheme.primary,
      title: l10n.planMyDay,
      subtitle: l10n.planMyDaySubtitle,
      onTap: () => askAgent(context, ref, l10n.planMyDayPrompt),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_greeting(l10n, now.hour),
              style: theme.textTheme.headlineMedium),
          Text(
            DateFormat.MMMMEEEEd(context.dateLocale).format(now),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: focus),
                const SizedBox(width: 12),
                Expanded(child: plan),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.18),
                color.withValues(alpha: 0.02),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
