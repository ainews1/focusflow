import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/quick_add/quick_add_sheet.dart';

/// Window width from which the side rail replaces the bottom bar.
const _railBreakpoint = 720.0;
const _extendedBreakpoint = 1120.0;

List<(String, String, IconData, IconData)> _destinationsFor(
  AppLocalizations l10n,
) =>
    [
      (
        AppRoutes.tasks,
        l10n.today,
        Icons.task_alt_outlined,
        Icons.task_alt,
      ),
      (
        AppRoutes.calendar,
        l10n.calendar,
        Icons.calendar_month_outlined,
        Icons.calendar_month,
      ),
      (
        AppRoutes.pomodoro,
        l10n.navFocus,
        Icons.timer_outlined,
        Icons.timer,
      ),
      (
        AppRoutes.chat,
        l10n.agent,
        Icons.auto_awesome_outlined,
        Icons.auto_awesome,
      ),
      (
        AppRoutes.goals,
        l10n.navGoals,
        Icons.account_tree_outlined,
        Icons.account_tree,
      ),
    ];

/// Adaptive navigation: side rail on desktop, bottom bar on phones.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinations = _destinationsFor(l10n);
    final location = GoRouterState.of(context).uri.path;
    var index = destinations.indexWhere((d) => location.startsWith(d.$1));
    if (index < 0) index = 0;

    void select(int i) => context.go(destinations[i].$1);
    void quickAdd() => showQuickAdd(context);

    final width = MediaQuery.sizeOf(context).width;
    final Widget scaffold;

    if (width >= _railBreakpoint) {
      final extended = width >= _extendedBreakpoint;
      scaffold = Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                extended: extended,
                // Short windows (a phone on its side) cannot fit every item.
                scrollable: true,
                minExtendedWidth: 200,
                selectedIndex: index,
                onDestinationSelected: select,
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: extended
                      ? FloatingActionButton.extended(
                          heroTag: 'quick-add',
                          onPressed: quickAdd,
                          icon: const Icon(Icons.bolt),
                          label: Text(l10n.quickAdd),
                          tooltip: '${l10n.quickAdd} (Ctrl/⌘ K)',
                        )
                      : FloatingActionButton.small(
                          heroTag: 'quick-add',
                          onPressed: quickAdd,
                          tooltip: '${l10n.quickAdd} (Ctrl/⌘ K)',
                          child: const Icon(Icons.bolt),
                        ),
                ),
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.$3),
                      selectedIcon: Icon(d.$4),
                      label: Text(d.$2),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        ),
      );
    } else {
      scaffold = Scaffold(
        body: child,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The agent tab has its own input.
            if (destinations[index].$1 != AppRoutes.chat)
              _QuickAddBar(onTap: quickAdd),
            NavigationBar(
              selectedIndex: index,
              onDestinationSelected: select,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.$3),
                    selectedIcon: Icon(d.$4),
                    label: d.$2,
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): quickAdd,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): quickAdd,
      },
      child: Focus(autofocus: true, child: scaffold),
    );
  }
}

class _QuickAddBar extends StatelessWidget {
  const _QuickAddBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.quickAddBar,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
