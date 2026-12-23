// Draws Settings > Changelog, so the history can be read as it ships: one card
// per piece of work, named once, carrying every line the work ever wrote.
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
import 'package:expensy/screens/changelog_screen.dart';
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
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
          brightness: Brightness.dark, fontFamily: 'Inter'),
      home: RepaintBoundary(key: _shotKey, child: const ChangelogScreen()),
    ));
    await tester.pumpAndSettle();

    // One card for the newest piece of work, carrying that work's newest build.
    final cards = changelogCards();
    expect(cards.length, workCards().length);
    expect(cards.first.version, kChangelog.first.version);
    expect(cards.first.headline, kChangelogWorks[kChangelog.first.card]!.en);
    expect(find.text('v${cards.first.version}'), findsOneWidget);

    final boundary =
        tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 3.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/screenshots').createSync(recursive: true);
      File('build/screenshots/changelog.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
    expect(File('build/screenshots/changelog.png').lengthSync(),
        greaterThan(20000));

    // Further down the same list: each release is one card, not each build.
    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    final lower =
        tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
    await tester.runAsync(() async {
      final image = await lower.toImage(pixelRatio: 3.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/screenshots/changelog-releases.png')
          .writeAsBytesSync(data!.buffer.asUint8List());
    });
    expect(File('build/screenshots/changelog-releases.png').lengthSync(),
        greaterThan(20000));
  });
}
