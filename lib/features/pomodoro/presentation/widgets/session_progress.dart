import 'package:flutter/material.dart';

class SessionProgress extends StatelessWidget {
  const SessionProgress({
    required this.totalSessions,
    required this.completedSessions,
    required this.currentSession,
    super.key,
  });

  final int totalSessions;
  final int completedSessions;
  final int currentSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSessions, (index) {
        final sessionNumber = index + 1;
        final isCompleted = sessionNumber <= completedSessions;
        final isCurrent = sessionNumber == currentSession;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isCurrent ? 14 : 10,
            height: isCurrent ? 14 : 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? theme.colorScheme.primary
                  : isCurrent
                      ? theme.colorScheme.primary.withOpacity(0.5)
                      : Colors.transparent,
              border: Border.all(
                color: isCompleted || isCurrent
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: 2,
              ),
            ),
          ),
        );
      }),
    );
  }
}
