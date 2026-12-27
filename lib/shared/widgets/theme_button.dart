import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/theme/theme_mode_controller.dart';
import 'package:focusflow/core/l10n/l10n.dart';

/// Opens the choice between the system, light and dark themes.
class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.dark_mode_outlined),
        tooltip: context.l10n.theme,
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _ThemeDialog(),
        ),
      );
}

class _ThemeDialog extends ConsumerWidget {
  const _ThemeDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeModeProvider);

    Widget option(String name, ThemeMode mode) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          title: Text(name),
          selected: mode == selected,
          trailing: mode == selected ? const Icon(Icons.check) : null,
          onTap: () {
            ref.read(themeModeProvider.notifier).select(mode);
            Navigator.pop(context);
          },
        );

    return SimpleDialog(
      title: Text(context.l10n.theme),
      children: [
        option(context.l10n.systemLanguage, ThemeMode.system),
        option(context.l10n.themeLight, ThemeMode.light),
        option(context.l10n.themeDark, ThemeMode.dark),
      ],
    );
  }
}
