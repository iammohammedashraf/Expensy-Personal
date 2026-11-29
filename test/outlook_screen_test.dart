// test/outlook_screen_test.dart
// note: Smoke test for the Outlook cash-flow planner: it must render with an
// empty provider (no database loaded), show the payday-to-payday plan, and
// still open the longer three-month view.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/outlook_screen.dart';

void main() {
  testWidgets('Outlook renders the planner and opens the longer view',
      (tester) async {
    final app = AppProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OutlookScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Outlook'), findsOneWidget);
    expect(find.textContaining('Safe to spend'), findsOneWidget);
    expect(find.textContaining('Minimum reserve'), findsOneWidget);
    expect(find.textContaining('Committed'), findsWidgets);

    final scrollable = find.byType(Scrollable).first;
    // The rest of the planner lives below the fold in the test viewport.
    await tester.scrollUntilVisible(find.text('What if'), 250,
        scrollable: scrollable);
    expect(find.textContaining('What if'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Upcoming'), 250,
        scrollable: scrollable);
    expect(find.textContaining('Upcoming'), findsOneWidget);

    // The three-month projection is collapsed until asked for.
    await tester.scrollUntilVisible(find.text('Longer view'), 250,
        scrollable: scrollable);
    await tester.tap(find.text('Longer view'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Projected'), findsWidgets);
  });
}
