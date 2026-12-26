import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/repositories/chat_repository_impl.dart';
import 'package:focusflow/features/task/domain/entities/task_entity.dart';
import 'package:focusflow/features/task/presentation/widgets/task_card.dart';
import 'package:focusflow/shared/widgets/language_button.dart';

Map<String, dynamic> _arb(String code) =>
    jsonDecode(File('assets/l10n/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

/// The same localization setup as the real app.
class _App extends ConsumerWidget {
  const _App({required this.home, this.locale});

  final Widget home;
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        locale: locale ?? ref.watch(localeProvider),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appLocales,
        localeListResolutionCallback: resolveAppLocale,
        home: Scaffold(body: home),
      );
}

void main() {
  final keys = _arb('en').keys.where((k) => !k.startsWith('@')).toSet();

  for (final language in appLanguages) {
    test('${language.englishName} translates every string', () {
      final translated = _arb(language.code).keys.toSet();
      expect(keys.difference(translated), isEmpty);
      expect(
        lookupAppLocalizations(language.locale).localeName,
        language.code,
      );
    });

    testWidgets('${language.englishName} renders a task and the date picker',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final day = DateTime(2026, 4, 15, 15);
      await tester.pumpWidget(
        ProviderScope(
          child: _App(
            locale: language.locale,
            home: Builder(
              builder: (context) => Column(
                children: [
                  TaskCard(
                    task: TaskEntity(
                      id: '1',
                      title: 'Test',
                      priority: Priority.high,
                      status: TaskStatus.todo,
                      dueDate: day,
                      scheduledStart: day,
                      createdAt: day,
                      updatedAt: day,
                    ),
                    onTap: () {},
                    onDelete: () async => false,
                    onStatusToggle: () {},
                  ),
                  TextButton(
                    onPressed: () => showDatePicker(
                      context: context,
                      initialDate: day,
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2027),
                    ),
                    child: const Text('open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(lookupAppLocalizations(language.locale).priorityHigh),
        findsOneWidget,
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('device languages resolve sensibly', () {
    String resolve(List<Locale> device) =>
        resolveAppLocale(device, appLocales).toString();

    expect(resolve(const [Locale('no', 'NO')]), 'nb');
    expect(resolve(const [Locale('nn', 'NO')]), 'nb');
    expect(resolve(const [Locale('lt', 'LT')]), 'lt');
    expect(resolve(const [Locale('zh', 'CN')]), 'zh');
    expect(resolve(const [Locale('sv'), Locale('de', 'AT')]), 'de');
    // Unsupported languages get English, not the first file alphabetically.
    expect(resolve(const [Locale('sv', 'SE')]), 'en');
  });

  test('the agent is told the app language', () {
    final prompt = ChatRepositoryImpl.buildSystemPrompt(
      DateTime(2026, 4, 15, 10),
      const [],
      language: 'Lithuanian',
    );
    expect(prompt, contains('The app is set to Lithuanian'));
  });

  testWidgets('picking a language switches the UI and is remembered',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    GetIt.instance.registerSingleton<SharedPreferences>(prefs);
    addTearDown(GetIt.instance.reset);

    await tester.pumpWidget(
      const ProviderScope(child: _App(home: LanguageButton())),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Language'), findsOneWidget);

    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lietuvių'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Kalba'), findsOneWidget);
    expect(prefs.getString('app_locale'), 'lt');
  });
}
