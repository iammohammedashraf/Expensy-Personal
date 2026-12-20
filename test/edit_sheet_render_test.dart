// Draws the edit sheet on a transfer that carried a fee, in both languages, so
// the two amounts and the fee's account are looked at rather than trusted.
// Every figure and label here comes from the app's own widgets.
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
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/transactions/bulk_edit_sheet.dart';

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
  final marks = FontLoader(kArabicMarksFontFamily)
    ..addFont(_fontBytes('assets/fonts/NotoSansArabic.ttf'));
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

Future<AppProvider> _seed() async {
  SharedPreferences.setMockInitialValues({});
  AppDatabase.setInstanceForTesting(AppDatabase(NativeDatabase.memory()));
  final app = AppProvider();
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  await app.addAccount(Account(
      id: 'acc_cib',
      name: 'CIB',
      type: 'bank',
      balance: 12480.5,
      colorValue: 0xFF2A9D8F));
  await app.addAccount(Account(
      id: 'acc_cash',
      name: 'Cash',
      type: 'cash',
      balance: 640,
      colorValue: 0xFF1565C0));
  await app.addTransfer(
      fromId: 'acc_cib',
      toId: 'acc_cash',
      fromAmount: 1200,
      feeAmount: 6.5,
      feeAccountId: 'acc_cib',
      date: DateTime(2026, 12, 20, 9, 30));
  return app;
}

Widget _app(AppProvider app, Widget child, {required bool arabic}) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(arabic ? 'ar' : 'en'),
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
          home: child,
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

  Future<void> open(WidgetTester tester, AppProvider app,
      {required bool arabic}) async {
    Numerals.setLanguageCode(arabic ? 'ar' : 'en');
    addTearDown(() => Numerals.setLanguageCode('en'));
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final leg = app.transactions.firstWhere((t) => t.isTransfer);
    await tester.pumpWidget(_app(
      app,
      Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => showBulkEditSheet(ctx, [leg.id]),
            child: const Text('open'),
          ),
        ),
      ),
      arabic: arabic,
    ));
    await _settle(tester);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // Turn on the two amounts, so the sheet shows what it can change.
    await tester.tap(find.byKey(const Key('bulkEdit_amount')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bulkEdit_feeAmount')));
    await tester.pumpAndSettle();
    // The fee's account sits below the fold; scroll the sheet to it.
    await tester.scrollUntilVisible(
        find.byKey(const Key('bulkEdit_feeAccount')), 220,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bulkEdit_feeAccount')));
    await tester.pumpAndSettle();
    // The account chips sit under the field card; bring them into view and
    // pick the bank the fee comes out of.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CIB').last);
    await tester.pumpAndSettle();
    // Both amounts typed, so the sheet shows what it will apply.
    await tester.enterText(
        find.byKey(const Key('bulkEdit_amountField')), '1,500');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bulkEdit_feeField')), '8');
    await tester.pumpAndSettle();
    await _settle(tester);
    // Both amounts and the fee's account are set, so the sheet can apply.
    final apply =
        tester.widget<FilledButton>(find.byKey(const Key('bulkEdit_apply')));
    expect(apply.onPressed, isNotNull,
        reason: 'with both amounts and the fee account filled, Apply works');
  }

  testWidgets('edit sheet: a transfer, its amount and its fee, in English',
      (tester) async {
    await _loadFonts();
    final app = await _seed();
    await open(tester, app, arabic: false);
    expect(find.text('Transfer amount'), findsOneWidget,
        reason: 'the amount field says what a transfer amount is');
    expect(find.text('Fee'), findsWidgets);
    await _capture(tester, 'edit-1-transfer-fee-en');
  });

  testWidgets('edit sheet: a transfer, its amount and its fee, in Arabic',
      (tester) async {
    await _loadFonts();
    final app = await _seed();
    await open(tester, app, arabic: true);
    await _capture(tester, 'edit-2-transfer-fee-ar');
  });
}
