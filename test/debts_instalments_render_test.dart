// The Debts & Loans module had no frames at all: five screens nobody had
// looked at since they were written. This draws them at phone size, in both
// languages, in the theme the app actually uses, so the Ember pass on them can
// be judged before and after instead of described.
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
import 'package:expensy/screens/debt_detail_screen.dart';
import 'package:expensy/screens/debts_loans_screen.dart';
import 'package:expensy/screens/lended_screen.dart';
import 'package:expensy/screens/loan_detail_screen.dart';
import 'package:expensy/screens/loans_screen.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



/// A module with something in every tab: money he lent, money he borrowed, a
/// loan with a bank, and an instalment plan on a card.
Future<AppProvider> _seed({String lang = 'en'}) async {
  // The language goes where the app reads it, before the provider loads.
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': lang}),
  });
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
    id: 'acc_valu',
    name: 'Valu',
    type: 'credit',
    balance: -8400,
    currency: 'EGP',
    colorValue: 0xFF6A1B9A,
    creditLimit: 25000,
    cardHolderName: 'MOHAMED ASHRAF',
    cardNumberLast4: '4417',
    cardExpiry: '09/29',
  ));
  for (final c in [
    ['cat_bills', 'Bills', 'expense'],
    ['cat_home', 'Home', 'expense'],
    ['cat_salary', 'Salary', 'income'],
  ]) {
    await app.addCategory(AppCategory(
        id: c[0], name: c[1], type: c[2], colorValue: 0xFF2E7D32));
  }

  await app.addLendedPerson(
      LendedPerson(id: 'p_mom', name: 'Mom', colorValue: 0xFF2A9D8F));
  await app.addLendedPerson(
      LendedPerson(id: 'p_omar', name: 'Omar', colorValue: 0xFFE76F51));

  // He lent Mom two amounts, one of them partly paid back.
  await app.addLended(LendedMoney(
    id: 'l_mom_1',
    personId: 'p_mom',
    amount: 3000,
    type: 'lent',
    accountId: 'acc_cib',
    date: DateTime(2026, 11, 20, 14, 30),
    // Behind him, so the module's overdue caption has something to say: the
    // caption is a string of its own and has to be seen in both languages.
    dueDate: DateTime(2026, 11, 28),
    paidAmount: 1000,
    notes: 'Kitchen',
  ));
  await app.addLended(LendedMoney(
    id: 'l_mom_2',
    personId: 'p_mom',
    amount: 450,
    type: 'lent',
    accountId: 'acc_cib',
    date: DateTime(2026, 12, 5, 19, 5),
    dueDate: DateTime(2027, 1, 10),
  ));
  // And he borrowed from Omar, still owed.
  await app.addLended(LendedMoney(
    id: 'l_omar_1',
    personId: 'p_omar',
    amount: 1200,
    type: 'borrowed',
    accountId: 'acc_cib',
    date: DateTime(2026, 12, 2, 11, 15),
    // Also behind, on the side he owes, so both halves of the caption render.
    dueDate: DateTime(2026, 11, 15),
  ));

  await app.addLoan(Loan(
    id: 'loan_car',
    name: 'Car loan',
    principal: 60000,
    currency: 'EGP',
    startDate: DateTime(2026, 3, 1),
    endDate: DateTime(2028, 3, 1),
    accountId: 'acc_cib',
    reminderEnabled: true,
    reminderDay: 5,
    reminderTime: '09:00',
    notes: 'NBE, 24 months',
  ));

  // The instalment plan that hangs on the card, so the loans & instalments tab
  // and the card instalments screen both have something to draw.
  await app.addRecurring(RecurringPayment(
    id: 'rec_iphone',
    name: 'iPhone 17',
    accountId: 'acc_valu',
    categoryId: 'cat_bills',
    amount: 2100,
    freqVal: 1,
    freqUnit: 'months',
    startDate: DateTime(2026, 3, 5),
    nextDate: DateTime(2026, 12, 5),
    endDate: DateTime(2027, 1, 5),
    paidPayments: 10,
    recurringType: 'installment',
  ));

  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _host(AppProvider app, Widget child, {required String lang}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(),
        home: RepaintBoundary(key: shotKey, child: child),
      ),
    );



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

  Future<AppProvider> open(WidgetTester tester, Widget Function(AppProvider)
      build, {required String lang}) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await _seed(lang: lang);
    await tester.pumpWidget(_host(app, build(app), lang: lang));
    await settle(tester);
    return app;
  }

  for (final lang in const ['en', 'ar']) {
    final suffix = lang == 'en' ? '' : '-$lang';

    testWidgets('the module shell, every tab ($lang)', (tester) async {
      await open(tester, (_) => const DebtsLoansScreen(), lang: lang);
      await captureFrame(tester, 'debts-1-all$suffix');

      // Two tabs since the revamp: the people list, then the loans.
      for (final tab in [
        [1, 'debts-2-loans'],
      ]) {
        await tester.tap(find.byKey(Key('debtsTab${tab[0]}')));
        await settle(tester);
        await captureFrame(tester, '${tab[1]}$suffix');
      }
    });

    testWidgets('the loans list ($lang)', (tester) async {
      await open(tester, (_) => const LoansScreen(), lang: lang);
      await captureFrame(tester, 'loans-1-list$suffix');
    });

    // The mark has to disappear as well as appear: a frame of the overdue
    // state alone proves half of it. This one is the same screen with a loan
    // that is current, so the two can be read against each other.
    testWidgets('the loans list with nothing overdue ($lang)', (tester) async {
      final app = await open(tester, (_) => const LoansScreen(), lang: lang);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dueDay = today.day + 2 > 28 ? 28 : today.day + 2;
      final loan = app.loans.first;
      await app.updateLoan(loan.copyWith(
        startDate: DateTime(today.year, today.month, 1),
        endDate: DateTime(today.year + 2, today.month, 1),
        reminderDay: dueDay,
      ));
      await tester.pumpWidget(_host(app, const LoansScreen(), lang: lang));
      await settle(tester);
      expect(app.loanOverdueAmount(app.loans.first), 0,
          reason: 'this frame is the nothing-overdue state');
      await captureFrame(tester, 'loans-2-current$suffix');
    });

    testWidgets('a loan, opened from the debts module ($lang)', (tester) async {
      await open(tester, (app) => LoanDetailScreen(loan: app.loans.first),
          lang: lang);
      await captureFrame(tester, 'loan-detail-1$suffix');
    });


    // The rows the add form writes for instalments he paid before the loan
    // reached the app. They are real history, and the log has to say so
    // rather than let them read as payments he logged.
    testWidgets('a loan whose early instalments came from the add form ($lang)',
        (tester) async {
      final app = await open(tester, (_) => const LoansScreen(), lang: lang);
      final now = DateTime.now();
      final start = DateTime(now.year, now.month - 5, 1);
      await app.addLoan(
        Loan(
          id: 'ln_seeded',
          // A loan name is his data, not UI copy: it is never translated.
          name: 'Furniture',
          principal: 1200,
          currency: 'EGP',
          startDate: start,
          endDate: DateTime(start.year + 1, start.month, 1),
          reminderDay: 12,
        ),
        alreadyPaid: 3,
      );
      final seeded = app.loans.firstWhere((l) => l.id == 'ln_seeded');
      expect(app.loanPaymentsFor(seeded.id).length, 3,
          reason: 'this frame is about the seeded rows');
      await tester.pumpWidget(_host(app, LoanDetailScreen(loan: seeded), lang: lang));
      await settle(tester);
      await captureFrame(tester, 'loan-seeded-1$suffix');
    });

    testWidgets('a lent record ($lang)', (tester) async {
      await open(
          tester,
          (app) =>
              DebtDetailScreen(entry: app.lended.firstWhere((l) => l.id == 'l_mom_1')),
          lang: lang);
      await captureFrame(tester, 'debt-detail-1$suffix');
    });

    testWidgets('the people he lent to ($lang)', (tester) async {
      await open(tester, (_) => const LendedScreen(), lang: lang);
      await captureFrame(tester, 'lended-1-list$suffix');
    });
  }
}
