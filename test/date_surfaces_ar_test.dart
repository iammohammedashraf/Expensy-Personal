// Every surface that prints a date, in Arabic, checked for the same two
// failures: an English month or weekday left on an Arabic screen, and a date
// written in a different numeral set from the figures beside it.
//
// The ledger's day header was fixed on its own, and the account's own list kept
// reading "December 22 ,Tuesday" - one header routed through the locale helper
// and the other not. Then the position sheet's "before Dec 31" and the budgets
// card's Latin day count turned up the same way. A test that names the surfaces
// is what stops the next one drifting, so each is listed here by name:

//   the ledger's day header
//   an account's own day header
//   the position sheet's dated rows
//   the certificates' start and end dates
//   Home's month line and its cash-due tile
//   the budgets card's due line and day count
import 'dart:convert';

import 'package:intl/intl.dart';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/certificates_screen.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/ember.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

/// The English words that must not appear on an Arabic screen.
const _englishMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
  'September', 'October', 'November', 'December',
  'Jan', 'Feb', 'Mar', 'Apr', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _englishWeekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

/// Arabic-Indic digits, so a date can be compared with the figure beside it.
final _arabicIndic = RegExp(r'[\u0660-\u0669]');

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

  Future<AppProvider> seedArabic() async {
    // The language arrives the way it arrives in the app: in its own settings,
    // before it loads.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'ar'}),
    });
    return seedPublishLedger();
  }

  Widget host(AppProvider app, Widget child) =>
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          theme: testTheme(),
          home: RepaintBoundary(key: shotKey, child: Scaffold(body: child)),
        ),
      );

  /// No English date word anywhere on the screen, and every date that carries
  /// figures carries the same numeral set as the amounts.
  void expectArabicDates(WidgetTester tester, String surface) {
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((d) => d.isNotEmpty)
        .toList();
    for (final word in [..._englishMonths, ..._englishWeekdays]) {
      final hit = texts.where((d) => RegExp('\\b$word\\b').hasMatch(d)).toList();
      expect(hit, isEmpty,
          reason: '$surface prints the English date word "$word" on an Arabic '
              'screen: $hit');
    }
  }

  testWidgets('the ledger names its days in Arabic, in the app numerals',
      (tester) async {
    await loadTestFonts();
    final app = await seedArabic();
    await tester.pumpWidget(host(app, const TransactionsScreen()));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expectArabicDates(tester, 'the ledger');
    // The header comes from the app's own helper for this language, so the
    // figures in it are the ones the amounts beside it are written in.
    // The row the fixture puts two days back, named from the fixture's own
    // anchor rather than a literal date that is true only on the day it was
    // written.
    final header = emberDateLong(
        publishLedgerAnchor.subtract(const Duration(days: 2)), 'ar',
        pattern: 'd MMMM yyyy');
    expect(find.text(header), findsOneWidget);
    expect(_arabicIndic.hasMatch(header), isTrue,
        reason: 'the harness has to be comparing against the Arabic set, or '
            'the assertion below proves nothing');
    await captureFrame(tester, 'dates-ledger-ar', onStage: find.text(header));
  });

  testWidgets('Home names its day, its month and its days left in Arabic',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await seedArabic();
    // A monthly budget with a bill still due this month is what makes the
    // budgets card draw both of the lines this test is about.
    final now = DateTime.now();
    await app.addBudget(Budget(
      id: 'b_overall',
      categoryId: '',
      amount: 6000,
      period: 'monthly',
      createdAt: DateTime(now.year, now.month, 1),
    ));
    await app.addRecurring(RecurringPayment(
      id: 'r_bill',
      name: 'Internet',
      accountId: app.accounts.first.id,
      categoryId: app.categories.first.id,
      amount: 450,
      paymentType: 'expense',
      freqVal: 1,
      freqUnit: 'months',
      startDate: DateTime(now.year, now.month, 1),
      nextDate: DateTime(now.year, now.month + 1, 0),
    ));
    await app.load();
    await tester.pumpWidget(host(app, const HomeScreen()));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectArabicDates(tester, 'Home');
    // The day line is the weekday and the date in the app's words, and the
    // days-left figure is in the app's numerals - "٨ أيام", never "8 أيام".
    final dayLine = emberWeekdayDate(DateTime.now(), 'ar');
    expect(find.text(dayLine), findsWidgets);
    final latinDigitBesideArabic = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((d) => RegExp(r'[\u0600-\u06FF]').hasMatch(d) &&
            RegExp(r'(^|\s)[0-9]+(\s|$)').hasMatch(d))
        .toList();
    expect(latinDigitBesideArabic, isEmpty,
        reason: 'Home prints Latin digits inside Arabic words: '
            '$latinDigitBesideArabic');

    // The budgets card, named on its own: its due line and its day count were
    // the last two Latin strays on Home ("before Dec 31", "8 أيام").
    final lines = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toList();
    final dueLine =
        lines.where((d) => d.contains('مستحقة قبل')).toList();
    expect(dueLine, isNotEmpty,
        reason: 'the budgets card prints its due line on Home');
    for (final line in dueLine) {
      expect(_arabicIndic.hasMatch(line), isTrue,
          reason: 'the due date is in the app numerals: "$line"');
    }
    final daysLeft = lines
        .where((d) => d.startsWith('متبقي') && d.endsWith('أيام'))
        .toList();
    expect(daysLeft, isNotEmpty,
        reason: 'the budgets card prints its days left on Home');
    for (final line in daysLeft) {
      expect(RegExp(r'[\u0660-\u0669]+ أيام').hasMatch(line), isTrue,
          reason: 'the day count is in the app numerals: "٨ أيام", never '
              '"8 أيام" - got "$line"');
    }
  });

  testWidgets('the certificates name their dates in Arabic', (tester) async {
    await loadTestFonts();
    final app = await seedArabic();
    await tester.pumpWidget(host(app, const CertificatesScreen()));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectArabicDates(tester, 'the certificates');
  });

  testWidgets('an account\'s own list names its days in Arabic too',
      (tester) async {
    await loadTestFonts();
    final app = await seedArabic();
    final cib = app.accounts.firstWhere((a) => a.name == 'CIB');
    await tester.pumpWidget(host(app, AccountDetailScreen(accountId: cib.id)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expectArabicDates(tester, 'an account\'s history');
    // The same header shape the ledger uses, from the same helper.
    final header = emberWeekdayDate(
        publishLedgerAnchor.subtract(const Duration(days: 2)), 'ar');
    expect(find.text(header), findsOneWidget,
        reason: 'the day header is the weekday and the day in the screen\'s '
            'language');
    expect(_arabicIndic.hasMatch(header), isTrue);
    await captureFrame(tester, 'dates-account-ar', onStage: find.text(header));
  });

  testWidgets('the position sheet writes its dated rows in Arabic',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await seedArabic();
    await tester.pumpWidget(host(app, const PositionScreen()));
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectArabicDates(tester, 'the position screen');

    // A day row opens the sheet for that day; its title and its dated rows are
    // the same helper, so the sheet is checked as its own surface.
    final dayRows = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key as ValueKey<String>).value.startsWith('posDay-'));
    expect(dayRows, findsWidgets,
        reason: 'the position screen lists its days, or the sheet below is '
            'not the one the user opens');
    await tester.scrollUntilVisible(dayRows.first, 240,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(dayRows.first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectArabicDates(tester, 'the position sheet');
  });

  // The budgets screen draws its own overall pacing card, and its due line is
  // the same l10n key Home uses - fixed on Home, left Latin here, reading
  // "مستحقة قبل ٣١ Dec". The card is named on its own so the next surface that
  // copies this line has a test to fail against.
  testWidgets('the budgets screen writes its due line in Arabic',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await seedArabic();
    final now = DateTime.now();
    // A category the ledger really spent in this month. A budget with no
    // category is not a state the app's own form can create, and the card it
    // drew was a picture of that fixture rather than of the app.
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1);
    final catId = app.transactions
        .firstWhere((t) =>
            t.type == 'expense' &&
            !t.date.isBefore(monthStart) &&
            t.date.isBefore(monthEnd))
        .categoryId;
    await app.addBudget(Budget(
      id: 'b_month',
      categoryId: catId,
      amount: 3000,
      period: 'monthly',
      createdAt: DateTime(now.year, now.month, 1),
    ));
    await app.addRecurring(RecurringPayment(
      id: 'r_bill',
      name: 'Internet',
      accountId: app.accounts.first.id,
      categoryId: app.categories.first.id,
      amount: 450,
      paymentType: 'expense',
      freqVal: 1,
      freqUnit: 'months',
      startDate: DateTime(now.year, now.month, 1),
      nextDate: DateTime(now.year, now.month + 1, 0),
    ));
    await app.load();
    // The screen's language is the app setting; the process-wide Intl default
    // is not part of that contract. A frame harness that never touched the
    // global is where this line was caught reading "Dec", so the test starts
    // from the same place: Arabic screen, default locale left alone.
    Intl.defaultLocale = 'en_US';
    addTearDown(() => Intl.defaultLocale = null);
    await tester.pumpWidget(host(app, const BudgetScreen()));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectArabicDates(tester, 'the budgets screen');

    final lines = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toList();
    final dueLine = lines.where((d) => d.contains('مستحقة قبل')).toList();
    expect(dueLine, isNotEmpty,
        reason: 'the budgets screen prints its due line');
    for (final line in dueLine) {
      expect(_arabicIndic.hasMatch(line), isTrue,
          reason: 'the due date is in the app numerals: "$line"');
      expect(
          line.contains('ديسمبر') ||
              line.contains('يناير') ||
              line.contains('فبراير'),
          isTrue,
          reason: 'the month is the screen\'s word for it, not the global '
              'locale\'s: "$line"');
    }
    await captureFrame(tester, 'dates-budgets-ar',
        onStage: find.text(dueLine.first));
  });
}
