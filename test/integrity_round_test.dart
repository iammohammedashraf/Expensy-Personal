// Regression tests for the financial-integrity round (1.10.2.1): selective
// backup coverage, one backup table registry, trash restore of account splits,
// loan overpayment ceiling, loan interest allocation order, the Gam3ya
// net-worth policy and the CI release guards.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/backup_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider app;

  Future<void> boot() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'a1', name: 'CIB', type: 'bank', balance: 1000, colorValue: 0xFF2A9D8F));
    await app.addAccount(Account(
        id: 'a2', name: 'Cash', type: 'cash', balance: 500, colorValue: 0xFF1565C0));
  }

  Future<void> shutdown() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  }

  group('H1/H2 backup registry and selective coverage', () {
    setUp(boot);
    tearDown(shutdown);

    test('every group table is a real backup table and every table has a group', () {
      final grouped = AppProvider.entityGroupTables.values.expand((x) => x).toSet();
      for (final t in grouped) {
        expect(AppDatabase.backupTables, contains(t), reason: '$t not a backup table');
      }
      // trash_items is deliberately not selectable.
      for (final t in AppDatabase.backupTables.where((t) => t != 'trash_items')) {
        expect(grouped, contains(t), reason: '$t is in no selective group');
      }
    });

    test('validator knows every backup table (one registry)', () {
      expect(BackupValidator.knownTables.containsAll(AppDatabase.backupTables), isTrue);
    });

    test('selective export and import keeps gam3ya, lent payments and account splits', () async {
      await db.insertGam3ya(Gam3ya(
          id: 'g1', name: 'Circle', monthlyAmount: 1000, durationMonths: 5,
          startDate: DateTime(2026, 1, 1), memberCount: 5, adminFee: 0,
          frequency: 'monthly', autoPay: false, accountId: null));
      await db.insertGam3yaPayment(Gam3yaPaymentRecord(
          id: 'gp1', gam3yaId: 'g1', monthIndex: 0, transactionId: null,
          date: DateTime(2026, 1, 1), amount: 1000));
      await db.insertLendedPerson(
          LendedPerson(id: 'p1', name: 'Sam', colorValue: 0xFF123456));
      await db.insertLended(LendedMoney(
          id: 'l1', personId: 'p1', amount: 500, type: 'lent',
          date: DateTime(2026, 1, 2)));
      await db.insertLendedPayment(LendedPayment(
          id: 'lp1', lendedId: 'l1', amount: 100, date: DateTime(2026, 1, 9)));
      await app.addTransaction(
        AppTransaction(
            id: 't1', type: 'expense', amount: 300, description: 'Split pay',
            accountId: 'a1', categoryId: 'cw_general_misc',
            date: DateTime(2026, 1, 5), currency: 'EGP'),
        accountSplits: const [
          AccountSplit(id: 's1', transactionId: 't1', accountId: 'a1', amount: 200),
          AccountSplit(id: 's2', transactionId: 't1', accountId: 'a2', amount: 100),
        ],
      );

      final tables = <String>{
        for (final g in ['transactions', 'gam3ya', 'lent_money'])
          ...AppProvider.entityGroupTables[g]!
      };
      final json = await db.exportSelective(tables);
      for (final t in ['gam3yas', 'gam3ya_payments', 'lended_payments', 'transaction_account_splits']) {
        expect((json[t] as List).length, greaterThan(0), reason: '$t missing from export');
      }
      expect(BackupValidator.validate(json).isValid, isTrue);

      final db2 = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db2);
      await db2.importSelective(json, tables);
      expect((await db2.getGam3yas()).single.id, 'g1');
      expect((await db2.getGam3yaPayments()).single.id, 'gp1');
      expect((await db2.getLendedPayments()).single.id, 'lp1');
      expect((await db2.getAllAccountSplits()).map((s) => s.id).toSet(), {'s1', 's2'});
      await db2.close();
      AppDatabase.setInstanceForTesting(db);
    });

    test('validator flags orphans in the previously unchecked tables', () async {
      final json = await db.exportAll();
      json['gam3ya_payments'] = [
        {'id': 'x', 'gam3ya_id': 'missing', 'month_index': 0, 'date': '2026-01-01', 'amount': 1}
      ];
      json['lended_payments'] = [
        {'id': 'y', 'lended_id': 'missing', 'amount': 1, 'date': '2026-01-01'}
      ];
      json['transaction_account_splits'] = [
        {'id': 'z', 'transaction_id': 'missing', 'account_id': 'a1', 'amount': 1}
      ];
      final preview = BackupValidator.validate(json);
      expect(preview.orphanCount, 3);
      expect(preview.tableCounts['gam3ya_payments'], 1);
      expect(preview.tableCounts['transaction_account_splits'], 1);
    });
  });

  group('M1 trash restore keeps account splits', () {
    setUp(boot);
    tearDown(shutdown);

    test('grouped transaction with account splits restores splits and balances', () async {
      final tx = AppTransaction(
          id: 'g1', type: 'expense', amount: 300, description: 'Grouped',
          accountId: 'a1', categoryId: 'cw_general_misc',
          date: DateTime(2026, 1, 5), currency: 'EGP', transferGroupId: 'grp1');
      await app.addTransaction(tx, accountSplits: const [
        AccountSplit(id: 's1', transactionId: 'g1', accountId: 'a1', amount: 200),
        AccountSplit(id: 's2', transactionId: 'g1', accountId: 'a2', amount: 100),
      ]);
      expect(app.accountById('a1')!.balance, 800);
      expect(app.accountById('a2')!.balance, 400);

      await app.deleteTransactionWithUndo('g1');
      expect(app.accountById('a1')!.balance, 1000);
      expect(app.accountById('a2')!.balance, 500);
      expect(await db.getAllAccountSplits(), isEmpty);

      app.trash = await db.getTrash();
      expect(await app.restoreFromTrash(app.trash.single.id), isTrue);
      expect(app.accountById('a1')!.balance, 800);
      expect(app.accountById('a2')!.balance, 400);
      final rows = await db.getAllAccountSplits();
      expect(rows.map((s) => s.id).toSet(), {'s1', 's2'});
      expect(app.getAccountSplits('g1').length, 2);
    });

    test('undo of a grouped delete restores splits and balances', () async {
      final tx = AppTransaction(
          id: 'g2', type: 'expense', amount: 300, description: 'Grouped',
          accountId: 'a1', categoryId: 'cw_general_misc',
          date: DateTime(2026, 1, 5), currency: 'EGP', transferGroupId: 'grp2');
      await app.addTransaction(tx, accountSplits: const [
        AccountSplit(id: 's3', transactionId: 'g2', accountId: 'a1', amount: 200),
        AccountSplit(id: 's4', transactionId: 'g2', accountId: 'a2', amount: 100),
      ]);
      final undo = await app.deleteTransactionWithUndo('g2');
      undo();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(app.accountById('a1')!.balance, 800);
      expect(app.accountById('a2')!.balance, 400);
      expect((await db.getAllAccountSplits()).length, 2);
    });
  });

  group('M2 Gam3ya net-worth policy', () {
    setUp(boot);
    tearDown(shutdown);

    test('pending contributions are shown but are not part of assets or net worth', () async {
      await app.addGam3ya(Gam3ya(
          id: 'g1', name: 'Circle', monthlyAmount: 1000, durationMonths: 5,
          startDate: DateTime(2026, 1, 1), memberCount: 5, adminFee: 0,
          frequency: 'monthly', autoPay: false, accountId: null));
      await db.insertGam3yaPayment(Gam3yaPaymentRecord(
          id: 'gp1', gam3yaId: 'g1', monthIndex: 0, transactionId: null,
          date: DateTime(2026, 1, 1), amount: 1000));
      app.gam3yaPayments = await db.getGam3yaPayments();
      expect(app.totalGam3yaValue, greaterThan(0));
      expect(
          app.totalWealthAssets,
          closeTo(
              app.totalLiquidAccountsValue +
                  app.totalGoldValue +
                  app.totalAssetsValue +
                  app.totalCertificatesValue +
                  app.totalLentMoneyValue,
              0.001));
    });
  });

  group('M3/M4 loans', () {
    setUp(boot);
    tearDown(shutdown);

    Loan mk(String id, {String timing = 'upfront'}) => Loan(
        id: id, name: 'Loan $id', principal: 300, currency: 'EGP',
        startDate: DateTime(2026, 1, 1), endDate: DateTime(2026, 4, 1),
        accountId: 'a1', interestMode: 'fixed', interestFixed: 30,
        interestTiming: timing);

    test('overpayment is rejected and changes nothing', () async {
      await app.addLoan(mk('L1'));
      final loan = app.loans.single; // payable 330
      await expectLater(app.payLoanInstallment(loan, amount: 400),
          throwsA(isA<LoanOverpaymentException>()));
      expect(app.loanPayments, isEmpty);
      expect(app.accountById('a1')!.balance, 1000);
    });

    test('paying exactly what is left settles the loan; more is refused', () async {
      await app.addLoan(mk('L2'));
      final before = app.accountById('a1')!.balance;
      var loan = app.loans.single;
      await app.payLoanInstallment(loan, amount: 130);
      await app.payLoanInstallment(loan, amount: 100);
      await expectLater(app.payLoanInstallment(loan, amount: 101),
          throwsA(isA<LoanOverpaymentException>()));
      await app.payLoanInstallment(loan, amount: 100);
      loan = app.loans.single;
      expect(loan.isSettled, isTrue);
      expect(app.loanRemaining(loan), 0);
      expect(app.accountById('a1')!.balance, closeTo(before - 330, 0.01));
      // Nothing is left to pay, so even a default payment is refused.
      await expectLater(app.payLoanInstallment(loan),
          throwsA(isA<LoanOverpaymentException>()));
      expect(app.loanPayments.length, 3);
    });

    test('default payment is capped to what is left', () async {
      await app.addLoan(mk('L3', timing: 'amortized'));
      final loan = app.loans.single; // 110 per month
      await app.payLoanInstallment(loan, amount: 300);
      await app.payLoanInstallment(loan); // schedule says 110, only 30 left
      expect(app.loanTotalPaid(loan), closeTo(330, 0.01));
    });

    test('editing a payment above the total is refused', () async {
      await app.addLoan(mk('L4'));
      final loan = app.loans.single;
      await app.payLoanInstallment(loan, amount: 130);
      final p = app.loanPayments.single;
      await expectLater(
          app.updateLoanPayment(LoanPayment(
              id: p.id, loanId: p.loanId, date: p.date, amount: 400,
              currency: 'EGP', accountId: p.accountId)),
          throwsA(isA<LoanOverpaymentException>()));
      expect(app.loanPayments.single.amount, 130);
    });

    test('interest allocation follows payment dates, not entry order', () async {
      await app.addLoan(mk('L5'));
      final loan = app.loans.single;
      // Entered newest first.
      await app.payLoanInstallment(loan, amount: 100, date: DateTime(2026, 3, 1));
      await app.payLoanInstallment(loan, amount: 100, date: DateTime(2026, 2, 1));
      await app.payLoanInstallment(loan, amount: 130, date: DateTime(2026, 1, 1));
      final items = app.loanInterestItems()
        ..sort((a, b) => a.date.compareTo(b.date));
      expect(items.length, 1); // upfront interest sits on the first dated payment
      expect(items.single.date, DateTime(2026, 1, 1));
      expect(items.single.amount, closeTo(30, 0.01));
    });
  });

  group('M5/H3 release guards', () {
    final wf = File('.github/workflows/build.yml').readAsStringSync();

    test('static analysis is a blocking CI step', () {
      expect(wf.contains('flutter analyze'), isTrue);
      expect(RegExp(r'flutter analyze[^\n]*\|\|\s*true').hasMatch(wf), isFalse);
    });

    String stepNamed(String name) {
      final start = wf.indexOf('- name: $name');
      expect(start, isNonNegative, reason: 'no step named "$name"');
      final next = wf.indexOf('\n      - ', start + 1);
      return next == -1 ? wf.substring(start) : wf.substring(start, next);
    }

    test('only a tag publishes a release', () {
      final publish = stepNamed("Publish this build as its version's release");
      expect(publish.contains("if: startsWith(github.ref, 'refs/tags/')"), isTrue,
          reason: 'a push to main must build without publishing');
      expect(wf.contains('ref: main'), isFalse,
          reason: 'a tag run must build the tagged commit, not main');
    });

    test('a published asset is never written over', () {
      final publish = stepNamed("Publish this build as its version's release");
      expect(publish.contains('--clobber'), isFalse,
          reason: 'a release that already carries its asset is not replaced');
      expect(publish.contains('a new build takes a new number'), isTrue,
          reason: 'the stop must say what to do next');
    });

    test('a release is never signed with a throwaway key', () {
      expect(wf.contains('keytool -genkeypair'), isFalse);
      expect(wf.contains('SIGNING_KEYSTORE_BASE64'), isTrue);
      expect(wf.contains('exit 1'), isTrue);
      expect(wf.toLowerCase().contains('fingerprint'), isTrue);
    });
  });
}
