// test/lended_partial_payments_test.dart
// Partial payments against a lend/borrow entry: outstanding maths and the
// database round-trip that keeps the payment history.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';

LendedMoney _entry({
  double amount = 1000,
  double paid = 0,
  String type = 'lent',
  bool settled = false,
}) =>
    LendedMoney(
      id: 'l1',
      personId: 'p1',
      amount: amount,
      type: type,
      date: DateTime(2026, 3, 1),
      isSettled: settled,
      paidAmount: paid,
    );

void main() {
  group('outstanding maths', () {
    test('a fresh entry owes the full amount', () {
      final l = _entry();
      expect(l.outstanding, 1000);
      expect(l.isCleared, isFalse);
      expect(l.hasPartialPayments, isFalse);
    });

    test('partial payments reduce what is owed', () {
      final l = _entry(paid: 400);
      expect(l.outstanding, 600);
      expect(l.isCleared, isFalse);
      expect(l.hasPartialPayments, isTrue);
    });

    test('overpaying never reports a negative balance', () {
      final l = _entry(paid: 1200);
      expect(l.outstanding, 0);
      expect(l.isCleared, isTrue);
    });

    test('round-trips through a map without losing the paid amount', () {
      final back = LendedMoney.fromMap(_entry(paid: 250).toMap());
      expect(back.paidAmount, 250);
      expect(back.outstanding, 750);
    });
  });

  group('database', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
    });

    tearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    test('stores payments and reads them back', () async {
      await db.insertLended(_entry(paid: 300));
      await db.insertLendedPayment(LendedPayment(
        id: 'pay1',
        lendedId: 'l1',
        amount: 300,
        date: DateTime(2026, 3, 10),
      ));

      final entries = await db.getLended();
      expect(entries.single.paidAmount, 300);
      expect(entries.single.outstanding, 700);

      final payments = await db.getLendedPayments();
      expect(payments.single.amount, 300);
      expect(payments.single.lendedId, 'l1');

      await db.deleteLendedPaymentsFor('l1');
      expect(await db.getLendedPayments(), isEmpty);
    });

    test('the payment table is part of the backup set', () {
      expect(AppDatabase.backupTables, contains('lended_payments'));
    });
  });
}
