// A card the user left out of totals must be out of both sides: the Accounts
// hero drops it, so net worth cannot still subtract it as debt.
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

  Future<AppProvider> seed({required bool excludeCard}) async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_bank',
        name: 'Bank',
        type: 'bank',
        balance: 1000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    await app.addAccount(Account(
        id: 'acc_card',
        name: 'Card',
        type: 'credit',
        balance: -400,
        currency: 'EGP',
        colorValue: 0xFFE53935,
        creditLimit: 5000,
        excludeFromTotal: excludeCard));
    await app.load();
    app.settings.currency = 'EGP';
    return app;
  }

  test('a card in the totals is debt and lowers net worth', () async {
    final app = await seed(excludeCard: false);
    expect(app.totalDebtAccounts, 400.0);
    expect(app.totalCardsOwed, 400.0);
    expect(app.liveNetWorth, 600.0);
  });

  test('a card left out of the totals is out of debt and net worth', () async {
    final app = await seed(excludeCard: true);
    expect(app.totalDebtAccounts, 0.0);
    expect(app.totalCardsOwed, 0.0);
    expect(app.liveNetWorth, 1000.0);
  });
}
