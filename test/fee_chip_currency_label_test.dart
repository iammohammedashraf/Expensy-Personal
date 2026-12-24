// The fee line names the unit the way the rest of the screen does.
//
// The chip formats a real amount, so whatever it is handed for the currency is
// printed as-is: a caller passing the code put "EGP" on an Arabic screen that
// says «جنيه مصري» everywhere else. The chip now names the unit itself, so no
// call site can get it wrong.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/entry_fee_sheet.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  Widget host(Locale locale, Widget child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: testTheme(),
        home: Scaffold(body: Center(child: child)),
      );

  String chipText(WidgetTester tester) {
    final text = tester.widget<Text>(find.byKey(const Key('feeChipLabel')));
    return text.data ?? '';
  }

  tearDown(() => ServiceLocalizations.setLanguageCode('en'));

  testWidgets('a code handed to the chip prints the Arabic unit', (tester) async {
    // The device setting he is actually in: Arabic, Arabic-Indic numerals. The
    // unit there is «ج.م», and the code must not appear either way.
    ServiceLocalizations.setLanguageCode('ar');
    await loadTestFonts();
    await tester.pumpWidget(host(
      const Locale('ar'),
      const EntryFeeChip(amountText: '40', currency: 'EGP', accent: Colors.teal),
    ));
    await settle(tester, steps: 4);

    final label = chipText(tester);
    expect(Numerals.arabicIndic, isTrue,
        reason: 'the test is in the Arabic-Indic setting, not beside it');
    expect(label.contains('جنيه مصري'), isTrue,
        reason: 'the Arabic-Indic screen names the unit: "$label"');
    expect(label.contains('EGP'), isFalse,
        reason: 'the code is not on the Arabic line: "$label"');
  });

  testWidgets('with Latin numerals the Arabic screen still names the unit',
      (tester) async {
    // The other state: Arabic words, Latin digits. Here the unit is the full
    // name, and the code is still not printed.
    ServiceLocalizations.setLanguageCode('en');
    await loadTestFonts();
    await tester.pumpWidget(host(
      const Locale('ar'),
      const EntryFeeChip(amountText: '40', currency: 'EGP', accent: Colors.teal),
    ));
    await settle(tester, steps: 4);

    final label = chipText(tester);
    expect(Numerals.arabicIndic, isFalse);
    expect(label.contains('جنيه مصري'), isTrue, reason: '"$label"');
    expect(label.contains('EGP'), isFalse, reason: '"$label"');
  });

  testWidgets('a label handed to the chip is left alone', (tester) async {
    await loadTestFonts();
    await tester.pumpWidget(host(
      const Locale('ar'),
      const EntryFeeChip(
          amountText: '40', currency: 'جنيه مصري', accent: Colors.teal),
    ));
    await settle(tester, steps: 4);

    final label = chipText(tester);
    expect(label.contains('جنيه مصري'), isTrue);
    expect(label.contains('جنيه مصري جنيه مصري'), isFalse,
        reason: 'the unit is named once: "$label"');
  });

  testWidgets('the English line keeps the code it always showed',
      (tester) async {
    await loadTestFonts();
    await tester.pumpWidget(host(
      const Locale('en'),
      const EntryFeeChip(amountText: '40', currency: 'EGP', accent: Colors.teal),
    ));
    await settle(tester, steps: 4);

    expect(chipText(tester).contains('EGP'), isTrue);
  });
}
