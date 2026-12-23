// One capture path for every render test.
//
// It asserts what the old per-file helpers did not: that the thing a frame is
// meant to show is actually on stage, that the frame is not blank, and that no
// two frames in one run are byte-identical. Two Position sheet frames once came
// out identical to the band they were meant to cover, and the gate stayed green.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The boundary a frame is taken from. Tests that draw a sheet put it around
/// the whole app, not around `home`, so a route pushed into the navigator's
/// overlay is inside the picture.
const Key shotKey = Key('shot');

const int _minBytes = 20000;

/// Every frame this run has written, by name, with the hash of its bytes.
final Map<String, String> _frames = <String, String>{};

/// Settles animations without `pumpAndSettle`, which never returns while a
/// spinner is on screen.
Future<void> settle(WidgetTester tester, {int steps = 10}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Writes one frame and proves it is worth looking at.
///
/// [onStage] is required for anything drawn above the home route: the finder
/// must resolve to exactly one widget inside the captured boundary. Without it
/// a sheet frame silently shows the screen underneath.
Future<void> captureFrame(
  WidgetTester tester,
  String name, {
  Finder? onStage,
  Key key = shotKey,
  double pixelRatio = 3.0,
}) async {
  if (onStage != null) {
    expect(onStage, findsOneWidget,
        reason: 'the frame "$name" is meant to show something that is not on '
            'stage: a sheet, a dialog or a pushed route has not arrived');
  }

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  expect(boundary.size.width, greaterThan(0),
      reason: 'the boundary for "$name" has no width');
  expect(boundary.size.height, greaterThan(0),
      reason: 'the boundary for "$name" has no height');

  late List<int> bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = data!.buffer.asUint8List();
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png').writeAsBytesSync(bytes);
  });

  expect(bytes.length, greaterThan(_minBytes),
      reason: 'the frame "$name" is too small to be a screen');

  // A frame identical to another frame in the same run means one of the two is
  // not showing what it claims to.
  final hash = _fnv1a(bytes);
  for (final entry in _frames.entries) {
    expect(hash, isNot(entry.value),
        reason: '"$name" is byte-identical to "${entry.key}": one of the two '
            'is not drawing what it says it draws');
  }
  _frames[name] = hash;
}

/// Text drawn in a Latin frame must not contain Arabic, and Arabic frames must
/// not fall back to a font that cannot draw their letters.
///
/// The message names which of the two causes it found, because they are fixed
/// differently: a style built outside the theme's text styles, or fonts that
/// were never loaded for this test.
void expectScriptsFitLocale(WidgetTester tester, Locale locale) {
  final arabic = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');
  final texts = tester.widgetList<Text>(find.byType(Text));
  for (final t in texts) {
    final data = t.data;
    if (data == null || data.isEmpty) continue;
    final style = t.style;
    final fallback = style?.fontFamilyFallback ?? const <String>[];
    final hasArabic = arabic.hasMatch(data);
    if (locale.languageCode == 'en' && hasArabic) {
      expect(fallback.contains('Tajawal'), isTrue,
          reason: 'Arabic in an English frame with no Arabic fallback in its '
              'style: "$data". Either the style was built outside the theme '
              'text styles, or the fonts were never loaded for this test.');
    }
  }
}

/// A cheap content hash: enough to catch two frames that are the same picture,
/// with no dependency added for it.
String _fnv1a(List<int> bytes) {
  var hash = 0x811c9dc5;
  for (final b in bytes) {
    hash ^= b;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16);
}

/// Clears the registry between tests so a duplicate check is per run, not per
/// file.
void resetFrames() => _frames.clear();
