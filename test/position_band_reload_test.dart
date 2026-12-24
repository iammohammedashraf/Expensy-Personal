// The Past band reloads on what its figures are made of, not on how many rows
// the ledger holds. An amount edited in place changes a figure and leaves the
// count alone, and the band used to keep drawing the old number while the
// Trends sheet, which tests identity, was already right.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/position_screen.dart';
import 'package:expensy/theme/app_theme.dart';

import 'support/test_theme.dart';

Widget _wrap(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: child,
      ),
    );

/// The provider with one door for a change the app makes itself: replacing the
/// list and notifying, which is what every mutation in it does after it writes.
class _TestAppProvider extends AppProvider {
  void touch() => notifyListeners();
}

_TestAppProvider _seededProvider() {
  final app = _TestAppProvider();
  final now = DateTime.now();

  app.accounts.clear();
  app.accounts.add(Account(
    id: 'acc_cash',
    name: 'Cash',
    type: 'cash',
    balance: 4200,
    currency: 'EGP',
    colorValue: 0xFF43A047,
  ));

  app.categories.clear();
  app.categories.addAll([
    AppCategory(
        id: 'cat_salary', name: 'Salary', type: 'income', colorValue: 0xFF2E7D32),
    AppCategory(
        id: 'cat_food', name: 'Food', type: 'expense', colorValue: 0xFFE65100),
  ]);

  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';

  app.transactions.clear();
  app.transactions.addAll([
    AppTransaction(
      id: 'tx_salary',
      type: 'income',
      amount: 10000,
      description: 'Salary',
      accountId: 'acc_cash',
      categoryId: 'cat_salary',
      date: DateTime(now.year, now.month, 2, 9),
      currency: 'EGP',
    ),
    AppTransaction(
      id: 'tx_food',
      type: 'expense',
      amount: 1500,
      description: 'Groceries',
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      date: DateTime(now.year, now.month, 3, 13),
      currency: 'EGP',
    ),
  ]);
  return app;
}

/// The band computes off the main isolate, so pump in steps and give the
/// isolate its moment instead of settling.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  testWidgets('an amount edited in place moves the Past band', (tester) async {
    tester.view.physicalSize = const Size(1200, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = _seededProvider();
    await tester.pumpWidget(_wrap(app, const PositionScreen()));
    await _settle(tester);

    // The band drew the ledger as it was: 1,500 out this month.
    expect(find.text(formatAmount(1500, 'EGP')), findsWidgets,
        reason: 'the Past band did not draw the period spend at all');

    // The same row, with a different amount: same count, same list length,
    // a different figure.
    final original = app.transactions.firstWhere((t) => t.id == 'tx_food');
    final edited = AppTransaction(
      id: original.id,
      type: original.type,
      amount: 2500,
      description: original.description,
      accountId: original.accountId,
      categoryId: original.categoryId,
      date: original.date,
      currency: original.currency,
    );
    // A new list of the same length, the way the provider leaves it after a
    // write: the count is unchanged and the figure is not.
    app.transactions = [
      for (final t in app.transactions)
        if (t.id == 'tx_food') edited else t
    ];
    app.touch();
    await _settle(tester);

    expect(find.text(formatAmount(2500, 'EGP')), findsWidgets,
        reason: 'the band kept the old figure after an amount was edited in '
            'place: it is reloading on the count of rows, not on the rows');
    expect(find.text(formatAmount(1500, 'EGP')), findsNothing);
  });
}
