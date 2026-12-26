// test/account_card_taps_test.dart
// The figures under the answer on the account page look tappable, and until
// now they were not: tapping one did nothing at all. Each figure now shows the
// chip that carries its name, and tapping it again puts the whole list back.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/account_detail_screen.dart';

import 'support/test_theme.dart';
import 'support/figure_words.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider provider;

  setUp(() {
    provider = AppProvider();
    provider.accounts = [
      Account(
        id: 'a1',
        name: 'CIB',
        type: 'bank',
        balance: 1450,
        currency: 'EGP',
        colorValue: 0xFF1565C0,
      ),
    ];
    provider.transactions = [
      AppTransaction(
        id: 't1',
        type: 'income',
        amount: 2000,
        description: 'Salary',
        accountId: 'a1',
        categoryId: 'salary',
        date: DateTime(2026, 12, 20),
      ),
      AppTransaction(
        id: 't2',
        type: 'expense',
        amount: 300,
        description: 'Groceries',
        accountId: 'a1',
        categoryId: 'food',
        date: DateTime(2026, 12, 19),
      ),
      AppTransaction(
        id: 't3',
        type: 'expense',
        amount: 500,
        description: 'Transfer out',
        accountId: 'a1',
        categoryId: 'sys_transfer',
        date: DateTime(2026, 12, 18),
        transferGroupId: 'grp1',
      ),
    ];
  });

  tearDown(() {
    provider.dispose();
  });

  Widget wrap(Widget child) => ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: testTheme(),
          home: child,
        ),
      );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await loadTestFonts();
    await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'a1')));
    await settle(tester);
  }

  String count(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('accCount'))).data!;

  /// Taps a figure where its words are actually drawn: the line is one
  /// paragraph, so a finder over widgets cannot say which span was hit, and a
  /// tap at the paragraph's centre would hit whichever figure sits there.
  Future<void> tapFigure(WidgetTester tester, String needle) async {
    final paragraph = tester.renderObject<RenderParagraph>(find.descendant(
      of: find.byKey(const Key('accFigures')),
      matching: find.byType(RichText),
    ));
    // The needle is looked for in the span the screen builds, not in the
    // paragraph's plain text: the two carry the same characters in the same
    // order, one for one, so the offsets the boxes are read at still line up.
    final plain = tester
        .widget<Text>(find.byKey(const Key('accFigures')))
        .textSpan!
        .toPlainText();
    final at = plain.indexOf(needle);
    expect(at, greaterThanOrEqualTo(0),
        reason: 'the line does not carry "$needle": $plain');
    final box = paragraph
        .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + needle.length))
        .first;
    final centre = Offset(
        (box.left + box.right) / 2, (box.top + box.bottom) / 2);
    await tester.tapAt(paragraph.localToGlobal(centre));
  }

  testWidgets('tapping the income figure shows the income rows', (tester) async {
    await open(tester);
    expect(count(tester), '3');

    await tapFigure(tester, figureWords('Income'));
    await settle(tester);
    expect(count(tester), '1');
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('tapping the expense figure shows the spending rows',
      (tester) async {
    await open(tester);
    await tapFigure(tester, figureWords('Expense'));
    await settle(tester);
    expect(count(tester), '1');
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
  });

  testWidgets('tapping the money in / out figure shows what moved',
      (tester) async {
    await open(tester);
    await tapFigure(tester, figureWords('Money in / out'));
    await settle(tester);
    expect(count(tester), '1');
    expect(find.text('Salary'), findsNothing);
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('tapping the balance changes figure shows what moved the balance',
      (tester) async {
    provider.transactions.add(AppTransaction(
      id: 't4',
      type: 'correction',
      amount: 150,
      description: 'Reconcile',
      accountId: 'a1',
      categoryId: 'sys_deposit',
      date: DateTime(2026, 12, 21),
    ));
    await open(tester);
    expect(count(tester), '4');

    await tapFigure(tester, figureWords('Balance changes'));
    await settle(tester);
    expect(count(tester), '1');
    // The one row left is the correction itself, by its own key: the figure
    // sums corrections, so the list under it must be those rows and not some
    // other single row that happened to survive the filter.
    expect(find.byKey(const Key('accTx_t4')), findsOneWidget);
    expect(find.byKey(const Key('accTx_t1')), findsNothing);
    expect(find.byKey(const Key('accTx_t2')), findsNothing);

    await tapFigure(tester, figureWords('Balance changes'));
    await settle(tester);
    expect(count(tester), '4');
  });

  testWidgets('the same tap twice puts the whole list back', (tester) async {
    await open(tester);
    await tapFigure(tester, figureWords('Income'));
    await settle(tester);
    expect(count(tester), '1');
    await tapFigure(tester, figureWords('Income'));
    await settle(tester);
    expect(count(tester), '3');
  });
}
