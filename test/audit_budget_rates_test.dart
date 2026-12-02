import 'dart:convert';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/budget_screen.dart';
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
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  testWidgets(
      'F-26: budget header normalizes weekly budgets to monthly equivalents',
      (tester) async {
    final app = AppProvider();
    final cat = AppCategory(
      id: 'cat_groceries',
      name: 'Groceries',
      type: 'expense',
      colorValue: 0xFF2E7D32,
    );
    app.categories = [cat];
    app.accounts = [];
    app.transactions = [];
    app.budgets = [
      Budget(
        id: 'b_week',
        categoryId: 'cat_groceries',
        amount: 100.0,
        period: 'weekly',
        createdAt: DateTime.now(),
      ),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BudgetScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 100 weekly x 52/12 = 433.33 monthly equivalent, not a raw 100.
    expect(find.textContaining('433.33'), findsWidgets);
    expect(find.textContaining('Budgeted: 100'), findsNothing);
    app.dispose();
  });

  group('F-28: no rate fetching for single-currency, no-gold setups', () {
    test('skips loading rates when everything is main currency', () async {
      SharedPreferences.setMockInitialValues({
        'er_rates': jsonEncode({'EGP': 1.0, 'USD': 0.02}),
        'er_fetched_at': DateTime.now().toIso8601String(),
      });
      await provider.addAccount(Account(
        id: 'a1',
        name: 'Main',
        type: 'bank',
        balance: 1000,
        colorValue: 0xFF1565C0,
        currency: 'EGP',
      ));
      await provider.load();
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // The guard returned before the cache was even read.
      expect(provider.ratesLoaded, isFalse);
      expect(provider.exchangeRates, isEmpty);
      expect(provider.ratesFetching, isFalse);
    });

    test('loads cached rates when a foreign-currency account exists',
        () async {
      SharedPreferences.setMockInitialValues({
        'er_rates': jsonEncode({'EGP': 1.0, 'USD': 0.02}),
        'er_fetched_at': DateTime.now().toIso8601String(),
      });
      await provider.addAccount(Account(
        id: 'a2',
        name: 'USD account',
        type: 'bank',
        balance: 100,
        colorValue: 0xFF1565C0,
        currency: 'USD',
      ));
      await provider.load();
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(provider.exchangeRates, isNotEmpty);
    });
  });
}
