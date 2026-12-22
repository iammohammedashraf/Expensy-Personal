// The plans screen states its month once, at the top, above the total it
// belongs to. That promise is only true if the figure follows the month, so
// this test swipes the pager and reads the headline: a stale figure above a
// moved month is exactly what the screen was rebuilt to stop doing.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/card_instalments_screen.dart';
import 'package:expensy/theme/app_theme.dart';

Future<AppProvider> _seed() async {
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': 'en'}),
  });
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Credit',
      type: 'credit',
      balance: -7420.5,
      currency: 'EGP',
      colorValue: 0xFFE9543F,
      creditLimit: 40000));

  // One instalment, billing this month and nothing after it: the month ahead
  // has to read zero, which is a figure a stale headline cannot fake.
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, 5);
  await app.addRecurring(RecurringPayment(
    id: 'r_phone',
    name: 'iPhone 17',
    accountId: 'acc_card',
    categoryId: 'cat_other',
    amount: 1200,
    freqVal: 1,
    freqUnit: 'months',
    startDate: day,
    nextDate: day,
    endDate: day,
    recurringType: 'installment',
  ));
  await app.load();
  return app;
}

String _headline(WidgetTester tester) {
  // The figure is drawn as spans, so its text is read off the rendered line
  // rather than off a Text widget's data.
  final line = find.descendant(
      of: find.byKey(const Key('instScreenTotal')),
      matching: find.byType(RichText));
  return tester.widget<RichText>(line.first).text.toPlainText();
}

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

  testWidgets('the headline total moves with the month', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final app = await _seed();
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: const CardInstalmentsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    final thisMonth = _headline(tester);
    expect(thisMonth, contains('1,200'),
        reason: 'the plan bills once this month');

    // Swipe the month control to the next month.
    await tester.drag(
        find.byKey(const Key('instScreenMonthPager')), const Offset(-320, 0));
    await tester.pumpAndSettle();

    final nextMonth = _headline(tester);
    expect(nextMonth, isNot(thisMonth),
        reason: 'the total above the cards must follow the month');
    expect(nextMonth, contains('0.00'),
        reason: 'nothing bills next month, so the headline is zero');
  });
}
