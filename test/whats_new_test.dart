import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/screens/whats_new_screen.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 1.10.2.0.1 vs 1.10.5: compare part by part, missing parts count as zero.
int compareVersions(String a, String b) {
  final pa = a.split('.').map(int.parse).toList();
  final pb = b.split('.').map(int.parse).toList();
  for (var i = 0; i < (pa.length > pb.length ? pa.length : pb.length); i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

void main() {
  test('the sheet has an entry for the version the app is running', () {
    expect(currentReleaseNotes().version, kAppVersion);
    expect(kReleaseNotes.first.version, kAppVersion);
    expect(kReleaseNotes.first.headline, kAppVersionName);
  });

  test('release notes are newest first', () {
    for (var i = 0; i + 1 < kReleaseNotes.length; i++) {
      expect(compareVersions(kReleaseNotes[i].version, kReleaseNotes[i + 1].version),
          greaterThan(0),
          reason:
              '${kReleaseNotes[i].version} should sort above ${kReleaseNotes[i + 1].version}');
    }
  });

  testWidgets('the sheet shows only the running version, expands items, offers the tour',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: const WhatsNewScreen()));
    await tester.pumpAndSettle();
    expect(find.text("What's new"), findsOneWidget);
    expect(find.text('v$kAppVersion'), findsOneWidget);
    // The card shows the window's name, not the build's own name.
    expect(find.text(kWindowNames[kAppVersion] ?? kAppVersionName), findsOneWidget);
    // No carousel: the previous version is not on this screen.
    expect(find.text('v${kReleaseNotes[1].version}'), findsNothing);
    expect(find.byKey(const Key('whatsNewDone')), findsOneWidget);
    // Expand the first item.
    await tester.tap(find.byKey(Key('change_${kReleaseNotes.first.version}_0')));
    await tester.pumpAndSettle();
    expect(find.text(kReleaseNotes.first.items.first.detail), findsOneWidget);
    expect(find.byKey(const Key('whatsNewSignature')), findsOneWidget);
    // One number for the day and one list: no build names inside the card.
    final card = currentReleaseNotes();
    expect(find.textContaining('Also in this build'), findsNothing);
    expect(find.textContaining('1.10.28'), findsNothing);
    expect(find.textContaining('1.11.0'), findsNothing,
        reason: 'the card carries the day number, not the builds inside it');
    expect(card.items.length, greaterThan(3),
        reason: 'the day items are merged into one list');
    await tester.tap(find.byKey(const Key('whatsNewTour')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourSkip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whatsNewDone')), findsOneWidget);
  });

  test('the 1.10.22 card covers the day in three kinds, in both languages', () {
    final card = kReleaseNotes.firstWhere((n) => n.version == '1.10.22');
    expect(card.items.length, greaterThanOrEqualTo(8));
    for (final kind in ChangeKind.values) {
      expect(card.items.where((i) => i.kind == kind), isNotEmpty,
          reason: 'no $kind entry: its heading would print over nothing');
    }
    for (final it in card.items) {
      expect(it.titleAr, isNotNull, reason: it.title);
      expect(it.detailAr, isNotNull, reason: it.title);
    }
    expect(card.headlineAr, isNotNull);
    final titles = card.items.map((i) => i.title).toList();
    expect(titles.toSet().length, titles.length, reason: 'a duplicate title');
  });

  testWidgets('the card comes back on every open until he silences it',
      (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: const WhatsNewScreen()));
    await tester.pumpAndSettle();

    // Closing the card is not a dismissal: the stored value stays empty.
    await tester.tap(find.byKey(const Key('whatsNewClose')));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('whats_new_silenced_version'), isNull,
        reason: 'closing the card must not silence it');

    // Only the explicit control silences it, and it records this version.
    await silenceWhatsNewForThisVersion();
    expect(prefs.getString('whats_new_silenced_version'), kAppVersion);
  });
}
