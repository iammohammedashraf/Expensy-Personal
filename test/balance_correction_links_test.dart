// test/balance_correction_links_test.dart
// Every balance he moves by hand writes one row and names it. The row is what
// the record opens and what he deletes to undo the edit, so the two must never
// drift apart: a link that points at the wrong entry sends him to someone
// else's money. Gold repricing is the exception that writes no row at all, and
// a row written before the column existed is linked once, and only when the
// match is unique.
import 'package:drift/drift.dart' show driftRuntimeOptions, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'helpers/platform_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late AppDatabase db;
  late AppProvider provider;

  Account bank(String id, double balance) => Account(
        id: id,
        name: 'Main',
        type: 'bank',
        balance: balance,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    mockBackupPlatformChannels();
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    await provider.addAccount(bank('a1', 1000));
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  /// Forgets the link on every recorded edit, which is the state an edit
  /// written before the column existed is in.
  Future<void> forgetLinks() async {
    await db.customUpdate('UPDATE balance_edits SET transaction_id = NULL',
        variables: const []);
  }

  group('a hand edit names the entry it wrote', () {
    test('the log row points at the correction it posted', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));

      final edit = provider.balanceEditsFor('a1').single;
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      expect(edit.transactionId, correction.id,
          reason: 'the record must open the entry it wrote');
      expect(correction.amount, 600);
      expect(correction.accountId, 'a1');
      expect(correction.isCorrectionDeposit, isTrue,
          reason: 'the money went up, so the entry says so');

      // And read it back through drift's own query rather than the raw SELECT
      // the app uses, so the generated table, its data class and its map are
      // exercised: the generated file is maintained by hand until build_runner
      // runs again, and this is what proves the hand-written column works.
      final viaDrift = await db.select(db.balanceEdits).get();
      expect(viaDrift.single.transactionId, correction.id,
          reason: 'drift reads the column back with the row it names');
    });

    test('a downward edit points at a withdrawal, not a deposit', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 400));

      final edit = provider.balanceEditsFor('a1').single;
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      expect(edit.transactionId, correction.id);
      expect(correction.amount, 600);
      expect(correction.isCorrectionDeposit, isFalse);
    });

    test('a reconcile posts a row and points at it', () async {
      // A ledger that says 1000, and a stored balance that drifted 250 above
      // it. Reconcile makes the balance match the ledger, so the fixture has
      // to hold a ledger: an account whose balance has no rows behind it
      // reconciles to zero, which is the app's own rule and not this test's.
      await provider.addTransaction(AppTransaction(
        id: 'seed_in',
        type: 'income',
        amount: 1000,
        description: 'Opening',
        accountId: 'a1',
        categoryId: 'sys_deposit',
        date: DateTime(2026, 12, 20),
      ));
      await DBHelper.applyBalanceDelta('a1', 250);
      provider.accounts = await DBHelper.getAccounts();
      expect(provider.accountById('a1')!.balance, 2250,
          reason: '2000 after the entry, 250 of drift on top');

      await provider.reconcileAccountBalance('a1');

      final edit = provider.balanceEditsFor('a1').single;
      expect(edit.source, BalanceEditSource.reconcile);
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      expect(edit.transactionId, correction.id);
      expect(correction.amount, closeTo(edit.delta.abs(), 0.001));
      expect(provider.accountById('a1')!.balance, 1000,
          reason: 'the row is written, not applied a second time');
    });

    test('a gold repricing writes no row at all', () async {
      await provider.addAccount(Account(
        id: 'g1',
        name: 'Gold',
        type: 'gold',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFFFFC107,
        goldKarat: 21,
        goldGrams: 10,
      ));
      provider.exchangeRates = {'XAU': 1 / 4500, 'EGP': 48.5};

      await provider.refreshGoldBalancesForTest();

      final edits = provider.balanceEditsFor('g1');
      expect(edits, hasLength(1), reason: 'the repricing is still written down');
      expect(edits.single.source, BalanceEditSource.gold);
      expect(edits.single.transactionId, isNull,
          reason: 'the price moved, he did not: nothing to open');
      expect(provider.transactions.where((t) => t.isCorrection), isEmpty,
          reason: 'a gold repricing is the one hand-move with no row');
    });
  });

  group('deleting the entry is the undo', () {
    test('the log row goes with it and the balance comes back', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      expect(provider.accountById('a1')!.balance, 1600);

      await provider.deleteTransaction(correction.id);

      expect(provider.accountById('a1')!.balance, 1000,
          reason: 'the correction carried the money');
      expect(provider.balanceEditsFor('a1'), isEmpty,
          reason: 'the record must not claim an edit that no longer holds');
      expect(await db.getBalanceEdits(), isEmpty,
          reason: 'gone from the database too, not only from memory');
    });

    test('deleting a different entry leaves the record alone', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));
      await provider.addTransaction(AppTransaction(
        id: 't1',
        type: 'expense',
        amount: 50,
        description: 'Tea',
        accountId: 'a1',
        categoryId: 'cw_food',
        date: DateTime.now(),
      ));

      await provider.deleteTransaction('t1');

      expect(provider.balanceEditsFor('a1'), hasLength(1));
    });
  });

  group('linking an edit written before the column existed', () {
    test('a unique match is taken', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      await forgetLinks();
      expect((await db.getBalanceEdits()).single.transactionId, isNull);

      await db.linkBalanceEditsToCorrections();

      expect((await db.getBalanceEdits()).single.transactionId, correction.id);
    });

    test('two edits of the same amount stay unlinked rather than guess',
        () async {
      await provider.updateAccount(
          provider.accountById('a1')!.copyWith(balance: 1100));
      await provider.updateAccount(
          provider.accountById('a1')!.copyWith(balance: 1200));
      expect(provider.balanceEditsFor('a1'), hasLength(2));
      expect(provider.transactions.where((t) => t.isCorrection), hasLength(2));
      await forgetLinks();

      await db.linkBalanceEditsToCorrections();

      final linked = (await db.getBalanceEdits())
          .where((e) => e.transactionId != null)
          .toList();
      expect(linked, isEmpty,
          reason: 'either entry could be either edit, so neither is linked');
    });

    test('an entry on another day does not match', () async {
      final acc = provider.accountById('a1')!;
      await provider.updateAccount(acc.copyWith(balance: 1600));
      final correction = provider.transactions.singleWhere((t) => t.isCorrection);
      await db.customUpdate(
        'UPDATE transactions SET date = ? WHERE id = ?',
        variables: [
          Variable<String>(DateTime.now()
              .subtract(const Duration(days: 1))
              .toIso8601String()),
          Variable<String>(correction.id),
        ],
      );
      await forgetLinks();

      await db.linkBalanceEditsToCorrections();

      expect((await db.getBalanceEdits()).single.transactionId, isNull,
          reason: 'a different day is a different edit');
    });
  });
}
