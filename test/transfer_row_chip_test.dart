// A transfer row is titled by its type and shows its two ends.
//
// A transfer has no category, so the shared row used to title itself with the
// account names and give it no type at all. The title is now the type name and
// the two accounts it moved between sit under it in one faded tab, blended from
// both accounts' own colours with an arrow between them - the same treatment
// the account split and the category split use.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/shared_widgets.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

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

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('a transfer row is titled by its type ($tag)', (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 760);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seedPublishLedger();
      // A transfer is two legs under one group: out of CIB, into Cash.
      final out = AppTransaction(
        id: 'tr-out',
        amount: 480,
        type: 'expense',
        accountId: 'acc_cib',
        date: DateTime(2026, 12, 22, 0, 16),
        currency: 'EGP',
        description: 'Transfer out',
        categoryId: 'sys_transfer',
        transferGroupId: 'g1',
      );
      final inn = AppTransaction(
        id: 'tr-in',
        amount: 480,
        type: 'income',
        accountId: 'acc_cash',
        date: DateTime(2026, 12, 22, 0, 16),
        currency: 'EGP',
        description: 'Transfer in',
        categoryId: 'sys_transfer',
        transferGroupId: 'g1',
      );
      app.transactions.addAll([out, inn]);

      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(surface: TestSurface.dark),
            home: Builder(builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              final data = transactionRowData(app, out,
                  transferLabel: l10n.transfer_transfer,
                  localeName: l10n.localeName);
              return Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TransactionRow(
                    data: data,
                    onTap: () {},
                    onLongPress: () {},
                  ),
                ),
              );
            }),
          ),
        ),
      ));
      await settle(tester, steps: 12);

      final l10n = AppLocalizations.of(
          tester.element(find.byType(TransactionRow)))!;
      // The title is the type name, and the pill under it names both accounts.
      expect(find.text(l10n.transfer_transfer), findsWidgets,
          reason: 'a transfer is titled by its type');
      final pill = find.byType(AccountBlendPill);
      expect(pill, findsOneWidget);
      // The ends are laid out in logical order, from then to, so the reading
      // direction places them: left to right in English, right to left in
      // Arabic. A single joined string put them in left-to-right order in both.
      final names = tester
          .widgetList<Text>(find.descendant(of: pill, matching: find.byType(Text)))
          .map((t) => t.data)
          .toList();
      expect(names, ['CIB', tag == 'ar' ? '\u2190' : '\u2192', 'Cash'],
          reason: 'the pill names the account it left, then the arrow, then '
              'the one it reached');
      // What a person sees: the account it left sits on the leading edge, and
      // the arrow points at the account the money reached - rightwards in
      // English, leftwards in Arabic. The glyph itself is asserted, because an
      // Icon that mirrors itself passed the previous version of this test
      // while the arrow pointed backwards.
      final cibX = tester
          .getTopLeft(find.descendant(of: pill, matching: find.text('CIB')))
          .dx;
      final cashX = tester
          .getTopLeft(find.descendant(of: pill, matching: find.text('Cash')))
          .dx;
      if (tag == 'ar') {
        expect(cibX, greaterThan(cashX),
            reason: 'Arabic puts the account it left on the right');
      } else {
        expect(cibX, lessThan(cashX),
            reason: 'English puts the account it left on the left');
      }
      expect(
          find.descendant(
              of: pill, matching: find.text(tag == 'ar' ? '\u2190' : '\u2192')),
          findsOneWidget,
          reason: 'the arrow points at the account the money reached, in the '
              'reading direction');
      await captureFrame(tester, 'transfer-row-$tag',
          onStage: find.byType(TransactionRow));
    });
  }
}
