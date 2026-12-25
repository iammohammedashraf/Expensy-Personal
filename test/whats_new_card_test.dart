// The card he described: one card over everything that shipped since the build
// he was on, the running version on top, every version he skipped under it as
// its own section with its own number and name. These tests pin the shape, the
// numbers, the Arabic, and draw the frames the shape is judged on.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/changelog/record.dart';
import 'package:expensy/generated/changelog.g.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/screens/whats_new_screen.dart';
import 'package:expensy/utils/app_version.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter =
      FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader('Tajawal')
    ..addFont(_fontBytes('assets/fonts/Tajawal-Regular.ttf'))
    ..addFont(_fontBytes('assets/fonts/Tajawal-Medium.ttf'))
    ..addFont(_fontBytes('assets/fonts/Tajawal-Bold.ttf'));
  await tajawal.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await loader.load();
    }
  }
}

Widget _app(Widget home, {required Locale locale}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: locale.languageCode == 'ar' ? 'Tajawal' : 'Inter'),
      home: RepaintBoundary(key: _shotKey, child: home),
    );


/// Let the font-load notification land before the tree is torn down, so the
/// test does not fail on a callback the binding still holds.
Future<void> _settleFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
  });
  await tester.pumpAndSettle();
}

/// A build from before this change, so the sections it produces are built from
/// entries that were already in the record.
const String kOlder = '1.22.1.2.131';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the card covers everything since the build he was on', () {
    test('a fresh install has nothing to report', () {
      final card = cardSince(kAppVersion, '');
      expect(card.sections, isEmpty);
      expect(card.skipped, 0);
    });

    test('reopened from Settings, it shows the card and nothing below it', () {
      final data = cardSince(kAppVersion, null);
      expect(data.sections.length, buildsOfCard(kChangelog.first.card).length);
      expect(data.sections.first.version, kAppVersion);
      expect(data.earlier, isEmpty);
      expect(data.skipped, 0);
    });

    test('one build behind is still the whole card', () {
      // The card is the subject, not the build: a build of the same card is a
      // section inside it, never a row below it.
      final card = buildsOfCard(kChangelog.first.card);
      final data = cardSince(kAppVersion, kChangelog[1].version);
      expect(data.sections.map((s) => s.version).toList(),
          card.map((e) => e.version).toList());
      expect(data.sections.first.version, kAppVersion);
      // A card is a whole subject. Where the build he was on belongs to the
      // running card, it is already one of the sections above and there is
      // nothing below; where it belongs to an older card, that card is the
      // first row - he may have seen only part of the one he left.
      if (kChangelog[1].card == kChangelog.first.card) {
        expect(data.earlier, isEmpty);
        expect(data.skipped, 0);
      } else {
        expect(data.earlier.map((c) => c.key).toList(), [kChangelog[1].card]);
        expect(data.skipped, 1);
      }
    });

    test('several builds behind are several sections, newest first', () {
      final data = cardSince(kAppVersion, kOlder);
      // The card's own builds, newest first, each its own section.
      final want = buildsOfCard(kChangelog.first.card)
          .map((e) => e.version)
          .toList();
      expect(data.sections.map((s) => s.version).toList(), want);
      expect(data.sections.first.version, kAppVersion);
      for (final s in data.sections) {
        expect(s.nameEn, isNotEmpty);
        expect(s.nameAr, isNotEmpty);
        expect(s.lines, isNotEmpty);
      }
    });

    test('every line of every build in the card is on it, once', () {
      final card = cardSince(kAppVersion, kOlder);
      final lines = buildsOfCard(kChangelog.first.card)
          .fold<int>(0, (n, e) => n + e.lines.length);
      expect(card.sections.fold<int>(0, (n, s) => n + s.lines.length), lines);
    });

    test('a range the record does not hold falls back to the card alone', () {
      final data = cardSince(kAppVersion, '0.0.0.0.1');
      expect(data.sections.first.version, kAppVersion);
      expect(data.sections.length, buildsOfCard(kChangelog.first.card).length);
      expect(data.earlier, isEmpty);
    });

    test('a long range lists one row per older card, capped and counted', () {
      final oldest = kChangelog.last.version;
      final data = cardSince(kAppVersion, oldest);
      expect(data.sections.length, buildsOfCard(kChangelog.first.card).length);
      // Every card below this one is a row, not every build.
      final cardsBelow = <String>{};
      var seen = false;
      for (final e in kChangelog) {
        if (e.card == kChangelog.first.card) {
          seen = true;
          continue;
        }
        if (!seen) continue;
        if (e.version == oldest) break;
        cardsBelow.add(e.card);
      }
      // One row per older card, back to and including the card he was on.
      expect(data.earlier.length, data.skipped.clamp(0, kCardSectionCap));
      expect(data.earlier.first.key, isNot(kChangelog.first.card));
      expect(data.capped, data.skipped > data.earlier.length);
      expect(cardsBelow, isNotEmpty);
    });

    test('the versions from before this change read Arabic too', () {
      final card = cardSince(kAppVersion, kOlder);
      for (final s in card.sections) {
        expect(s.nameAr, isNotEmpty, reason: s.version);
        for (final l in s.lines) {
          expect(l.titleAr, isNotEmpty, reason: '${s.version}: ${l.title}');
          expect(l.detailAr, isNotEmpty, reason: '${s.version}: ${l.title}');
        }
      }
    });
  });

  testWidgets('the running version is on top and every skipped one opens',
      (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
        _app(WhatsNewScreen(rangeFrom: kOlder), locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text("What's new"), findsOneWidget);
    // The card's chip and its newest build's row both carry the number.
    expect(find.text('v$kAppVersion'), findsWidgets);
    expect(find.text('Earlier versions'), findsOneWidget);

    final card = cardSince(kAppVersion, kOlder);
    for (final s in card.sections.skip(1)) {
      expect(find.byKey(Key('whatsNewVersion_${s.version}')), findsOneWidget);
    }
    // The card below this one is a row with its own number and name.
    final firstEarlier = card.earlier.first;
    expect(find.byKey(Key('whatsNewVersion_${firstEarlier.version}')),
        findsOneWidget);

    // Every build of the running card is open on arrival, not only the newest
    // one: one card is one piece of work, and a build that changed nothing
    // must not be the only thing he reads of the round behind it.
    for (final s in card.sections) {
      final row = find.byKey(Key('whatsNewVersion_${s.version}'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(find.text(s.lines.first.title), findsOneWidget,
          reason: '${s.version} is open with the card');
    }
    await _settleFonts(tester);
  });

  testWidgets('the card speaks Arabic end to end', (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
        _app(WhatsNewScreen(rangeFrom: kOlder), locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('ما الجديد'), findsOneWidget);
    expect(find.text('تم'), findsOneWidget);
    expect(find.text('نسخ سابقة'), findsOneWidget);
    expect(find.text('جولة سريعة (اختياري)'), findsOneWidget);
    expect(find.text('صنعه محمد أشرف'), findsOneWidget);
    // His four headings, from the record's own kinds. Every build of the card
    // is open, so the headings of all of them are drawn.
    final open = cardSince(kAppVersion, kOlder).sections.first;
    for (final label in ['مضاف', 'متغير', 'مصلح', 'محذوف']) {
      if (open.lines.any((l) => _kindAr(l.kind) == label)) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    }
    // No English left in the frame.
    for (final english in [
      "What's new",
      'Done',
      'Earlier versions',
      'Take a quick tour (optional)',
      'Built by Mohamed Ashraf',
      'Based on Expensy by Mina Android, GPL-3.0',
    ]) {
      expect(find.text(english), findsNothing, reason: english);
    }

    await tester.tap(find.byKey(const Key('whatsNewTour')));
    await tester.pumpAndSettle();
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tourSkip')));
    await tester.pumpAndSettle();
    await _settleFonts(tester);
  });

  testWidgets('frames: the several-versions-behind card, both languages',
      (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('build/screenshots').createSync(recursive: true);

    Future<void> shot(String name) async {
      final boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2.0);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/screenshots/$name.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
      expect(File('build/screenshots/$name.png').lengthSync(),
          greaterThan(20000));
    }

    for (final lang in ['en', 'ar']) {
      // A fresh tree per language, so the scroll position from the pass before
      // it does not carry over into the next frame.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(
          WhatsNewScreen(key: ValueKey(lang), rangeFrom: kOlder),
          locale: Locale(lang)));
      await tester.pumpAndSettle();
      await shot('whats-new-behind-$lang-top');

      // The frame that shows the list below the card: the first older card's
      // row, which is the first thing under the running card whatever the
      // running card holds.
      final data = cardSince(kAppVersion, kOlder);
      final target = data.earlier.isNotEmpty
          ? data.earlier.first.version
          : data.sections.last.version;
      final row = find.byKey(Key('whatsNewVersion_$target'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await shot('whats-new-behind-$lang-earlier');
    }
  });

  testWidgets('frames: a card with more than one build opens all of them',
      (tester) async {
    SharedPreferences.setMockInitialValues({'whats_new_installed': true});
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    // Tall enough to hold the whole card: the point of the frame is that the
    // round is open, and a cut frame would not show it.
    tester.view.physicalSize = const Size(1170, 4200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Directory('build/screenshots').createSync(recursive: true);

    Future<void> shot(String name) async {
      final boundary =
          tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2.0);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/screenshots/$name.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
      expect(File('build/screenshots/$name.png').lengthSync(),
          greaterThan(20000));
    }

    // The card itself, drawn with the subject that has more than one build in
    // the record. It is drawn directly rather than through the sheet because
    // the sheet opens on the card of whatever build is running, and this pins
    // the rule for any card that grows a second build - not only the one that
    // happened to be newest when the test was written.
    final footnote = buildsOfCard('footnote');
    expect(footnote.length, greaterThan(1),
        reason: 'the card this pins has more than one build');
    final sections = <CardSection>[
      for (final e in footnote)
        CardSection(e, kChangelogWorks[e.work]?.en ?? e.work,
            kChangelogWorks[e.work]?.ar ?? e.work),
    ];

    for (final lang in ['en', 'ar']) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(
          Scaffold(
            body: SingleChildScrollView(
              child: CardWithSections(
                cardName: 'Footnote',
                sections: sections,
                colour: const Color(0xFFFF6F5E),
                isAr: lang == 'ar',
              ),
            ),
          ),
          locale: Locale(lang)));
      await tester.pumpAndSettle();
      // Every build is open without a tap, first line to last.
      for (final s in sections) {
        final first = lang == 'ar' && s.lines.first.titleAr.isNotEmpty
            ? s.lines.first.titleAr
            : s.lines.first.title;
        final last = lang == 'ar' && s.lines.last.titleAr.isNotEmpty
            ? s.lines.last.titleAr
            : s.lines.last.title;
        expect(find.text(first), findsOneWidget,
            reason: '${s.entry.version} opens with the card, $lang');
        expect(find.text(last), findsOneWidget,
            reason: '${s.entry.version} reads to its last line, $lang');
      }
      await shot('card-sections-open-$lang');
    }
  });
}

String _kindAr(String kind) {
  switch (kind) {
    case 'Added':
      return 'مضاف';
    case 'Fixed':
      return 'مصلح';
    case 'Removed':
      return 'محذوف';
    default:
      return 'متغير';
  }
}
