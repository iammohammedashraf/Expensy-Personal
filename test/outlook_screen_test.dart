// test/outlook_screen_test.dart
// note: Smoke test for the Outlook screen: it must render with an empty
// provider (no database loaded) and show the summary plus three months.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/outlook_screen.dart';

void main() {
  testWidgets('Outlook renders summary and three months on an empty provider',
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
    // Three month cards, each showing a projected closing balance.
    expect(find.textContaining('Projected'), findsWidgets);
  });
}

