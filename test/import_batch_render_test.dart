// Draws the two questions an import asks before it writes anything: a file
// that was already imported, and rows already in the ledger from an import
// that left no stamps. Synthetic data, invented values.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:expensy/import/import_batch_service.dart';
import 'package:expensy/import/import_batches.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/theme/ember.dart';
import 'package:expensy/utils/numerals.dart';
import 'package:expensy/widgets/import_batch_sheet.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



Widget _app(Widget child, {Locale locale = const Locale('en')}) => RepaintBoundary(
      key: shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        theme: testTheme(amoled: true),
        home: Scaffold(
          backgroundColor: Ember.bg,
          body: child,
        ),
      ),
    );



void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a file that was already imported', (tester) async {
    await loadTestFonts();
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
    await settle(tester);
    await tester.tap(find.text('open'));
    await settle(tester);
    // The sheet names the import he is about to replace, not only its size:
    // with the category out of the fingerprint, a re-export after he
    // recategorised in Cashew looks like the same file.
    expect(find.textContaining('Imported on'), findsOneWidget);
    expect(find.textContaining('4 Mar 2026'), findsOneWidget);
    expect(find.textContaining('cashew-2026-12-22.sql'), findsOneWidget);
    await captureFrame(tester, 'import-batch-1-already-imported');
  });

  testWidgets('rows already in the ledger, in Arabic', (tester) async {
    await loadTestFonts();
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
    await settle(tester);
    await tester.tap(find.text('open'));
    await settle(tester);
    await captureFrame(tester, 'import-batch-2-adopt-arabic');
  });

  testWidgets('the already-imported sheet in Arabic', (tester) async {
    await loadTestFonts();
    Numerals.setLanguageCode('ar');
    Intl.defaultLocale = 'ar';
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(
      Builder(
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
      ),
      locale: const Locale('ar'),
    ));
    await settle(tester);
    await tester.tap(find.text('open'));
    await settle(tester);
    // The one sheet that stands between him and a doubled ledger reads in his
    // language, with the count and the date through the app's own formatters.
    expect(find.text('هذا الملف سبق استيراده'), findsOneWidget);
    expect(find.textContaining('استوردته في'), findsOneWidget);
    expect(find.textContaining('٤ مارس ٢٠٢٦'), findsOneWidget);
    expect(find.textContaining('١,٦٨٧'), findsWidgets);
    expect(find.text('استبدالها بهذا الاستيراد'), findsOneWidget);
    await captureFrame(tester, 'import-batch-3-already-arabic');
  });
}
