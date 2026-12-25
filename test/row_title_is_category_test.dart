// An entry is named by the category he filed it under.
//
// His rule (Dec 25): "عنوان المعاملة يكون اسم التصنيف المختار وليس اي عنوان.
// الملاحظات والنوتس تظل اخل المعاملة." The title is the chosen category, not any
// other title, and the notes stay inside the entry. A row that has no category
// names its type instead, and the category never appears twice - once as the
// title and once as a chip under it.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:expensy/widgets/transactions/transaction_detail_sheet.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

String _catNamed(AppProvider app, String needle, {String type = 'expense'}) {
  final ofType =
      app.categories.where((c) => c.type == type && !c.isSubcategory).toList();
  final match = ofType.where((c) =>
      c.id.toLowerCase().contains(needle.toLowerCase()) ||
      c.name.toLowerCase().contains(needle.toLowerCase()));
  if (match.isNotEmpty) return match.first.id;
  return ofType.isNotEmpty ? ofType.first.id : app.categories.first.id;
}

Widget _host(AppProvider app, Widget child, {String lang = 'en'}) =>
    RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(surface: TestSurface.dark),
        home: child,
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

  Future<AppProvider> seed() async {
    await initializeDateFormatting('en');
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_cib',
        name: 'CIB',
        type: 'bank',
        balance: 26400,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    return app;
  }

  test('the title is the category, not the description and not the note',
      () async {
    final app = await seed();
    final food = _catNamed(app, 'food');
    final t = AppTransaction(
      id: 'tx_1',
      type: 'expense',
      amount: 1840,
      description: 'Carrefour',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 25, 19, 42),
      note: 'week shopping',
    );
    await app.addTransaction(t);

    final data = transactionRowData(app, t);
    expect(data.title, app.categoryDisplayName(food),
        reason: 'the entry is called what he filed it under');
    expect(data.title, isNot('Carrefour'),
        reason: 'the description is not the title any more');
    expect(data.title, isNot('week shopping'),
        reason: 'a note is never a title: it stays inside the entry');
    expect(data.hasNote, isTrue,
        reason: 'the row still says there is a note on it');
  });

  test('the category is not printed twice - no category chip', () async {
    final app = await seed();
    final food = _catNamed(app, 'food');
    final t = AppTransaction(
      id: 'tx_2',
      type: 'expense',
      amount: 65,
      description: 'Starbucks',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 25, 9, 15),
    );
    await app.addTransaction(t);

    final data = transactionRowData(app, t);
    final labels = data.chips
        .whereType<TintedPill>()
        .map((p) => p.label)
        .toList();
    expect(labels, isNot(contains(app.categoryDisplayName(food))),
        reason: 'the title already carries the category');
    expect(labels, contains('CIB'),
        reason: 'the account keeps its chip: it is not the title');
  });

  test('a row with no category is named by its type', () async {
    final app = await seed();
    final out = AppTransaction(
      id: 'tx_3',
      type: 'expense',
      amount: 40,
      description: '',
      accountId: 'acc_cib',
      categoryId: '',
      date: DateTime(2026, 12, 25, 10),
    );
    final inn = AppTransaction(
      id: 'tx_4',
      type: 'income',
      amount: 500,
      description: '',
      accountId: 'acc_cib',
      categoryId: '',
      date: DateTime(2026, 12, 25, 11),
    );
    await app.addTransaction(out);
    await app.addTransaction(inn);

    expect(transactionRowData(app, out).title,
        'Expense');
    expect(transactionRowData(app, inn).title, 'Income');
  });

  test('a transfer is named by its type, and a split says it is a split',
      () async {
    final app = await seed();
    final food = _catNamed(app, 'food');
    final shopping = _catNamed(app, 'shopping');
    await app.addAccount(Account(
        id: 'acc_cash',
        name: 'Cash',
        type: 'cash',
        balance: 4850,
        currency: 'EGP',
        colorValue: 0xFF43A047));
    await app.addTransfer(
      fromId: 'acc_cib',
      toId: 'acc_cash',
      fromAmount: 1000,
      feeAmount: 0,
      feeAccountId: 'acc_cib',
      date: DateTime(2026, 12, 24, 12),
    );
    final splitTx = AppTransaction(
      id: 'tx_split',
      type: 'expense',
      amount: 600,
      description: 'Metro',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 24, 10),
    );
    await app.addTransaction(splitTx, splits: [
      TransactionSplit(
          id: 'sp_1',
          transactionId: 'tx_split',
          categoryId: food,
          amount: 400),
      TransactionSplit(
          id: 'sp_2',
          transactionId: 'tx_split',
          categoryId: shopping,
          amount: 200),
    ]);

    final out = app.transactions.firstWhere((t) => t.isTransfer);
    expect(transactionRowData(app, out, transferLabel: 'Transfer').title,
        'Transfer',
        reason: 'a transfer has no category of its own to be called by');
    expect(transactionRowData(app, splitTx, splitLabel: 'Split').title, 'Split',
        reason: 'one name cannot stand for two categories');
  });

  for (final lang in ['en', 'ar']) {
  testWidgets('the card is named by the category and keeps his words inside '
      '($lang)', (tester) async {
    await loadTestFonts();
    // The language has to reach the app the way it does in the build: the
    // provider re-applies the saved one, and the numerals follow it. Without
    // this the card draws with the machine's default digits and the frame is
    // not evidence of what he will see.
    ServiceLocalizations.setLanguageCode(lang);
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': lang}),
    });
    Numerals.setLanguageCode(lang);
    addTearDown(() {
      ServiceLocalizations.setLanguageCode('en');
      Numerals.setLanguageCode('en');
    });
    tester.view.physicalSize = const Size(1170, 1400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = await seed();
    final food = _catNamed(app, 'food');
    final t = AppTransaction(
      id: 'tx_card',
      type: 'expense',
      amount: 1840,
      description: 'Carrefour',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 25, 19, 42),
      note: 'week shopping',
    );
    await app.addTransaction(t);

    // The row first, from this same app and this same transaction: the pair
    // has to be one entry wearing one name, or the two frames prove nothing
    // about the rule they are taken for.
    await tester.pumpWidget(
        _host(app, const TransactionsScreen(), lang: lang));
    await settle(tester, steps: 10);
    final rowTitle = find.text(app.categoryDisplayName(food));
    expect(rowTitle, findsWidgets,
        reason: 'the ledger row is called by the same name as the card');
    await captureFrame(tester, 'row-title-$lang',
        onStage: rowTitle.first);

    await tester.pumpWidget(_host(
      app,
      lang: lang,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  showTransactionDetailSheet(context, transaction: t),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await settle(tester, steps: 14);

    final l10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('transactionDetailCard'))))!;
    final categoryName = app.categoryDisplayName(food);
    expect(find.text(categoryName), findsWidgets,
        reason: 'the card is called what the row is called');
    expect(find.text('Carrefour'), findsOneWidget,
        reason: 'what he typed is still there, inside the entry');
    expect(find.text('week shopping'), findsOneWidget,
        reason: 'and the note stays inside the entry');
    expect(find.text(l10n.detail_category), findsNothing,
        reason: 'a category row would print the name a second time');

    await captureFrame(tester, 'detail-title-$lang',
        onStage: find.byKey(const Key('transactionDetailCard')));
  });
  }

  testWidgets('a debt entry is named by its type and keeps the person',
      (tester) async {
    final app = await seed();
    await app.addLendedPerson(
        LendedPerson(id: 'p_1', name: 'Ahmed', colorValue: 0xFF2E7D32));
    await app.addLended(LendedMoney(
      id: 'l_1',
      personId: 'p_1',
      amount: 500,
      type: 'lent',
      accountId: 'acc_cib',
      date: DateTime(2026, 12, 22, 14),
      currency: 'EGP',
      notes: 'concert tickets',
    ));

    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'en'}),
    });
    ServiceLocalizations.setLanguageCode('en');
    addTearDown(() => ServiceLocalizations.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(app, const TransactionsScreen()));
    await settle(tester);

    final l10n = AppLocalizations.of(
        tester.element(find.byType(TransactionsScreen)))!;
    expect(find.text(l10n.transactions_lent), findsOneWidget,
        reason: 'the debt entry is called by its type');
    expect(find.text('Ahmed'), findsOneWidget,
        reason: 'who it is with is a chip, not the title');
    expect(find.text('concert tickets'), findsNothing,
        reason: 'the note stays inside the entry, on the person\'s page');
  });
}
