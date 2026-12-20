// A recurring payment dated in the future must appear from its first due date,
// and a stored date that carries a time of day must not move it. Both used to
// go wrong in the same place: the schedule compared a day-precision cursor
// against a timestamp, so 22 Dec 12:19 read as "after 22 Dec".
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/providers/forecast.dart';

RecurringPayment _bill({
  required DateTime start,
  DateTime? end,
  String id = 'r1',
}) =>
    RecurringPayment(
      id: id,
      name: 'Gym',
      accountId: 'acc',
      categoryId: 'sys_other',
      amount: 500,
      paymentType: 'expense',
      freqVal: 1,
      freqUnit: 'months',
      startDate: start,
      nextDate: start,
      endDate: end,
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

  test('a bill starting next month appears from its first due date', () {
    final start = DateTime(2027, 1, 5);
    final r = _bill(start: start);
    expect(recurringOccurrences(r, DateTime(2026, 12, 1), DateTime(2027, 1, 1)),
        isEmpty,
        reason: 'not before its first due date');
    expect(recurringOccurrences(r, DateTime(2027, 1, 1), DateTime(2027, 2, 1)),
        [start]);
  });

  test('a start that carries a time of day is still that day', () {
    final start = DateTime(2026, 12, 22, 12, 19, 55);
    final r = _bill(start: start);
    expect(
        recurringOccurrences(r, DateTime(2026, 12, 1), DateTime(2027, 1, 1)),
        [DateTime(2026, 12, 22)],
        reason: 'the first occurrence must not slip a month');
  });

  test('an end that carries a time of day keeps its last occurrence', () {
    final start = DateTime(2026, 12, 22, 12, 19, 55);
    final r = _bill(start: start, end: DateTime(2026, 12, 22, 12, 19, 55));
    expect(
        recurringOccurrences(r, DateTime(2026, 12, 1), DateTime(2027, 1, 1)),
        [DateTime(2026, 12, 22)]);
    expect(recurringOccurrences(r, DateTime(2027, 1, 1), DateTime(2027, 2, 1)),
        isEmpty);
  });

  test('a bill that starts next month reaches the plan and is not paid', () async {
    final app = AppProvider();
    await app.load();
    app.settings.currency = 'EGP';
    await app.addAccount(Account(
        id: 'acc',
        name: 'CIB',
        type: 'bank',
        balance: 10000,
        currency: 'EGP',
        colorValue: 0xFF1E88E5));
    final now = DateTime.now();
    final start = DateTime(now.year, now.month + 1, 5);
    await app.addRecurring(_bill(start: start));

    final plan = app.buildCashFlowPlanView(
        today: DateTime(now.year, now.month, now.day));
    final line = plan.upcoming.where((i) => i.label == 'Gym').toList();
    expect(line, isNotEmpty, reason: 'the plan has to know the bill exists');
    expect(line.first.date, start);
    expect(line.first.amount, 500);
    expect(app.transactions, isEmpty,
        reason: 'a future bill is not a payment that already happened');
  });
}
