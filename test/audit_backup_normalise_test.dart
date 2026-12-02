import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test(
      'F-20: restoring a pre-v32 backup fills defaults for newer NOT NULL columns',
      () async {
    final backup = <String, dynamic>{
      'version': 31,
      'settings': {'currency': 'EGP'},
      'lended_money': [
        {
          'id': 'ld1',
          'person_id': 'p1',
          'amount': 500.0,
          'type': 'lent',
          'date': '2026-01-01T00:00:00.000',
          // no paid_amount (v33), no currency
        }
      ],
      'lended_people': [
        {'id': 'p1', 'name': 'Mona'}
      ],
      'loans': [
        {
          'id': 'ln1',
          'name': 'Old loan',
          'principal': 1000.0,
          'start_date': '2026-01-01T00:00:00.000',
          'end_date': '2026-12-01T00:00:00.000',
          // no interest_mode / interest_fixed / interest_timing (v34)
        }
      ],
      // no gam3yas / gam3ya_payments / lended_payments /
      // transaction_account_splits / trash_items keys at all
    };

    await db.importAll(backup);

    final lended = await db.customSelect('SELECT * FROM lended_money').get();
    expect(lended.single.data['paid_amount'], 0.0);
    expect(lended.single.data['currency'], 'EGP');

    final loans = await db.customSelect('SELECT * FROM loans').get();
    expect(loans.single.data['interest_mode'], 'percent');
    expect(loans.single.data['interest_timing'], 'amortized');

    // Missing newer tables restore as empty, not crash.
    for (final t in const [
      'gam3yas',
      'gam3ya_payments',
      'lended_payments',
      'transaction_account_splits',
      'trash_items',
    ]) {
      final rows = await db.customSelect('SELECT * FROM $t').get();
      expect(rows, isEmpty, reason: t);
    }
  });

  test('F-20: v33 lended_payments restore fills v38 columns', () async {
    final backup = <String, dynamic>{
      'version': 33,
      'lended_money': [
        {
          'id': 'ld1',
          'person_id': 'p1',
          'amount': 500.0,
          'type': 'lent',
          'date': '2026-01-01T00:00:00.000',
          'paid_amount': 100.0,
        }
      ],
      'lended_people': [
        {'id': 'p1', 'name': 'Mona'}
      ],
      'lended_payments': [
        {
          'id': 'lp1',
          'lended_id': 'ld1',
          'amount': 100.0,
          'date': '2026-02-01T00:00:00.000',
          // no notes / created_at / account_id / no_transaction
        }
      ],
    };

    await db.importAll(backup);
    final rows = await db.customSelect('SELECT * FROM lended_payments').get();
    expect(rows.single.data['no_transaction'], 0);
    expect(rows.single.data['account_id'], isNull);
    expect(rows.single.data['notes'], '');
  });
}
