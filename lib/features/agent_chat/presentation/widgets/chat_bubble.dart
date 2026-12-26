import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/action_card.dart';

/// A single chat message: the user's on the right, the agent's Markdown on the
/// left, and tool calls as [ActionCard]s.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    this.onActionTap,
    this.onConfirmDelete,
    super.key,
  });

  final ChatMessage message;

  /// Called when the user taps on an action card. Receives the function call.
  final void Function(AgentFunctionCall)? onActionTap;
  final VoidCallback? onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    final call = message.functionCall;
    // A bare tool result is internal plumbing.
    if (call == null && message.functionResult != null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.role == ChatRole.user;
    final textColor = isUser ? scheme.onPrimary : scheme.onSurface;
    final style = theme.textTheme.bodyMedium!.copyWith(
      color: textColor,
      height: 1.45,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (call != null)
            ActionCard(
              functionCall: call,
              result: message.functionResult,
              onTap: onActionTap == null ? null : () => onActionTap!(call),
              onConfirmDelete: onConfirmDelete,
            )
          else
            Container(
              constraints: const BoxConstraints(maxWidth: 620),
              margin: EdgeInsets.only(
                left: isUser ? 40 : 0,
                right: isUser ? 0 : 24,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isUser ? scheme.primary : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
              ),
              child: message.isStreaming && message.content.isEmpty
                  ? _TypingIndicator(color: textColor)
                  : isUser
                      ? Text(message.content, style: style)
                      : MarkdownBody(
                          data: message.content,
                          selectable: !message.isStreaming,
                          styleSheet:
                              MarkdownStyleSheet.fromTheme(theme).copyWith(
                            p: style,
                            listBullet: style,
                            code: style.copyWith(
                              fontFamily: 'monospace',
                              backgroundColor: scheme.surfaceContainerLow,
                            ),
                          ),
                        ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animated indicators
// ---------------------------------------------------------------------------

/// Three-dot typing indicator shown while the assistant is generating.
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({required this.color});

  final Color color;

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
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
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final value = ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity = (1 - (value - 0.5).abs() * 2).clamp(0.3, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.color,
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
