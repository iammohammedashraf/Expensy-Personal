// test/account_list_merged_rows_test.dart
// The account page's list is one list: the transactions plus the lends, the
// gam3ya turns and the loan instalments that moved the same account. A lend
// writes its own table and a raw balance delta, so it was never a row of the
// list at all - which is what he saw when the Money in / out chip showed one
// transfer and the page's own linked rows showed a lend that was missing.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';


import 'support/test_theme.dart';
import 'support/figure_words.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider provider;

  setUp(() {
    provider = AppProvider();
    provider.accounts = [
      Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1450,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ),
    ];
    provider.lendedPeople = [
      LendedPerson(id: 'p1', name: 'Mom', colorValue: 0xFF43A047),
    ];
    provider.lended = [
      LendedMoney(
        id: 'l1',
        personId: 'p1',
        amount: 5000,
        type: 'lent',
        accountId: 'a1',
        date: DateTime(2026, 12, 22),
      ),
    ];
    provider.gam3yas = [
      Gam3ya(
        id: 'g1',
        name: 'Work circle',
        monthlyAmount: 500,
        durationMonths: 10,
        startDate: DateTime(2026, 6, 1),
        accountId: 'a1',
      ),
    ];
    provider.gam3yaPayments = [
      Gam3yaPaymentRecord(
        id: 'gp1',
        gam3yaId: 'g1',
        monthIndex: 0,
        date: DateTime(2026, 12, 21),
        amount: 500,
        accountId: 'a1',
      ),
    ];
    provider.loans = [
      Loan(
        id: 'ln1',
        name: 'Car loan',
        principal: 24000,
        currency: 'EGP',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2027, 1, 1),
        accountId: 'a1',
      ),
    ];
    provider.loanPayments = [
      LoanPayment(
        id: 'lp1',
        loanId: 'ln1',
        date: DateTime(2026, 12, 20),
        amount: 1200,
        currency: 'EGP',
        accountId: 'a1',
      ),
    ];
    provider.transactions = [
      AppTransaction(
        id: 't1',
        type: 'income',
        amount: 2000,
        description: 'Salary',
        accountId: 'a1',
        categoryId: 'salary',
        date: DateTime(2026, 12, 23),
      ),
      AppTransaction(
        id: 't2',
        type: 'expense',
        amount: 700,
        description: 'Transfer out',
        accountId: 'a1',
        categoryId: 'sys_transfer',
        date: DateTime(2026, 12, 19),
        transferGroupId: 'grp1',
      ),
    ];
  });

  tearDown(() {
    provider.dispose();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 5000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await loadTestFonts();
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: provider,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: testTheme(),
        home: const AccountDetailScreen(accountId: 'a1'),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
  }

  /// Taps a figure of the summary line where its words are drawn. The chip
  /// row scrolls sideways and its last chip can sit outside the viewport, so
  /// the figure that carries the same name is the reliable way in.
  Future<void> tapFigure(WidgetTester tester, String needle) async {
    final paragraph = tester.renderObject<RenderParagraph>(find.descendant(
      of: find.byKey(const Key('accFigures')),
      matching: find.byType(RichText),
    ));
    // The needle is looked for in the span the screen builds, not in the
    // paragraph's plain text: the two carry the same characters in the same
    // order, one for one, so the offsets the boxes are read at still line up.
    final plain = tester
        .widget<Text>(find.byKey(const Key('accFigures')))
        .textSpan!
        .toPlainText();
    final at = plain.indexOf(needle);
    expect(at, greaterThanOrEqualTo(0), reason: 'no "$needle" in: $plain');
    final box = paragraph
        .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + needle.length))
        .first;
    await tester.tapAt(paragraph.localToGlobal(
        Offset((box.left + box.right) / 2, (box.top + box.bottom) / 2)));
  }

  testWidgets('a lend, a turn and an instalment are rows of the list',
      (tester) async {
    await open(tester);
    expect(find.byKey(const Key('accExtra_lend:l1')), findsOneWidget);
    expect(find.byKey(const Key('accExtra_gam3ya:gp1')), findsOneWidget);
    expect(find.byKey(const Key('accExtra_loan:lp1')), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);
  });

  testWidgets('Money in / out shows what moved and nothing else',
      (tester) async {
    await open(tester);
    final l10n = AppLocalizations.of(
        tester.element(find.byType(AccountDetailScreen)))!;
    await tapFigure(tester, figureWords(l10n.accountDetail_filterDw));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('accExtra_lend:l1')), findsOneWidget);
    expect(find.byKey(const Key('accExtra_gam3ya:gp1')), findsOneWidget);
    expect(find.byKey(const Key('accExtra_loan:lp1')), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
  });

  testWidgets('Income shows the salary and none of them', (tester) async {
    await open(tester);
    final l10n = AppLocalizations.of(
        tester.element(find.byType(AccountDetailScreen)))!;
    await tapFigure(tester, figureWords(l10n.accounts_income));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Salary'), findsOneWidget);
    expect(find.byKey(const Key('accExtra_lend:l1')), findsNothing);
    expect(find.byKey(const Key('accExtra_gam3ya:gp1')), findsNothing);
    expect(find.byKey(const Key('accExtra_loan:lp1')), findsNothing);
  });
}
