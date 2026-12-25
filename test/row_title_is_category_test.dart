// The row keeps its own title, and the category keeps its chip.
//
// Nametag made the category the title and took the chip away. He corrected it
// on Dec 25: the category chip stays where it always was, and the category's
// name stands in for the title only when the entry has no title of its own.
// The same rule in the card that opens from the row.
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

  /// One entry with his own words, one with none, in the same category.
  Future<AppProvider> seedPair() async {
    final app = await seed();
    final food = _catNamed(app, 'food');
    await app.addTransaction(AppTransaction(
      id: 'tx_titled',
      type: 'expense',
      amount: 1840,
      description: 'Carrefour',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 25, 19, 42),
      note: 'week shopping',
    ));
    await app.addTransaction(AppTransaction(
      id: 'tx_untitled',
      type: 'expense',
      amount: 65,
      description: '',
      accountId: 'acc_cib',
      categoryId: food,
      date: DateTime(2026, 12, 25, 9, 5),
    ));
    return app;
  }

  test('an entry with a title is called by it, and the category is a chip',
      () async {
    final app = await seedPair();
    final food = _catNamed(app, 'food');
    final t = app.transactions.firstWhere((x) => x.id == 'tx_titled');
    final data = transactionRowData(app, t);

    expect(data.title, 'Carrefour',
        reason: 'his own words are the title when he wrote them');
    expect(data.title, isNot(app.categoryDisplayName(food)),
        reason: 'the category does not take the title away');
    expect(data.chips.whereType<TintedPill>(), isNotEmpty,
        reason: 'the category chip is back where it was');
  });

  test('an entry with no title is called by its category, chip and all',
      () async {
    final app = await seedPair();
    final food = _catNamed(app, 'food');
    final t = app.transactions.firstWhere((x) => x.id == 'tx_untitled');
    final data = transactionRowData(app, t);

    expect(data.title, app.categoryDisplayName(food),
        reason: 'with nothing written, the category stands in for the title');
    expect(data.chips.whereType<TintedPill>(), isNotEmpty,
        reason: 'and the chip stays: he said it has nothing to do with this');
  });

  test('a note is never a title', () async {
    final app = await seedPair();
    final t = app.transactions.firstWhere((x) => x.id == 'tx_titled');
    final data = transactionRowData(app, t);

    expect(data.title, isNot('week shopping'));
    expect(data.hasNote, isTrue, reason: 'the row still says there is a note');
  });

  // One test per state and language: a screen and a sheet in the same test
  // leave a keyed row behind and the second pump trips over it, and two frames
  // from one app cannot show two different rows anyway.
  for (final state in ['has', 'none']) {
    for (final lang in ['en', 'ar']) {
      testWidgets('frames: the row and the card, $state a title ($lang)',
          (tester) async {
        await loadTestFonts();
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
          id: 'tx_$state',
          type: 'expense',
          amount: state == 'has' ? 1840 : 65,
          description: state == 'has' ? 'Carrefour' : '',
          accountId: 'acc_cib',
          categoryId: food,
          date: DateTime(2026, 12, 25, 19, 42),
          note: state == 'has' ? 'week shopping' : '',
        );
        await app.addTransaction(t);

        await tester.pumpWidget(
            _host(app, const TransactionsScreen(), lang: lang));
        await settle(tester, steps: 10);
        if (state == 'has') {
          expect(find.text('Carrefour'), findsOneWidget,
              reason: 'the row is titled by his own words');
        } else {
          expect(find.text(app.categoryDisplayName(food)), findsWidgets,
              reason: 'with nothing written, the category stands in');
        }
        await captureFrame(tester, 'row-title-$state-$lang');

        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        await tester.pumpWidget(_host(
          app,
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
          lang: lang,
        ));
        await tester.tap(find.text('open'));
        await settle(tester, steps: 14);
        await captureFrame(tester, 'card-title-$state-$lang',
            onStage: find.byKey(const Key('transactionDetailCard')));
      });
    }
  }
}
