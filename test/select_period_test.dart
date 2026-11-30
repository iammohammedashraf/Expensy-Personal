import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/home/select_period_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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
    provider.accounts = [
      Account(
        id: 'acc_a',
        name: 'Main',
        type: 'cash',
        balance: 1000,
        currency: 'USD',
        colorValue: 0xFF1976D2,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];
    provider.categories = [
      AppCategory(
          id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0),
    ];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  AppTransaction txAt(String id, DateTime date) => AppTransaction(
        id: id,
        type: 'expense',
        amount: 10,
        description: 'Test $id',
        accountId: 'acc_a',
        categoryId: 'cat_food',
        date: date,
      );

  test('all time: open-ended range', () async {
    await provider.setPeriod(type: 'all');
    expect(provider.periodRange.from, isNull);
    expect(provider.periodRange.to, isNull);
  });

  test('past days: from N-1 days back through today', () async {
    await provider.setPeriod(type: 'pastDays', pastDays: 7);
    final r = provider.periodRange;
    final today = DateTime.now();
    expect(r.to!.year, today.year);
    expect(r.to!.month, today.month);
    expect(r.to!.day, today.day);
    final expectFrom = today.subtract(const Duration(days: 6));
    expect(DateTime(r.from!.year, r.from!.month, r.from!.day),
        DateTime(expectFrom.year, expectFrom.month, expectFrom.day));
  });

  test('range: uses the stored from/to', () async {
    await provider.setPeriod(
        type: 'range',
        rangeFrom: DateTime(2026, 9, 1).toIso8601String(),
        rangeTo: DateTime(2026, 9, 30).toIso8601String());
    final r = provider.periodRange;
    expect(r.from, DateTime(2026, 9, 1));
    expect(r.to, DateTime(2026, 9, 30));
  });

  test('cycle: current period starts on the latest cycle boundary', () async {
    final now = DateTime.now();
    final anchor = DateTime(now.year, now.month - 2, 1);
    await provider.setPeriod(
        type: 'cycle',
        cycleVal: 1,
        cycleUnit: 'months',
        cycleStart: anchor.toIso8601String());
    final r = provider.periodRange;
    expect(r.from, DateTime(now.year, now.month, 1));
    expect(r.to!.day, now.day);
  });

  test('cycle: weekly anchor walks forward week by week', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final anchor = today.subtract(const Duration(days: 16));
    await provider.setPeriod(
        type: 'cycle',
        cycleVal: 1,
        cycleUnit: 'weeks',
        cycleStart: anchor.toIso8601String());
    final r = provider.periodRange;
    // The current weekly period must contain today and start on a boundary.
    expect(!r.from!.isAfter(today), isTrue);
    expect(r.from!.add(const Duration(days: 7)).isAfter(today), isTrue);
  });

  test('periodTransactions filters to the selected period', () async {
    provider.transactions = [
      txAt('old', DateTime.now().subtract(const Duration(days: 60))),
      txAt('recent', DateTime.now().subtract(const Duration(days: 2))),
    ];
    await provider.setPeriod(type: 'pastDays', pastDays: 30);
    final ids = provider.periodTransactions.map((t) => t.id).toList();
    expect(ids, contains('recent'));
    expect(ids, isNot(contains('old')));
    await provider.setPeriod(type: 'all');
    expect(provider.periodTransactions.length, 2);
  });

  testWidgets('Select Period sheet applies Past Days to settings',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () => showSelectPeriodSheet(ctx),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Select Period'), findsOneWidget);
    await tester.tap(find.text('Past Days'));
    await tester.pumpAndSettle();

    // Replace the default days value with 10.
    await tester.enterText(find.byType(TextField).first, '10');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(provider.settings.periodType, 'pastDays');
    expect(provider.settings.periodPastDays, 10);
  });
}
