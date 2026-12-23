// test/duplicate_detection_test.dart
// What counts as the same payment entered twice, and what only looks like it.
// He reported on 23 Dec that the warning fires on transactions that are not
// duplicates. A false warning is the case that matters: it trains him to tap
// through the dialog, and then the real duplicate goes in with it.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppProvider app;

  Account account(String id, String type,
          {String? linkedTo, String currency = 'EGP'}) =>
      Account(
        id: id,
        name: id,
        type: type,
        balance: 0,
        currency: currency,
        colorValue: 0xFF1E88E5,
        linkedAccountId: linkedTo,
      );

  AppTransaction entry({
    required String id,
    double amount = 45,
    String description = 'قهوة الصبح',
    String categoryId = 'cat_food',
    String accountId = 'acc_bank',
    String? paidVia,
    String currency = 'EGP',
    String type = 'expense',
    DateTime? date,
    String? certificateId,
    String? transferGroupId,
  }) =>
      AppTransaction(
        id: id,
        type: type,
        amount: amount,
        description: description,
        accountId: accountId,
        categoryId: categoryId,
        date: date ?? DateTime(2026, 12, 23, 9),
        currency: currency,
        paidViaAccountId: paidVia,
        certificateId: certificateId,
        transferGroupId: transferGroupId,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    app.accounts = [
      account('acc_bank', 'bank'),
      account('acc_wallet', 'cash'),
      // Two debit cards on the same bank: the bank pays, the card is what was
      // used, and the rows are stored under the bank with the card beside them.
      account('card_a', 'debit', linkedTo: 'acc_bank'),
      account('card_b', 'debit', linkedTo: 'acc_bank'),
      account('acc_usd', 'bank', currency: 'USD'),
    ];
    app.categories = [
      AppCategory(id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0),
      AppCategory(
          id: 'cat_transport', name: 'Transport', type: 'expense', colorValue: 0),
    ];
    app.transactions = [];
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  group('the same payment entered twice is caught', () {
    test('the identical entry on the same day', () {
      final existing = entry(id: 't1');
      app.transactions = [existing];
      expect(app.findPossibleDuplicates(entry(id: 't2')), hasLength(1));
    });

    test('the same payment a day later, the way a forgotten entry looks', () {
      app.transactions = [
        entry(id: 't1', description: 'Coffee and lunch',
            date: DateTime(2026, 12, 22, 14)),
      ];
      expect(
          app.findPossibleDuplicates(entry(
              id: 't2',
              description: 'Coffee and lunch',
              date: DateTime(2026, 12, 23, 9))),
          hasLength(1));
    });

    test('two calendar days apart is still the same payment', () {
      app.transactions = [
        entry(id: 't1', date: DateTime(2026, 12, 21, 9)),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', date: DateTime(2026, 12, 23, 9))),
          hasLength(1));
    });

    test('a description that only differs in case and spacing', () {
      app.transactions = [
        entry(id: 't1', description: 'Coffee  and lunch'),
      ];
      expect(
          app.findPossibleDuplicates(
              entry(id: 't2', description: 'coffee and lunch')),
          hasLength(1));
    });

    test('Arabic typed with and without its marks', () {
      app.transactions = [
        entry(id: 't1', description: 'إيجار الشقة'),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', description: 'ايجار الشقه')),
          hasLength(1));
    });

    test('one of the two has no description at all', () {
      app.transactions = [
        entry(id: 't1', description: 'بقالة'),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', description: '')),
          hasLength(1));
    });

    test('an amount that differs only by floating point noise', () {
      app.transactions = [
        entry(id: 't1', amount: 99.99000000000001),
      ];
      expect(app.findPossibleDuplicates(entry(id: 't2', amount: 99.99)),
          hasLength(1));
    });

    test('a debit-card payment entered twice, once from the card', () {
      // What the app stores for a card payment: the bank pays, the card is
      // named beside it. The entry form still holds the card when it asks.
      app.transactions = [
        entry(id: 't1', accountId: 'acc_bank', paidVia: 'card_a'),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', accountId: 'card_a')),
          hasLength(1));
    });
  });

  group('an unrelated payment of the same amount is not a duplicate', () {
    test('same amount, same day, different description and category', () {
      app.transactions = [
        entry(id: 't1', description: 'قهوة الصبح', categoryId: 'cat_food'),
      ];
      expect(
          app.findPossibleDuplicates(entry(
              id: 't2', description: 'بنزين', categoryId: 'cat_transport')),
          isEmpty);
    });

    test('same amount, same day, same category, plainly different words', () {
      // The trade this fix makes: two different coffees look alike on paper.
      // Stopping the false warning costs this case, and it is written down so
      // it is a decision rather than a surprise.
      app.transactions = [
        entry(id: 't1', description: 'قهوة'),
      ];
      expect(app.findPossibleDuplicates(entry(id: 't2', description: 'كافيه')),
          isEmpty);
    });

    test('same amount in another currency', () {
      app.transactions = [
        entry(id: 't1', amount: 100, currency: 'USD', accountId: 'acc_usd'),
      ];
      expect(
          app.findPossibleDuplicates(
              entry(id: 't2', amount: 100, currency: 'USD', accountId: 'acc_usd')),
          hasLength(1));
      app.transactions = [
        entry(id: 't3', amount: 100, currency: 'USD'),
      ];
      expect(
          app.findPossibleDuplicates(
              entry(id: 't4', amount: 100, currency: 'EGP')),
          isEmpty);
    });

    test('the same amount on another account', () {
      app.transactions = [entry(id: 't1', accountId: 'acc_bank')];
      expect(app.findPossibleDuplicates(entry(id: 't2', accountId: 'acc_wallet')),
          isEmpty);
    });

    test('money in against money out', () {
      app.transactions = [entry(id: 't1', type: 'income')];
      expect(app.findPossibleDuplicates(entry(id: 't2', type: 'expense')),
          isEmpty);
    });

    test('three calendar days apart, even though it is under three days by '
        'the clock', () {
      app.transactions = [
        entry(id: 't1', date: DateTime(2026, 12, 20, 23)),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', date: DateTime(2026, 12, 23, 9))),
          isEmpty);
    });

    test('the same amount on two different cards behind one bank', () {
      app.transactions = [
        entry(id: 't1', accountId: 'acc_bank', paidVia: 'card_a'),
      ];
      expect(
          app.findPossibleDuplicates(entry(id: 't2', accountId: 'card_b')),
          isEmpty);
    });
  });

  group('a transfer or an investment never raises the warning', () {
    test('the existing row is a transfer', () {
      app.transactions = [entry(id: 't1', transferGroupId: 'g1')];
      expect(app.findPossibleDuplicates(entry(id: 't2')), isEmpty);
    });

    test('the new row is a transfer', () {
      app.transactions = [entry(id: 't1')];
      expect(app.findPossibleDuplicates(entry(id: 't2', transferGroupId: 'g2')),
          isEmpty);
    });

    test('the existing row belongs to a certificate', () {
      app.transactions = [entry(id: 't1', certificateId: 'cert1')];
      expect(app.findPossibleDuplicates(entry(id: 't2')), isEmpty);
    });
  });

  test('editing a transaction does not find itself', () {
    final existing = entry(id: 't1');
    app.transactions = [existing];
    expect(app.findPossibleDuplicates(existing, excludeId: 't1'), isEmpty);
  });
}
