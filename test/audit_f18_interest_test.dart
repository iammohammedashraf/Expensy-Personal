import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AppProvider provider;

  Loan mkLoan(String id,
          {String timing = 'amortized',
          double principal = 1200,
          double rate = 12}) =>
      Loan(
        id: id,
        name: id,
        principal: principal,
        currency: 'USD',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2027, 1, 1),
        interestRate: rate,
        interestTiming: timing,
      );

  LoanPayment mkPay(String id, String loanId, double amount, DateTime date) =>
      LoanPayment(
          id: id, loanId: loanId, date: date, amount: amount, currency: 'USD');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    provider.accounts = [];
    provider.categories = [];
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('F-18: skipped first installment keeps upfront interest visible',
      () async {
    final loan = mkLoan('l1', timing: 'upfront');
    // totalInterest = 1200 * 12% * 1y = 144, all due with the first payment.
    provider.loans = [loan];
    provider.loanPayments = [
      mkPay('p0', 'l1', 0, DateTime(2026, 2, 1)), // skipped installment
      mkPay('p1', 'l1', 244, DateTime(2026, 3, 1)),
    ];

    final items = provider.loanInterestItems();
    expect(items, hasLength(1));
    expect(items.single.amount, closeTo(144, 0.01));
    expect(items.single.date, DateTime(2026, 3, 1));
  });

  test('F-18: amortized interest spreads over real payments only', () async {
    final loan = mkLoan('l2', timing: 'amortized');
    provider.loans = [loan];
    provider.loanPayments = [
      mkPay('p0', 'l2', 0, DateTime(2026, 2, 1)), // skipped
      mkPay('p1', 'l2', 112, DateTime(2026, 3, 1)),
      mkPay('p2', 'l2', 112, DateTime(2026, 4, 1)),
    ];

    final items = provider.loanInterestItems();
    expect(items, hasLength(2));
    // 144 / 1344 share of each 112 payment = 12.
    for (final i in items) {
      expect(i.amount, closeTo(12, 0.01));
    }
  });

  test('F-18: deferred interest lands on the last payments', () async {
    final loan = mkLoan('l3', timing: 'deferred');
    provider.loans = [loan];
    provider.loanPayments = [
      mkPay('p1', 'l3', 100, DateTime(2026, 2, 1)),
      mkPay('p2', 'l3', 200, DateTime(2026, 3, 1)),
    ];

    final items = provider.loanInterestItems();
    // Interest only once cumulative paid passes the 1200 principal, so
    // neither of these small payments carries interest yet.
    expect(items, isEmpty);
  });

  test('F-18: Wrapped counts interest against the loans category', () async {
    final month = DateTime(2026, 3, 1);
    final loan = mkLoan('l4', timing: 'upfront');
    provider.loans = [loan];
    provider.loanPayments = [
      mkPay('p1', 'l4', 244, DateTime(2026, 3, 5)),
    ];
    provider.transactions = [];

    final data = provider.getWrappedData(month);
    expect(data.totalOutflow, greaterThan(0));
    expect(data.topCategoryId, isNotNull,
        reason: 'interest alone still yields a top category');
    expect(data.topCategoryAmount, closeTo(data.totalOutflow, 0.01));
  });
}
