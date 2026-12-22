// Two screens the gate never drew before, and both of them shipped broken:
//
// 1. The update card, drawn with a release body that carries a heading, bold
//    leads and bullets. It used to print the markers as text and run past the
//    card's edge.
// 2. The pay and skip sheets, whose summary line used to be built by hand at
//    three call sites. This draws the line the app builds now.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/update_service.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/widgets/payment_sheets.dart';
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
  final tajawal = FontLoader(kArabicFontFamily);
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
    tajawal.addFont(_fontBytes('assets/fonts/Tajawal-$weight.ttf'));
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

const String _body = '''## Qirsh 1.22.1.1.129 "Reachable"

Personal Android build (arm64 release APK). Installs over the previous build
and keeps your data. Fork of [mina-android/Expensy](https://github.com/x/y),
GPL-3.0, original attribution kept.

**Fixed**

- **The updater installs again.** The downloaded file landed in a folder the app
  could not hand to Android's installer, so every update failed at the last step
  and the phone stayed on an older build.
- **The release notes read as notes.** The card printed `**Fixed**` and
  backticks literally.

**Changed**

- **One month, one control, one total.** The plans screen states the month once,
  above the total it belongs to.

<!-- ar -->

## قرش 1.22.1.2.130 «بلسانه»

**اللي اتصلّح**

- **التحديث بقى بيتثبّت تاني.** الملف كان بينزل في مجلد التطبيق مش قادر
  يسلّمه لمثبّت أندرويد، فكل تحديث كان بيفشل في آخر خطوة.
- **الكارت بيتكلم لغة الشاشة.** الملاحظات بقت بتتعرض صح، والملاحظات الطويلة
  بتتحرك جوّه الكارت.
''';

Widget _host(Widget child, String lang, {AppProvider? app}) {
  final tree = RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
        home: Scaffold(
          backgroundColor: const Color(0xFF14090B),
          body: child,
        ),
      ));
  if (app == null) return tree;
  return ChangeNotifierProvider<AppProvider>.value(value: app, child: tree);
}

/// The same provider the plans and debts frames are drawn with, so the sheet
/// frame shows the digits and the date the app really draws.
Future<AppProvider> _seedApp() async {
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': 'ar'}),
  });
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5));
  await app.load();
  return app;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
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
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  setUpAll(_loadFonts);

  // A version the app does not know, which is every newer build: that is the
  // case where the card draws the release's own body.
  final release = UpdateRelease(
    version: '1.23.0.0.130',
    notes: _body,
    assetName: 'app-release.apk',
    assetUrl: Uri.parse('https://example.com/app-release.apk'),
    assetSize: 33916751,
  );

  for (final lang in ['en', 'ar']) {
    final suffix = lang == 'ar' ? '-ar' : '-en';
    testWidgets('the update card with a real body ($lang)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_host(
        Padding(
          padding: const EdgeInsets.all(16),
          child: UpdateCardBody(
            state: UpdateState(UpdateStage.available, release: release),
            onUpdate: () {},
            onClose: () {},
          ),
        ),
        lang,
      ));
      await _settle(tester);
      await _capture(tester, 'update-1-card$suffix');
    });
  }

  testWidgets('the pay sheet, with the line the app builds (ar)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final app = await _seedApp();
    await tester.pumpWidget(_host(
      Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => showPaymentConfirmSheet(
              context,
              skip: false,
              summary: paymentSummaryLine('iPhone 17', 1200, 'EGP', 'متغيّر'),
              choice: PayChoice('acc_cib'),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      'ar',
      app: app,
    ));
    await tester.tap(find.text('open'));
    await _settle(tester);
    await _capture(tester, 'sheet-pay-confirm-ar');
  });

  testWidgets('the skip sheet (ar)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final app = await _seedApp();
    await tester.pumpWidget(_host(
      Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => showPaymentConfirmSheet(
              context,
              skip: true,
              summary: paymentSummaryLine('Living room sofa', 1500, 'EGP', 'متغيّر'),
              choice: PayChoice('acc_cib'),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      'ar',
      app: app,
    ));
    await tester.tap(find.text('open'));
    await _settle(tester);
    await _capture(tester, 'sheet-skip-confirm-ar');
  });
}
