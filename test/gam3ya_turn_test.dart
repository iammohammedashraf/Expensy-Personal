// The turn and the pot live on the circle, and the forecast reads them from
// there. A circle with no turn must not be given one by default.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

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
      expect(app.payoutGaps(today: DateTime(2026, 12, 19)), ['50K Gam3ya']);
      final plan = app.buildCashFlowPlanView(today: DateTime(2026, 12, 19));
      expect(plan.assumedNoPayout, ['50K Gam3ya']);
      expect(plan.upcoming.where((i) => i.isIncome), isEmpty);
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
}
