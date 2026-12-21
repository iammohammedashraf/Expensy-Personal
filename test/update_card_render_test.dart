// Draws the updater's surfaces so they can be read before they ship: the mark
// in the header, the card waiting for him, the card mid-download, and the card
// when Android's install permission has not been granted.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/services/update_service.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/update_card.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
  await inter.load();
  final tajawal = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$w.ttf'));
  }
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

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/screenshots').createSync(recursive: true);
    File('build/screenshots/$name.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
  expect(File('build/screenshots/$name.png').lengthSync(), greaterThan(20000));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final release = UpdateRelease(
    version: '1.19.14.0.113',
    notes: 'The app checks for a newer build itself, brings it down inside the '
        'app and hands it to Android to install. A small mark appears in the '
        'header when one is waiting, and this card carries the notes, the '
        'progress and the one button.',
    assetName: 'qirsh-1.19.14.0.113.apk',
    assetUrl: Uri.parse('https://example.test/qirsh.apk'),
    assetSize: 24000000,
  );

  Widget wrap(Widget child, String lang) => MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: Scaffold(
          backgroundColor: const Color(0xFF14090B),
          body: RepaintBoundary(
            key: _shotKey,
            child: Stack(children: [
              Positioned(
                top: 40,
                left: 20,
                child: UpdateMark(onTap: () {}),
              ),
              Align(alignment: Alignment.bottomCenter, child: child),
            ]),
          ),
        ),
      );

  for (final lang in ['en', 'ar']) {
    testWidgets('The updater card, every state ($lang)', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(lang);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. waiting for him: the mark above, the card with its notes and Update
      await tester.pumpWidget(wrap(
          UpdateCardBody(
            state: UpdateState(UpdateStage.available, release: release),
            onUpdate: () {},
          ),
          lang));
      await tester.pumpAndSettle();
      await _capture(
          tester, lang == 'en' ? 'update-1-available' : 'update-1-available-$lang');
      expect(find.byKey(const Key('updateMark')), findsOneWidget);
      expect(find.byKey(const Key('updateNow')), findsOneWidget);

      // 2. mid-download
      await tester.pumpWidget(wrap(
          UpdateCardBody(
            state: UpdateState(UpdateStage.downloading,
                release: release, progress: 0.42),
            onUpdate: () {},
          ),
          lang));
      await tester.pumpAndSettle();
      await _capture(tester,
          lang == 'en' ? 'update-2-downloading' : 'update-2-downloading-$lang');
      expect(find.byKey(const Key('updateProgress')), findsOneWidget);

      // 3. the permission Android wants, before anything can be installed
      await tester.pumpWidget(wrap(
          UpdateCardBody(
            state:
                UpdateState(UpdateStage.needsPermission, release: release),
            onOpenSettings: () {},
          ),
          lang));
      await tester.pumpAndSettle();
      await _capture(tester,
          lang == 'en' ? 'update-3-permission' : 'update-3-permission-$lang');
      expect(find.byKey(const Key('updateOpenSettings')), findsOneWidget);

      // 4. a download that failed, with the way back
      await tester.pumpWidget(wrap(
          UpdateCardBody(
            state: UpdateState(UpdateStage.failed,
                release: release, message: 'the connection dropped'),
            onRetry: () {},
          ),
          lang));
      await tester.pumpAndSettle();
      await _capture(
          tester, lang == 'en' ? 'update-4-failed' : 'update-4-failed-$lang');
      expect(find.byKey(const Key('updateRetry')), findsOneWidget);
    });
  }
}
