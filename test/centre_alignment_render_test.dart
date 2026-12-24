// Frames for the centred-text alignment pass: the screens whose body copy
// moved from centred to the start edge.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/wrapped_screen.dart';
import 'package:expensy/screens/whats_new_screen.dart';
import 'package:expensy/utils/service_localizations.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  Future<AppProvider> seed() async {
    final app = AppProvider();
    final acc = Account(
      id: 'acc1',
      name: 'Checking',
      type: 'bank',
      balance: 10000,
      currency: 'USD',
      colorValue: 0xFF1E88E5,
    );
    final food = AppCategory(
      id: 'cat_food',
      name: 'Food',
      type: 'expense',
      colorValue: 0xFFE65100,
    );
    final travel = AppCategory(
      id: 'cat_travel',
      name: 'Travel',
      type: 'expense',
      colorValue: 0xFF1976D2,
    );
    app.accounts
      ..clear()
      ..add(acc);
    app.categories
      ..clear()
      ..addAll([food, travel]);
    app.settings.currency = 'USD';
    app.transactions.clear();
    app.transactions.addAll([
      AppTransaction(
        id: 't1',
        amount: 4000,
        type: 'income',
        accountId: 'acc1',
        date: DateTime(2026, 8, 1, 9, 0),
        currency: 'USD',
        description: 'Salary',
        categoryId: 'cat_income',
      ),
      AppTransaction(
        id: 't2',
        amount: 1200,
        type: 'expense',
        accountId: 'acc1',
        date: DateTime(2026, 8, 6, 12, 0),
        currency: 'USD',
        description: 'Groceries',
        categoryId: 'cat_food',
      ),
      AppTransaction(
        id: 't3',
        amount: 600,
        type: 'expense',
        accountId: 'acc1',
        date: DateTime(2026, 8, 14, 20, 0),
        currency: 'USD',
        description: 'Dinner',
        categoryId: 'cat_travel',
      ),
    ]);
    return app;
  }

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    testWidgets('the wrapped story, body copy alignment ($tag)', (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(surface: TestSurface.dark),
            home: WrappedScreen(initialMonth: DateTime(2026, 8, 1)),
          ),
        ),
      ));
      await settle(tester);

      // Slide 1: the headline and the sentence under it.
      await captureFrame(tester, 'centre-wrapped-$tag',
          onStage: find.byType(WrappedScreen));

      // Slide 2 carries the second paragraph under its own headline. The story
      // overlay puts "next" on the trailing side, which is the left in Arabic,
      // so the tap goes to the leading side on an RTL screen.
      final forward = tag == 'ar' ? const Offset(-100, 0) : const Offset(100, 0);
      await tester.tapAt(tester.getCenter(find.byType(WrappedScreen)) + forward);
      await settle(tester);
      await captureFrame(tester, 'centre-wrapped-$tag-2',
          onStage: find.byType(WrappedScreen));
    });

    testWidgets('the what\'s-new tour body alignment ($tag)', (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(tag);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await seed();
      await tester.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: testTheme(surface: TestSurface.dark),
            home: const WhatsNewScreen(),
          ),
        ),
      ));
      await settle(tester);

      final tour = find.byKey(const Key('whatsNewTour'));
      if (tour.evaluate().isEmpty) return;
      await tester.ensureVisible(tour);
      await settle(tester);
      await tester.tap(tour);
      await settle(tester);
      await captureFrame(tester, 'centre-tour-$tag',
          onStage: find.byKey(const Key('tourSkip')));
    });
  }
}
