// The frames are drawn in the theme the app opens in. If the app's defaults
// move and this file does not, every frame quietly stops proving the real
// thing, which is exactly what happened for months with violet and Inter.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/providers/app_provider.dart';

import 'test_theme.dart';

void main() {
  test('the harness draws the app\'s own defaults', () {
    final settings = AppSettings();
    expect(kTestSeed, settings.themeSeed);
    expect(kTestFont, settings.appFont);
    // The ground as well as the palette. AMOLED was the one flag the harness
    // kept for itself, and a frame drawn without it showed grey cards and a
    // grey dialog on a build whose cards are black.
    expect(kTestAmoled, settings.amoledSurfaces);
    expect(testTheme().colorScheme.surface, Colors.black,
        reason: 'the app opens with AMOLED surfaces on, so a frame is drawn on '
            'black rather than on the dark scheme\'s grey');
    // A caller may still ask for the other ground deliberately; the default is
    // the app's.
    expect(testTheme(amoled: false).colorScheme.surface, isNot(Colors.black));
  });

  test('dark is the default ground, light is the exception', () {
    expect(testTheme().brightness, Brightness.dark);
    expect(testTheme(surface: TestSurface.light).brightness, Brightness.light);
  });
}
