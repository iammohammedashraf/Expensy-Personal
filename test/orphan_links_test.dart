// Deleting a ledger entry must not leave anything pointing at it. A circle
// payment is not a bystander: the entry IS the payment, so the provider's
// two-way sync takes the payment row with it (and puts the circle's month back
// to unpaid). A bill share keeps its row, because the share happened whether
// or not the entry survives, and only its link goes null.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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

  test('deleting an entry leaves no row pointing at it', () async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));

    final now = DateTime.now();
    final catId = app.categories.first.id;

    await app.addTransaction(AppTransaction(
      id: 'tx_g',
      type: 'expense',
      amount: 500,
      description: 'Circle',
      accountId: 'a1',
      categoryId: catId,
      date: now,
    ));
    await app.addGam3ya(Gam3ya(
      id: 'g1',
      name: 'Family',
      monthlyAmount: 500,
      durationMonths: 6,
      startDate: DateTime(now.year, now.month, 1),
      memberCount: 6,
      turnMonth: 2,
    ));
    await app.load();
    await db.insertGam3yaPayment(Gam3yaPaymentRecord(
      id: 'gp1',
      gam3yaId: 'g1',
      monthIndex: 0,
      transactionId: 'tx_g',
      date: now,
      amount: 500,
      currency: 'EGP',
      accountId: 'a1',
      createdAt: now,
    ));
    await app.load();

    expect(app.gam3yaTrackedPaid('g1'), 1);

    await app.deleteTransaction('tx_g');
    await app.load();

    final payments = await db.getGam3yaPayments();
    // The payment went with the entry, so nothing is left pointing at it.
    expect(payments.where((p) => p.id == 'gp1'), isEmpty,
        reason: 'a circle payment does not outlive the entry that paid it');
    expect(app.gam3yaTrackedPaid('g1'), 0);
    expect((await db.orphanCensus())['gam3ya_payments.transaction_id -> transactions.id'],
        isNull);
  });

  test('deleting a category files its rows somewhere, never nowhere',
      () async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    // A category he made, not a system one: the system ones are re-seeded on
    // load and would come straight back.
    final oldCat = AppCategory(
        id: 'cat_old', name: 'Old', type: 'expense', colorValue: 0xFF112233);
    final newCat = AppCategory(
        id: 'cat_new', name: 'New', type: 'expense', colorValue: 0xFF445566);
    await app.addCategory(oldCat);
    await app.addCategory(newCat);
    await app.addTransaction(AppTransaction(
      id: 'tx1',
      type: 'expense',
      amount: 10,
      description: 'Filed',
      accountId: 'a1',
      categoryId: oldCat.id,
      date: DateTime.now(),
    ));
    await app.load();

    expect(await app.categoryUsage(oldCat.id), 1);
    await app.deleteCategoryInto(oldCat.id, newCat.id);
    await app.load();

    final moved = app.transactions.firstWhere((t) => t.id == 'tx1');
    expect(moved.categoryId, newCat.id);
    expect(app.categories.any((c) => c.id == oldCat.id), isFalse);
    expect((await db.orphanCensus())['transactions.category_id -> categories.id'],
        isNull);
  });

  test('the census finds a link that points at nothing', () async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    await app.addTransaction(AppTransaction(
      id: 'tx1',
      type: 'expense',
      amount: 10,
      description: 'Orphan',
      accountId: 'a1',
      categoryId: 'no_such_category',
      date: DateTime.now(),
    ));
    await app.load();

    final report = await db.orphanCensus();
    expect(report['transactions.category_id -> categories.id'], 1);

    // Deleting the entry clears the row it came from, so the census is clean.
    await app.deleteTransaction('tx1');
    await app.load();
    final after = await db.orphanCensus();
    expect(after['transactions.category_id -> categories.id'], isNull);
  });
}
