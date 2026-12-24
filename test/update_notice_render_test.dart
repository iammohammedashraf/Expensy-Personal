// The two surfaces this round adds that the app does not draw itself: the
// notice in the phone's shade, and the one system dialog that grants it. They
// are drawn here from the app's own strings, in both languages, so the words and
// the numerals can be looked at before a build exists - the shade and the dialog
// are Android's, not Qirsh's, and this is the closest a test can come to them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

/// The face a line is drawn in: the app's Arabic font where the line is Arabic,
/// the Latin one everywhere else.
String _face(bool arabic) => arabic ? kArabicFontFamily : 'Inter';

Widget _pill(String label, {required bool arabic}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: _face(arabic),
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

Widget _frame({required bool arabic, required Widget body}) {
  // The shade is drawn inside a Material in the app; without one here every
  // line picks up Flutter's yellow "no Material ancestor" underline, which is
  // the harness missing a widget, not something the shade shows.
  return Material(
    color: const Color(0xFF0A0A0B),
    child: Directionality(
    textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
    child: Container(
      color: const Color(0xFF0A0A0B),
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                arabic ? '٩:١٨' : '9:18',
                style: TextStyle(
                  fontFamily: _face(arabic),
                  color: Colors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  arabic ? 'الأربعاء، ٢٣ ديسمبر' : 'Wed, Dec 23',
                  style: TextStyle(
                    fontFamily: _face(arabic),
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          body,
          const Spacer(),
          Row(
            children: [
              _pill(arabic ? 'إعدادات الإشعارات' : 'Notification settings',
                  arabic: arabic),
              const Spacer(),
              _pill(arabic ? 'مسح' : 'Clear', arabic: arabic),
            ],
          ),
          const SizedBox(height: 28),
        ],
      ),
    ),
    ),
  );
}

/// The notice itself, drawn with the same strings and numerals the app posts.
Widget _notice({required bool arabic, required String version}) {
  final loc = ServiceLocalizations.current;
  return Container(
    key: const Key('notice'),
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: const Color(0xFF1B1B1D),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Ember.accent, width: 1.5),
          ),
          child: Text(
            'ق',
            style: TextStyle(
              fontFamily: kArabicFontFamily,
              color: Ember.accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Qirsh',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    arabic ? '٩:١٧ م' : '9:17 PM',
                    style: TextStyle(
                      fontFamily: _face(arabic),
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                loc.notif_updateReadyTitle(version),
                style: TextStyle(
                  fontFamily: _face(arabic),
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                loc.notif_updateReadyBody,
                style: TextStyle(
                  fontFamily: _face(arabic),
                  color: Colors.white.withValues(alpha: 0.66),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Android's own permission dialog. The app cannot change a word of it: the
/// name, the question and both buttons are the system's, in the system's
/// language, which is why it is drawn here rather than shipped as app text.
Widget _permission({required bool arabic}) {
  final title = arabic
      ? 'السماح لـ Qirsh بإرسال إشعارات؟'
      : 'Allow Qirsh to send you notifications?';
  final body = arabic
      ? 'يمكنك تغيير هذا لاحقًا في الإعدادات.'
      : 'You can change this later in Settings.';
  return Container(
    key: const Key('permission'),
    color: Colors.black.withValues(alpha: 0.55),
    alignment: Alignment.center,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 34),
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF202024),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: _face(arabic),
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontFamily: _face(arabic),
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: arabic ? Alignment.centerLeft : Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  arabic ? 'عدم السماح' : "Don't allow",
                  style: TextStyle(
                    fontFamily: _face(arabic),
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 26),
                Text(
                  arabic ? 'السماح' : 'Allow',
                  style: TextStyle(
                    fontFamily: _face(arabic),
                    color: Ember.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The registry of written frames is per run: without this, a frame would be
  // compared against the one the test before it wrote.
  setUp(resetFrames);

  Future<void> shoot(
    WidgetTester tester, {
    required String lang,
    required bool arabic,
    required String name,
    required Key subject,
    required Widget Function() body,
  }) async {
    await loadTestFonts();
    ServiceLocalizations.setLanguageCode(lang);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: testTheme(),
          home: _frame(arabic: arabic, body: Builder(builder: (_) => body())),
        ),
      ),
    );
    await settle(tester);
    await captureFrame(tester, name, onStage: find.byKey(subject));
  }

  for (final entry in {'ar': true, 'en': false}.entries) {
    final arabic = entry.value;
    ServiceLocalizations.setLanguageCode(entry.key);
    // The version the notice would name is the one this build carries, one
    // build on: the frames show the shape, not a claim about the feed.
    final version = Numerals.digits(
        '${kAppVersion.split('.').take(4).join('.')}.${kAppBuild + 1}');

    testWidgets('The update notice in the shade (${entry.key})', (tester) async {
      await shoot(
        tester,
        lang: entry.key,
        arabic: arabic,
        name: 'update-notice-${entry.key}',
        subject: const Key('notice'),
        body: () => _notice(arabic: arabic, version: version),
      );
    });

    testWidgets('The permission dialog (${entry.key})', (tester) async {
      await shoot(
        tester,
        lang: entry.key,
        arabic: arabic,
        name: 'update-notice-permission-${entry.key}',
        subject: const Key('permission'),
        body: () => _permission(arabic: arabic),
      );
    });
  }
}
