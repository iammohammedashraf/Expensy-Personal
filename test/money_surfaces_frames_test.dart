// One amount, one builder: the same figures framed in both languages.
//
// The row amount and the day's movement sit in one picture on purpose. Before
// this round the row kept its sign next to the figure while the day line put a
// different minus at the end of a different string, and the figure's own
// decimals could land on the wrong side of the integer in Arabic. A frame that
// shows them together is the only one that can catch the three disagreeing.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('a row amount and a day total in one frame ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 1400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The language arrives in the app's own settings, before it loads.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();

      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(),
            home: const TransactionsScreen(),
          ),
        ),
      ));
      await settle(tester, steps: 12);

      // The day's net line and the rows under it are the two figures this
      // frame exists to compare, so the frame is taken with both on stage.
      final row = find.byType(TransactionRow).first;
      expect(row, findsOneWidget);
      await captureFrame(tester, 'money-surfaces-$tag', onStage: row);
    });
  }
}
