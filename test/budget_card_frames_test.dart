// The budgets card's arithmetic, checked against the figures the card prints.
//
// A frame showed "Spent this month: 0.00" beside "Budgeted per month:
// 6,000.00" and a daily rate of 693.75 - and 693.75 is exactly
// (6,000 - 0 - 450) / 8, so the card was right and the seed was wrong: the
// budget in it had no category, which the app's own form cannot create, so its
// spending matched nothing. A frame of a state the app cannot reach is not
// evidence about the app, so the fixture now budgets a category that really
// has spending this month, and the test pins the daily against the three
// figures printed above it rather than trusting any of them on its own.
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
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

/// The first number the line prints, in either numeral set.
double _figure(String line) {
  final m = RegExp(r'[\d\u0660-\u0669][\d\u0660-\u0669,.\u066B]*')
      .firstMatch(line);
  expect(m, isNotNull, reason: 'the line prints a figure: "$line"');
  final latin = m!
      .group(0)!
      .replaceAllMapped(RegExp(r'[\u0660-\u0669]'),
          (c) => '${c.group(0)!.codeUnitAt(0) - 0x0660}')
      .replaceAll(',', '');
  return double.parse(latin);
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

  for (final tag in const ['ar', 'en']) {
    testWidgets('the budgets card reconciles its own figures ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 1);

      // A category the ledger really spent in this month: the budget is drawn
      // against money that exists, which is the only way the card's spent line
      // can be checked against anything.
      final monthExpenses = app.transactions
          .where((t) =>
              t.type == 'expense' &&
              !t.date.isBefore(monthStart) &&
              t.date.isBefore(monthEnd))
          .toList();
      expect(monthExpenses, isNotEmpty);
      final catId = monthExpenses.first.categoryId;
      final spent = monthExpenses
          .where((t) => t.categoryId == catId)
          .fold(0.0, (s, t) => s + t.amount);
      expect(spent, greaterThan(0));
      const allowance = 3000.0;
      expect(spent, lessThan(allowance),
          reason: 'the fixture budget has to be able to cover what was spent');

      await app.addBudget(Budget(
        id: 'b_card',
        categoryId: catId,
        amount: allowance,
        period: 'monthly',
        createdAt: DateTime(now.year, now.month, 1),
      ));
      await app.addRecurring(RecurringPayment(
        id: 'r_bill',
        name: 'Internet',
        accountId: app.accounts.first.id,
        categoryId: app.categories.first.id,
        amount: 450,
        paymentType: 'expense',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(now.year, now.month, 1),
        nextDate: DateTime(now.year, now.month + 1, 0),
      ));
      await app.load();

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(tag),
          theme: testTheme(),
          home: RepaintBoundary(
              key: shotKey, child: const Scaffold(body: BudgetScreen())),
        ),
      ));
      await settle(tester, steps: 14);

      final cur = app.settings.currency;
      final lines = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((d) => d.isNotEmpty)
          .toList();
      String only(String label) {
        final hits = lines.where((d) => d.contains(label)).toList();
        expect(hits, hasLength(1),
            reason: 'the card prints one "$label" line: $hits');
        return hits.single;
      }

      final spentLine = only(tag == 'ar'
          ? 'ما تم إنفاقه هذا الشهر'
          : 'Spent this month');
      final allowanceLine = only(tag == 'ar'
          ? 'الميزانية المحددة في الشهر'
          : 'Budgeted per month');
      final dueLine = only(tag == 'ar' ? 'مستحقة قبل' : 'due by');
      // The row is named for its own question - what this budget alone has
      // left a day - so it never reads as the header's safe-to-spend figure.
      final dailyLine = only(tag == 'ar'
          ? 'متبقي في الباقة'
          : 'Left in this budget');

      // A currency never leaves its figure. The English card printed
      // "Spent this month: 1,840.00" and then "EGP" on a line of its own,
      // because the space between them was breakable; the builder now joins
      // them with a no-break space, and this is the assertion that keeps it.
      // Only the unit is checked, not any word after a number: "31 Dec" is a
      // date and may break. A plain space between the unit and the figure is
      // what let the currency fall to its own line.
      final unit = RegExp.escape(Numerals.currency(cur));
      for (final line in [spentLine, allowanceLine, dueLine]) {
        for (final pattern in [
          '[\\d\\u0660-\\u0669] $unit',
          '$unit [\\d\\u0660-\\u0669]',
        ]) {
          expect(RegExp(pattern).hasMatch(line), isFalse,
              reason: 'the currency is part of the figure, on one line, in '
                  'both word orders: "$line"');
        }
      }
      expect(formatAmount(1840, 'EGP').contains('\u00A0'), isTrue,
          reason: 'the money builder joins the unit to the figure with a '
              'no-break space');

      final spentPrinted = _figure(spentLine);
      final allowancePrinted = _figure(allowanceLine);
      final committedPrinted = _figure(dueLine);
      // "Safe to spend: 145.00 EGP/day (8 left)" - the days left are the last
      // figure on that line, in either language.
      final daysPrinted = _figure(
          RegExp(r'[\d\u0660-\u0669][\d\u0660-\u0669,.]*')
              .allMatches(dailyLine)
              .last
              .group(0)!);

      // What the card prints, not what the provider holds: the spent line was
      // read as zero over a real amount, and only the printed figures can
      // settle which number was wrong.
      expect(spentPrinted, closeTo(spent, 0.01),
          reason: 'the card prints the spending it measured: $spentLine');
      expect(allowancePrinted, closeTo(allowance, 0.01));
      expect(committedPrinted, closeTo(450, 0.01));

      // The daily rate is the remainder over the days left, measured from the
      // three figures printed above it rather than from the provider, so a
      // card whose lines stop agreeing with each other fails here.
      final pacing = app.overallMonthlyBudgetPacing();
      expect(pacing, isNotNull);
      expect(daysPrinted, pacing!.daysRemaining.toDouble());
      expect(pacing.safeDailyAllowance,
          closeTo(
              (allowancePrinted - spentPrinted - committedPrinted) /
                  daysPrinted,
              0.01),
          reason: 'the daily rate is what is left after the spending and the '
              'bills already committed, over the days left: '
              '$allowancePrinted - $spentPrinted - $committedPrinted, over '
              '$daysPrinted');

      // The row subtracts nothing but its own spending: the bills the header
      // reserves are not this category's bills, and pushing them in would make
      // the row wrong in the other direction.
      expect(_figure(dailyLine),
          closeTo((allowancePrinted - spentPrinted) / daysPrinted, 0.01),
          reason: 'the row is this budget\'s own remainder a day: '
              '$allowancePrinted - $spentPrinted, over $daysPrinted');

      // And the figure the card draws in its hero is that same daily rate,
      // not a second computation that happens to sit beside it.
      final heroFigure = formatAmount(pacing.safeDailyAllowance, cur);
      expect(
          find.byWidgetPredicate((w) => w is EmberMoney && w.text == heroFigure),
          findsOneWidget,
          reason: 'the card draws "$heroFigure" as its daily rate');

      await captureFrame(tester, 'budget-card-$tag',
          onStage: find.text(spentLine));
    });
  }
}
