// The fixture proof for the Home net worth card: is the figure wrong, or the
// sentence? Three fixtures on the same period and the same account scope, plus
// the All Time baseline, printing exactly what the card renders.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/home/net_worth_card.dart';

import 'support/test_theme.dart';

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
        theme: testTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

/// The net worth figure on its own line, as a number: "1,150.00 EGP".
double? _figure(List<String> lines) {
  for (final l in lines) {
    // The card prints its amount through the app's builder, which wraps the
    // figure and the unit in bidi isolates and joins them with a no-break
    // space. Read the number out of that: drop the controls, then read.
    final plain = l
        .replaceAll('\u2066', '')
        .replaceAll('\u2069', '')
        .replaceAll('\u2068', '')
        .replaceAll('\u2067', '')
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u2212', '-');
    final m = RegExp(r'^([-\d,]+\.\d\d) (?:EGP|\u062C\.\u0645)$')
        .firstMatch(plain);
    if (m != null) return double.tryParse(m.group(1)!.replaceAll(',', ''));
  }
  return null;
}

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

  /// [previous] is the figure the card was showing before this fixture, or
  /// null when the card is mounting for the first time.
  Future<void> report(WidgetTester tester, String name, AppProvider app,
      {required String expectedChange, double? previous}) async {
    await tester.pumpWidget(_app(app, const NetWorthCard()));
    await tester.pump(const Duration(milliseconds: 300));
    final mid = _cardLines(tester);
    await tester.pump(const Duration(milliseconds: 900));
    final settled = _cardLines(tester);

    final expected = formatAmount(app.liveNetWorth, app.settings.currency);
    // ignore: avoid_print
    print('FIXTURE [$name] period=${app.settings.periodType} '
        'liveNetWorth=$expected mid=${mid.join(' | ')} '
        'settled=${settled.join(' | ')}');

    if (previous == null) {
      // On the way in the card prints the real figure at once. Counting up
      // from zero would show a smaller, wrong number here.
      expect(mid, contains(expected),
          reason: '$name: card showed $mid on the way in, expected $expected');
    } else {
      // The figure changed under it, so it counts from the value it had: the
      // number on screen stays inside that range and never drops below it.
      final shown = _figure(mid);
      expect(shown, isNotNull, reason: '$name: no figure in $mid');
      expect(shown, inInclusiveRange(previous, app.liveNetWorth),
          reason: '$name: showed $shown, outside $previous..${app.liveNetWorth}');
    }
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
        expectedChange: 'No change since you started');

    // 2. activity that nets to zero: 200 in, 200 out.
    await report(
        tester,
        'nets-to-zero',
        await seed(bank: 1000, txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 200.0, 'Groceries'],
        ]),
        expectedChange: 'No change since you started',
        previous: 1000);

    // 3. real movement: 200 in, 50 out.
    await report(
        tester,
        'real-movement',
        await seed(bank: 1000, txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '${signedAmount(150, 'EGP', '+')} all time', previous: 1000);

    // 4. the All Time baseline, the one on his home screen.
    await report(
        tester,
        'all-time-real-movement',
        await seed(bank: 1000, periodType: 'all', txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '${signedAmount(150, 'EGP', '+')} all time', previous: 1000);

    // 5. the past 30 days he has selected: the line names the day it starts.
    final today = DateTime.now();
    final windowStart =
        DateTime(today.year, today.month, today.day).subtract(const Duration(days: 29));
    final sinceLabel = DateFormat('d MMM').format(windowStart);
    await report(
        tester,
        'past-days-window',
        await seed(bank: 1000, periodType: 'pastDays', txs: [
          ['income', 200.0, 'Refund'],
          ['expense', 50.0, 'Groceries'],
        ]),
        expectedChange: '${signedAmount(150, 'EGP', '+')} since $sinceLabel',
        previous: 1000);

    // Leave nothing animating, and let the font loader's system-fonts notice
    // arrive: it comes over the platform channel and schedules a frame of its
    // own, which is what the teardown complains about, not the card.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });
}
