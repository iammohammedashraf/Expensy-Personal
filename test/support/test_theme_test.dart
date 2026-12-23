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
  });

  test('dark is the default ground, light is the exception', () {
    expect(testTheme().brightness, Brightness.dark);
    expect(testTheme(surface: TestSurface.light).brightness, Brightness.light);
  });
}
