import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/pages/llm_settings_page.dart';
import 'package:focusflow/features/agent_chat/presentation/report_reply.dart';
import 'package:focusflow/features/agent_chat/presentation/states/chat_state.dart';
import 'package:focusflow/features/agent_chat/presentation/viewmodels/chat_viewmodel.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/chat_bubble.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/voice_input_button.dart';
import 'package:focusflow/shared/widgets/content_width.dart';

List<(IconData, String, String)> _suggestions(AppLocalizations l10n) => [
      (Icons.auto_awesome, l10n.planMyDay, l10n.planMyDayPrompt),
      (
        Icons.account_tree_outlined,
        l10n.suggestBreakDown,
        l10n.suggestBreakDownPrompt,
      ),
      (Icons.bolt, l10n.suggestNow, l10n.suggestNowPrompt),
      (Icons.insights, l10n.suggestProgress, l10n.suggestProgressPrompt),
    ];

/// The agent conversation.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  late final ChatApiService _chatService = getIt<ChatApiService>();
  bool _hasApiKey = true;

  @override
  void initState() {
    super.initState();
    _checkApiKey();
  }

  Future<void> _checkApiKey() async {
    final has = await _chatService.hasApiKey();
    if (mounted) setState(() => _hasApiKey = has);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(builder: (_) => const LlmSettingsPage()),
    );
    await _checkApiKey();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? prompt]) {
    final busy = switch (ref.read(chatViewmodelProvider)) {
      ChatLoaded(:final isTyping) => isTyping,
      _ => false,
    };
    final text = (prompt ?? _textController.text).trim();
    if (busy || text.isEmpty) return;
    if (prompt == null) _textController.clear();
    ref.read(chatViewmodelProvider.notifier).sendMessage(text);
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.clearChatTitle),
        content: Text(context.l10n.clearChatBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.clear),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(chatViewmodelProvider.notifier).clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatViewmodelProvider);
    final scheme = Theme.of(context).colorScheme;
    final notifier = ref.read(chatViewmodelProvider.notifier);

    // The list is reversed, so offset 0 is the newest message.
    ref.listen(chatViewmodelProvider, (_, __) {
      if (_scrollController.hasClients && _scrollController.offset < 120) {
        _scrollController.jumpTo(0);
      }
    });

    final (messages, isTyping, errorMessage) = switch (chatState) {
      ChatLoaded(:final messages, :final isTyping) => (
          messages,
          isTyping,
          null,
        ),
      ChatError(:final messages, :final message) => (messages, false, message),
      ChatInitial() => (<ChatMessage>[], false, null),
    };

    // Dots while waiting, unless a reply or action is already on screen.
    final showDots = isTyping &&
        (messages.isEmpty ||
            (!messages.last.isStreaming &&
                !(messages.last.functionCall != null &&
                    messages.last.functionResult == null)));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.agent),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: context.l10n.aiSettingsAndMemory,
            onPressed: _openSettings,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: context.l10n.clearChat,
            onPressed: messages.isEmpty ? null : _confirmClear,
          ),
        ],
      ),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 780,
          child: Column(
            children: [
              if (!_hasApiKey)
                _Notice(
                  text: offersOllama
                      ? context.l10n.needApiKey
                      : context.l10n.needApiKeyPhone,
                  action: context.l10n.settings,
                  onAction: _openSettings,
                ),
              Expanded(
                child: messages.isEmpty && !isTyping
                    ? _Welcome(onPick: _send)
                    : ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: messages.length + (showDots ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (showDots && index == 0) {
                            return ChatBubble(
                              message: ChatMessage(
                                id: 'typing',
                                role: ChatRole.assistant,
                                content: '',
                                isStreaming: true,
                                createdAt: DateTime.now(),
                              ),
                            );
                          }
                          final message = messages[messages.length -
                              1 -
                              (index - (showDots ? 1 : 0))];
                          return ChatBubble(
                            key: ValueKey(message.id),
                            message: message,
                            onConfirmDelete: isTyping
                                ? null
                                : () => notifier.confirmDelete(message.id),
                            onReport: reportUrl.isEmpty
                                ? null
                                : () =>
                                    showReportDialog(context, message.content),
                          );
                        },
                      ),
              ),
              if (errorMessage != null)
                _Notice(
                  text: errorMessage,
                  action: context.l10n.retry,
                  onAction: notifier.retry,
                  color: scheme.error,
                ),
              _InputBar(
                controller: _textController,
                isTyping: isTyping,
                onSend: _send,
                onStop: notifier.stop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.text,
    required this.action,
    required this.onAction,
    this.color,
  });

  final String text;
  final String action;
  final VoidCallback onAction;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(text, maxLines: 4, overflow: TextOverflow.ellipsis),
          ),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.auto_awesome,
              size: 44,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.chatWelcomeTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.chatWelcomeBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final (icon, label, prompt) in _suggestions(context.l10n))
                  ActionChip(
                    avatar: Icon(
                      icon,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(label),
                    onPressed: () => onPick(prompt),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.isTyping,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final bool isTyping;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            // Enter sends on a hardware keyboard; Shift+Enter is a new line.
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.enter): onSend,
              },
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 5,
                minLines: 1,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: context.l10n.chatHint,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          VoiceInputButton(
            onTextReceived: (text) {
              final current = controller.text;
              controller.text = current.isEmpty ? text : '$current $text';
              controller.selection = TextSelection.collapsed(
                offset: controller.text.length,
              );
            },
            disabled: isTyping,
          ),
          const SizedBox(width: 4),
          if (isTyping)
            IconButton.filledTonal(
              onPressed: onStop,
              icon: const Icon(Icons.stop),
              tooltip: context.l10n.stop,
            )
          else
            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(Icons.arrow_upward),
              tooltip: context.l10n.send,
            ),
        ],
      ),
    );
  }
}
