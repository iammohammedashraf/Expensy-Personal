// Draws Settings > Changelog, so the history can be read as it ships: one card
// per piece of work, named once, carrying every line the work ever wrote.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/changelog/record.dart';
import 'package:expensy/generated/changelog.g.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/screens/changelog_screen.dart';
import 'package:expensy/screens/whats_new_screen.dart';
import 'package:expensy/utils/app_version.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



void main() {
  // The card in the app and the notes the release is published with are two
  // places the same name is written. This fails when they drift: a build whose
  // RELEASE_NOTES.md section is for another version, or names it differently
  // from the card, stops here rather than shipping two stories.
  test('the running build is the newest entry, and its card names it', () {
    // The record is the source now, not RELEASE_NOTES.md: the newest entry is
    // the build the app is running, and the card for it carries the work's name
    // in both languages.
    expect(kChangelog.first.version, kAppVersion,
        reason: 'the newest entry in the record is not the running build');
    expect(kChangelogWorks[kChangelog.first.work]!.en, kAppVersionName,
        reason: 'the running build work and the app own name disagree');
    // The card is named for the build that started its subject, and carries
    // that subject's newest build. The running build keeps its own name as the
    // section inside the card, which is what kAppVersionName still holds.
    final cardKey = kChangelog.first.card;
    final card = changelogCards().first;
    expect(card.version, buildsOfCard(cardKey).first.version,
        reason: 'the newest card is not the newest build of its subject');
    expect(card.headline, kChangelogWorks[cardKey]!.en);
    expect(card.headlineAr, kChangelogWorks[cardKey]!.ar);
    expect(kChangelogWorks[kChangelog.first.work]!.en, kAppVersionName,
        reason: 'the running build carries its own name as its section');
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the history is one card per piece of work, named once',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await loadTestFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: testTheme(),
      home: RepaintBoundary(key: shotKey, child: const ChangelogScreen()),
    ));
    await tester.pumpAndSettle();

    // One card for the newest piece of work, carrying that work's newest build.
    final cards = changelogCards();
    expect(cards.length, workCards().length);
    expect(cards.first.version, kChangelog.first.version);
    expect(cards.first.headline, kChangelogWorks[kChangelog.first.card]!.en);
    expect(find.text('v${cards.first.version}'), findsOneWidget);

    await captureFrame(tester, 'changelog');

    // Further down the same list: each release is one card, not each build.
    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    await captureFrame(tester, 'changelog-releases');
  });
}
