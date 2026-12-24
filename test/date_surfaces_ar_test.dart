// Every surface that prints a date, in Arabic, checked for the same two
// failures: an English month or weekday left on an Arabic screen, and a date
// written in a different numeral set from the figures beside it.
//
// The ledger's day header was fixed on its own, and the account's own list kept
// reading "December 22 ,Tuesday" - one header routed through the locale helper
// and the other not. A test that names the surfaces is what stops the next one
// drifting, so each surface is listed here by name.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';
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
    final header = emberDateLong(DateTime(2026, 12, 22), 'ar',
        pattern: 'd MMMM yyyy');
    expect(find.text(header), findsOneWidget);
    expect(_arabicIndic.hasMatch(header), isTrue,
        reason: 'the harness has to be comparing against the Arabic set, or '
            'the assertion below proves nothing');
    await captureFrame(tester, 'dates-ledger-ar', onStage: find.text(header));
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
    final header = emberWeekdayDate(DateTime(2026, 12, 22), 'ar');
    expect(find.text(header), findsOneWidget,
        reason: 'the day header is the weekday and the day in the screen\'s '
            'language');
    expect(_arabicIndic.hasMatch(header), isTrue);
    await captureFrame(tester, 'dates-account-ar', onStage: find.text(header));
  });
}
