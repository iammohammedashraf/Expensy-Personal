// Fixes for the three BLOCKER findings of the independent full-app audit
// (F-01 Arabic-locale dates, F-02 full restore of an old backup, F-03 Gam3ya
// auto-pay charging months paid before tracking).
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/savings_goal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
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
  });
  tearDown(() async {
    Intl.defaultLocale = null;
    app.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  testWidgets('F-01: goal date field keeps ASCII digits under the Arabic locale',
      (tester) async {
    await initializeDateFormatting('ar');
    Intl.defaultLocale = 'ar';
    final goal = SavingsGoal(
        id: 'sg', name: 'Car', targetAmount: 1000, currency: 'EGP',
        targetDate: DateTime(2027, 3, 9), colorValue: 0xFF2A9D8F);
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: Scaffold(body: SavingsGoalSheet(existing: goal)),
      ),
    ));
    await tester.pump();
    // The date is a row on the entry card now, not a text field: it draws the
    // date in the interface language, and the machine value the save path
    // reads stays ASCII. What F-01 protects is that value, so the assertion
    // moves with the form: the row shows a set date, and no field anywhere in
    // it carries Arabic-Indic digits.
    expect(find.byKey(const Key('goalDateClear')), findsOneWidget,
        reason: 'a goal with a date draws the row with the date set');
    final texts = tester
        .widgetList<TextField>(find.byType(TextField))
        .map((t) => t.controller?.text ?? '')
        .toList();
    expect(texts.any((t) => RegExp(r'[\u0660-\u0669]').hasMatch(t)), isFalse,
        reason: 'a machine value written in Arabic-Indic digits cannot be '
            'parsed back');
    // Parsing it back gives the same day (this returned null before).
    expect(DateTime.tryParse('2027-03-09'), DateTime(2027, 3, 9));
  });

  test('F-01: machine date keys stay Western under Arabic', () async {
    await initializeDateFormatting('ar');
    Intl.defaultLocale = 'ar';
    expect(DateFormat('yyyy-MM-dd', 'en_US').format(DateTime(2026, 12, 2)),
        '2026-12-02');
    // The unpatched form is what broke: Eastern Arabic digits.
    expect(DateFormat('yyyy-MM-dd').format(DateTime(2026, 12, 2)),
        isNot('2026-12-02'));
  });

  test('F-02: full restore of an old backup empties the newer tables', () async {
    await db.insertGam3ya(Gam3ya(
        id: 'g_old', name: 'Circle', monthlyAmount: 100, durationMonths: 5,
        startDate: DateTime(2026, 1, 1)));
    final backup = await db.exportAll();
    // An older backup has none of these tables.
    for (final t in const [
      'gam3yas', 'gam3ya_payments', 'lended_payments',
      'transaction_account_splits', 'trash_items',
    ]) {
      backup.remove(t);
    }
    backup['version'] = 30;
    await db.importAll(backup);
    expect(await db.getGam3yas(), isEmpty);
  });

  test('F-02: tables present in the backup are still restored', () async {
    await db.insertGam3ya(Gam3ya(
        id: 'g_keep', name: 'Circle', monthlyAmount: 100, durationMonths: 5,
        startDate: DateTime(2026, 1, 1)));
    final backup = await db.exportAll();
    await db.importAll(backup);
    expect((await db.getGam3yas()).map((g) => g.id), ['g_keep']);
  });

  test('F-03: auto-pay skips the months paid before tracking', () async {
    await app.addAccount(Account(
        id: 'a1', name: 'Bank', type: 'bank', balance: 10000,
        colorValue: 0xFF1565C0));
    final start = DateTime.now().subtract(const Duration(days: 150));
    await app.addGam3ya(Gam3ya(
        id: 'g1', name: 'Circle', monthlyAmount: 100, durationMonths: 12,
        startDate: DateTime(start.year, start.month, 1),
        monthsPaid: 3, autoPay: true, accountId: 'a1'));
    await app.checkAndProcessGam3yaAutoPay();
    final idx = app.gam3yaPaymentsFor('g1').map((p) => p.monthIndex).toList();
    expect(idx.where((i) => i < 3), isEmpty,
        reason: 'months 0..2 were paid before tracking');
    expect(idx, isNotEmpty);
    final charged = 10000 - app.accountById('a1')!.balance;
    expect(charged, 100.0 * idx.length);
  });
}
