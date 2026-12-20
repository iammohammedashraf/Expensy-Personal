// Debts and loans carry a time as well as a date (1.10.3). No schema change:
// the stored text was already a full timestamp. Old records saved at exactly
// midnight count as "no time recorded" and show no time.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/database/db_helper.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/lended_person_screen.dart';
import 'package:expensy/screens/transactions_screen.dart';
import 'package:expensy/utils/record_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('record time helpers', () {
    test('midnight means no time recorded', () {
      expect(hasRecordedTime(DateTime(2026, 12, 1)), isFalse);
      expect(recordedTimeLabel(DateTime(2026, 12, 1)), isNull);
      expect(hasRecordedTime(DateTime(2026, 12, 1, 0, 1)), isTrue);
      expect(recordedTimeLabel(DateTime(2026, 12, 1, 21, 41)), '9:41 PM');
      expect(dateWithOptionalTime(DateTime(2026, 12, 1)), '1 Dec 2026');
      expect(dateWithOptionalTime(DateTime(2026, 12, 1, 9, 5)),
          '1 Dec 2026 · 9:05 AM');
    });
    test('picking a date keeps the time, picking a time keeps the date', () {
      final prev = DateTime(2026, 12, 1, 21, 41);
      expect(keepTimeOfDay(DateTime(2026, 11, 3), prev),
          DateTime(2026, 11, 3, 21, 41));
      expect(withPickedTime(prev, const TimeOfDay(hour: 8, minute: 15)),
          DateTime(2026, 12, 1, 8, 15));
    });
  });

  group('with the app', () {
    late AppDatabase db;
    late AppProvider app;
    final person = LendedPerson(id: 'p1', name: 'Mom', colorValue: 0xFF2A9D8F);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      AppDatabase.setInstanceForTesting(db);
      app = AppProvider();
      await app.addAccount(Account(
          id: 'a1', name: 'CIB', type: 'bank', balance: 5000,
          colorValue: 0xFF1565C0));
      await app.addLendedPerson(person);
    });
    tearDown(() async {
      app.dispose();
      await db.close();
      AppDatabase.setInstanceForTesting(null);
    });

    Widget host(Widget child) => ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: child,
          ),
        );

    test('the time survives a save and reload, backups keep the full stamp',
        () async {
      await app.addLended(LendedMoney(
          id: 'l1', personId: 'p1', amount: 100, type: 'lent',
          accountId: 'a1', date: DateTime(2026, 12, 1, 21, 41)));
      final rows = await DBHelper.getLended();
      expect(rows.single.date, DateTime(2026, 12, 1, 21, 41));
      expect(rows.single.toMap()['date'], '2026-12-01T21:41:00.000');
    });

    test('a loan keeps its start time', () async {
      await app.addLoan(Loan(
          id: 'ln1', name: 'Car', principal: 1000, currency: 'EGP',
          startDate: DateTime(2026, 12, 1, 14, 30),
          endDate: DateTime(2027, 12, 1), accountId: 'a1',
          transferAccountId: 'a1'));
      expect(app.loans.single.startDate, DateTime(2026, 12, 1, 14, 30));
      final stored = (await DBHelper.getLoans()).single;
      expect(stored.startDate, DateTime(2026, 12, 1, 14, 30));
    });

    testWidgets('edit form shows the saved time',
        (tester) async {
      await tester.runAsync(() async {
        await app.addLended(LendedMoney(
            id: 'l1', personId: 'p1', amount: 100, type: 'lent',
            accountId: 'a1', date: DateTime(2026, 12, 1, 21, 41)));
      });
      await tester.pumpWidget(host(LendedPersonScreen(person: person)));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('1 Dec 2026 · 9:41 PM'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      final chip = find.byKey(const Key('lendedTime'));
      expect(chip, findsOneWidget);
      expect(find.descendant(of: chip, matching: find.text('9:41 PM')),
          findsOneWidget);
    });

    testWidgets('an old midnight record offers Add time in the edit form',
        (tester) async {
      await tester.runAsync(() async {
        await app.addLended(LendedMoney(
            id: 'l2', personId: 'p1', amount: 100, type: 'lent',
            accountId: 'a1', date: DateTime(2026, 11, 2)));
      });
      await tester.pumpWidget(host(LendedPersonScreen(person: person)));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: find.byKey(const Key('lendedTime')),
              matching: find.text('Add time')),
          findsOneWidget);
    });

    testWidgets('an old midnight record shows no time in the ledger',
        (tester) async {
      await tester.runAsync(() async {
        await app.addLended(LendedMoney(
            id: 'old', personId: 'p1', amount: 50, type: 'borrowed',
            accountId: 'a1', date: DateTime(2026, 11, 2)));
        await app.addLended(LendedMoney(
            id: 'new', personId: 'p1', amount: 70, type: 'lent',
            accountId: 'a1', date: DateTime(2026, 11, 3, 18, 20)));
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();
      // The date is the day card's, the time is the row's.
      expect(find.textContaining('6:20 PM'), findsOneWidget);
      expect(find.text('2 November 2026'), findsOneWidget);
      expect(find.text('3 November 2026'), findsOneWidget);
      expect(find.textContaining('12:00 AM'), findsNothing);
    });

    testWidgets('a loan with a start time shows it in the ledger',
        (tester) async {
      await tester.runAsync(() async {
        await app.addLoan(Loan(
            id: 'ln1', name: 'Car', principal: 1000, currency: 'EGP',
            startDate: DateTime(2026, 12, 1, 14, 30),
            endDate: DateTime(2027, 12, 1), accountId: 'a1',
            transferAccountId: 'a1'));
      });
      await tester.pumpWidget(host(const TransactionsScreen()));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('2:30 PM'), findsOneWidget);
      expect(find.text('1 December 2026'), findsOneWidget);
    });
  });
}
