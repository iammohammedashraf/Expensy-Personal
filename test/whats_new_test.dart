import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/changelog/record.dart';
import 'package:expensy/generated/changelog.g.dart';
import 'package:expensy/l10n/app_localizations.dart';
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

/// The card reads its own strings from the app's localizations, so a test that
/// pumps it has to hand them over, the way the app does.
Widget _app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData.dark(),
      home: home,
    );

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
    await tester.pumpWidget(_app(const WhatsNewScreen()));
    await tester.pumpAndSettle();
    expect(find.text("What's new"), findsOneWidget);
    // The card's chip and the running build's own row both carry the number.
    expect(find.text('v$kAppVersion'), findsWidgets);
    // The card is titled with the subject's name, and the running build keeps
    // its own name as the section inside it.
    // The card's name is the title, and it also appears as the row of the
    // build that started the subject: that build carries the same name.
    // The card title, and the row of the build that started the subject: the
    // starting build carries the card's own name.
    expect(find.text(kChangelogWorks[kChangelog.first.card]!.en), findsWidgets);
    expect(find.text(kAppVersionName), findsWidgets);
    // No carousel, and no card below this one: a build of the same card is a
    // row inside it, a build of another card is not on this screen at all.
    final otherCard = workCards()
        .firstWhere((c) => c.key != kChangelog.first.card);
    expect(find.text('v${otherCard.version}'), findsNothing);
    expect(find.byKey(const Key('whatsNewDone')), findsOneWidget);
    // Expand the first item. The card carries the whole day's work, so its
    // first item can sit near the bottom of the sheet: bring it in first.
    final firstItem = find.byKey(Key('change_${kReleaseNotes.first.version}_0'));
    await tester.ensureVisible(firstItem);
    await tester.pumpAndSettle();
    await tester.tap(firstItem);
    await tester.pumpAndSettle();
    expect(find.text(currentReleaseNotes().items.first.detail), findsOneWidget);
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
    final grown = workCards().firstWhere((c) => buildsOfCard(c.key).length > 1,
        orElse: () => workCards().first);
    final newestBuild = recordFor(grown.version)!;
    expect(grown.lines.length, greaterThanOrEqualTo(newestBuild.lines.length),
        reason: 'the card carries the work, not only its newest build');
    await tester.tap(find.byKey(const Key('whatsNewTour')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourSkip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('whatsNewDone')), findsOneWidget);
  });

  test('a card that carries several kinds prints each one, in both languages', () {
    final cards = changelogCards();
    final card = cards.firstWhere(
        (c) =>
            c.items.any((i) => i.kind == ChangeKind.feature) &&
            c.items.any((i) => i.kind == ChangeKind.change) &&
            c.items.any((i) => i.kind == ChangeKind.fix),
        orElse: () => cards.first);
    expect(card.items, isNotEmpty);
    for (final it in card.items) {
      expect(it.titleAr, isNotNull, reason: it.title);
      expect(it.detailAr, isNotNull, reason: it.title);
      expect(it.titleAr, isNotEmpty, reason: '${it.title} has no Arabic title');
    }
    expect(card.headlineAr, isNotNull);
    expect(card.headlineAr, isNotEmpty);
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
    await tester.pumpWidget(_app(const WhatsNewScreen()));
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

  test('a build belongs to its release, and its card to its subject', () {
    expect(windowKeyOf('1.17.0.0.83'), '1.17.0.0');
    expect(windowKeyOf('1.22.1.2.131'), '1.22.1.2');
    final cardKey = kChangelog.first.card;
    final card = currentReleaseNotes();
    expect(card.version, buildsOfCard(cardKey).first.version,
        reason: 'the card carries the newest build of its subject');
    expect(card.headline, kChangelogWorks[cardKey]!.en);
    expect(card.headlineAr, kChangelogWorks[cardKey]!.ar);
  });

  test('every build in the record appears on the screen, none merged away', () {
    expect(kReleaseNotes.length, kChangelog.length);
    expect(kReleaseNotes.map((n) => n.version).toList(),
        kChangelog.map((e) => e.version).toList(),
        reason: 'the screen reads the record, in the record order');
  });

  test('a work whose builds are not adjacent is still one card', () {
    final cards = changelogCards();
    expect(cards.length, workCards().length);
    for (final card in cards) {
      final titles = card.items.map((i) => i.title).toList();
      expect(titles.toSet().length, titles.length,
          reason: '${card.version} prints a line twice');
    }
    final repeated = <String, int>{};
    for (final e in kChangelog) {
      repeated[e.work] = (repeated[e.work] ?? 0) + 1;
    }
    expect(repeated.values.where((n) => n > 1), isNotEmpty,
        reason: 'the record has work that grew across builds');
  });

  test('the card carries four sections and one number', () {
    // His shape: one version number at the top, then Added, Changed, Fixed,
    // Removed - the record's own four kinds, in that order.
    expect(ChangeKind.values.map((k) => k.name).toList(),
        ['feature', 'change', 'fix', 'removed']);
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
    await tester.pumpWidget(_app(const WhatsNewScreen()));
    await tester.pumpAndSettle();

    final card = kReleaseNotes.firstWhere((n) => n.version == kAppVersion);
    final firstKind = ChangeKind.values
        .firstWhere((k) => card.items.any((it) => it.kind == k));
    final firstItem = card.items.firstWhere((it) => it.kind == firstKind);

    expect(find.text(firstItem.title), findsOneWidget,
        reason: 'every section starts open');
    final header = find.byKey(
        Key('whatsNewSection_${card.version}_${firstKind.name}'));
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

  test('the changelog is one card per subject, and nothing prints twice', () {
    final cards = changelogCards();
    final works = workCards();

    // A subject is one card, whatever number of builds carried it.
    final names = cards.map((c) => c.headline).toList();
    expect(names.toSet().length, names.length,
        reason: 'a subject name is one card');
    expect(cards.length, works.length, reason: 'one card per subject');

    // Each card is printed under the newest build that subject reached, and
    // carries the lines of every build in it rather than only the newest.
    for (var i = 0; i < cards.length; i++) {
      final c = cards[i];
      final builds = buildsOfCard(works[i].key);
      expect(c.version, builds.first.version,
          reason: '${c.headline} prints its newest build');
      for (final b in builds) {
        expect(c.items.map((it) => it.title), containsAll(b.lines.map((l) => l.title)),
            reason: '${c.headline} carries every build in it');
      }
    }

    // No line prints twice inside a card: a line belongs to the work that
    // wrote it. A title may appear under two different works only if the
    // record itself carries it twice, which is the record's business and the
    // generator's check, not this screen's.
    for (final c in cards) {
      final seen = <String>{};
      for (final it in c.items) {
        expect(seen.add(it.title.trim().toLowerCase()), isTrue,
            reason: '"${it.title}" printed twice under ${c.headline}');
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
