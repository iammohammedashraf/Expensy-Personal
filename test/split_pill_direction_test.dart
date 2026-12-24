// The split pills in Arabic, framed so the names' order can be read.
//
// A transfer's tab was fixed to build its run from widgets in logical order,
// which is what mirrors it. The account-split tab shares that widget, so it is
// framed here too: before the fix it joined its names into one string and left
// them in left-to-right order in Arabic. The category split carries one word
// and no names, so it has nothing to mirror; it is framed beside them to show
// that.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/widgets/shared_widgets.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the split tabs read in the reading direction ($tag)',
        (tester) async {
      await loadTestFonts();
      tester.view.physicalSize = const Size(1170, 500);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          theme: testTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Account split', style: TextStyle(fontSize: 11)),
                  const SizedBox(height: 6),
                  AccountBlendPill(accounts: const [
                    BlendedAccount('CIB', Color(0xFF2F4B8F)),
                    BlendedAccount('Cash', Color(0xFF2E7D5B)),
                  ]),
                  const SizedBox(height: 18),
                  const Text('Category split', style: TextStyle(fontSize: 11)),
                  const SizedBox(height: 6),
                  const SplitBlendPill(
                    colors: [Color(0xFF2F4B8F), Color(0xFFB4552F)],
                    label: 'Split',
                  ),
                ],
              ),
            ),
          ),
        ),
      ));
      await settle(tester, steps: 8);

      final pill = find.byType(AccountBlendPill);
      final names = tester
          .widgetList<Text>(find.descendant(of: pill, matching: find.byType(Text)))
          .map((t) => t.data)
          .toList();
      expect(names, ['CIB', '+', 'Cash'],
          reason: 'the split names are laid out in logical order, joined by '
              'the plus a split uses');
      expect(find.text('Split'), findsOneWidget);

      await captureFrame(tester, 'split-pill-$tag', onStage: pill);
    });
  }
}
