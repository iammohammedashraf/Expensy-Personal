// Draws the Bulk Edit sheet at phone size with a real selection and keeps the
// pixels in build/screenshots, so the layout can be looked at instead of
// trusted.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/transactions/bulk_edit_sheet.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Future<AppProvider> _seed({bool arabic = false}) async {
  // The language goes where the app reads it: the provider re-applies the
  // saved language when it loads, so a locale on the widget tree alone left
  // this frame with Western digits and a Latin month under Arabic strings.
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': arabic ? 'ar' : 'en'}),
  });
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 4850,
      currency: 'EGP',
      colorValue: 0xFF43A047));
  await app.addCategory(AppCategory(
      id: 'cat_food',
      name: 'Food & Drinks',
      type: 'expense',
      colorValue: 0xFFE65100));
  await app.addCategory(AppCategory(
      id: 'cat_transport',
      name: 'Transport',
      type: 'expense',
      colorValue: 0xFF1565C0));
  await app.addTransaction(AppTransaction(
      id: 'tx_food',
      type: 'expense',
      amount: 10,
      description: 'Fast Food',
      accountId: 'acc_cib',
      categoryId: 'cat_food',
      date: DateTime(2026, 12, 19, 16, 30)));
  await app.addTransaction(AppTransaction(
      id: 'tx_taxi',
      type: 'expense',
      amount: 65,
      description: 'Work Transportation',
      accountId: 'acc_cash',
      categoryId: 'cat_transport',
      date: DateTime(2026, 12, 19, 12, 20)));
  await app.addTransaction(AppTransaction(
      id: 'tx_groc',
      type: 'expense',
      amount: 240,
      description: 'Groceries',
      accountId: 'acc_cib',
      categoryId: 'cat_food',
      date: DateTime(2026, 12, 18, 19, 5)));
  await app.addTransfer(
      fromId: 'acc_cib',
      toId: 'acc_cash',
      fromAmount: 203,
      date: DateTime(2026, 12, 19, 22, 30));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, {bool arabic = false}) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(arabic ? 'ar' : 'en'),
        theme: testTheme(),
        home: RepaintBoundary(
          key: shotKey,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Builder(
                builder: (ctx) => Material(
                  color: Theme.of(ctx).colorScheme.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );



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

  Future<AppProvider> open(
    WidgetTester tester,
    List<String> Function(AppProvider app) ids, {
    bool arabic = false,
  }) async {
    final app = await _seed(arabic: arabic);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester
        .pumpWidget(_app(app, BulkEditSheet(ids: ids(app)), arabic: arabic));
    await settle(tester);
    return app;
  }

  testWidgets('Bulk Edit, nothing turned on', (tester) async {
    await loadTestFonts();
    await open(tester, (_) => ['tx_food', 'tx_taxi', 'tx_groc']);
    await captureFrame(tester, 'bulk-edit-1-default');

    await tester.tap(find.byKey(const Key('bulkEdit_dateTime')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('bulkEdit_pickDate')));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('bulkEdit_title')));
    await settle(tester);
    await tester.enterText(
        find.byKey(const Key('bulkEdit_titleField')), 'Weekend');
    await settle(tester);
    await captureFrame(tester, 'bulk-edit-2-fields');
  });

  testWidgets('Bulk Edit on a transfer', (tester) async {
    await loadTestFonts();
    await open(tester,
        (app) => [app.transactions.firstWhere((t) => t.isTransfer).id]);
    await captureFrame(tester, 'bulk-edit-3-transfer');
  });

  testWidgets('Bulk Edit in Arabic', (tester) async {
    await loadTestFonts();
    await open(tester, (_) => ['tx_food', 'tx_taxi'], arabic: true);
    await captureFrame(tester, 'bulk-edit-4-arabic');
  });
}
