// Draws Settings > Changelog, so the history can be read as it ships: one card
// per night's work, named once, with everything that landed in it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/screens/changelog_screen.dart';
import 'package:expensy/screens/whats_new_screen.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:expensy/screens/whats_new_screen.dart';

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
  test('the newest card and the release notes agree on version and name', () {
    final notes = File('RELEASE_NOTES.md').readAsStringSync();
    final heading = RegExp(r'^## Expensy Personal ([0-9.]+) "([^"]+)"',
            multiLine: true)
        .firstMatch(notes);
    expect(heading, isNotNull, reason: 'RELEASE_NOTES.md opens with no release');
    expect(heading!.group(1), kAppVersion,
        reason: 'the newest release notes are for another version');
    expect(heading.group(2), changelogCards().first.headline,
        reason: 'the card and the release notes name this release differently');
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the history is one card per night, named once', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
          brightness: Brightness.dark, fontFamily: 'Inter'),
      home: RepaintBoundary(key: _shotKey, child: const ChangelogScreen()),
    ));
    await tester.pumpAndSettle();

    // One card for the newest night, and it carries the whole night's name.
    final cards = changelogCards();
    expect(cards.first.version, kReleaseNotes.first.version);
    expect(cards.first.headline, 'What\'s Left');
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
