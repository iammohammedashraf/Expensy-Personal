// The debt record form: one entry card, in both languages, creating and
// editing. It was the last form still drawing the old account chips and its
// own switch row.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/lended_person_screen.dart';
import 'package:expensy/screens/lended_screen.dart';

import 'support/capture.dart';
import 'support/publish_ledger.dart';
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

  for (final entry in const [('en', Locale('en')), ('ar', Locale('ar'))]) {
    final tag = entry.$1;
    final locale = entry.$2;

    Future<(AppProvider, LendedPerson, LendedMoney)> seed() async {
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': tag}),
      });
      final app = await seedPublishLedger();
      final person = LendedPerson(
          id: 'p_dad', name: 'Dad', colorValue: 0xFF8B5CF6);
      await app.addLendedPerson(person);
      final record = LendedMoney(
        id: 'l1',
        personId: person.id,
        amount: 1455,
        type: 'lent',
        accountId: app.accounts.first.id,
        currency: app.settings.currency,
        date: DateTime.now().subtract(const Duration(days: 2)),
        notes: '',
      );
      await app.addLended(record);
      await app.load();
      return (app, app.personById(person.id)!, record);
    }

    // The boundary wraps the whole app, not its body: the form is a sheet on
    // the navigator's overlay, and a boundary around the page underneath would
    // photograph an empty screen.
    Widget host(AppProvider app, Widget Function(BuildContext) builder) =>
        RepaintBoundary(
          key: shotKey,
          child: ChangeNotifierProvider<AppProvider>.value(
            value: app,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: testTheme(),
              home: Scaffold(
                body: Builder(builder: (ctx) => builder(ctx)),
              ),
            ),
          ),
        );

    for (final state in const ['new', 'edit']) {
      testWidgets('the person form ($tag, $state)', (tester) async {
        await loadTestFonts();
        tester.view.physicalSize = const Size(1170, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final (app, person, _) = await seed();
        await tester.pumpWidget(host(
          app,
          (ctx) => Center(
            child: TextButton(
              onPressed: () => LendedScreen.openPersonSheet(
                ctx,
                existing: state == 'edit' ? person : null,
              ),
              child: const Text('open'),
            ),
          ),
        ));
        await settle(tester, steps: 6);
        await tester.tap(find.text('open'));
        await settle(tester, steps: 16);
        final title = state == 'edit'
            ? (tag == 'ar' ? 'تعديل الشخص' : 'Edit Person')
            : (tag == 'ar' ? 'إضافة شخص' : 'Add Person');
        await captureFrame(tester, 'person-form-$state-$tag',
            onStage: find.text(title).first);
        // The colour swatches are the card's last row and the save button is
        // pinned over the scroll, so the whole form is only in one picture
        // once the card is scrolled to its end.
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
        await settle(tester, steps: 6);
        await captureFrame(tester, 'person-form-$state-$tag-colors',
            onStage: find.text(tag == 'ar' ? 'اللون' : 'Color').first);
      });
    }

    for (final state in const ['new', 'edit']) {
      testWidgets('the debt record form ($tag, $state)', (tester) async {
        await loadTestFonts();
        tester.view.physicalSize = const Size(1170, 2400);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final (app, person, record) = await seed();
        await tester.pumpWidget(host(
          app,
          (ctx) => Center(
            child: TextButton(
              onPressed: () => LendedPersonScreen.openEntrySheet(
                ctx,
                person,
                existing: state == 'edit' ? record : null,
              ),
              child: const Text('open'),
            ),
          ),
        ));
        await settle(tester, steps: 6);
        await tester.tap(find.text('open'));
        await settle(tester, steps: 16);
        final title = state == 'edit'
            ? (tag == 'ar' ? 'تعديل السجل' : 'Edit Record')
            : (tag == 'ar' ? 'إضافة سجل' : 'Add Record');
        await captureFrame(tester, 'debt-entry-$state-$tag',
            onStage: find.text(title).first);

        // The account row is under the keypad until the card is scrolled, and
        // it is the field this round changed, so it gets its own frame.
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -430));
        await settle(tester, steps: 8);
        final account = find.text(
            tag == 'ar' ? 'الحساب (اختياري)' : 'Account (optional)');
        await captureFrame(tester, 'debt-entry-$state-$tag-account',
            onStage: account.first);
      });
    }
  }
}
