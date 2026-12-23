import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/screens/changelog_screen.dart';
import 'package:expensy/screens/whats_new_screen.dart';

void main() {
  testWidgets('the Changelog screen lists every version as cards, newest first',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData.dark(),
        home: const ChangelogScreen()));
    await tester.pumpAndSettle();
    // The app bar says Changelog; the newest card carries its own name.
    expect(find.widgetWithText(AppBar, 'Changelog'), findsOneWidget);
    // The newest release is the first card, with its version chip and name.
    // The card is named for the build that started its subject, so its name
    // comes from the card, not from the running build's own entry.
    final newest = changelogCards().first;
    expect(find.text('v${newest.version}'), findsOneWidget);
    // The card's own title (the app bar carries the same word). A window name
    // may be reused by a later window, so the newest card carrying it is what
    // matters, not that the words appear once on the screen.
    expect(
        find.descendant(
            of: find.byType(ReleaseCard),
            matching: find.text(newest.headline)),
        findsWidgets);
    // An older release is reachable further down the list.
    final older = changelogCards()[1];
    await tester.scrollUntilVisible(find.text('v${older.version}'), 400,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('v${older.version}'), findsOneWidget);
    // Expanding a row still opens its explanation.
    await tester.tap(find.byKey(Key('change_${older.version}_0')));
    await tester.pumpAndSettle();
    expect(find.text(older.items.first.detail), findsOneWidget);
  });
}
