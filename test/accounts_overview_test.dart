import 'dart:io';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';
import 'package:expensy/theme/app_theme.dart';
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
    provider.settings.currency = 'EGP';
    provider.categories = [];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Account acc(String id, String name, String type, double balance,
          {bool? setAside, bool excluded = false}) =>
      Account(
        id: id,
        name: name,
        type: type,
        balance: balance,
        currency: 'EGP',
        colorValue: 0xFF1976D2,
        setAside: setAside,
        excludeFromTotal: excluded,
        createdAt: DateTime(2026, 1, 1),
      );

  test('a savings account is set aside unless he says otherwise', () {
    expect(acc('s', 'Savings', 'savings', 5000).setAside, isTrue);
    expect(acc('b', 'Bank', 'bank', 100).setAside, isFalse);
    expect(acc('c', 'Cash', 'cash', 100, setAside: true).setAside, isTrue);
    expect(acc('d', 'Bank', 'bank', 100, setAside: false).setAside, isFalse);
    // An older backup has no column: the type decides, as it does at creation.
    final legacy = Account.fromMap({
      'id': 'old',
      'name': 'Old savings',
      'type': 'savings',
      'balance': 1000,
      'color_value': 0xFF000000,
      'created_at': '2026-01-01T00:00:00.000',
    });
    expect(legacy.setAside, isTrue);
  });

  test('the owned total splits in two and falls by the excluded account', () {
    provider.accounts = [
      acc('bank', 'CIB', 'bank', 648.96, excluded: true),
      acc('cash', 'Cash', 'cash', 273.50),
      acc('wallet', 'VF Cash', 'wallet', 0.93),
      acc('sav', 'Savings', 'savings', 10000),
    ];

    expect(AccountsOverview.ownedTotal(provider), closeTo(10274.43, 0.01));
    expect(AccountsOverview.tierTotal(provider, setAside: false),
        closeTo(274.43, 0.01));
    expect(AccountsOverview.tierTotal(provider, setAside: true),
        closeTo(10000, 0.01));
    expect(AccountsOverview.ownedTotal(provider), isNot(closeTo(10923.39, 0.01)),
        reason: 'the excluded account is not in the total');
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(
            body: SingleChildScrollView(child: AccountsOverview()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the section shows the total, both tiers and the left-out group',
      (tester) async {
    provider.accounts = [
      acc('bank', 'CIB', 'bank', 648.96, excluded: true),
      acc('cash', 'Cash', 'cash', 273.50),
      acc('wallet', 'VF Cash', 'wallet', 0.93),
      acc('sav', 'Savings', 'savings', 10000),
    ];
    await pump(tester);

    expect(find.text('OWNED'), findsOneWidget);
    expect(find.text('3 of 4 counted'), findsOneWidget);
    // Every figure on this section is drawn by moneyFigure, the card's own
    // figure with no unit: the expectation is that builder's run, isolates and
    // all, not a copy of today's output.
    expect(find.text(moneyFigure(10274.43)), findsOneWidget);
    expect(find.text(moneyFigure(274.43)), findsWidgets);
    expect(find.text(moneyFigure(10000)), findsWidgets);
    expect(find.text('LEFT OUT'), findsOneWidget);
    expect(find.text('NOT COUNTED'), findsOneWidget);
    expect(find.text('CIB left out · ${formatAmount(648.96, 'EGP')}'),
        findsOneWidget);
  });

  testWidgets('the eye leaves an account out and puts it back', (tester) async {
    final cash = acc('cash', 'Cash', 'cash', 500);
    final wallet = acc('wallet', 'VF Cash', 'wallet', 100);
    // The eye writes through the provider, which reloads accounts from the
    // database, so the rows have to exist there as they do in the app.
    await db.insertAccount(cash);
    await db.insertAccount(wallet);
    provider.accounts = [cash, wallet];
    await pump(tester);

    expect(find.text(moneyFigure(600)), findsWidgets);
    expect(find.text('2 of 2 counted'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('accountEye_wallet')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(provider.accountById('wallet')!.excludeFromTotal, isTrue);
    expect(find.text(moneyFigure(500)), findsWidgets);
    expect(find.text('1 of 2 counted'), findsOneWidget);
    expect(find.text('NOT COUNTED'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('accountEye_wallet')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(provider.accountById('wallet')!.excludeFromTotal, isFalse);
    expect(find.text(moneyFigure(600)), findsWidgets);
  });

  test('a database from schema 40 gains the column and keeps savings set aside',
      () async {
    final file = File(
        '${Directory.systemTemp.path}/expensy_setaside_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    addTearDown(() {
      if (file.existsSync()) file.deleteSync();
    });

    var old = AppDatabase(NativeDatabase(file));
    await old.customInsert(
      "INSERT INTO accounts (id, name, type, balance, currency, color_value,"
      " exclude_from_total, exclude_from_bank_total, set_aside,"
      " dont_link_to_card, created_at) VALUES"
      " ('s1', 'Savings', 'savings', 10000, 'EGP', 0, 0, 0, 0, 0,"
      " '2026-01-01T00:00:00.000')",
    );
    await old.customInsert(
      "INSERT INTO accounts (id, name, type, balance, currency, color_value,"
      " exclude_from_total, exclude_from_bank_total, set_aside,"
      " dont_link_to_card, created_at) VALUES"
      " ('b1', 'CIB', 'bank', 500, 'EGP', 0, 0, 0, 0, 0,"
      " '2026-01-01T00:00:00.000')",
    );
    await old.customStatement('ALTER TABLE accounts DROP COLUMN set_aside');
    await old.customStatement('PRAGMA user_version = 40');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final rows = await upgraded.customSelect(
        'SELECT id, set_aside FROM accounts ORDER BY id').get();
    expect(rows.length, 2);
    expect(rows.firstWhere((r) => r.data['id'] == 's1').data['set_aside'], 1,
        reason: 'a savings account was already money he set aside');
    expect(rows.firstWhere((r) => r.data['id'] == 'b1').data['set_aside'], 0);
    await upgraded.close();
  });
}
