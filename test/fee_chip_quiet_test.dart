// The fee chip in a currency with nothing to charge: the chip draws quiet and
// tapping it says why, rather than opening a sheet that can only end in a
// refusal. The entry screen already made that call; this pins it so a later
// change cannot quietly re-open the sheet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: testTheme(),
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(key: shotKey, child: child),
          ),
        ),
      );

  tearDown(() => ServiceLocalizations.setLanguageCode('en'));

  testWidgets('a quiet chip says why and opens nothing', (tester) async {
    var opened = 0;
    var saidWhy = 0;
    await loadTestFonts();
    await tester.pumpWidget(host(EntryFeeChip(
      amountText: '0',
      currency: 'EGP',
      accent: const Color(0xFF2E7D6F),
      available: false,
      onTap: () => opened++,
      onUnavailable: () => saidWhy++,
    )));
    await settle(tester);
    await captureFrame(tester, 'fee-chip-quiet');
    await tester.tap(find.byKey(const Key('feeChipLabel')));
    await tester.pump();
    expect(opened, 0,
        reason: 'the quiet chip must not open the fee sheet');
    expect(saidWhy, 1,
        reason: 'the quiet chip must say why it will not open');
  });

  testWidgets('a working chip still opens its sheet', (tester) async {
    var opened = 0;
    var saidWhy = 0;
    await loadTestFonts();
    await tester.pumpWidget(host(EntryFeeChip(
      amountText: '100',
      currency: 'EGP',
      accent: const Color(0xFF2E7D6F),
      onTap: () => opened++,
      onUnavailable: () => saidWhy++,
    )));
    await settle(tester);
    await captureFrame(tester, 'fee-chip-working');
    await tester.tap(find.byKey(const Key('feeChipLabel')));
    await tester.pump();
    expect(opened, 1, reason: 'a working chip must still open the sheet');
    expect(saidWhy, 0);
  });
}
