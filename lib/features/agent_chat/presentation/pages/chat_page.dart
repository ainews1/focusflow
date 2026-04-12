import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/pages/llm_settings_page.dart';
import 'package:focusflow/features/agent_chat/presentation/states/chat_state.dart';
import 'package:focusflow/features/agent_chat/presentation/viewmodels/chat_viewmodel.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/chat_bubble.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/voice_input_button.dart';

/// Full-screen agent chat page.
///
/// Displays the conversation in a reversed [ListView], a text input field with
/// a send button, and a row of quick-action suggestion chips when the
/// conversation is empty or the assistant is idle.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late final ChatApiService _chatService = getIt<ChatApiService>();
  bool _hasApiKey = false;

  static const _suggestions = [
    "What's my schedule?",
    'Create a task',
    'Start focus session',
    'Summarize today',
  ];

  @override
  void initState() {
    super.initState();
    _checkApiKey();
  }

  Future<void> _checkApiKey() async {
    final has = await _chatService.hasApiKey();
    if (mounted) {
      setState(() => _hasApiKey = has);
      if (!has) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openSettings();
        });
      }
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const LlmSettingsPage()),
    );
    // Re-check key after returning from settings.
    await _checkApiKey();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    ref.read(chatViewmodelProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  void _sendSuggestion(String text) {
    _textController.text = text;
    _send();
  }

  void _scrollToBottom() {
    // The list is reversed so index 0 is the bottom.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatViewmodelProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Auto-scroll whenever state changes (new messages / streaming update).
    ref.listen(chatViewmodelProvider, (_, __) => _scrollToBottom());

    final messages = switch (chatState) {
      ChatLoaded(:final messages) => messages,
      ChatError(:final messages) => messages,
      _ => <ChatMessage>[],
    };

    final isTyping = switch (chatState) {
      ChatLoaded(:final isTyping) => isTyping,
      _ => false,
    };

    final errorMessage = switch (chatState) {
      ChatError(:final message) => message,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow Agent'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'LLM Settings',
            onPressed: _openSettings,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear chat',
            onPressed: () {
              ref.read(chatViewmodelProvider.notifier).clearHistory();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Error banner
            if (errorMessage != null)
              MaterialBanner(
                content: Text(errorMessage),
                backgroundColor: colorScheme.errorContainer,
                actions: [
                  TextButton(
                    onPressed: () {
                      ref.read(chatViewmodelProvider.notifier).retry();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),

            // Messages
            Expanded(
              child: messages.isEmpty
                  ? _EmptyState(
                      suggestions: _suggestions,
                      onSuggestionTap: _sendSuggestion,
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      itemCount: messages.length + (isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        // Typing indicator at position 0 (bottom of reversed list).
                        if (isTyping && index == 0) {
                          final lastMsg = messages.isNotEmpty
                              ? messages.last
                              : null;
                          // Show indicator only if the latest message is not
                          // already a streaming assistant message.
                          if (lastMsg == null || !lastMsg.isStreaming) {
                            return const _TypingRow();
                          }
                          // Skip the extra indicator; fall through to normal
                          // message rendering.
                          return ChatBubble(
                            message: messages[messages.length - 1 - 0],
                          );
                        }

                        final msgIndex = isTyping
                            ? messages.length - index
                            : messages.length - 1 - index;
                        if (msgIndex < 0 || msgIndex >= messages.length) {
                          return const SizedBox.shrink();
                        }
                        return ChatBubble(message: messages[msgIndex]);
                      },
                    ),
            ),

            // Suggestion chips (show when not typing and conversation
            // has messages).
            if (!isTyping && messages.isNotEmpty)
              _SuggestionChips(
                suggestions: _suggestions,
                onTap: _sendSuggestion,
              ),

            // Input bar
            _InputBar(
              controller: _textController,
              focusNode: _focusNode,
              isTyping: isTyping,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.suggestions,
    required this.onSuggestionTap,
  });

  final List<String> suggestions;
  final ValueChanged<String> onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 64,
              color: theme.colorScheme.primary.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'Hi! I\'m your FocusFlow assistant.',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ask me to manage tasks, check your schedule, or start a focus session.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: suggestions
                  .map(
                    (s) => ActionChip(
                      label: Text(s),
                      onPressed: () => onSuggestionTap(s),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({
    required this.suggestions,
    required this.onTap,
  });

  final List<String> suggestions;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ActionChip(
            label: Text(suggestions[index]),
            onPressed: () => onTap(suggestions[index]),
          );
        },
      ),
    );
  }
}

class _TypingRow extends StatelessWidget {
  const _TypingRow();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
            ),
          ),
          child: SizedBox(
            width: 40,
            height: 20,
            child: _AnimatedDots(color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}

class _AnimatedDots extends StatefulWidget {
  const _AnimatedDots({required this.color});

  final Color color;

  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final value =
                ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
            final scale = 0.5 + 0.5 * (1 - (value - 0.5).abs() * 2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isTyping;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: TextStyle(color: colorScheme.onSurface),
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 1,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Ask FocusFlow...',
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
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
          IconButton.filled(
            onPressed: isTyping ? null : onSend,
            icon: const Icon(Icons.send),
            tooltip: 'Send',
          ),
        ],
      ),
    );
  }
}
