import 'package:flutter/material.dart';

import 'package:focusflow/features/agent_chat/domain/entities/chat_entity.dart';
import 'package:focusflow/features/agent_chat/presentation/widgets/action_card.dart';

/// A single chat message bubble.
///
/// - **User** messages are right-aligned with the primary colour.
/// - **Assistant** messages are left-aligned with the surface variant colour
///   and support basic Markdown-style bold / italic rendering.
/// - When [ChatMessage.isStreaming] is true an animated typing cursor is shown.
/// - When the message contains a [AgentFunctionCall] an [ActionCard] is
///   displayed instead of plain text.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    required this.message,
    this.onActionTap,
    super.key,
  });

  final ChatMessage message;

  /// Called when the user taps on an action card. Receives the function call.
  final void Function(AgentFunctionCall)? onActionTap;

  bool get _isUser => message.role == ChatRole.user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Skip tool-result messages (they are internal plumbing).
    if (message.functionResult != null) {
      return const SizedBox.shrink();
    }

    final alignment =
        _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    final bgColor = _isUser
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest;

    final textColor = _isUser
        ? colorScheme.onPrimary
        : colorScheme.onSurface;

    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(_isUser ? 16 : 4),
      bottomRight: Radius.circular(_isUser ? 4 : 16),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          // Action card for tool-use messages.
          if (message.functionCall != null)
            ActionCard(
              functionCall: message.functionCall!,
              onTap: onActionTap != null
                  ? () => onActionTap!(message.functionCall!)
                  : null,
            )
          else
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.78,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: borderRadius,
              ),
              child: message.isStreaming && message.content.isEmpty
                  ? _TypingIndicator(color: textColor)
                  : _RichContentText(
                      text: message.content,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: textColor,
                        height: 1.4,
                      ),
                      isStreaming: message.isStreaming,
                    ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Markdown-lite text widget
// ---------------------------------------------------------------------------

/// Renders simple Markdown bold (`**text**`) and italic (`*text*`) inline
/// formatting. For full Markdown support, swap with a `flutter_markdown`
/// widget.
class _RichContentText extends StatelessWidget {
  const _RichContentText({
    required this.text,
    required this.style,
    this.isStreaming = false,
  });

  final String text;
  final TextStyle style;
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|([^*]+)');

    for (final match in regex.allMatches(text)) {
      if (match.group(1) != null) {
        // Bold
        spans.add(
          TextSpan(
            text: match.group(1),
            style: style.copyWith(fontWeight: FontWeight.bold),
          ),
        );
      } else if (match.group(2) != null) {
        // Italic
        spans.add(
          TextSpan(
            text: match.group(2),
            style: style.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else {
        spans.add(TextSpan(text: match.group(3), style: style));
      }
    }

    // Append a blinking cursor when streaming.
    if (isStreaming) {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _BlinkingCursor(color: style.color ?? Colors.white),
        ),
      );
    }

    return Text.rich(TextSpan(children: spans));
  }
}

// ---------------------------------------------------------------------------
// Animated indicators
// ---------------------------------------------------------------------------

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor({required this.color});

  final Color color;

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 16,
        margin: const EdgeInsets.only(left: 2),
        color: widget.color,
      ),
    );
  }
}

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
            final value =
                ((_controller.value - delay) % 1.0).clamp(0.0, 1.0);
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
