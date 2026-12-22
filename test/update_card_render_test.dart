// The update card's body is a real release body: a heading, two paragraphs of
// bold leads, bullets, and code. A two-line body fits whether the notes area is
// bounded or not, so this test draws one long enough to overflow the card at a
// short screen height and fails on the overflow itself. Before the bound was
// added, the text ran past the card's edge and the buttons were drawn over it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/services/update_service.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/update_card.dart';

String _longBody() {
  final b = StringBuffer('## Qirsh 1.2.3.4.5 "Name"\n\n');
  b.writeln('Personal Android build (arm64 release APK). Installs over the '
      'previous build and keeps your data. Fork of mina-android/Expensy, '
      'GPL-3.0, original attribution kept.\n');
  b.writeln('**Fixed**\n');
  for (var i = 0; i < 14; i++) {
    b.writeln('- **A figure leads the sheet.** The card said `0.00` where a '
        'plan varies, and the sheet said `Varies` in English on an Arabic '
        'screen, which is the same plan described two ways.');
  }
  b.writeln('\n**Changed**\n');
  for (var i = 0; i < 10; i++) {
    b.writeln('- **One rule for the colour.** Every page in the territory '
        'shares one reach, so a child page looks like its parent.');
  }
  return b.toString();
}

Widget _wrap(Widget child, String lang) => MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(lang),
      theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
      home: Scaffold(backgroundColor: const Color(0xFF14090B), body: child),
    );

void main() {
  testWidgets('a long release body scrolls inside the card instead of overflowing',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final release = UpdateRelease(
      version: '9.9.9.9.999',
      notes: _longBody(),
      assetName: 'app-release.apk',
      assetUrl: Uri.parse('https://example.com/app-release.apk'),
      assetSize: 1024,
    );

    await tester.pumpWidget(_wrap(
      Padding(
        padding: const EdgeInsets.all(16),
        child: UpdateCardBody(
          state: UpdateState(UpdateStage.available, release: release),
          onUpdate: () {},
          onClose: () {},
        ),
      ),
      'en',
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull,
        reason: 'the notes ran past the card and the buttons drew over them');
    expect(find.byKey(const Key('updateNotes')), findsOneWidget);
  });

  testWidgets('the Arabic card draws the same long body without overflowing',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final release = UpdateRelease(
      version: '9.9.9.9.999',
      notes: _longBody(),
      assetName: 'app-release.apk',
      assetUrl: Uri.parse('https://example.com/app-release.apk'),
      assetSize: 1024,
    );

    await tester.pumpWidget(_wrap(
      Padding(
        padding: const EdgeInsets.all(16),
        child: UpdateCardBody(
          state: UpdateState(UpdateStage.available, release: release),
          onUpdate: () {},
          onClose: () {},
        ),
      ),
      'ar',
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // No notes area at all: this build has no Arabic body, and an English one
    // on an Arabic screen is mangled by bidi.
    expect(find.byKey(const Key('updateNotes')), findsNothing,
        reason: 'the Arabic card shows the version and the button, no body');
  });
}
