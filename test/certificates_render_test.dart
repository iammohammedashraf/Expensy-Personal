// Draws the certificates list and one certificate's detail from the app's own
// screens, in both languages.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/certificates_screen.dart';
import 'package:expensy/screens/certificate_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/service_localizations.dart';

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

Future<AppProvider> _seed() async {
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
  final now = DateTime.now();
  await app.addCertificate(Certificate(
    id: 'cert_1',
    name: 'CIB 3-Year Deposit',
    amount: 50000,
    currency: 'EGP',
    startDate: DateTime(now.year - 1, now.month, 12),
    endDate: DateTime(now.year + 2, now.month, 12),
    interestRate: 21.5,
    collectionType: 'monthly',
    collectionDay: 12,
    accountId: 'acc_cib',
  ));
  await app.addCertificate(Certificate(
    id: 'cert_2',
    name: 'Banque Misr Deposit',
    amount: 20000,
    currency: 'EGP',
    startDate: DateTime(now.year - 1, 3, 1),
    endDate: DateTime(now.year, 9, 1),
    interestRate: 18,
    collectionType: 'yearly',
    collectionDay: 1,
    accountId: 'acc_cib',
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) =>
    RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: buildTheme(seed: 'violet', dark: false, appFont: 'inter'),
          home: child,
        ),
      ),
    );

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

  for (final entry in {'en': const Locale('en'), 'ar': const Locale('ar')}
      .entries) {
    testWidgets('Certificates list (${entry.key})', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      await tester
          .pumpWidget(_app(app, const CertificatesScreen(), entry.value));
      await _settle(tester);
      await _capture(tester, 'certs-list-${entry.key}');
    });

    testWidgets('Certificate sheet with the keyboard up (${entry.key})',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      await tester
          .pumpWidget(_app(app, const CertificatesScreen(), entry.value));
      await _settle(tester);
      CertificatesScreen.openSheet(
          tester.element(find.byType(CertificatesScreen)));
      await _settle(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
      await _settle(tester);
      await tester.tap(find.byType(TextField).first);
      await _settle(tester);
      await _capture(tester, 'certs-sheet-${entry.key}');
    });

    testWidgets('Certificate detail (${entry.key})', (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      final cert = app.certificates.firstWhere((c) => c.id == 'cert_1');
      await tester.pumpWidget(
          _app(app, CertificateDetailScreen(certificate: cert), entry.value));
      await _settle(tester);
      expect(find.text(entry.key == 'ar'
          ? 'شهرياً (يوم ١٢ من الشهر)'
          : 'Monthly (Day 12)'), findsOneWidget);
      await _capture(tester, 'certs-detail-${entry.key}');
    });
  }
}
