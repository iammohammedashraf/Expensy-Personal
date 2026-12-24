// Page-level section headers sit on the card edge, not outside it.
//
// A card draws its 1px border inside its box and a glyph carries about a pixel
// of left bearing, so a header written at the same inset as the card reads as
// hanging a couple of pixels outside it. The header and its subtitle move in by
// exactly that much, in one place, so every page-level header moves together.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/home_screen.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/widgets/home/accounts_overview.dart';
import 'package:expensy/widgets/section_header_inset.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';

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

  AppProvider seed() {
    final app = AppProvider();
    final now = DateTime.now();
    app.accounts
      ..clear()
      ..addAll([
        Account(
          id: 'acc1',
          name: 'Cash',
          type: 'cash',
          balance: 400.50,
          currency: 'USD',
          colorValue: 0xFF43A047,
        ),
        Account(
          id: 'acc2',
          name: 'CIB',
          type: 'bank',
          balance: 256.81,
          currency: 'USD',
          colorValue: 0xFF1E88E5,
        ),
      ]);
    app.categories.clear();
    app.settings.currency = 'USD';
    app.settings.userName = 'Mohamed';
    app.transactions.clear();
    app.transactions.add(AppTransaction(
      id: 't1',
      amount: 120,
      type: 'expense',
      accountId: 'acc1',
      date: DateTime(now.year, now.month, 4, 12),
      currency: 'USD',
      description: 'Groceries',
      categoryId: 'cw_food',
    ));
    return app;
  }

  for (final entry in const [
    ('en-360', Locale('en'), 360.0),
    ('ar-360', Locale('ar'), 360.0),
    ('en-400', Locale('en'), 400.0),
    ('ar-400', Locale('ar'), 400.0),
  ]) {
    final tag = entry.$1;
    final locale = entry.$2;
    final width = entry.$3;

    testWidgets('the Accounts header sits on the card edge ($tag)',
        (tester) async {
      await loadTestFonts();
      ServiceLocalizations.setLanguageCode(locale.languageCode);
      tester.view.physicalSize = Size(width * 3, 780 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = seed();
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
            home: const HomeScreen(),
          ),
        ),
      ));
      await settle(tester, steps: 25);

      final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;
      final header = tester.getRect(find.descendant(
          of: find.byType(AccountsOverview),
          matching: find.text(l10n.accountsOverview_title)));
      final card =
          tester.getRect(find.byKey(const Key('accountsOwnedCard')));
      // Arabic insets from the right, so the comparison follows the start edge.
      final rtl = Directionality.of(tester.element(find.byType(AccountsOverview))) ==
          TextDirection.rtl;
      final gap =
          rtl ? card.right - header.right : header.left - card.left;
      // The header's ink starts where the card's edge starts: same box, plus
      // the optical inset that cancels the border and the glyph's bearing.
      expect(gap, closeTo(kSectionHeaderInset, 0.01),
          reason: 'the section header must not hang outside its card');

      // Scroll so the section header and the card are both in the frame.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
      await settle(tester, steps: 10);
      await captureFrame(tester, 'section-header-$tag',
          onStage: find.byType(HomeScreen));

      // The Templates section: its card must take the page's margins and its
      // create action must be there before anything is saved.
      await tester.scrollUntilVisible(find.text(l10n.presets_title), 300,
          scrollable: find.byType(Scrollable).first);
      await settle(tester, steps: 10);
      await captureFrame(tester, 'home-templates-$tag',
          onStage: find.byType(HomeScreen));
    });
  }
}
