// The fixture proof for the Home net worth card: is the figure wrong, or the
// sentence? Three fixtures on the same period and the same account scope, plus
// the All Time baseline, printing exactly what the card renders.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/home/net_worth_card.dart';

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')
    ..addFont(Future.value(ByteData.view(
        File('assets/fonts/Inter.ttf').readAsBytesSync().buffer)));
  await inter.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

Widget _app(AppProvider app, Widget child) =>
    ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
        home: Scaffold(body: Center(child: child)),
      ),
    );

/// Everything the card prints, top to bottom, with the numbers it used.
List<String> _cardLines(WidgetTester tester) {
  final out = <String>[];
  for (final w in tester.widgetList<Text>(find.byType(Text))) {
    final t = w.data ?? w.textSpan?.toPlainText() ?? '';
    if (t.trim().isNotEmpty) out.add(t.trim());
  }
  return out;
}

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

  Future<AppProvider> seed({
    required double bank,
    List<List<Object>> txs = const [],
    String periodType = 'all',
  }) async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc_bank',
        name: 'Bank',
        type: 'bank',
        balance: bank,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    final catId = app.categories
        .firstWhere((c) => c.type == 'expense', orElse: () => app.categories.first)
        .id;
    final now = DateTime.now();
    for (final tx in txs) {
      await app.addTransaction(AppTransaction(
        id: 'tx_${tx[0]}',
        type: tx[0] as String,
        amount: tx[1] as double,
        description: tx[2] as String,
        accountId: 'acc_bank',
        categoryId: catId,
        date: DateTime(now.year, now.month, now.day),
      ));
    }
    await app.load();
    app.settings.currency = 'EGP';
    app.settings.periodType = periodType;
    return app;
  }

  Future<void> report(WidgetTester tester, String name, AppProvider app,
      {required String expectedChange}) async {
    await tester.pumpWidget(_app(app, const NetWorthCard()));
    // The card must show the real figure immediately: a count-up from zero
    // would print a smaller number here.
    await tester.pump(const Duration(milliseconds: 300));
    final mid = _cardLines(tester);
    await tester.pump(const Duration(milliseconds: 900));
    final settled = _cardLines(tester);

    final expected = formatAmount(app.liveNetWorth, app.settings.currency);
    // ignore: avoid_print
    print('FIXTURE [$name] period=${app.settings.periodType} '
        'liveNetWorth=$expected mid=${mid.join(' | ')} '
        'settled=${settled.join(' | ')}');

    expect(mid, contains(expected),
        reason: '$name: the card showed $mid before settling, expected $expected');
    expect(settled, contains(expected), reason: '$name: settled figure');
    expect(settled, contains(expectedChange),
        reason: '$name: change line should read "$expectedChange"');
  }

  testWidgets('net worth card fixtures', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. no activity at all.
    await report(tester, 'no-activity', await seed(bank: 1000),
        expectedChange: 'Nothing moved in this period');

    // 2. activity that nets to zero: 200 in, 200 out.
    await report(
        tester,
        'nets-to-zero',
        await seed(bank: 1000, txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 200.0, 'Groceries'],
        ]),
        expectedChange: 'Nothing moved in this period');

    // 3. real movement: 200 in, 50 out.
    await report(
        tester,
        'real-movement',
        await seed(bank: 1000, txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '+150.00 EGP in this period');

    // 4. the All Time baseline, the one on his home screen.
    await report(
        tester,
        'all-time-real-movement',
        await seed(bank: 1000, periodType: 'all', txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '+150.00 EGP in this period');

    // 5. the same day window he has selected, 18 Dec to today.
    await report(
        tester,
        'past-days-window',
        await seed(bank: 1000, periodType: 'pastDays', txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '+150.00 EGP in this period');

    // Leave nothing animating: a leftover callback fails the next test's
    // teardown rather than anything in the card.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
