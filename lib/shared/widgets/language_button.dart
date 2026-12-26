import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/core/l10n/l10n.dart';

/// Opens the list of UI languages.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.language),
        tooltip: context.l10n.language,
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _LanguageDialog(),
        ),
      );
}

class _LanguageDialog extends ConsumerWidget {
  const _LanguageDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(localeProvider);

    Widget option(String name, Locale? locale) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          title: Text(name, locale: locale),
          selected: locale == selected,
          trailing: locale == selected ? const Icon(Icons.check) : null,
          onTap: () {
            ref.read(localeProvider.notifier).select(locale);
            Navigator.pop(context);
          },
        );

    return SimpleDialog(
      title: Text(context.l10n.language),
      children: [
        option(context.l10n.systemLanguage, null),
        for (final l in appLanguages) option(l.nativeName, l.locale),
      ],
    );
  }
}
