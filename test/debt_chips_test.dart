// The ledger rows for debts and loans still say, in the row itself, which
// account it came out of, which way the money went, and where the debt
// stands. In the Ember row those are the row's own line and a tag rather than
// coloured chips, so this checks the same three facts in their new shape.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        id: 'a1', name: 'CIB', type: 'bank', balance: 5000,
        colorValue: 0xFF1565C0));
    await app.addLendedPerson(
        LendedPerson(id: 'p1', name: 'Mom', colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Widget host() => ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: TransactionsScreen()),
        ),
      );

  testWidgets('lent row names the account, the direction and the state',
      (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l1', personId: 'p1', amount: 3000, type: 'lent',
          accountId: 'a1', date: DateTime.now()));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    // The restored row names the account and the direction as pills of their
    // own beside the title, and the state as a pill after them, so each one is
    // its own string rather than a single joined line.
    expect(find.text('Lent to Mom'), findsOneWidget);
    expect(find.text('CIB'), findsOneWidget);
    expect(find.text('Lent'), findsOneWidget);
    expect(find.text('Unsettled'), findsOneWidget);
  });

  testWidgets('lent row carries its time under the amount', (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l3', personId: 'p1', amount: 3000, type: 'lent',
          accountId: 'a1', date: DateTime(2026, 12, 1, 22, 0)));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    // The day card owns the long date; the row carries the short date and the
    // time together, under the figure rather than above it.
    final timeF = find.text('1 Dec · 10:00 PM');
    expect(timeF, findsOneWidget);
    // The figure is on the same row, in the row's trailing column.
    // The figure comes from the builder: U+2212 for the minus, wrapped in its
    // own isolate. Asking for the builder's own run is the specification.
    expect(find.textContaining(moneyFigure(-3000)), findsWidgets);
    expect(find.text('1 December 2026'), findsOneWidget);
  });

  testWidgets('a borrowed, settled row says both', (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l2', personId: 'p1', amount: 100, type: 'borrowed',
          accountId: 'a1', date: DateTime.now(), isSettled: true));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    expect(find.text('Borrowed from Mom'), findsOneWidget);
    expect(find.text('Borrowed'), findsOneWidget);
    expect(find.text('CIB'), findsOneWidget);
    // Settled is named on the row itself as well as in the ledger's own count.
    expect(find.text('Settled'), findsWidgets);
    expect(find.textContaining('+100.00'), findsWidgets);
  });
}
