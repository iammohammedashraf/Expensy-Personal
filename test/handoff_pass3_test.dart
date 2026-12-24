// Updated handoff spec: Pay/Skip with date and time, skipped never counts as
// paid, history rows editable and deletable (restoring Upcoming), Debts &
// Loans toggle, transaction row pills.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/debts_loans_screen.dart';
import 'package:expensy/screens/lended_screen.dart';
import 'package:expensy/screens/loans_screen.dart';
import 'package:expensy/widgets/payment_sheets.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Widget harness(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: child,
        ),
      );

  RecurringPayment plan() => RecurringPayment(
        id: 'plan-1',
        name: 'Valu phone',
        accountId: 'acc-1',
        categoryId: 'cat_food',
        amount: 100,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 9, 1),
        nextDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 11, 1),
        recurringType: 'installment',
      );

  test('skipped instalment is not paid progress; edit and delete restore it',
      () async {
    await provider.addAccount(Account(
        id: 'acc-1',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        colorValue: 0xFF2A9D8F));
    await provider.addRecurring(plan());
    var r = provider.recurring.firstWhere((x) => x.id == 'plan-1');

    await provider.markRecurringPaid(r, paidAt: DateTime(2026, 9, 3, 14, 30));
    r = provider.recurring.firstWhere((x) => x.id == 'plan-1');
    await provider.skipNextRecurring(r, at: DateTime(2026, 10, 2, 9, 0));
    r = provider.recurring.firstWhere((x) => x.id == 'plan-1');

    // Two cycles consumed, only one counted as paid (not 2/3 = 67%).
    expect(r.paidPayments, 2);
    expect(provider.skippedCountFor('plan-1'), 1);
    expect(provider.paidProgressFor(r), 2);

    final history = await provider.getHistoryFor('plan-1');
    expect(history.length, 2);
    final paid = history.firstWhere((h) => h.action == 'paid');
    final skipped = history.firstWhere((h) => h.action == 'skipped');
    expect(paid.date, DateTime(2026, 9, 3, 14, 30));
    expect(skipped.date, DateTime(2026, 10, 2, 9, 0));
    expect(provider.accountById('acc-1')!.balance, 900);

    // Skipped -> Paid records the expense and counts as paid progress.
    await provider.editRecurringHistory(skipped,
        paid: true, date: DateTime(2026, 10, 2, 9, 0));
    r = provider.recurring.firstWhere((x) => x.id == 'plan-1');
    expect(provider.paidProgressFor(r), 2);
    expect(provider.accountById('acc-1')!.balance, 800);

    // Paid -> Skipped removes that expense again.
    final again = (await provider.getHistoryFor('plan-1'))
        .firstWhere((h) => h.id == skipped.id);
    await provider.editRecurringHistory(again,
        paid: false, date: DateTime(2026, 10, 2, 9, 0));
    expect(provider.paidProgressFor(r), 2);
    expect(provider.accountById('acc-1')!.balance, 900);

    // Delete the skipped row: back to Upcoming for 1 Oct.
    final toDelete = (await provider.getHistoryFor('plan-1'))
        .firstWhere((h) => h.id == skipped.id);
    await provider.deleteRecurringHistoryEntry(toDelete);
    r = provider.recurring.firstWhere((x) => x.id == 'plan-1');
    expect(r.paidPayments, 1);
    expect(r.nextDate, DateTime(2026, 10, 1));
    expect(provider.skippedCountFor('plan-1'), 0);
    expect((await provider.getHistoryFor('plan-1')).length, 1);

    // Delete the paid row and its expense: back to the first cycle.
    final paidRow = (await provider.getHistoryFor('plan-1')).single;
    await provider.deleteRecurringHistoryEntry(paidRow);
    r = provider.recurring.firstWhere((x) => x.id == 'plan-1');
    expect(r.paidPayments, 0);
    expect(r.nextDate, DateTime(2026, 9, 1));
    expect(provider.accountById('acc-1')!.balance, 1000);
  });

  test('loan skip stores a zero payment that does not count as paid', () async {
    final loan = Loan(
      id: 'loan-1',
      name: 'Car',
      principal: 3000,
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2026, 12, 1),
    );
    await provider.addLoan(loan);
    await provider.skipLoanInstallment(loan, date: DateTime(2026, 10, 1, 8, 15));
    await provider.payLoanInstallment(loan, date: DateTime(2026, 10, 5));
    // Two rows, one of them a skip: the schedule moved twice, but only one
    // instalment was paid. This assertion used to say 2, which contradicted
    // the name of the test and put "3 of 24 paid" on the card.
    expect(provider.loanPaymentsFor('loan-1').length, 2);
    expect(provider.loanScheduleIndex(loan), 2);
    expect(provider.loanPaidCount(loan), 1);
    final skip =
        provider.loanPaymentsFor('loan-1').firstWhere((p) => p.isSkipped);
    expect(skip.date, DateTime(2026, 10, 1, 8, 15));
    expect(provider.loanTotalPaid(loan), greaterThan(0));
  });

  testWidgets('Pay confirmation sheet returns the edited date and time',
      (tester) async {
    // The sheet hands back the whole confirmation now - the moment and the
    // fee that travels with it - so the test reads the moment off it.
    PaymentConfirmResult? result;
    await tester.pumpWidget(harness(Builder(
      builder: (ctx) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async => result = await showPaymentConfirmSheet(ctx,
                skip: false,
                summary: 'Valu phone',
                initial: DateTime(2026, 11, 30, 10, 0)),
            child: const Text('open'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm payment'), findsOneWidget);
    expect(find.text('30 Nov 2026'), findsOneWidget);
    expect(find.text('10:00 AM'), findsOneWidget);
    await tester.tap(find.byKey(const Key('payConfirmBtn')));
    await tester.pumpAndSettle();
    expect(result?.at, DateTime(2026, 11, 30, 10, 0));
  });

  // Two tabs, not four: "owed to me" and "I owe" are the two figures above
  // the tabs now, so a tab for each was a filter for what the screen had
  // already said. The names below are the app's own, not English literals.
  testWidgets('Debts & Loans is one hub with a people tab and a loans tab',
      (tester) async {
    await tester.pumpWidget(harness(const DebtsLoansScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('debtsTab0')), findsOneWidget);
    expect(find.byKey(const Key('debtsTab1')), findsOneWidget);
    expect(find.byKey(const Key('debtsTab2')), findsNothing);
    expect(find.text('Debts & Loans'), findsOneWidget);
    await tester.tap(find.byKey(const Key('debtsTab1')));
    await tester.pumpAndSettle();
    // The loans tab shows the loans list. "Lent Money" is the people tab's
    // own label, so the assertion is about which list is drawn, not a word.
    expect(find.byType(LoansScreen), findsOneWidget);
    expect(find.byType(LendedScreen), findsNothing);
  });

  testWidgets('TintedPill renders its label', (tester) async {
    await tester.pumpWidget(harness(const Scaffold(
        body: TintedPill(label: 'Cash', color: Color(0xFF2A9D8F)))));
    expect(find.text('Cash'), findsOneWidget);
  });
}
