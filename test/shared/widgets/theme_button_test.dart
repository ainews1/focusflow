import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/app/theme/theme_mode_controller.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/shared/widgets/theme_button.dart';

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ref.watch(themeModeProvider),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appLocales,
        home: const Scaffold(body: ThemeButton()),
      );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    GetIt.I.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );
  });

  tearDown(GetIt.I.reset);

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(ThemeButton))).brightness;

  testWidgets('picking Dark applies it and remembers it', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: _App()));
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.byType(ThemeButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(brightness(tester), Brightness.dark);
    expect(GetIt.I<SharedPreferences>().getString('app_theme_mode'), 'dark');

    // A fresh start reads the saved choice.
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });
}
