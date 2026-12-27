import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/app/theme/app_theme.dart';
import 'package:focusflow/app/theme/theme_mode_controller.dart';
import 'package:focusflow/core/l10n/l10n.dart';

class FocusFlowApp extends ConsumerWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'FocusFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appLocales,
      localeListResolutionCallback: resolveAppLocale,
      builder: (context, child) {
        currentL10n = context.l10n;
        return child!;
      },
      routerConfig: router,
    );
  }
}
