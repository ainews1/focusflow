import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/voice_input_button.dart';
import 'package:focusflow/features/calendar/presentation/viewmodels/calendar_viewmodel.dart';
import 'package:focusflow/features/quick_add/quick_add_parser.dart';
import 'package:focusflow/features/quick_add/quick_add_service.dart';
import 'package:focusflow/features/task/domain/repositories/task_repository.dart';
import 'package:focusflow/features/task/presentation/task_labels.dart';
import 'package:focusflow/features/task/presentation/viewmodels/task_list_viewmodel.dart';

/// Opens the quick add dialog.
Future<void> showQuickAdd(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const Dialog(
        alignment: Alignment(0, -0.4),
        insetPadding: EdgeInsets.all(16),
        child: _QuickAdd(),
      ),
    );

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd();

  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _controller = TextEditingController();
  late final _service = QuickAddService(
    getIt<ChatApiService>(),
    getIt<TaskRepository>(),
  );

  TaskDraft? _draft;
  bool _usedAi = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _controller.text.trim().isEmpty) return;
    final draft = _draft;
    setState(() => _busy = true);
    if (draft == null) {
      final result = await _service.parse(_controller.text);
      if (!mounted) return;
      setState(() {
        _draft = result.draft;
        _usedAi = result.usedAi;
        _busy = false;
      });
      return;
    }

    final saved = await _service.save(draft);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!saved) {
      setState(() => _busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.taskSaveFailed)),
      );
      return;
    }
    ref
      ..invalidate(taskListViewmodelProvider)
      ..invalidate(calendarViewModelProvider);
    final added = context.l10n.taskAdded(draft.title);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(added)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = _draft;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.quickAdd, style: theme.textTheme.titleLarge),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_draft != null) setState(() => _draft = null);
                    },
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: context.l10n.quickAddHint,
                    ),
                  ),
                ),
                VoiceInputButton(
                  disabled: _busy,
                  onTextReceived: (text) => setState(() {
                    _controller.text = text;
                    _draft = null;
                  }),
                ),
              ],
            ),
            if (draft != null) ...[
              const SizedBox(height: 14),
              _DraftPreview(draft: draft),
              const SizedBox(height: 6),
              Text(
                _usedAi
                    ? context.l10n.quickAddReadByAi
                    : context.l10n.quickAddReadOffline,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _submit,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(draft == null ? Icons.auto_awesome : Icons.check),
              label: Text(
                draft == null
                    ? context.l10n.quickAddRead
                    : context.l10n.addTask,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftPreview extends StatelessWidget {
  const _DraftPreview({required this.draft});

  final TaskDraft draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = draft.dueDate;
    final start = draft.start;

    Widget fact(IconData icon, String label) => Chip(
          avatar: Icon(icon, size: 16),
          label: Text(label),
          visualDensity: VisualDensity.compact,
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(draft.title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                fact(
                  Icons.flag_outlined,
                  draft.priority.label(context.l10n),
                ),
                if (due != null)
                  fact(
                    Icons.event,
                    DateFormat.MMMEd(context.dateLocale).format(due),
                  ),
                if (start != null)
                  fact(
                    Icons.schedule,
                    DateFormat.jm(context.dateLocale).format(start),
                  ),
                fact(Icons.timer_outlined, '${draft.pomodoros}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
