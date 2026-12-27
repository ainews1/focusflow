import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_memory.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/features/agent_chat/presentation/pages/llm_settings_page.dart';

void main() {
  late ChatApiService service;

  Future<void> setUpApp([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    FlutterSecureStorage.setMockInitialValues({});
    final shared = await SharedPreferences.getInstance();
    service = ChatApiService(prefs: shared);
    GetIt.I
      ..registerSingleton<ChatApiService>(service)
      ..registerSingleton<AgentMemory>(AgentMemory(shared));
  }

  tearDown(GetIt.I.reset);

  Future<void> openSettings(WidgetTester tester) async {
    // Tall enough for the whole provider list.
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appLocales,
        home: const LlmSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeKeyAndSave(WidgetTester tester, String key) async {
    await tester.enterText(find.byType(TextField), key);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  Finder addKeyFor(String provider) => find.descendant(
        of: find.widgetWithText(ListTile, provider),
        matching: find.byType(IconButton),
      );

  testWidgets('saving a key from the list selects that provider',
      (tester) async {
    await setUpApp();
    await openSettings(tester);

    await tester.tap(addKeyFor('Groq'));
    await tester.pumpAndSettle();
    await typeKeyAndSave(tester, 'gsk_test');

    expect(service.selectedProviderType, LlmProviderType.groq);
  });

  testWidgets('a voice key does not replace a provider that already works',
      (tester) async {
    await setUpApp();
    await service.saveApiKey(LlmProviderType.anthropic, 'sk_test');
    await openSettings(tester);

    await tester.tap(find.text('Groq Whisper'));
    await tester.pumpAndSettle();
    await typeKeyAndSave(tester, 'gsk_test');

    expect(service.selectedProviderType, LlmProviderType.anthropic);
  });

  testWidgets('a voice key is used for chat when nothing else is set up',
      (tester) async {
    await setUpApp();
    await openSettings(tester);

    await tester.tap(find.text('Groq Whisper'));
    await tester.pumpAndSettle();
    await typeKeyAndSave(tester, 'gsk_test');

    expect(service.selectedProviderType, LlmProviderType.groq);
  });

  testWidgets(
    'Ollama is not offered on phones',
    (tester) async {
      // A choice saved by an earlier version must not leave a phone stuck.
      await setUpApp({'llm_provider': 'ollama'});
      await openSettings(tester);

      expect(find.text('Ollama (Local)'), findsNothing);
      expect(service.selectedProviderType, LlmProviderType.anthropic);
    },
    variant: const TargetPlatformVariant(
      {TargetPlatform.android, TargetPlatform.iOS},
    ),
  );

  testWidgets(
    'Ollama is offered on computers',
    (tester) async {
      await setUpApp({'llm_provider': 'ollama'});
      await openSettings(tester);

      expect(find.text('Ollama (Local)'), findsOneWidget);
      expect(service.selectedProviderType, LlmProviderType.ollama);
    },
    variant: const TargetPlatformVariant(
      {TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux},
    ),
  );
}
