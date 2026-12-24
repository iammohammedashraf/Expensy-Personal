// The turn and the pot live on the circle, and the forecast reads them from
// there. A circle with no turn must not be given one by default.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/screens/gam3ya_screen.dart';
import 'package:expensy/widgets/entry_card.dart';

Gam3ya _circle({
  String id = 'g1',
  String name = '50K Gam3ya',
  int months = 10,
  DateTime? start,
  int turn = 0,
  bool received = false,
  int monthsPaid = 0,
}) =>
    Gam3ya(
      id: id,
      name: name,
      monthlyAmount: 5000,
      durationMonths: months,
      startDate: start ?? DateTime(2026, 4, 1),
      monthsPaid: monthsPaid,
      turnMonth: turn,
      turnMonthSet: turn >= 1,
      payoutReceived: received,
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

  group('an unset turn', () {
    test('is not a position the app invents', () {
      final g = _circle();
      expect(g.hasTurn, isFalse);
      expect(g.payoutDate, isNull);
      expect(g.payoutDue(DateTime(2026, 12, 19)), isFalse);
    });

    test('keeps the forecast from assuming a pot', () async {
      final app = AppProvider();
      app.gam3yas = [_circle()];
      // No turn month: the circle is left out of the forecast altogether, and
      // named as left out rather than counted as a payout of zero.
      expect(app.leftOutNoTurn(today: DateTime(2026, 12, 19)), ['50K Gam3ya']);
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), isEmpty);
      final plan = app.buildCashFlowPlanView(today: DateTime(2026, 12, 19));
      expect(plan.leftOutNoTurn, ['50K Gam3ya']);
      expect(plan.assumedNoPayout, isEmpty);
      expect(plan.upcoming.where((i) => i.isIncome), isEmpty);
      expect(
        app.plannedExtras(today: DateTime(2026, 12, 19)).where(
            (e) => e.label == '50K Gam3ya'),
        isEmpty,
        reason: 'its instalments are left out too',
      );
    });

    test('a set turn puts the pot back in the plan', () async {
      final app = AppProvider();
      // Turn 3 of a circle that started on 1 November: the pot is due 1 Jan.
      app.gam3yas = [_circle(turn: 3, start: DateTime(2026, 11, 1))];
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), isEmpty);
      final extras = app.plannedExtras(today: DateTime(2026, 12, 19));
      final pots = extras.where((e) => e.isIncome).toList();
      expect(pots.single.amount, 50000);
      expect(pots.single.date, DateTime(2027, 1, 1));
    });

    test('a turn already past without the pot is still named', () async {
      final app = AppProvider();
      app.gam3yas = [_circle(turn: 3, start: DateTime(2026, 4, 1))];
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), ['50K Gam3ya']);
    });
  });

  group('a turn the data already points at', () {
    test('comes from the day the pot was recorded', () {
      final g = _circle(start: DateTime(2026, 4, 1), months: 10);
      // Pot recorded on the fourth period's due date.
      expect(g.derivedTurnMonth(DateTime(2026, 7, 1)), 4);
      // A pot that arrived between two periods belongs to the next one.
      expect(g.derivedTurnMonth(DateTime(2026, 7, 15)), 5);
      // Nothing recorded, nothing derived.
      expect(g.derivedTurnMonth(null), isNull);
    });

    test('is shown but not written over the field he can set', () async {
      final app = AppProvider();
      final g = _circle(start: DateTime(2026, 4, 1), months: 10);
      await app.addGam3ya(g);
      await app.addAccount(Account(
        id: 'acc',
        name: 'CIB',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5,
      ));
      await app.addCategory(AppCategory(
        id: 'cat',
        name: 'Circle',
        type: 'income',
        colorValue: 0xFF2E7D32,
      ));
      await app.receiveGam3yaPayout(
        app.gam3yas.first,
        accountId: 'acc',
        date: DateTime(2026, 7, 1),
        amount: 50000,
      );
      final fresh = app.gam3yas.first;
      expect(fresh.turnMonth, 0, reason: 'the field stays empty for him');
      expect(app.derivedGam3yaTurn(fresh), 4);
      expect(fresh.payoutReceived, isTrue);
      // Received, so the forecast neither counts it again nor assumes it away.
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), isEmpty);
      expect(
        app.plannedExtras(today: DateTime(2026, 12, 19)).where((e) => e.isIncome),
        isEmpty,
      );
    });
  });

  group('the flag that tells a chosen turn from the old default', () {
    // A row written before build 74: it has a turn_month, but no
    // turn_month_set, because the column did not exist yet.
    Future<void> insertOldRow({String id = 'old1', int turn = 1}) async {
      await db.customStatement(
        'INSERT INTO gam3yas (id, name, monthly_amount, duration_months, '
        'start_date, months_paid, turn_month, currency, payout_received, '
        'notes, created_at, member_count) '
        'VALUES (?, ?, ?, ?, ?, 0, ?, ?, 0, ?, ?, 10)',
        [
          id,
          'Old circle',
          5000.0,
          10,
          DateTime(2026, 4, 1).toIso8601String(),
          turn,
          'EGP',
          '',
          DateTime(2026, 4, 1).toIso8601String(),
        ],
      );
    }

    test('an old row that says month 1 reads as unset', () async {
      await insertOldRow();
      final g = (await db.getGam3yas()).single;
      expect(g.turnMonth, 1, reason: 'the stored number is left alone');
      expect(g.turnMonthSet, isFalse);
      expect(g.hasTurn, isFalse, reason: 'a default is not a position');
      expect(g.payoutDate, isNull);

      final app = AppProvider();
      app.gam3yas = [g];
      expect(app.leftOutNoTurn(today: DateTime(2026, 12, 19)), ['Old circle']);
      expect(
        app.buildCashFlowPlanView(today: DateTime(2026, 12, 19)).leftOutNoTurn,
        ['Old circle'],
      );
    });

    test('month 1 sticks once the field is set', () async {
      final g = Gam3ya(
        id: 'm1',
        name: 'Month one',
        monthlyAmount: 5000,
        durationMonths: 10,
        startDate: DateTime(2027, 1, 1),
        turnMonth: 1,
        turnMonthSet: true,
      );
      await db.insertGam3ya(g);
      final fresh = (await db.getGam3yas()).single;
      expect(fresh.hasTurn, isTrue);
      expect(fresh.payoutDate, DateTime(2027, 1, 1));

      final app = AppProvider();
      app.gam3yas = [fresh];
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), isEmpty);
      final pots = app
          .plannedExtras(today: DateTime(2026, 12, 19))
          .where((e) => e.isIncome)
          .toList();
      expect(pots.single.date, DateTime(2027, 1, 1));
    });

    testWidgets('the editor writes the flag, month 1 included', (tester) async {
      await insertOldRow(id: 'edit', turn: 1);
      final app = AppProvider();
      await app.load();
      app.gam3yas = await db.getGam3yas();
      expect(app.gam3yas.single.hasTurn, isFalse);

      await tester.pumpWidget(ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Gam3yaScreen(),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('gam3yaSheetTurn'));
      expect(field, findsOneWidget);
      // The card draws the row; the field lives on the row's own sheet.
      expect(
        tester
            .widget<EntryTextRow>(find.ancestor(
                of: field, matching: find.byType(EntryTextRow)))
            .controller
            .text,
        '',
        reason: 'an old default is not shown as a turn he chose',
      );
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('emberTextField')), '1');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // The card saves with its own pinned button.
      final save = find.byKey(const Key('gam3yaSave'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = (await db.getGam3yas()).single;
      expect(saved.turnMonth, 1);
      expect(saved.turnMonthSet, isTrue);
      expect(saved.hasTurn, isTrue);
      expect(saved.payoutDate, DateTime(2026, 4, 1));
    });

    test('an upgrade from schema 38 adds the flag and trusts nothing it did not set',
        () async {
      final dir = await Directory.systemTemp.createTemp('gam3ya-mig');
      final file = File('${dir.path}/expensy.db');
      // The pre-39 table, taken from the current one so the two cannot drift.
      final current = await db
          .customSelect(
              "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'gam3yas'")
          .getSingle();
      // Cut the column out of the CREATE statement, whatever its formatting.
      final sql = current.data['sql'] as String;
      final at = sql.indexOf('turn_month_set');
      expect(at, greaterThan(0));
      final from = sql.lastIndexOf(',', at);
      var to = sql.indexOf(',', at);
      if (to == -1) to = sql.indexOf(')', at);
      final oldSql = sql.substring(0, from) + sql.substring(to);
      expect(oldSql.contains('turn_month_set'), isFalse);

      final raw = sqlite.sqlite3.open(file.path);
      raw.execute(oldSql);
      raw.execute(
          "INSERT INTO gam3yas (id, name, monthly_amount, duration_months, "
          "start_date, created_at) VALUES ('old', 'Old circle', 5000, 10, "
          "'2026-04-01T00:00:00.000', '2026-04-01T00:00:00.000')");
      raw.execute('PRAGMA user_version = 38');
      raw.dispose();

      final upgraded = AppDatabase(NativeDatabase(file));
      addTearDown(() async {
        await upgraded.close();
        await dir.delete(recursive: true);
      });

      final cols = await upgraded.customSelect('PRAGMA table_info(gam3yas)').get();
      expect(cols.map((c) => c.data['name']), contains('turn_month_set'));

      final row = (await upgraded.getGam3yas()).single;
      expect(row.turnMonth, 1);
      expect(row.hasTurn, isFalse, reason: 'the upgrade must not invent a turn');

      await upgraded
          .updateGam3ya(row.copyWith(turnMonth: 1, turnMonthSet: true));
      final chosen = (await upgraded.getGam3yas()).single;
      expect(chosen.hasTurn, isTrue);
      expect(chosen.payoutDate, DateTime(2026, 4, 1));
    });
  });
}
