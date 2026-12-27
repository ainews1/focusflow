import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/app/app.dart';
import 'package:focusflow/app/di/injection.dart';
import 'package:integration_test/integration_test.dart';

/// Smoke test on a real app and a real database. Run it on an EMULATOR only:
/// `flutter test integration_test -d <emulator-id>`
/// (the app and its data are removed from the device afterwards).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'a new task is saved and listed straight away',
    (tester) async {
      await configureDependencies();
      await tester.pumpWidget(const ProviderScope(child: FocusFlowApp()));
      await tester.pumpAndSettle();

      final title = 'Smoke ${DateTime.now().millisecondsSinceEpoch}';
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, title);
      FocusManager.instance.primaryFocus?.unfocus(); // close keyboard
      await tester.pumpAndSettle();
      // The save button is the only FilledButton on the new-task page.
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
    },
    // Desktop would write into the real database in Documents.
    skip: !Platform.isAndroid && !Platform.isIOS,
  );
}
