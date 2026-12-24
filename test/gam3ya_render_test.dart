// Draws the Gam3ya list and one circle's detail in both languages, with one
// circle whose turn month is set and one whose turn month is not: the unset
// case has to read as a circle that does not know yet, not as month zero.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:expensy/widgets/payment_sheets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/widgets/app_numeric_keypad.dart';
import 'package:expensy/widgets/entry_card.dart';
import 'package:expensy/screens/gam3ya_detail_screen.dart';
import 'package:expensy/theme/app_theme.dart';
import 'package:expensy/utils/service_localizations.dart';
import 'package:expensy/utils/numerals.dart';

import 'support/capture.dart';
import 'support/test_theme.dart';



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
  // A circle with a turn he chose.
  await app.addGam3ya(Gam3ya(
    id: 'gam_set',
    name: 'Family circle',
    monthlyAmount: 2000,
    durationMonths: 10,
    startDate: DateTime(2026, 3, 1),
    monthsPaid: 3,
    turnMonth: 5,
    turnMonthSet: true,
    accountId: 'acc_cib',
    currency: 'EGP',
    memberCount: 10,
  ));
  // A circle whose turn was never set: turnMonth carries the old default 1
  // with the flag off, and the card must not read that as month one.
  await app.addGam3ya(Gam3ya(
    id: 'gam_unset',
    name: 'Work circle',
    monthlyAmount: 1500,
    durationMonths: 12,
    startDate: DateTime(2026, 6, 1),
    monthsPaid: 2,
    accountId: 'acc_cib',
    currency: 'EGP',
  ));
  await app.load();
  app.settings.currency = 'EGP';
  app.settings.appFont = 'inter';
  return app;
}

Widget _app(AppProvider app, Widget child, Locale locale) => RepaintBoundary(
      key: shotKey,
      child: ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          theme: testTheme(),
          home: child,
        ),
      ),
    );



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

  testWidgets('An early August payment leaves June open in all three controls',
      (tester) async {
    await initializeDateFormatting('en');
    final app = AppProvider();
    await app.load();
    final year = DateTime.now().year - 1;
    final circle = Gam3ya(
      id: 'gap',
      name: 'Family circle',
      monthlyAmount: 2000,
      durationMonths: 10,
      startDate: DateTime(year, 3, 1),
      monthsPaid: 3,
    );
    await app.addGam3ya(circle);
    final earlyPayment = Gam3yaPaymentRecord(
      id: 'august',
      gam3yaId: circle.id,
      monthIndex: 5,
      date: DateTime(year, 5, 28),
      amount: 2000,
    );
    await db.insertGam3yaPayment(earlyPayment);
    await app.load();
    ServiceLocalizations.setLanguageCode('en');
    // The provider re-applies the saved language when it loads, so the
    // language goes where the app reads it, not only into the setter.
    SharedPreferences.setMockInitialValues({
      'settings': jsonEncode({'languageCode': 'en'}),
    });
    await tester
        .pumpWidget(_app(app, const Gam3yaScreen(), const Locale('en')));
    await settle(tester);
    final l10n =
        AppLocalizations.of(tester.element(find.byType(Gam3yaScreen)))!;
    final firstOpen = DateTime(year, 6, 1);
    final date = AppDate('d MMM yyyy').format(firstOpen);
    expect(app.gam3yaNextDueDate(circle), firstOpen);
    await tester.tap(find.text('${l10n.gam3ya_filterDue} · 1'));
    await settle(tester);
    expect(find.text(l10n.gam3ya_overdueLine(6, '6', date)), findsOneWidget);
    expect(find.text(l10n.gam3ya_nextDueLine(date, formatAmount(2000, 'EGP'))),
        findsOneWidget);
    final markPaid = find.byKey(const Key('gam3yaCardPaygap'));
    await tester.ensureVisible(markPaid);
    await settle(tester);
    await tester.tap(markPaid);
    await settle(tester);
    final preset =
        tester.widget<DateTimeFields>(find.byType(DateTimeFields)).value;
    expect(DateUtils.dateOnly(preset), firstOpen);
    // Do not submit the shortcut. The recorded payment is still August.
    expect((await db.getGam3yaPayments()).single.monthIndex, 5);
  });

  test('Future paid periods do not reduce an already open period', () {
    final app = AppProvider();
    addTearDown(app.dispose);
    final circle = Gam3ya(
      id: 'future',
      name: 'Circle',
      monthlyAmount: 2000,
      durationMonths: 10,
      startDate: DateTime(2026, 3, 1),
      monthsPaid: 3,
    );
    app.gam3yaPayments = [
      Gam3yaPaymentRecord(
        id: 'august',
        gam3yaId: circle.id,
        monthIndex: 5,
        date: DateTime(2026, 5, 28),
        amount: 2000,
      )
    ];
    final overdue = gam3yaOverdue(circle, app, DateTime(2026, 6, 20));
    expect(overdue, (count: 1, oldest: DateTime(2026, 6, 1)));
    app.gam3yaPayments.add(Gam3yaPaymentRecord(
      id: 'skip-july',
      gam3yaId: circle.id,
      monthIndex: 4,
      date: DateTime(2026, 7, 1),
      amount: 0,
    ));
    expect(gam3yaOverdue(circle, app, DateTime(2026, 9, 20)),
        (count: 2, oldest: DateTime(2026, 6, 1)));
  });

  for (final entry
      in {'en': const Locale('en'), 'ar': const Locale('ar')}.entries) {
    testWidgets('Gam3ya list, one turn set and one not (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      Numerals.setLanguageCode(entry.key);
      await tester.pumpWidget(_app(app, const Gam3yaScreen(), entry.value));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-list-${entry.key}');
      // The final card and its unset turn must stay inside the FAB-free viewport.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await settle(tester);
      final l10n = AppLocalizations.of(tester.element(find.byType(Gam3yaScreen)))!;
      final unset = find.text(l10n.gam3ya_turnNotSet);
      expect(unset.hitTestable(), findsOneWidget);
      expect(tester.getRect(unset).bottom,
          lessThan(tester.getRect(find.byType(FloatingActionButton)).top));
      await captureFrame(tester, 'gam3ya-list-end-${entry.key}');
    });

    testWidgets('Gam3ya add sheet with the keyboard up (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      Numerals.setLanguageCode(entry.key);
      await tester.pumpWidget(_app(app, const Gam3yaScreen(), entry.value));
      await settle(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await settle(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
      await settle(tester);
      expect(find.byType(EntryCard), findsOneWidget);
      await captureFrame(tester, 'gam3ya-sheet-${entry.key}',
          onStage: find.byType(EntryCard));

      final l10n = AppLocalizations.of(tester.element(find.byType(EntryCard)))!;
      await tester.tap(find.byKey(const Key('gam3yaSave')));
      await settle(tester);
      expect(find.text(l10n.error_required), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('gam3yaName')));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-sheet-invalid-${entry.key}',
          onStage: find.byType(EntryCard));

      // The card types the amount on its own keypad, not the system keyboard,
      // so the keyboard comes back down before the typing.
      tester.view.resetViewInsets();
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('gam3yaMonthly')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('gam3yaMonthly')));
      await settle(tester);
      final pad = find.byType(AppNumericKeypad);
      // The keypad draws its digits in the interface's numerals, so the taps
      // are made with the same ones the card shows.
      for (final digit in ['2', '0', '0', '0']) {
        await tester.tap(
            find.descendant(of: pad, matching: find.text(Numerals.digits(digit))).first);
        await settle(tester, steps: 2);
      }
      await tester.tap(find.byKey(const Key('gam3yaMonths')));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('emberTextField')), '11');
      await tester.tap(find.text(
          MaterialLocalizations.of(tester.element(find.byType(EntryCard)))
              .okButtonLabel));
      await settle(tester);
      expect(
          tester
              .widget<EntryAmountHero>(find.byKey(const Key('gam3yaMonthly')))
              .controller
              .text,
          isNot(''),
          reason: 'the keypad typed into the hero');
      expect(find.textContaining(formatAmount(22000, 'EGP')), findsOneWidget,
          reason: 'the total rides in the hero as the amount times the months');
      final today = DateTime.now();
      final last = DateTime(today.year, today.month + 11, 0).day;
      final expected = DateTime(
          today.year, today.month + 10, today.day > last ? last : today.day);
      expect(
          find.text(AppDate('d MMM yyyy').format(expected)), findsOneWidget,
          reason: 'the end date follows the months');
      await captureFrame(tester, 'gam3ya-sheet-filled-${entry.key}',
          onStage: find.byType(EntryCard));

      FocusManager.instance.primaryFocus?.unfocus();
      tester.view.resetViewInsets();
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('gam3yaStart')));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-sheet-dates-${entry.key}',
          onStage: find.byType(EntryCard));
    });

    testWidgets('Gam3ya populated sheet without keyboard (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      Numerals.setLanguageCode(entry.key);
      await tester.pumpWidget(_app(app, const Gam3yaScreen(), entry.value));
      await settle(tester);
      final existing = Gam3ya(
        id: 'render_form',
        name: 'Family circle',
        monthlyAmount: 2000,
        durationMonths: 11,
        startDate: DateTime(2026, 12, 20),
      );
      openGam3yaSheet(tester.element(find.byType(Gam3yaScreen)), existing);
      await settle(tester);
      expect(
          tester
              .widget<EntryTextRow>(find.ancestor(
                  of: find.byKey(const Key('gam3yaMonths')),
                  matching: find.byType(EntryTextRow)))
              .controller
              .text,
          '11');
      expect(
          find.text(AppDate('d MMM yyyy').format(DateTime(2027, 10, 20))),
          findsOneWidget);
      await captureFrame(tester, 'gam3ya-sheet-filled-${entry.key}',
          onStage: find.byType(EntryCard));

      // The keyboard covers the lower half; the card scrolls and the pinned
      // Save stays above it.
      addTearDown(tester.view.resetViewInsets);
      tester.view.padding = const FakeViewPadding(top: 72);
      tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('gam3yaName')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('gam3yaName')));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-sheet-filled-keyboard-${entry.key}',
          onStage: find.byType(EntryCard));
      await tester.tap(find.text(
          MaterialLocalizations.of(tester.element(find.byType(EntryCard)))
              .okButtonLabel));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('gam3yaStart')));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-sheet-filled-dates-${entry.key}',
          onStage: find.byType(EntryCard));
    });

    testWidgets('Gam3ya empty state (${entry.key})', (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // A first run with nothing in it: the screen has to say what it is for
      // and offer the one action, not sit blank behind a filter row.
      final app = AppProvider();
      await app.load();
      app.settings.currency = 'EGP';
      app.settings.appFont = 'inter';
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      Numerals.setLanguageCode(entry.key);
      await tester.pumpWidget(_app(app, const Gam3yaScreen(), entry.value));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-empty-${entry.key}');
    });

    testWidgets('Gam3ya detail of the unset circle (${entry.key})',
        (tester) async {
      await loadTestFonts();
      await initializeDateFormatting(entry.key);
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final app = await _seed();
      ServiceLocalizations.setLanguageCode(entry.key);
      // The provider re-applies the saved language when it loads, so the
      // language goes where the app reads it, not only into the setter.
      SharedPreferences.setMockInitialValues({
        'settings': jsonEncode({'languageCode': entry.key}),
      });
      Numerals.setLanguageCode(entry.key);
      await tester.pumpWidget(_app(
          app, const Gam3yaDetailScreen(gam3yaId: 'gam_unset'), entry.value));
      await settle(tester);
      await captureFrame(tester, 'gam3ya-detail-${entry.key}');
    });
  }
}
