// lib/database/tables.dart
import 'package:drift/drift.dart';

@DataClassName('AccountEntry')
class Accounts extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  TextColumn get type => text().named('type')();
  RealColumn get balance => real().named('balance')();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  IntColumn get colorValue => integer().named('color_value')();
  IntColumn get excludeFromTotal => integer().named('exclude_from_total').withDefault(const Constant(0))();
  TextColumn get createdAt => text().named('created_at')();
  IntColumn get goldKarat => integer().named('gold_karat').nullable()();
  RealColumn get goldGrams => real().named('gold_grams').nullable()();
  TextColumn get cardHolderName => text().named('card_holder_name').nullable()();
  TextColumn get cardNumberLast4 => text().named('card_number_last4').nullable()();
  TextColumn get cardExpiry => text().named('card_expiry').nullable()();
  IntColumn get statementDay => integer().named('statement_day').nullable()();
  IntColumn get dueDay => integer().named('due_day').nullable()();
  RealColumn get creditLimit => real().named('credit_limit').nullable()();
  RealColumn get minPaymentAmount => real().named('min_payment_amount').nullable()();
  RealColumn get minPaymentPercent => real().named('min_payment_percent').nullable()();
  IntColumn get creditReminderEnabled => integer().named('credit_reminder_enabled').withDefault(const Constant(0))();
  TextColumn get creditReminderTime => text().named('credit_reminder_time').nullable().withDefault(const Constant('09:00'))();
  IntColumn get creditEarlyReminderEnabled => integer().named('credit_early_reminder_enabled').nullable().withDefault(const Constant(0))();
  TextColumn get linkedAccountId => text().named('linked_account_id').nullable()();
  IntColumn get orderIndex => integer().named('order_index').nullable().withDefault(const Constant(0))();
  IntColumn get excludeFromBankTotal => integer().named('exclude_from_bank_total').withDefault(const Constant(0))();
  IntColumn get setAside => integer().named('set_aside').withDefault(const Constant(0))();
  IntColumn get dontLinkToCard => integer().named('dont_link_to_card').withDefault(const Constant(0))();
  TextColumn get walletPhone => text().named('wallet_phone').nullable()();
  RealColumn get savingsTarget => real().named('savings_target').nullable()();
  RealColumn get savingsYield => real().named('savings_yield').nullable()();
  TextColumn get savingsLockUntil => text().named('savings_lock_until').nullable()();

  /// The statement figure and the statement it belongs to, with where the
  /// figure came from: 'bank' (a message he accepted), 'typed' (his own
  /// number) or 'calculated' (the app's arithmetic). One slot, one row on the
  /// card page, and the source always visible beside it.
  RealColumn get statementAmount => real().named('statement_amount').nullable()();
  TextColumn get statementAmountDate => text().named('statement_amount_date').nullable()();
  TextColumn get statementAmountSource => text().named('statement_amount_source').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryEntry')
class Categories extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  TextColumn get type => text().named('type')();
  TextColumn get nameAr => text().named('name_ar').withDefault(const Constant(''))();
  IntColumn get colorValue => integer().named('color_value')();
  IntColumn get iconCodePoint => integer().named('icon_code_point').withDefault(const Constant(0))();
  IntColumn get orderIndex => integer().named('order_index').withDefault(const Constant(0))();
  TextColumn get parentId => text().named('parent_id').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionEntry')
class Transactions extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get type => text().named('type')();
  RealColumn get amount => real().named('amount')();
  TextColumn get description => text().named('description')();
  TextColumn get accountId => text().named('account_id')();
  TextColumn get categoryId => text().named('category_id')();
  TextColumn get date => text().named('date')();
  TextColumn get note => text().named('note').withDefault(const Constant(''))();
  TextColumn get currency => text().named('currency').withDefault(const Constant(''))();
  TextColumn get transferGroupId => text().named('transfer_group_id').nullable()();
  TextColumn get paidViaAccountId => text().named('paid_via_account_id').nullable()();
  TextColumn get certificateId => text().named('certificate_id').nullable()();
  TextColumn get feeGroupId => text().named('fee_group_id').nullable()();

  /// The recurring plan a payment came from. A payment the app writes for a
  /// plan used to say "<plan name> (recurring)" in [description]; the suffix
  /// is gone from the stored text and the link lives here instead, so the row
  /// can draw a chip from the record rather than parse a string.
  TextColumn get recurringId => text().named('recurring_id').nullable()();

  /// False until the entry is paid. A future-dated entry starts unsettled, and
  /// its Pay button stays wherever it sits - the card, today, or a past day -
  /// until it is paid. Paying is what settles it, not the calendar.
  BoolColumn get settled =>
      boolean().named('settled').withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecurringPaymentEntry')
class RecurringPayments extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  TextColumn get accountId => text().named('account_id')();
  TextColumn get categoryId => text().named('category_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get paymentType => text().named('payment_type').withDefault(const Constant('expense'))();
  IntColumn get freqVal => integer().named('freq_val').withDefault(const Constant(1))();
  TextColumn get freqUnit => text().named('freq_unit').withDefault(const Constant('months'))();
  TextColumn get startDate => text().named('start_date')();
  TextColumn get nextDate => text().named('next_date')();
  TextColumn get endDate => text().named('end_date').nullable()();
  IntColumn get paidPayments => integer().named('paid_payments').withDefault(const Constant(0))();
  IntColumn get reminderEnabled => integer().named('reminder_enabled').withDefault(const Constant(0))();
  TextColumn get reminderTime => text().named('reminder_time').withDefault(const Constant('09:00'))();
  IntColumn get earlyReminderEnabled => integer().named('early_reminder_enabled').withDefault(const Constant(0))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get recurringType => text().named('recurring_type').withDefault(const Constant('subscription'))();
  IntColumn get autoPayEnabled => integer().named('auto_pay_enabled').withDefault(const Constant(0))();
  TextColumn get autoPayTime => text().named('auto_pay_time').withDefault(const Constant('09:00'))();
  TextColumn get toAccountId => text().named('to_account_id').nullable()();
  RealColumn get toAmount => real().named('to_amount').nullable()();

  /// The instalment plan's interest: 'percent' of what is financed, or
  /// 'amount' financed and spread the same way. Null on every plan written
  /// before the plan kept its interest.
  TextColumn get interestType => text().named('interest_type').nullable()();
  RealColumn get interestValue => real().named('interest_value').nullable()();

  /// The extra fee charged today from an account, and the advance fees paid
  /// today with the down payment. Null on every plan written before the plan
  /// kept its charges.
  RealColumn get extraFeeAmount => real().named('extra_fee_amount').nullable()();
  RealColumn get advanceFeeAmount =>
      real().named('advance_fee_amount').nullable()();

  /// What the plan cost, so reopening it shows the price it was entered with
  /// rather than a zero in the amount hero. Null on plans written before the
  /// plan kept its price.
  RealColumn get price => real().named('price').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WishlistEntry')
class Wishlist extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get targetPrice => real().named('target_price')();
  TextColumn get priority => text().named('priority')();
  IntColumn get isPurchased => integer().named('is_purchased').withDefault(const Constant(0))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get goalId => text().named('goal_id').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Legacy orphaned table from pre-v5 schema, retained for schema fidelity.
@DataClassName('AssetItemEntry')
class AssetItems extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get value => real().named('value')();
  IntColumn get colorValue => integer().named('color_value')();
  TextColumn get notes => text().named('notes').nullable()();
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NetWorthSnapshotEntry')
class NetWorthSnapshots extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get date => text().named('date')();
  RealColumn get totalAccounts => real().named('total_accounts')();
  RealColumn get totalAssets => real().named('total_assets')();
  RealColumn get netWorth => real().named('net_worth')();
  TextColumn get currency => text().named('currency')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LendedPersonEntry')
class LendedPeople extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  IntColumn get colorValue => integer().named('color_value')();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();
  // Optional folder (e.g. "Family Home") grouping several people.
  TextColumn get folder => text().named('folder').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TrashItemEntry')
class TrashItems extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get kind => text().named('kind')();
  TextColumn get label => text().named('label')();
  TextColumn get payload => text().named('payload')();
  TextColumn get deletedAt => text().named('deleted_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// One thing that happened to his records, kept for 24 hours so the app can
/// show what changed. Append-only: nothing here is edited after it is written,
/// and the label is the one the object had at that moment, so a row still
/// reads after the object is gone. Pruned on every write and on open; never in
/// a backup (see D-005).
@DataClassName('ActivityLogEntry')
class ActivityLog extends Table {
  @override
  String get tableName => 'activity_log';

  TextColumn get id => text().named('id')();
  TextColumn get at => text().named('at')();
  TextColumn get action => text().named('action')();
  TextColumn get kind => text().named('kind')();
  TextColumn get objectId => text().named('object_id').nullable()();
  TextColumn get label => text().named('label')();
  TextColumn get detail => text().named('detail').withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LendedMoneyEntry')
class LendedMoneyTable extends Table {
  @override
  String get tableName => 'lended_money';

  TextColumn get id => text().named('id')();
  TextColumn get personId => text().named('person_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get type => text().named('type')();
  TextColumn get accountId => text().named('account_id').nullable()();
  IntColumn get isSettled => integer().named('is_settled').withDefault(const Constant(0))();
  TextColumn get date => text().named('date')();
  TextColumn get dueDate => text().named('due_date').nullable()();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  IntColumn get reminderEnabled => integer().named('reminder_enabled').withDefault(const Constant(0))();
  TextColumn get reminderTime => text().named('reminder_time').withDefault(const Constant('09:00'))();
  TextColumn get currency => text().named('currency').withDefault(const Constant(''))();
  RealColumn get paidAmount => real().named('paid_amount').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LendedPaymentRow')
class LendedPayments extends Table {
  @override
  String get tableName => 'lended_payments';

  TextColumn get id => text().named('id')();
  TextColumn get lendedId => text().named('lended_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get date => text().named('date')();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();
  // The account the payment actually moved (null = the entry's own account)
  // and whether it moved money at all, so deleteLended can reverse exactly.
  TextColumn get accountId => text().named('account_id').nullable()();
  BoolColumn get noTransaction =>
      boolean().named('no_transaction').withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssetEntry')
class Assets extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get value => real().named('value')();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetEntry')
class Budgets extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get categoryId => text().named('category_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get period => text().named('period').withDefault(const Constant('monthly'))();
  TextColumn get createdAt => text().named('created_at')();
  IntColumn get allowRollover => integer().named('allow_rollover').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecurringHistoryRow')
class RecurringHistory extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get recurringId => text().named('recurring_id')();
  TextColumn get action => text().named('action')();
  TextColumn get date => text().named('date')();
  RealColumn get amount => real().named('amount')();
  TextColumn get currency => text().named('currency')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SavingsGoalEntry')
class SavingsGoals extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get targetAmount => real().named('target_amount')();
  RealColumn get currentAmount => real().named('current_amount').withDefault(const Constant(0))();
  TextColumn get currency => text().named('currency')();
  TextColumn get targetDate => text().named('target_date').nullable()();
  IntColumn get colorValue => integer().named('color_value')();
  IntColumn get isCompleted => integer().named('is_completed').withDefault(const Constant(0))();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get completedAt => text().named('completed_at').nullable()();
  TextColumn get wishlistItemId => text().named('wishlist_item_id').nullable()();
  RealColumn get monthlyTarget => real().named('monthly_target').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SavingsContributionEntry')
class SavingsContributions extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get goalId => text().named('goal_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get accountId => text().named('account_id')();
  TextColumn get type => text().named('type')();
  TextColumn get date => text().named('date')();
  TextColumn get note => text().named('note').withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoanEntry')
class Loans extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get principal => real().named('principal')();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  TextColumn get startDate => text().named('start_date')();
  TextColumn get endDate => text().named('end_date')();
  RealColumn get interestRate => real().named('interest_rate').nullable()();
  TextColumn get accountId => text().named('account_id').nullable()();
  TextColumn get transferAccountId => text().named('transfer_account_id').nullable()();
  IntColumn get reminderEnabled => integer().named('reminder_enabled').withDefault(const Constant(0))();
  IntColumn get reminderDay => integer().named('reminder_day').withDefault(const Constant(1))();
  TextColumn get reminderTime => text().named('reminder_time').withDefault(const Constant('09:00'))();
  IntColumn get isSettled => integer().named('is_settled').withDefault(const Constant(0))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get interestMode => text().named('interest_mode').withDefault(const Constant('percent'))();
  RealColumn get interestFixed => real().named('interest_fixed').nullable()();
  TextColumn get interestTiming => text().named('interest_timing').withDefault(const Constant('amortized'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoanPaymentEntry')
class LoanPayments extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get loanId => text().named('loan_id')();
  TextColumn get date => text().named('date')();
  RealColumn get amount => real().named('amount')();
  TextColumn get currency => text().named('currency')();
  TextColumn get accountId => text().named('account_id').nullable()();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();

  /// The month of the loan's schedule this row settles, as 'yyyy-MM'. A
  /// payment made early or late still belongs to the instalment it paid, so
  /// the settled month is the instalment's month, not the payment date's.
  /// A month is a fact about what he paid; a position in the schedule is not,
  /// because editing the loan's dates moves every position with it.
  TextColumn get settledMonth => text().named('settled_month').nullable()();

  /// Who wrote this row: 'logged' when he recorded the payment, 'seeded' when
  /// the add form wrote it for instalments he said were already paid. The log
  /// draws them differently, so it never claims he did something he did not.
  TextColumn get origin =>
      text().named('origin').withDefault(const Constant('logged'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A bill's other people. The bill is one expense for its full amount; these
/// rows say who else was in it and what became of their part, so a part
/// already paid is an inflow in the account it came into and a part still owed
/// is a receivable against that person - never a second expense.
@DataClassName('BillShareEntry')
class BillShares extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get transactionId => text().named('transaction_id')();
  TextColumn get personId => text().named('person_id').nullable()();
  TextColumn get name => text().named('name').withDefault(const Constant(''))();
  RealColumn get amount => real().named('amount')();
  TextColumn get kind => text().named('kind').withDefault(const Constant('share'))();
  TextColumn get accountId => text().named('account_id').nullable()();
  TextColumn get settledTransactionId =>
      text().named('settled_transaction_id').nullable()();
  TextColumn get lendedId => text().named('lended_id').nullable()();
  TextColumn get dueDate => text().named('due_date').nullable()();
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionPresetEntry')
class TransactionPresets extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get title => text().named('title')();
  TextColumn get type => text().named('type')(); // expense | income
  RealColumn get amount => real().named('amount')();
  TextColumn get accountId => text().named('account_id')();
  TextColumn get categoryId => text().named('category_id')();
  TextColumn get currency => text().named('currency').withDefault(const Constant(''))();
  TextColumn get note => text().named('note').withDefault(const Constant(''))();
  IntColumn get colorValue => integer().named('color_value')();
  IntColumn get iconCodePoint => integer().named('icon_code_point').withDefault(const Constant(0))();
  IntColumn get orderIndex => integer().named('order_index').withDefault(const Constant(0))();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get toAccountId => text().named('to_account_id').nullable()();
  RealColumn get toAmount => real().named('to_amount').nullable()();
  /// 'fixed' logs the saved amount on tap; 'ask' opens the entry screen with
  /// everything but the amount filled in. Every existing row is 'fixed'.
  TextColumn get amountMode =>
      text().named('amount_mode').withDefault(const Constant('fixed'))();
  /// Set by logPreset and shown on the manager row only.
  TextColumn get lastUsedAt => text().named('last_used_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'transaction_presets';
}

@DataClassName('TransactionSplitEntry')
class TransactionSplits extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get transactionId => text().named('transaction_id')();
  TextColumn get categoryId => text().named('category_id')();
  RealColumn get amount => real().named('amount')();
  TextColumn get note => text().named('note').withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'transaction_splits';
}

/// One account's share of a transaction paid from several accounts. When a
/// transaction has rows here, its balance movement is split across these
/// accounts (each by [amount]) instead of debiting the main account in full.
@DataClassName('TransactionAccountSplitEntry')
class TransactionAccountSplits extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get transactionId => text().named('transaction_id')();
  TextColumn get accountId => text().named('account_id')();
  RealColumn get amount => real().named('amount')();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'transaction_account_splits';
}

@DataClassName('CertificateEntry')
class Certificates extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get amount => real().named('amount')();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  TextColumn get startDate => text().named('start_date')();
  TextColumn get endDate => text().named('end_date')();
  RealColumn get interestRate => real().named('interest_rate')();
  TextColumn get collectionType => text().named('collection_type').withDefault(const Constant('monthly'))();
  IntColumn get collectionDay => integer().named('collection_day').withDefault(const Constant(1))();
  RealColumn get customPayoutAmount => real().named('custom_payout_amount').nullable()();
  TextColumn get accountId => text().named('account_id')();
  IntColumn get reminderEnabled => integer().named('reminder_enabled').withDefault(const Constant(0))();
  TextColumn get reminderTime => text().named('reminder_time').withDefault(const Constant('09:00'))();
  IntColumn get reminderEarlyEnabled => integer().named('reminder_early_enabled').withDefault(const Constant(0))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  IntColumn get isSettled => integer().named('is_settled').withDefault(const Constant(0))();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get lastCollectedDate => text().named('last_collected_date').nullable()();
  RealColumn get totalCollectedAmount => real().named('total_collected_amount').withDefault(const Constant(0.0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'certificates';
}

@DataClassName('Gam3yaEntry')
class Gam3yas extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get name => text().named('name')();
  RealColumn get monthlyAmount => real().named('monthly_amount')();
  IntColumn get durationMonths => integer().named('duration_months')();
  TextColumn get startDate => text().named('start_date')();
  IntColumn get monthsPaid => integer().named('months_paid').withDefault(const Constant(0))();
  IntColumn get turnMonth => integer().named('turn_month').withDefault(const Constant(1))();

  /// Whether [turnMonth] was chosen rather than left at the old default of 1.
  /// Rows written before this column existed default to 0, which reads as an
  /// unset turn: the forecast must not place a payout nobody chose.
  IntColumn get turnMonthSet =>
      integer().named('turn_month_set').withDefault(const Constant(0))();
  TextColumn get accountId => text().named('account_id').nullable()();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  IntColumn get payoutReceived => integer().named('payout_received').withDefault(const Constant(0))();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();
  IntColumn get memberCount => integer().named('member_count').withDefault(const Constant(0))();
  RealColumn get adminFee => real().named('admin_fee').nullable()();
  TextColumn get frequency => text().named('frequency').withDefault(const Constant('monthly'))();
  IntColumn get reminderEnabled => integer().named('reminder_enabled').withDefault(const Constant(0))();
  IntColumn get reminderDay => integer().named('reminder_day').withDefault(const Constant(1))();
  TextColumn get reminderTime => text().named('reminder_time').withDefault(const Constant('09:00'))();
  IntColumn get autoPay => integer().named('auto_pay').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One paid contribution of a Gam3ya circle. [transactionId] links the
/// generated expense transaction so deleting the transaction also removes
/// the payment (two-way sync).
class Gam3yaPayments extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get gam3yaId => text().named('gam3ya_id')();
  IntColumn get monthIndex => integer().named('month_index')();
  TextColumn get transactionId => text().named('transaction_id').nullable()();
  TextColumn get date => text().named('date')();
  RealColumn get amount => real().named('amount')();
  TextColumn get currency => text().named('currency').withDefault(const Constant('EGP'))();
  TextColumn get accountId => text().named('account_id').nullable()();
  TextColumn get notes => text().named('notes').withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// One balance that moved by hand, written in the same transaction as the
/// move itself.
///
/// A balance is edited from the account and card editors, set by the card's
/// reconcile action, and repriced for gold. None of those is a transaction:
/// they move the balance, the account totals and net worth, so without this
/// row the change has no explanation anywhere in the app. [source] is one of
/// `edit`, `reconcile` or `gold`; nothing here is spending, and no category is
/// involved.
@DataClassName('BalanceEditEntry')
class BalanceEdits extends Table {
  TextColumn get id => text().named('id')();
  TextColumn get accountId => text().named('account_id')();
  RealColumn get oldBalance => real().named('old_balance')();
  RealColumn get newBalance => real().named('new_balance')();
  RealColumn get delta => real().named('delta')();
  TextColumn get source => text().named('source')();

  /// The entry this edit wrote, when it wrote one. Null for a hand edit
  /// logged before build 123 and for a gold repricing, which moves the value
  /// of the gold but not money he moved, so it writes no row.
  TextColumn get transactionId => text().named('transaction_id').nullable()();
  TextColumn get note => text().named('note').nullable()();
  TextColumn get createdAt => text().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// One message the bank sent, kept whole.
///
/// The row is the message, not a summary of it: [body] is the text exactly as
/// it arrived, and [parseJson] is what the reader made of it. Keeping both
/// means a parse can be re-run and argued with later without asking the phone
/// again, and a message he rejected stays rejected instead of returning on the
/// next scan.
@DataClassName('BankMessageEntry')
class BankMessages extends Table {
  /// The phone's own id for the message, or a digest of (sender, time, text)
  /// when the phone had none. The primary key, so one message is one row
  /// however often the inbox is read.
  TextColumn get id => text().named('id')();
  TextColumn get sender => text().named('sender')();
  TextColumn get body => text().named('body')();

  /// When the phone received it, and when this app first stored it.
  TextColumn get receivedAt => text().named('received_at')();
  TextColumn get storedAt => text().named('stored_at')();

  /// 'pending' until he decides, then 'accepted' or 'rejected'.
  TextColumn get state => text().named('state').withDefault(const Constant('pending'))();

  /// The parse, as JSON: kind, amount, currency, last4, merchant, date and the
  /// statement figures. Null when the reader understood nothing.
  TextColumn get parseJson => text().named('parse_json').nullable()();

  /// The entry acceptance wrote, when it wrote one. Null on a rejected
  /// message and on one whose kind writes nothing.
  TextColumn get transactionId => text().named('transaction_id').nullable()();
  TextColumn get decidedAt => text().named('decided_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
