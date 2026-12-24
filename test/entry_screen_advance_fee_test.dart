// The entry screen carries the advance fees it does not show.
//
// An instalment plan's payment can carry two charges: the extra fee, which the
// entry screen has a chip for, and the advance fees paid with the down
// payment, which it has no line for. Saving from that screen rewrites both
// slots from what the form holds, so a screen that read back only the extra
// fee would write 40 into the advance slot as well and lose the 60.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/add_transaction_screen.dart';
import 'package:expensy/theme/ember.dart';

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

  testWidgets('saving an entry that carries both charges keeps both',
      (tester) async {
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    final parent = AppTransaction(
      id: 'tx_both_parent',
      type: 'expense',
      amount: 500,
      description: 'Instalment down payment',
      accountId: 'acc_cib',
      categoryId: 'sys_other',
      date: DateTime(2026, 12, 24),
      currency: 'EGP',
    );
    await app.addTransaction(
      parent,
      feeAmount: 40,
      feeAccountId: 'acc_cib',
      advanceFeeAmount: 60,
      advanceFeeAccountId: 'acc_cash',
    );
    final stored = app.transactions.firstWhere((t) => t.id == parent.id);

    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: AddTransactionScreen(existing: stored),
      ),
    ));
    await settle(tester, steps: 24);

    final save = find.byType(EmberSaveButton);
    expect(save, findsOneWidget);
    await tester.ensureVisible(save);
    await settle(tester, steps: 4);
    await tester.tap(save);
    await settle(tester, steps: 20);

    final extra = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(parent.id))
        .toList();
    final advance = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xadvanceGroupIdFor(parent.id))
        .toList();
    expect(extra, hasLength(1), reason: 'the extra fee is still there');
    expect(advance, hasLength(1), reason: 'the advance fees are still there');
    expect(extra.single.amount, 40,
        reason: 'the extra fee keeps its own amount');
    expect(extra.single.accountId, 'acc_cib');
    expect(advance.single.amount, 60,
        reason: 'the advance fees were not overwritten by the extra fee');
    expect(advance.single.accountId, 'acc_cash');

    await tester.pump(const Duration(seconds: 5));
  });
}
