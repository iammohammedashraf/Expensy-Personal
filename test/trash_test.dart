import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppProvider app;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    app = AppProvider();
    await app.addAccount(Account(
        id: 'a1', name: 'CIB', type: 'bank', balance: 1000, colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('deleted transaction goes to Trash and restores with its balance effect', () async {
    final t = AppTransaction(
        id: 't1', type: 'expense', amount: 100, description: 'Lunch',
        accountId: 'a1', categoryId: 'cw_general_misc', date: DateTime.now(),
        currency: 'EGP');
    await app.addTransaction(t);
    expect(app.accountById('a1')!.balance, 900);
    await app.deleteTransactionWithUndo('t1');
    expect(app.accountById('a1')!.balance, 1000);
    expect(app.trash.length, 1);
    expect(app.trash.first.label, 'Lunch');
    // Survives a reload from the database (persisted, not in-memory).
    app.trash = await DBHelper_getTrash();
    final ok = await app.restoreFromTrash(app.trash.first.id);
    expect(ok, isTrue);
    expect(app.accountById('a1')!.balance, 900);
    expect(app.transactions.any((x) => x.id == 't1'), isTrue);
    expect(app.trash, isEmpty);
  });

  test('deleted recurring plan restores; auto-delete purges old items only', () async {
    final r = RecurringPayment(
        id: 'r1', name: 'Gym', accountId: 'a1', categoryId: 'cw_general_misc',
        amount: 50, freqVal: 1, freqUnit: 'months',
        startDate: DateTime(2026, 12, 1), nextDate: DateTime(2026, 12, 1));
    await app.addRecurring(r);
    await app.deleteRecurringWithUndo('r1');
    expect(app.recurring.any((x) => x.id == 'r1'), isFalse);
    expect(app.trash.single.kind, 'recurring');
    // An old entry is purged, a fresh one stays.
    await db.insertTrash(TrashEntry(
        id: 'old', kind: 'recurring', label: 'Old', payload: '{}',
        deletedAt: DateTime.now().subtract(const Duration(days: 40))));
    app.trash = await db.getTrash();
    await app.purgeExpiredTrash();
    expect(app.trash.map((e) => e.id).contains('old'), isFalse);
    expect(app.trash.length, 1);
    expect(await app.restoreFromTrash(app.trash.single.id), isTrue);
    expect(app.recurring.any((x) => x.id == 'r1'), isTrue);
  });

  test('trash survives export and import', () async {
    await db.insertTrash(TrashEntry(id: 'x', kind: 'loan', label: 'L', payload: '{}'));
    final exp = await db.exportAll();
    final db2 = AppDatabase(NativeDatabase.memory());
    await db2.importAll(exp);
    expect((await db2.getTrash()).single.id, 'x');
    await db2.close();
  });
}

Future<List<TrashEntry>> DBHelper_getTrash() => AppDatabase.instance.getTrash();
