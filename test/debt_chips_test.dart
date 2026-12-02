// The ledger rows for debts and loans use coloured chips like every other row
// (1.10.3): account, lent/borrowed, settled/due/unsettled. They were plain grey
// text before.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/shared_widgets.dart';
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

  TintedPill pill(WidgetTester t, String label) => t
      .widgetList<TintedPill>(find.byType(TintedPill))
      .firstWhere((p) => p.label == label);

  testWidgets('lent row shows account, Lent and Unsettled as coloured chips',
      (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l1', personId: 'p1', amount: 3000, type: 'lent',
          accountId: 'a1', date: DateTime.now()));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    expect(pill(tester, 'CIB').color, const Color(0xFF1565C0));
    expect(pill(tester, 'Lent').color, kAssetsColor);
    expect(pill(tester, 'Unsettled').color, kWarningColor);
    // No leftover plain "CIB · Lent · Unsettled" line.
    expect(find.text('CIB  ·  Lent  ·  Unsettled'), findsNothing);
  });

  testWidgets('lent row shows "date · time" above the amount like other rows',
      (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l3', personId: 'p1', amount: 3000, type: 'lent',
          accountId: 'a1', date: DateTime(2026, 12, 1, 22, 0)));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    final dateF = find.text('1 Dec · 10:00 PM');
    expect(dateF, findsOneWidget);
    final amountF = find.text('-3,000.00 EGP').last;
    
    expect(tester.getTopLeft(dateF).dy < tester.getTopLeft(amountF).dy, isTrue);
    expect(find.text('10:00 PM'), findsNothing);
  });

  testWidgets('a borrowed, settled row is coloured too', (tester) async {
    await tester.runAsync(() async {
      await app.addLended(LendedMoney(
          id: 'l2', personId: 'p1', amount: 100, type: 'borrowed',
          accountId: 'a1', date: DateTime.now(), isSettled: true));
    });
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    expect(pill(tester, 'Borrowed').color, const Color(0xFFE65140));
    expect(pill(tester, 'Settled').color, kSuccessColor);
  });
}
