import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/app/router/app_shell.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:go_router/go_router.dart';

void main() {
  GoRouter router() => GoRouter(
        initialLocation: AppRoutes.tasks,
        routes: [
          ShellRoute(
            builder: (_, __, child) => AppShell(child: child),
            routes: [
              for (final path in [AppRoutes.tasks, AppRoutes.goals])
                GoRoute(path: path, builder: (_, __) => Text('page $path')),
            ],
          ),
        ],
      );

  // A phone on its side (rail), and a short desktop window (extended rail).
  for (final size in const [Size(890, 360), Size(1200, 300)]) {
    testWidgets('every destination is reachable at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router(),
          locale: const Locale('en'),
          supportedLocales: appLocales,
          localizationsDelegates: appLocalizationsDelegates,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Goals'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('page ${AppRoutes.goals}'), findsOneWidget);
    });
  }
}
