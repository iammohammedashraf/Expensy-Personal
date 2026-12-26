// The fee chip has to answer a thumb landing in the middle of its face, not
// only on its leading edge. The defect recorded on 25 December was that a tap
// at the chip's centre did nothing: the amount's tap target sat over it.
//
// The tap is computed from the chip's rendered box, never from a hand-picked
// coordinate, so a layout change moves the tap with the chip instead of
// leaving the test aiming at where the chip used to be.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';

import 'package:drift/native.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/add_transaction_screen.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
import 'support/test_theme.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: Scaffold(body: Center(child: child)),
      );

  testWidgets('a tap at the middle of the fee chip reaches it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(EntryFeeChip(
      key: const Key('feeChip'),
      amountText: '',
      currency: 'EGP',
      accent: const Color(0xFF2A9D8F),
      onTap: () => taps++,
    )));
    await tester.pump();

    // The chip's own face, not the widget that holds it: EntryFeeChip's root
    // is an Align, so its box is the whole line and its centre is empty space
    // beside the chip. The face is the gesture area.
    final box = tester.getRect(find.descendant(
        of: find.byKey(const Key('feeChip')),
        matching: find.byType(GestureDetector)));
    await tester.tapAt(box.center);
    await tester.pump();
    expect(taps, 1, reason: 'the middle of the chip did not reach it: $box');
  });

  testWidgets('a tap at the middle of the fee chip inside the amount card',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(EmberHero(
      dotColor: const Color(0xFF2A9D8F),
      eyebrow: 'Expense',
      amount: const Text('250', style: TextStyle(fontSize: 40)),
      meta: '',
      accent: const Color(0xFF2A9D8F),
      underAmount: EntryFeeChip(
        key: const Key('feeChip'),
        amountText: '',
        currency: 'EGP',
        accent: const Color(0xFF2A9D8F),
        onTap: () => taps++,
      ),
    )));
    await tester.pump();

    final box = tester.getRect(find.descendant(
        of: find.byKey(const Key('feeChip')),
        matching: find.byType(GestureDetector)));
    await tester.tapAt(box.center);
    await tester.pump();
    expect(taps, 1,
        reason: 'inside the amount card the middle of the chip did not reach '
            'it: $box');
  });

  testWidgets('the entry screen opens the fee sheet from the middle of the chip',
      (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    addTearDown(() async {
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });
    await loadTestFonts();
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await seedPublishLedger();
    await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
      value: app,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: const AddTransactionScreen(),
      ),
    ));
    await settle(tester, steps: 24);

    final chip = find.byKey(const Key('feeChip'));
    expect(chip, findsOneWidget, reason: 'the entry screen draws no fee chip');
    await tester.ensureVisible(chip);
    await settle(tester, steps: 4);

    // The chip's face, from the rendered box, not a hand-picked coordinate.
    final face = tester.getRect(find.descendant(
        of: chip, matching: find.byType(GestureDetector)));
    await tester.tapAt(face.center);
    await settle(tester, steps: 20);

    expect(find.byKey(const Key('feeSheetHero')), findsOneWidget,
        reason: 'a tap at the middle of the chip did not open the fee sheet: '
            'the chip\'s face was $face');
    await tester.pump(const Duration(seconds: 2));
  });
}
