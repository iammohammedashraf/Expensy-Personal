// Draws the two questions an import asks before it writes anything: a file
// that was already imported, and rows already in the ledger from an import
// that left no stamps. Synthetic data, invented values.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:expensy/import/import_batch_service.dart';
import 'package:expensy/import/import_batches.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/import_batch_sheet.dart';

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

Widget _app(Widget child, {Locale locale = const Locale('en')}) => RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: buildTheme(seed: 'violet', dark: true, amoled: true, appFont: 'inter'),
        home: Scaffold(
          backgroundColor: Ember.bg,
          body: child,
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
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

  testWidgets('a file that was already imported', (tester) async {
    await _loadFonts();
    Numerals.setLanguageCode('en');
    Intl.defaultLocale = 'en_US';
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => showAlreadyImportedSheet(
            context,
            batch: ImportBatch(
              id: 'b1',
              source: 'cashew',
              fingerprint: 'fp',
              importedAt: DateTime(2026, 3, 4, 18, 22),
              rowCount: 1687,
              fileName: 'cashew-2026-12-22.sql',
            ),
            editedRows: 4,
          ),
          child: const Text('open'),
        ),
      ),
    )));
    await _settle(tester);
    await tester.tap(find.text('open'));
    await _settle(tester);
    await _capture(tester, 'import-batch-1-already-imported');
  });

  testWidgets('rows already in the ledger, in Arabic', (tester) async {
    await _loadFonts();
    Numerals.setLanguageCode('ar');
    Intl.defaultLocale = 'ar';
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final scan = AdoptionScan(
      identical: const <AppTransaction>[],
      categoryDiffers: List<AppTransaction>.filled(
          304,
          AppTransaction(
            id: 'x',
            type: 'expense',
            amount: 500,
            description: 'transfer',
            accountId: 'a',
            categoryId: 'cw_general_misc',
            date: DateTime(2025, 3, 6),
          )),
      amountDiffers: List<AppTransaction>.filled(
          4,
          AppTransaction(
            id: 'y',
            type: 'expense',
            amount: 60,
            description: 'edited',
            accountId: 'a',
            categoryId: 'cw_food',
            date: DateTime(2025, 3, 7),
          )),
    );

    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => showAdoptionSheet(context, scan: scan),
            child: const Text('open'),
          ),
        ),
      ),
      locale: const Locale('ar'),
    ));
    await _settle(tester);
    await tester.tap(find.text('open'));
    await _settle(tester);
    await _capture(tester, 'import-batch-2-adopt-arabic');
  });
}
