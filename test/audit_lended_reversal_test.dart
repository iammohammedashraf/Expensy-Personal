import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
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
    await provider.addAccount(Account(
      id: 'a1',
      name: 'Main',
      type: 'bank',
      balance: 10000,
      colorValue: 0xFF1565C0,
      currency: 'EGP',
    ));
    await provider.addAccount(Account(
      id: 'a2',
      name: 'Wallet',
      type: 'cash',
      balance: 2000,
      colorValue: 0xFF00897B,
      currency: 'EGP',
    ));
    await provider.addLendedPerson(LendedPerson(
      id: 'p1',
      name: 'Mona',
      colorValue: 0xFF6A5ACD,
    ));
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  double bal(String id) => provider.accountById(id)!.balance;

  Future<LendedMoney> addEntry({String? accountId, double amount = 1000}) async {
    final l = LendedMoney(
      id: 'ld_${DateTime.now().microsecondsSinceEpoch}',
      personId: 'p1',
      amount: amount,
      type: 'lent',
      accountId: accountId,
      date: DateTime(2026, 3, 1),
      currency: 'EGP',
    );
    await provider.addLended(l);
    return provider.lended.firstWhere((x) => x.id == l.id);
  }

  test(
      'F-21: deleteLended reverses redirected and no-transaction payments exactly',
      () async {
    final l = await addEntry(accountId: 'a1'); // lent 1000 from a1
    expect(bal('a1'), closeTo(9000, 0.01));

    // 300 redirected into a2.
    await provider.recordLendedPayment(l, 300, accountId: 'a2');
    expect(bal('a1'), closeTo(9000, 0.01));
    expect(bal('a2'), closeTo(2300, 0.01));

    // 200 logged without moving money.
    await provider.recordLendedPayment(provider.lended.firstWhere((x) => x.id == l.id), 200,
        noTransaction: true);
    expect(bal('a1'), closeTo(9000, 0.01));
    expect(provider.lended.firstWhere((x) => x.id == l.id).outstanding,
        closeTo(500, 0.01));

    await provider.deleteLended(l.id);
    // a1 gets back the full 1000 it is still down; a2 returns the 300.
    expect(bal('a1'), closeTo(10000, 0.01));
    expect(bal('a2'), closeTo(2000, 0.01));
  });

  test('F-21: normal payment plus open remainder reverses on the entry account',
      () async {
    final l = await addEntry(accountId: 'a1');
    await provider.recordLendedPayment(l, 400); // lands back on a1
    expect(bal('a1'), closeTo(9400, 0.01));

    await provider.deleteLended(l.id);
    expect(bal('a1'), closeTo(10000, 0.01));
  });

  test('F-21: entry without an account reverses payments on their accounts',
      () async {
    final l = await addEntry(accountId: null, amount: 500);
    expect(bal('a1'), closeTo(10000, 0.01));
    await provider.recordLendedPayment(l, 500, accountId: 'a2');
    expect(bal('a2'), closeTo(2500, 0.01));
    expect(provider.lended.firstWhere((x) => x.id == l.id).isSettled, isTrue);

    await provider.deleteLended(l.id);
    expect(bal('a2'), closeTo(2000, 0.01));
  });

  test('F-21: undo restore re-applies the exact same movements', () async {
    final l = await addEntry(accountId: 'a1');
    await provider.recordLendedPayment(l, 300, accountId: 'a2');
    final undo = await provider.deleteLendedWithUndo(l.id);
    expect(bal('a1'), closeTo(10000, 0.01));
    expect(bal('a2'), closeTo(2000, 0.01));

    // VoidCallback hides an async body; cast to await it.
    await (undo as Future<void> Function())();
    expect(bal('a1'), closeTo(9000, 0.01));
    expect(bal('a2'), closeTo(2300, 0.01));
  });
}
