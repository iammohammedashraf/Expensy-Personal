// The rest of the sheets that moved onto the glass route and had no frame of
// their own: the budget sheet, the loan payment sheet and the preset sheet, in
// both languages. Each one's action button is the app's accent, so the frame
// is also the check that the accent survived the move.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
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
import 'package:expensy/screens/budget_screen.dart';
import 'package:expensy/screens/loan_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/preset_sheet.dart';

import 'support/publish_ledger.dart';

const Key _shotKey = Key('shot');

Future<ByteData> _fontBytes(String path) async {
  try {
    return await rootBundle.load(path);
  } catch (_) {
    return ByteData.view(File(path).readAsBytesSync().buffer);
  }
}

Future<void> _loadFonts() async {
  final inter =
      FontLoader('Inter')..addFont(_fontBytes('assets/fonts/Inter.ttf'));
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

/// The boundary wraps the whole app: a sheet lives in the navigator above the
/// first route, so a boundary around the route alone would photograph the page
/// and not the sheet.
Widget _app(AppProvider app, Widget child, Locale locale) => RepaintBoundary(
      key: _shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: buildTheme(seed: 'violet', dark: true, appFont: 'inter'),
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

/// The round's ledger plus the loan the payment sheet is drawn against. It has
/// nothing logged against it, so the page offers the way to log the first one.
Future<AppProvider> _seed(String lang) async {
  SharedPreferences.setMockInitialValues({
    'settings': jsonEncode({'languageCode': lang}),
  });
  ServiceLocalizations.setLanguageCode(lang);
  final app = await seedPublishLedger(homeExtras: true);
  await app.addLoan(Loan(
    id: 'loan_car',
    name: 'Car loan',
    principal: 60000,
    currency: 'EGP',
    startDate: DateTime(2026, 3, 1),
    endDate: DateTime(2028, 3, 1),
    accountId: 'acc_cib',
    reminderEnabled: true,
    reminderDay: 5,
    reminderTime: '09:00',
    notes: 'NBE, 24 months',
  ));
  await app.load();
  return app;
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
    testWidgets('The budget sheet on the glass (${entry.key})',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(entry.key);

      await tester.pumpWidget(_app(app, const BudgetScreen(), entry.value));
      await _settle(tester);
      while (tester.takeException() != null) {}

      // The sheet is behind the budget card: tapping it opens the same form
      // the screen's own add control opens, with the card's budget in it.
      await tester.tap(find
          .descendant(
            of: find.byKey(const ValueKey('budgets_list')),
            matching: find.byType(InkWell),
          )
          .first);
      await _settle(tester);
      while (tester.takeException() != null) {}

      final l10n =
          AppLocalizations.of(tester.element(find.byType(BudgetScreen)))!;
      // The save button is pinned under the scroll: it has to be on the first
      // screen, not at the end of a scroll a person may never make.
      expect(find.text(l10n.budget_saveChanges), findsOneWidget);
      expect(find.byKey(const Key('budgetSubmit')), findsOneWidget);

      expect(find.byType(BackdropFilter), findsWidgets);
      await _capture(tester, 'glass-budget-${entry.key}');
    });

    testWidgets('The loan payment sheet on the glass (${entry.key})',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(entry.key);
      final loan = app.loans.first;

      await tester.pumpWidget(_app(
          app, LoanDetailScreen(loan: loan), entry.value));
      await _settle(tester);
      while (tester.takeException() != null) {}

      await tester.tap(find.byKey(const ValueKey('loanEmptyLogPayment')));
      await _settle(tester);
      while (tester.takeException() != null) {}

      expect(find.byType(BackdropFilter), findsWidgets);
      await _capture(tester, 'glass-loan-payment-${entry.key}');
    });

    testWidgets('The preset sheet on the glass (${entry.key})',
        (tester) async {
      await _loadFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed(entry.key);

      await tester.pumpWidget(_app(
        app,
        Builder(builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => PresetSheet.show(context),
                child: const Text('open'),
              ),
            ),
          );
        }),
        entry.value,
      ));
      await _settle(tester);
      while (tester.takeException() != null) {}

      await tester.tap(find.text('open'));
      await _settle(tester);
      while (tester.takeException() != null) {}

      // The form is longer than the phone, so the button that finishes it is
      // pinned under the scroll: it has to be on the first screen, not at the
      // end of a scroll a person may never make.
      final l10n =
          AppLocalizations.of(tester.element(find.byType(PresetSheet)))!;
      expect(find.text(l10n.presets_createPreset), findsOneWidget);
      expect(find.byKey(const Key('presetSubmit')), findsOneWidget);

      expect(find.byType(BackdropFilter), findsWidgets);
      await _capture(tester, 'glass-preset-${entry.key}');
    });
  }
}
