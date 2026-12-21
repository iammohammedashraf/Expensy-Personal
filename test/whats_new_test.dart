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
    // Expand the first item. The card carries the whole day's work, so its
    // first item can sit near the bottom of the sheet: bring it in first.
    final firstItem = find.byKey(Key('change_${kReleaseNotes.first.version}_0'));
    await tester.ensureVisible(firstItem);
    await tester.pumpAndSettle();
    await tester.tap(firstItem);
    await tester.pumpAndSettle();
    expect(find.text(kReleaseNotes.first.items.first.detail), findsOneWidget);
    expect(find.byKey(const Key('whatsNewSignature')), findsOneWidget);
    // One number for the day and one list: no build names inside the card.
    final card = currentReleaseNotes();
    expect(find.textContaining('Also in this build'), findsNothing);
    expect(find.textContaining('1.10.28'), findsNothing);
    expect(find.textContaining('1.11.0'), findsNothing,
        reason: 'the card carries the day number, not the builds inside it');
    // The day's items are one list, with no per-build sections inside it. The
    // running card may carry a single line, so the merge is checked on the
    // card that has several.
    expect(card.items, isNotEmpty);
    final merged = kReleaseNotes.firstWhere((n) => n.version == '1.18.0.0.91');
    expect(merged.items.length, greaterThan(3),
        reason: 'the day items are merged into one list');
    await tester.tap(find.byKey(const Key('whatsNewTour')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourSkip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whatsNewDone')), findsOneWidget);
  });

  test('the Qalam card covers the day in three kinds, in both languages', () {
    final card = kReleaseNotes.firstWhere((n) => n.version == '1.12.0.0.75');
    expect(card.items.length, greaterThanOrEqualTo(8));
    for (final kind in const [
      ChangeKind.feature,
      ChangeKind.change,
      ChangeKind.fix,
    ]) {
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

  test('a three-part and a four-part version resolve to the same window', () {
    expect(windowKeyOf('1.17.0.0.83'), '1.17.0.0');
    expect(windowKeyOf('1.17.1.1.84'), '1.17.1.1');
    // A later fix in the same window keeps the window's key.
    expect(windowKeyOf('1.17.1.1.85'), '1.17.1.1');
    expect(kVersionAliases['1.12.0'], '1.17.0.0.83',
        reason: 'the string a device stored still resolves');
    expect(kVersionAliases['1.13.0'], '1.17.1.1.85');
    expect(groupedReleaseNotes(kReleaseNotes.firstWhere((n) => n.version == '1.17.0.0.83')).items,
        isNotEmpty);
    // One card per window: the published 84 lines and the 85 lines share it.
    final mother = kReleaseNotes.firstWhere((n) => n.version == '1.17.1.1.85');
    expect(groupedReleaseNotes(mother).items.length, greaterThan(4));
    expect(kReleaseNotes.where((n) => n.version.startsWith('1.17.1.1.')).length, 1);
  });

  test('a version with no window shows its own lines and no borrowed name', () {
    final orphan = groupedReleaseNotes(
        ReleaseNotes('9.9.9.0.99', 'A Card Of Its Own', const Color(0xFF000000), [
      ChangeItem(Icons.star_rounded, 'Only its own line', 'x',
          kind: ChangeKind.feature, titleAr: 'سطر وحده', detailAr: 'س'),
    ]));
    expect(orphan.version, '9.9.9.0.99');
    expect(orphan.headline, 'A Card Of Its Own');
    expect(orphan.items.length, 1);
  });

  test('the card carries four sections and one number', () {
    // His shape: one version number at the top, then New, Changed, Fixed,
    // Improved, in that order. Improved is a card section only - it is not a
    // level on the ladder.
    expect(ChangeKind.values.map((k) => k.name).toList(),
        ['feature', 'change', 'fix', 'improved']);
    final card = kReleaseNotes.firstWhere((n) => n.version == '1.17.1.1.85');
    expect(card.version, '1.17.1.1.85');
    // No second version number anywhere in the body.
    for (final it in card.items) {
      expect(RegExp(r'\b\d+\.\d+\.\d+').hasMatch(it.title), isFalse,
          reason: 'a version number in the body: ${it.title}');
      expect(RegExp(r'\b\d+\.\d+\.\d+').hasMatch(it.detail), isFalse,
          reason: 'a version number in the body: ${it.detail}');
    }
  });

  testWidgets('a section closes on a tap, reopens on the next, and starts open',
      (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: const WhatsNewScreen()));
    await tester.pumpAndSettle();

    final card = kReleaseNotes.firstWhere((n) => n.version == kAppVersion);
    final firstKind = ChangeKind.values
        .firstWhere((k) => card.items.any((it) => it.kind == k));
    final firstItem = card.items.firstWhere((it) => it.kind == firstKind);

    expect(find.text(firstItem.title), findsOneWidget,
        reason: 'every section starts open');
    final header = find.byKey(Key('whatsNewSection_${firstKind.name}'));
    expect(header, findsOneWidget);
    // The header carries a count in the app's own numerals, so a closed
    // section still says how much it holds.
    expect(find.descendant(of: header, matching: find.byType(Text)).evaluate().length,
        greaterThan(1),
        reason: 'the header carries its label and a count');

    // The header sits inside the sheet's scroll view; bring it into the
    // viewport before tapping, or the tap lands on whatever covers it.
    await tester.ensureVisible(header);
    await tester.pumpAndSettle();
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text(firstItem.title), findsNothing,
        reason: 'a closed section hides its entries');

    await tester.ensureVisible(header);
    await tester.pumpAndSettle();
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.text(firstItem.title), findsOneWidget);
  });

  test('the changelog is one card per release, and nothing prints twice', () {
    final cards = changelogCards();

    // A release is one card, whatever number of builds carried it.
    final names = cards.map((c) => c.headline).toList();
    expect(names.toSet().length, names.length,
        reason: 'a release name is one card');

    // Each card is printed under the highest version in its train.
    for (final c in cards) {
      final train = kReleaseNotes.where((n) => n.headline == c.headline);
      expect(train.map((n) => n.version), contains(c.version));
      expect(c.version, train.first.version,
          reason: '${c.headline} prints its newest build');
    }

    // No line prints twice anywhere in the history: a repeat stays under the
    // build where it first landed.
    final seen = <String>{};
    for (final c in cards) {
      for (final it in c.items) {
        expect(seen.add(it.title.trim().toLowerCase()), isTrue,
            reason: '"${it.title}" printed again under ${c.headline}');
      }
    }

    // The launcher icon was written in two builds and prints once.
    var launcher = 0;
    for (final c in cards) {
      launcher +=
          c.items.where((it) => it.title == 'A new launcher icon').length;
    }
    expect(launcher, 1);
  });
}
