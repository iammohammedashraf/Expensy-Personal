// A transfer row says what it is.
//
// A transfer has no category, so the shared row used to give it no type chip at
// all: it read emptier than the expense and debt rows beside it. The row now
// carries a Transfer chip in the transfer indigo, with the fee chip beside it,
// and because it is the shared row every surface that draws a transaction gets
// the same chip.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/transactions/transaction_row.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  AppProvider seed() {
    final app = AppProvider();
    app.accounts
      ..clear()
      ..addAll([
        Account(
            id: 'a1',
            name: 'CIB',
            type: 'bank',
            balance: 1000,
            currency: 'USD',
            colorValue: 0xFF1E88E5),
        Account(
            id: 'a2',
            name: 'Cash',
            type: 'cash',
            balance: 480,
            currency: 'USD',
            colorValue: 0xFF43A047),
      ]);
    app.categories.clear();
    app.settings.currency = 'USD';
    app.transactions.clear();
    return app;
  }

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('a transfer row carries its type chip ($tag)', (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 900);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = seed();
      final transfer = AppTransaction(
        id: 'tr1',
        amount: 480,
        type: 'transfer',
        accountId: 'a1',
        paidViaAccountId: 'a2',
        date: DateTime(2026, 12, 22, 0, 16),
        currency: 'USD',
        description: 'CIB → Cash',
        categoryId: '',
        transferGroupId: 'g1',
      );
      app.transactions.add(transfer);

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
              final data = transactionRowData(app, transfer,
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
      // before-frame run: the chip is absent by construction
      expect(find.text(l10n.transfer_transfer), findsOneWidget,
          reason: 'a transfer row must carry its type chip');
      await captureFrame(tester, 'transfer-row-$tag',
          onStage: find.byType(TransactionRow));
    });
  }
}
