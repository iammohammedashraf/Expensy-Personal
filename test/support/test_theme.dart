// One place builds the theme for every render test.
//
// Before this file, 61 `buildTheme(` calls passed a seed and a font by hand and
// 58 tests passed `dark: true` or `dark: false`. Not one of them used the app's
// own defaults, so every frame in the repo was drawn in violet and Inter, a
// palette and a typeface the default user never sees.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/theme/app_theme.dart';

/// Which ground a frame is proving. The app opens on `themeMode: system`, and
/// the phone it is looked at on is dark, so dark is the default here. Light is
/// kept for the handful of surfaces that exist to catch a light-mode
/// regression, and each of those says why in its own file.
enum TestSurface { dark, light }

/// The app's own defaults, read from [AppSettings] rather than copied, so a
/// frame is drawn in what he sees and a change to the defaults moves the
/// harness with them.
///
/// Both of this round's misleading frames came from here: the language was set
/// after the app loaded, and the ground was drawn with AMOLED off while the app
/// opens with it on. A frame drawn in a theme the user will never see is not
/// evidence, so the harness asks the app instead of remembering.
final AppSettings kAppDefaults = AppSettings();
final String kTestSeed = kAppDefaults.themeSeed;
final String kTestFont = kAppDefaults.appFont;

/// AMOLED surfaces are part of the app's defaults and the reason its cards read
/// black: with them off, every surface is the dark scheme's grey.
final bool kTestAmoled = kAppDefaults.amoledSurfaces;

ThemeData testTheme({
  TestSurface surface = TestSurface.dark,
  bool? amoled,
  String? appFont,
}) =>
    buildTheme(
      seed: kTestSeed,
      dark: surface == TestSurface.dark,
      amoled: amoled ?? kTestAmoled,
      appFont: appFont ?? kTestFont,
    );

/// Loads the fonts the app ships, so a frame is drawn with real glyphs rather
/// than the test placeholder. Every render test needs it; one copy, so a test
/// cannot load half of them and produce boxes.
Future<void> loadTestFonts() async {
  // A font load fires the system-fonts-change message, and that message comes
  // back on a platform channel. In a widget test's fake-async zone it can land
  // after the last pump, and then every RenderParagraph in the tree schedules
  // one more frame callback: the binding reports "an animation is still
  // running even after the widget tree was disposed" and the test fails at
  // teardown over something it never asserted. Real async delivers the message
  // while there is no tree to schedule for. Outside a test (setUpAll) there is
  // no fake-async zone to escape, so the files are loaded directly.
  final binding = TestWidgetsFlutterBinding.instance;
  if (binding.inTest) {
    await binding.runAsync(_loadFontFiles);
  } else {
    await _loadFontFiles();
  }
}

Future<void> _loadFontFiles() async {
  Future<ByteData> bytes(String path) async {
    try {
      return await rootBundle.load(path);
    } catch (_) {
      return ByteData.view(File(path).readAsBytesSync().buffer);
    }
  }

  final latin = FontLoader('Inter')..addFont(bytes('assets/fonts/Inter.ttf'));
  await latin.load();
  // The app's default family is the device's own Latin face, and a test
  // environment has none: without this, text with no family set draws in the
  // test placeholder, which is far wider than any real face and overflows rows
  // that fit on a phone. Serving the bundled Latin face under that name keeps
  // the frame's metrics real.
  // The Arabic faces ride along under the same name. A phone's default face
  // carries Arabic-Indic figures; this one did not, so an Arabic amount that
  // asks for tabular figures drew empty boxes while the keypad and the dates,
  // which set their own family, were fine. Coverage is what was missing, and a
  // family in Flutter is a list: the Latin face answers for Latin, these answer
  // for the Arabic block, and neither changes the other's metrics.
  final systemLatin = FontLoader('Roboto')
    ..addFont(bytes('assets/fonts/Inter.ttf'))
    ..addFont(bytes('assets/fonts/NotoSansArabic.ttf'))
    ..addFont(bytes('assets/fonts/Tajawal-Regular.ttf'));
  await systemLatin.load();
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(bytes('assets/fonts/Tajawal-$weight.ttf'));
  }
  await tajawal.load();
  final marks = FontLoader(kArabicMarksFontFamily)
    ..addFont(bytes('assets/fonts/NotoSansArabic.ttf'));
  await marks.load();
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
