// Draws the version dot in all three states, so the green, the amber and the
// red can be read before they ship: the newest build, one build behind, two or
// more behind, each with its label beside it.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:expensy/widgets/version_indicator.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';





void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The build the feed named, [plus] above the running one.
  String newestVersion(int plus) {
    final parts = kAppVersion.split('.');
    parts[parts.length - 1] = '${int.parse(parts.last) + plus}';
    return parts.join('.');
  }

  Widget wrap(Widget child, String lang) => MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: testTheme(),
        home: Scaffold(
          backgroundColor: const Color(0xFF14090B),
          body: RepaintBoundary(
            key: shotKey,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Ember.surfaceAlt,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Ember.line),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Version',
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 16),
                    child,
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Ember.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('v$kAppVersion',
                          style: const TextStyle(
                              color: Ember.accentSoft,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );

  /// The pulse repeats while there is something to do about it, so the frames
  /// are taken with fixed pumps rather than a settle.
  Future<void> show(WidgetTester tester, Widget child, String lang) async {
    await tester.pumpWidget(wrap(child, lang));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('The version dot, all three states ($lang)', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. the newest build: a still green dot and its word
      SharedPreferences.setMockInitialValues(
          {'update_newest_version': kAppVersion});
      await show(tester, const VersionIndicator(key: ValueKey('latest')), lang);
      await captureFrame(tester,
          lang == 'en' ? 'version-dot-1-latest' : 'version-dot-1-latest-$lang');
      expect(find.byKey(const Key('versionIndicator_latest')), findsOneWidget);

      // 2. one build behind: amber, and the dot moves
      SharedPreferences.setMockInitialValues(
          {'update_newest_version': newestVersion(1)});
      await show(tester, const VersionIndicator(key: ValueKey('oneBehind')), lang);
      await captureFrame(tester,
          lang == 'en' ? 'version-dot-2-update' : 'version-dot-2-update-$lang');
      expect(find.byKey(const Key('versionIndicator_oneBehind')), findsOneWidget);

      // 3. two or more behind: red
      SharedPreferences.setMockInitialValues(
          {'update_newest_version': newestVersion(3)});
      await show(tester, const VersionIndicator(key: ValueKey('outdated')), lang);
      await captureFrame(tester,
          lang == 'en' ? 'version-dot-3-outdated' : 'version-dot-3-outdated-$lang');
      expect(find.byKey(const Key('versionIndicator_outdated')), findsOneWidget);

      // 4. nothing answered yet: nothing drawn. "Not checked yet" is a state
      // with no explanation and no action, so the header says nothing until
      // there is a result to report.
      SharedPreferences.setMockInitialValues({});
      await show(tester, const VersionIndicator(key: ValueKey('unknown')), lang);
      expect(find.byKey(const Key('versionIndicator_unknown')), findsNothing,
          reason: 'an unchecked indicator states nothing');
    });
  }
}
