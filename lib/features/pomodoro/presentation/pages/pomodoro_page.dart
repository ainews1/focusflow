import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/core/constants/app_constants.dart';
import 'package:focusflow/core/extensions/date_extensions.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/pomodoro/domain/entities/pomodoro_entity.dart';
import 'package:focusflow/features/pomodoro/presentation/states/pomodoro_state.dart';
import 'package:focusflow/features/pomodoro/presentation/viewmodels/pomodoro_viewmodel.dart';
import 'package:focusflow/features/pomodoro/presentation/widgets/circular_timer.dart';
import 'package:focusflow/features/pomodoro/presentation/widgets/session_progress.dart';

class PomodoroPage extends ConsumerWidget {
  const PomodoroPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pomodoroViewModelProvider);
    final viewModel = ref.read(pomodoroViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navFocus),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showConfigSheet(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),

                  // Circular timer.
                  _buildTimer(state, theme),

                  const SizedBox(height: 24),

                  // Session progress dots.
                  _buildSessionProgress(state),

                  const SizedBox(height: 32),

                  // Control buttons.
                  _buildControls(state, viewModel, context.l10n),

                  const SizedBox(height: 32),

                  // Selected task.
                  _buildTaskSelector(state, theme, context.l10n),

                  const SizedBox(height: 32),

                  // Today's stats.
                  _buildStats(state, theme, context.l10n),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimer(PomodoroState state, ThemeData theme) {
    return switch (state) {
      PomodoroRunning(:final remaining, :final total, :final type) =>
        CircularTimer(remaining: remaining, total: total, type: type),
      PomodoroPaused(:final remaining, :final total, :final type) =>
        CircularTimer(remaining: remaining, total: total, type: type),
      PomodoroBreakTime(:final remaining, :final total, :final type) =>
        CircularTimer(remaining: remaining, total: total, type: type),
      PomodoroIdle(:final config) => CircularTimer(
          remaining: config.workDuration,
          total: config.workDuration,
          type: TimerType.work,
        ),
      PomodoroCompleted() => CircularTimer(
          remaining: Duration.zero,
          total: const Duration(minutes: 25),
          type: TimerType.work,
        ),
    };
  }

  Widget _buildSessionProgress(PomodoroState state) {
    return switch (state) {
      PomodoroRunning(
        :final currentSession,
        :final totalSessions,
      ) =>
        SessionProgress(
          totalSessions: totalSessions,
          completedSessions: currentSession - 1,
          currentSession: currentSession,
        ),
      _ => SessionProgress(
          totalSessions: AppConstants.sessionsBeforeLongBreak,
          completedSessions: 0,
          currentSession: 0,
        ),
    };
  }

  Widget _buildControls(
    PomodoroState state,
    PomodoroViewModel viewModel,
    AppLocalizations l10n,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: switch (state) {
        PomodoroIdle() => [
            FilledButton.icon(
              onPressed: viewModel.start,
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.pomodoroStart),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        PomodoroRunning() => [
            IconButton.outlined(
              onPressed: viewModel.reset,
              icon: const Icon(Icons.stop),
              iconSize: 28,
            ),
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: viewModel.pause,
              icon: const Icon(Icons.pause),
              label: Text(l10n.pomodoroPause),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              onPressed: viewModel.skip,
              icon: const Icon(Icons.skip_next),
              iconSize: 28,
            ),
          ],
        PomodoroPaused() => [
            IconButton.outlined(
              onPressed: viewModel.reset,
              icon: const Icon(Icons.stop),
              iconSize: 28,
            ),
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: viewModel.resume,
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.pomodoroResume),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        PomodoroBreakTime() => [
            FilledButton.icon(
              onPressed: viewModel.skip,
              icon: const Icon(Icons.skip_next),
              label: Text(l10n.skipBreak),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        PomodoroCompleted() => [
            FilledButton.icon(
              onPressed: viewModel.reset,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.newSession),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
      },
    );
  }

  Widget _buildTaskSelector(
    PomodoroState state,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final taskId = switch (state) {
      PomodoroIdle(:final selectedTaskId) => selectedTaskId,
      PomodoroRunning(:final selectedTaskId) => selectedTaskId,
      PomodoroPaused(:final selectedTaskId) => selectedTaskId,
      _ => null,
    };

    return InkWell(
      onTap: () {
        // TODO: Open task picker dialog.
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              taskId != null ? Icons.task_alt : Icons.add_task,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              taskId ?? l10n.selectTask,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: taskId != null
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(
    PomodoroState state,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final stats = switch (state) {
      PomodoroIdle(:final stats) => stats,
      PomodoroCompleted(:final stats) => stats,
      _ => null,
    };

    if (stats == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _StatItem(
            label: l10n.pomodoroSessions,
            value: '${stats.todaySessions}',
            icon: Icons.check_circle_outline,
            theme: theme,
          ),
          _StatItem(
            label: l10n.pomodoroFocusTime,
            value: stats.totalFocusTime.shortFormatted,
            icon: Icons.timer_outlined,
            theme: theme,
          ),
          _StatItem(
            label: l10n.pomodoroStreak,
            value: '${stats.currentStreak}',
            icon: Icons.local_fire_department_outlined,
            theme: theme,
          ),
        ],
      ),
    );
  }

  void _showConfigSheet(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(pomodoroViewModelProvider.notifier);
    final state = ref.read(pomodoroViewModelProvider);

    final config = switch (state) {
      PomodoroIdle(:final config) => config,
      PomodoroRunning(:final config) => config,
      PomodoroPaused(:final config) => config,
      PomodoroBreakTime(:final config) => config,
      _ => const TimerConfig(),
    };

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ConfigSheet(
        config: config,
        onSave: viewModel.updateConfig,
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.theme,
  });

  final String label;
  final String value;
  final IconData icon;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ConfigSheet extends StatefulWidget {
  const _ConfigSheet({required this.config, required this.onSave});

  final TimerConfig config;
  final Future<void> Function(TimerConfig) onSave;

  @override
  State<_ConfigSheet> createState() => _ConfigSheetState();
}

class _ConfigSheetState extends State<_ConfigSheet> {
  late int _workMinutes;
  late int _shortBreakMinutes;
  late int _longBreakMinutes;
  late int _sessionsBeforeLongBreak;
  late bool _autoStartBreaks;
  late bool _autoStartWork;

  @override
  void initState() {
    super.initState();
    _workMinutes = widget.config.workDuration.inMinutes;
    _shortBreakMinutes = widget.config.shortBreakDuration.inMinutes;
    _longBreakMinutes = widget.config.longBreakDuration.inMinutes;
    _sessionsBeforeLongBreak = widget.config.sessionsBeforeLongBreak;
    _autoStartBreaks = widget.config.autoStartBreaks;
    _autoStartWork = widget.config.autoStartWork;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.pomodoroSettings, style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          _SliderRow(
            label: l10n.workDuration,
            value: _workMinutes,
            min: 5,
            max: 60,
            format: l10n.minutesShort,
            onChanged: (v) => setState(() => _workMinutes = v),
          ),
          _SliderRow(
            label: l10n.shortBreakDuration,
            value: _shortBreakMinutes,
            min: 1,
            max: 15,
            format: l10n.minutesShort,
            onChanged: (v) => setState(() => _shortBreakMinutes = v),
          ),
          _SliderRow(
            label: l10n.longBreakDuration,
            value: _longBreakMinutes,
            min: 5,
            max: 30,
            format: l10n.minutesShort,
            onChanged: (v) => setState(() => _longBreakMinutes = v),
          ),
          _SliderRow(
            label: l10n.sessionsBeforeLongBreak,
            value: _sessionsBeforeLongBreak,
            min: 2,
            max: 8,
            format: (v) => '$v',
            onChanged: (v) => setState(() => _sessionsBeforeLongBreak = v),
          ),
          SwitchListTile(
            title: Text(l10n.autoStartBreaks),
            value: _autoStartBreaks,
            onChanged: (v) => setState(() => _autoStartBreaks = v),
            contentPadding: EdgeInsets.zero,
          ),
          SwitchListTile(
            title: Text(l10n.autoStartWork),
            value: _autoStartWork,
            onChanged: (v) => setState(() => _autoStartWork = v),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSave(
                  TimerConfig(
                    workDuration: Duration(minutes: _workMinutes),
                    shortBreakDuration: Duration(minutes: _shortBreakMinutes),
                    longBreakDuration: Duration(minutes: _longBreakMinutes),
                    sessionsBeforeLongBreak: _sessionsBeforeLongBreak,
                    autoStartBreaks: _autoStartBreaks,
                    autoStartWork: _autoStartWork,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(label, style: theme.textTheme.bodyMedium)),
              Text(
                format(value),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ],
      ),
    );
  }
}
