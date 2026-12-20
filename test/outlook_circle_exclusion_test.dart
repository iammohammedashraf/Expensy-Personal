// A circle with no turn month is left out of the forecast; a circle whose turn
// has passed keeps its instalments and is named as a missing payout. These are
// two different statements on the Outlook card and they must not merge.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

Future<AppProvider> _provider() async {
  AppDatabase.setInstanceForTesting(
      AppDatabase(NativeDatabase.memory()));
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.minCashReserve = 0;
  await app.addAccount(Account(
      id: 'acc',
      name: 'CIB',
      type: 'bank',
      balance: 10000,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await AppDatabase.instance.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a circle with no turn month contributes nothing', () async {
    final app = await _provider();
    final now = DateTime.now();
    final started = DateTime(now.year, now.month - 1, 1);
    await app.addGam3ya(Gam3ya(
      id: 'unset',
      name: 'Unset Gam3ya',
      monthlyAmount: 1000,
      durationMonths: 10,
      startDate: started,
      accountId: 'acc',
      // No turn month chosen.
    ));

    final extras = app.plannedExtras(today: now);
    expect(extras.where((e) => e.label.startsWith('Unset Gam3ya')), isEmpty,
        reason: 'neither its instalments nor its pot may enter the forecast');
    expect(app.leftOutNoTurn(today: now), ['Unset Gam3ya']);
    expect(app.payoutGaps(today: now), isEmpty);
  });

  test('a circle whose turn has passed keeps its instalments and is named',
      () async {
    final app = await _provider();
    final now = DateTime.now();
    final started = DateTime(now.year, now.month - 3, 1);
    await app.addGam3ya(Gam3ya(
      id: 'passed',
      name: 'Passed Gam3ya',
      monthlyAmount: 1000,
      durationMonths: 10,
      startDate: started,
      accountId: 'acc',
      turnMonth: 2,
      turnMonthSet: true,
    ));

    final extras = app.plannedExtras(today: now);
    expect(extras.where((e) => e.label == 'Passed Gam3ya'), isNotEmpty,
        reason: 'a known turn does not excuse its instalments');
    expect(app.leftOutNoTurn(today: now), isEmpty);
    expect(app.payoutGaps(today: now), ['Passed Gam3ya']);
  });
}
