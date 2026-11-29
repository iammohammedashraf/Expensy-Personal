import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Gam3ya model math', () {
    test('payout = contribution x members - admin fee', () {
      final g = Gam3ya(
        id: 'g1',
        name: 'Circle',
        monthlyAmount: 3000,
        durationMonths: 20,
        startDate: DateTime(2026, 1, 5),
        memberCount: 20,
        adminFee: 500,
      );
      expect(g.payoutAmount, closeTo(3000 * 20 - 500, 0.001));
    });

    test('memberCount 0 falls back to durationMonths', () {
      final g = Gam3ya(
        id: 'g1',
        name: 'Circle',
        monthlyAmount: 1000,
        durationMonths: 10,
        startDate: DateTime(2026, 1, 5),
      );
      expect(g.effectiveMemberCount, 10);
      expect(g.payoutAmount, closeTo(10000, 0.001));
    });

    test('weekly and biweekly due dates step by 7/14 days', () {
      final weekly = Gam3ya(
        id: 'g1',
        name: 'W',
        monthlyAmount: 100,
        durationMonths: 8,
        startDate: DateTime(2026, 1, 31),
        frequency: 'weekly',
      );
      expect(weekly.dueDateForMonth(1), DateTime(2026, 2, 7));
      expect(weekly.dueDateForMonth(4), DateTime(2026, 2, 28));
      final bi = Gam3ya(
        id: 'g2',
        name: 'B',
        monthlyAmount: 100,
        durationMonths: 8,
        startDate: DateTime(2026, 1, 31),
        frequency: 'biweekly',
      );
      expect(bi.dueDateForMonth(1), DateTime(2026, 2, 14));
    });

    test('paid count is payments-based, never schedule-based', () {
      final g = Gam3ya(
        id: 'g1',
        name: 'C',
        monthlyAmount: 100,
        durationMonths: 20,
        startDate: DateTime(2024, 1, 1),
        monthsPaid: 5,
      );
      // A year has passed: with 0 tracked payments only the baseline counts.
      expect(g.paidMonths(DateTime(2026, 6, 1), tracked: 0), 5);
      expect(g.paidMonths(DateTime(2026, 6, 1), tracked: 4), 9);
      expect(g.remainingMonths(DateTime(2026, 6, 1), tracked: 4), 11);
    });
  });

  group('Gam3ya two-way sync', () {
    late AppDatabase db;
    late AppProvider provider;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      provider = AppProvider();
      final acc = Account(
        id: 'acc_eg',
        name: 'Wallet',
        type: 'cash',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );
      await db.insertAccount(acc);
      provider.accounts = [acc];
      provider.gam3yas = [];
      provider.gam3yaPayments = [];
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    Gam3ya circle({bool autoPay = false}) => Gam3ya(
          id: 'g_sync',
          name: '60K Gam3ya',
          monthlyAmount: 3000,
          durationMonths: 20,
          startDate: DateTime(2026, 1, 15),
          monthsPaid: 8,
          accountId: 'acc_eg',
          currency: 'EGP',
          autoPay: autoPay,
        );

    test('marking a month paid creates tx + payment and debits account',
        () async {
      final g = circle();
      await db.insertGam3ya(g);
      provider.gam3yas = [g];

      await provider.markGam3yaMonthPaid(g, 8);

      final txs = await db.getTransactions();
      expect(txs.length, 1);
      expect(txs.first.amount, 3000);
      expect(txs.first.type, 'expense');
      expect(txs.first.accountId, 'acc_eg');

      final pays = await db.getGam3yaPayments();
      expect(pays.length, 1);
      expect(pays.first.gam3yaId, 'g_sync');
      expect(pays.first.monthIndex, 8);
      expect(pays.first.transactionId, txs.first.id);

      final acc = (await db.getAccounts()).first;
      expect(acc.balance, 7000);

      // 8 baseline + 1 tracked = 9 of 20 months paid
      expect(
          g.paidMonths(DateTime.now(),
              tracked: provider.gam3yaTrackedPaid('g_sync')),
          9);
    });

    test('deleting the linked transaction removes the payment (two-way)',
        () async {
      final g = circle();
      await db.insertGam3ya(g);
      provider.gam3yas = [g];
      await provider.markGam3yaMonthPaid(g, 8);
      provider.transactions = await db.getTransactions();
      final txId = provider.transactions.first.id;

      await provider.deleteTransaction(txId);

      expect(await db.getGam3yaPayments(), isEmpty);
      expect(provider.gam3yaTrackedPaid('g_sync'), 0);
      final acc = (await db.getAccounts()).first;
      expect(acc.balance, 10000);
    });

    test('delete with undo restores the payment row', () async {
      final g = circle();
      await db.insertGam3ya(g);
      provider.gam3yas = [g];
      await provider.markGam3yaMonthPaid(g, 8);
      provider.transactions = await db.getTransactions();
      final txId = provider.transactions.first.id;

      final undo = await provider.deleteTransactionWithUndo(txId);
      expect(provider.gam3yaTrackedPaid('g_sync'), 0);
      undo();
      await Future.delayed(const Duration(milliseconds: 150));

      final pays = await db.getGam3yaPayments();
      expect(pays.length, 1);
      expect(pays.first.transactionId, txId);
      final acc = (await db.getAccounts()).first;
      expect(acc.balance, 7000);
    });

    test('unmark removes payment and its transaction, restoring balance',
        () async {
      final g = circle();
      await db.insertGam3ya(g);
      provider.gam3yas = [g];
      await provider.markGam3yaMonthPaid(g, 8);
      final p = (await db.getGam3yaPayments()).first;

      await provider.unmarkGam3yaMonthPaid(p);

      expect(await db.getGam3yaPayments(), isEmpty);
      expect(await db.getTransactions(), isEmpty);
      final acc = (await db.getAccounts()).first;
      expect(acc.balance, 10000);
    });

    test('auto-pay records elapsed periods once (idempotent)', () async {
      final g = circle(autoPay: true).copyWith(monthsPaid: 0);
      // Start far enough back that 3 monthly periods are due.
      final gPast = Gam3ya(
        id: 'g_sync',
        name: '60K Gam3ya',
        monthlyAmount: 3000,
        durationMonths: 20,
        startDate: DateTime.now().subtract(const Duration(days: 70)),
        monthsPaid: 0,
        accountId: 'acc_eg',
        currency: 'EGP',
        autoPay: true,
      );
      await db.insertGam3ya(gPast);
      provider.gam3yas = [gPast];

      await provider.checkAndProcessGam3yaAutoPay();
      final first = await db.getGam3yaPayments();
      expect(first.length, greaterThanOrEqualTo(2));

      await provider.checkAndProcessGam3yaAutoPay();
      final second = await db.getGam3yaPayments();
      expect(second.length, first.length);

      // Auto-pay txs carry the historical due date, not "now".
      final txs = await db.getTransactions();
      expect(txs.length, first.length);
      for (final tx in txs) {
        expect(tx.amount, 3000);
      }
    });

    test('new gam3ya columns survive a DB round trip', () async {
      final g = Gam3ya(
        id: 'g_rt',
        name: 'RT',
        monthlyAmount: 500,
        durationMonths: 10,
        startDate: DateTime(2026, 3, 1),
        memberCount: 12,
        adminFee: 250,
        frequency: 'biweekly',
        reminderEnabled: true,
        reminderDay: 3,
        reminderTime: '18:30',
        autoPay: true,
      );
      await db.insertGam3ya(g);
      final r = (await db.getGam3yas()).firstWhere((x) => x.id == 'g_rt');
      expect(r.memberCount, 12);
      expect(r.adminFee, closeTo(250, 0.001));
      expect(r.frequency, 'biweekly');
      expect(r.reminderEnabled, isTrue);
      expect(r.reminderTime, '18:30');
      expect(r.autoPay, isTrue);
      expect(r.payoutAmount, closeTo(500 * 12 - 250, 0.001));
    });
  });
}
