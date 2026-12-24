// Pass 5: open-balance debts.
// (setup copied from pass 4)
// neutral flows, Gam3ya payout/skip/edit, Fawry+ grouping, auto categories.
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expensy/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
    provider = AppProvider();
    await provider.addAccount(Account(
        id: 'acc-1', name: 'CIB', type: 'bank', balance: 10000, colorValue: 0xFF2A9D8F));
  });
  tearDown(() async {
    provider.dispose();
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('currency suffix, grouping and decimals', () {
    // The one amount builder, spelled out. Three isolates, and each has a job:
    // the outer one makes the whole amount a single left-to-right object, so
    // the direction of the page cannot reorder it; the figure has its own so
    // the sign stays attached to its digits; the unit has its own so an Arabic
    // unit keeps its own direction. A no-break space joins them, so a narrow
    // line wraps before or after the amount and never between the number and
    // its currency.
    //
    // Which of the two comes first is the language's rule, not a constant:
    // English reads figure then unit, Arabic reads unit then figure, which
    // puts the unit on the left of the digits where an Arabic reader expects
    // it. The sign is U+2212, the app's one minus.
    expect(formatAmount(123, 'EGP'),
        '\u2066\u2066123.00\u2069\u00A0\u2066EGP\u2069\u2069');
    expect(formatAmount(-1234.56, 'EGP'),
        '\u2066\u2066\u22121,234.56\u2069\u00A0\u2066EGP\u2069\u2069');
  });

  test('pending gam3ya is not net worth', () async {
    final before = provider.totalWealthAssets;
    provider.gam3yas = [Gam3ya(id: 'gp', name: 'Pending', monthlyAmount: 100,
      durationMonths: 10, startDate: DateTime(2026, 1, 1), monthsPaid: 2,
      turnMonth: 5, currency: 'EGP')];
    expect(provider.totalWealthAssets, before);
  });

  test('overpaying a borrowed debt flips the extra to a lent balance', () async {
    await provider.addLendedPerson(
        LendedPerson(id: 'p1', name: 'Dad', colorValue: 0xFF2A9D8F));
    final b = LendedMoney(
        id: 'b1',
        personId: 'p1',
        amount: 100,
        type: 'borrowed',
        accountId: 'acc-1',
        date: DateTime(2026, 11, 1),
        currency: 'EGP');
    await provider.addLended(b);
    expect(provider.accountById('acc-1')!.balance, 10100);
    await provider.recordLendedPayment(provider.lended.first, 150);
    final entries = provider.lendedFor('p1');
    expect(entries.length, 2);
    final orig = entries.firstWhere((e) => e.id == 'b1');
    expect(orig.isSettled, true);
    final flipped = entries.firstWhere((e) => e.id != 'b1');
    expect(flipped.type, 'lent');
    expect(flipped.amount, 50);
    expect(provider.accountById('acc-1')!.balance, 9950);
    expect(provider.personBalance('p1'), 50);
  });

  test('mark payout received only: no transaction, balance untouched', () async {
    final g = Gam3ya(id: 'gr', name: 'Circle', monthlyAmount: 100,
        durationMonths: 10, startDate: DateTime(2026, 1, 1), turnMonth: 2,
        currency: 'EGP');
    await provider.addGam3ya(g);
    final txBefore = provider.transactions.length;
    await provider.markGam3yaPayoutReceivedOnly(
        provider.gam3yas.firstWhere((x) => x.id == 'gr'));
    expect(provider.gam3yas.firstWhere((x) => x.id == 'gr').payoutReceived, true);
    expect(provider.transactions.length, txBefore);
    expect(provider.accountById('acc-1')!.balance, 10000);
  });

  test('variable-amount recurring: paid with the confirmed amount, stays variable',
      () async {
    final r = RecurringPayment(
        id: 'rv',
        name: 'Electricity',
        accountId: 'acc-1',
        categoryId: 'cw_bills',
        amount: 0,
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 11, 1),
        nextDate: DateTime(2026, 11, 1));
    await provider.addRecurring(r);
    final stored = provider.recurring.firstWhere((x) => x.id == 'rv');
    // No amount, no payment.
    await provider.markRecurringPaid(stored);
    expect(provider.accountById('acc-1')!.balance, 10000);
    await provider.markRecurringPaid(stored,
        paidAt: DateTime(2026, 11, 2), amount: 350.5);
    expect(provider.accountById('acc-1')!.balance, closeTo(10000 - 350.5, 0.001));
    expect(provider.recurring.firstWhere((x) => x.id == 'rv').amount, 0);
  });

  test('deleting an instalment plan can also remove its posted payments',
      () async {
    final r = RecurringPayment(
        id: 'ri',
        name: 'Phone',
        accountId: 'acc-1',
        categoryId: 'cw_general_misc',
        amount: 54,
        recurringType: 'installment',
        freqVal: 1,
        freqUnit: 'months',
        startDate: DateTime(2026, 11, 1),
        nextDate: DateTime(2026, 11, 1),
        endDate: DateTime(2027, 4, 1));
    await provider.addRecurring(r);
    final stored = provider.recurring.firstWhere((x) => x.id == 'ri');
    final before = provider.accountById('acc-1')!.balance;
    await provider.markRecurringPaid(stored, paidAt: DateTime(2026, 11, 2));
    expect(provider.accountById('acc-1')!.balance, closeTo(before - 54, 0.001));
    final removed = await provider.deleteRecurringWithPayments('ri');
    expect(removed, 1);
    expect(provider.accountById('acc-1')!.balance, closeTo(before, 0.001));
    expect(provider.recurring.any((x) => x.id == 'ri'), isFalse);
  });
}
