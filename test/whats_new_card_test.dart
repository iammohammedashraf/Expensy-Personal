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

    test('reopened from Settings, it shows the running build alone', () {
      final card = cardSince(kAppVersion, null);
      expect(card.sections.length, 1);
      expect(card.sections.first.version, kAppVersion);
      expect(card.skipped, 0);
    });

    test('one build behind is one section', () {
      final card = cardSince(kAppVersion, kChangelog[1].version);
      expect(card.sections.map((s) => s.version).toList(),
          [kAppVersion]);
      expect(card.skipped, 0);
    });

    test('several builds behind are several sections, newest first', () {
      final card = cardSince(kAppVersion, kOlder);
      final want = <String>[];
      for (final e in kChangelog) {
        if (e.version == kOlder) break;
        want.add(e.version);
      }
      expect(card.sections.map((s) => s.version).toList(), want);
      expect(card.sections.first.version, kAppVersion);
      expect(card.skipped, want.length - 1);
      for (final s in card.sections) {
        expect(s.nameEn, isNotEmpty);
        expect(s.nameAr, isNotEmpty);
        expect(s.lines, isNotEmpty);
      }
    });

    test('every line of every covered version is on the card, once', () {
      final card = cardSince(kAppVersion, kOlder);
      var lines = 0;
      for (final e in kChangelog) {
        if (e.version == kOlder) break;
        lines += e.lines.length;
      }
      expect(card.sections.fold<int>(0, (n, s) => n + s.lines.length), lines);
    });

    test('a range the record does not hold falls back to the running build', () {
      final card = cardSince(kAppVersion, '0.0.0.0.1');
      expect(card.sections.length, 1);
      expect(card.sections.first.version, kAppVersion);
    });

    test('a long range is capped, and says how many it skipped', () {
      final oldest = kChangelog.last.version;
      final card = cardSince(kAppVersion, oldest);
      expect(card.sections.length, kCardSectionCap);
      expect(card.skipped, kChangelog.length - 2);
      expect(card.capped, isTrue);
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
    expect(find.text('v$kAppVersion'), findsOneWidget);
    expect(find.text('Earlier versions'), findsOneWidget);

    final card = cardSince(kAppVersion, kOlder);
    for (final s in card.sections.skip(1)) {
      expect(find.byKey(Key('whatsNewVersion_${s.version}')), findsOneWidget);
    }

    // A skipped version opens to its own lines, inside the same card.
    final row = find.byKey(Key('whatsNewVersion_${card.sections[1].version}'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text(card.sections[1].lines.first.title), findsOneWidget);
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
    // His four headings, from the record's own kinds.
    for (final label in ['مضاف', 'متغير', 'مصلح', 'محذوف']) {
      final section = cardSince(kAppVersion, kOlder)
          .sections
          .any((s) => s.lines.any((l) => _kindAr(l.kind) == label));
      if (section) {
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

      final row = find.byKey(Key(
          'whatsNewVersion_${cardSince(kAppVersion, kOlder).sections[1].version}'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await shot('whats-new-behind-$lang-earlier');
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
