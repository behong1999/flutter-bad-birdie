import 'package:bad_birdie/features/learning_hub/domain/learning_resource.dart';
import 'package:bad_birdie/features/learning_hub/presentation/screens/learning_hub_screen.dart';
import 'package:bad_birdie/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpHub(WidgetTester tester, {LearningCategory? category}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LearningHubScreen(initialCategory: category),
    ),
  );
  // Asset loading is real I/O, so give it real time outside the fake clock.
  final spinner = find.byType(CircularProgressIndicator);
  for (var i = 0; i < 100 && spinner.evaluate().isNotEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  // A cached asset future from an earlier test never completes in a new test zone.
  setUp(rootBundle.clear);

  testWidgets('initialCategory shows only that category', (tester) async {
    await _pumpHub(tester, category: LearningCategory.footwork);

    expect(find.text('FeatherBaller: Footwork for Beginners'), findsOneWidget);
    expect(find.text('Shuttle Life'), findsNothing);
  });

  testWidgets('no initialCategory shows all categories', (tester) async {
    await _pumpHub(tester);

    expect(find.text('FeatherBaller: Footwork for Beginners'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Shuttle Life'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Shuttle Life'), findsOneWidget);
  });
}
