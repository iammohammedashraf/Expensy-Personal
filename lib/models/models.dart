// lib/models/models.dart
import 'dart:convert';

import '../l10n/app_localizations.dart';
import '../services/bank_message_parser.dart';

class Account {
  final String id;
  String name;
  String type; // bank|cash|savings|credit|wallet|gold|paylater
  double balance;
  String currency;
  int colorValue;
  bool excludeFromTotal;
  bool excludeFromBankTotal;

  /// Money he keeps rather than spends: savings by default, and anything else
  /// he marks. It stays his and stays in the owned total, but it sits in its
  /// own tier on Home so the figure he can spend is the figure he can spend.
  bool setAside;
  bool dontLinkToCard;
  DateTime createdAt;
  // Gold-specific fields (null for non-gold accounts)
  final int? goldKarat; // 24, 22, 21, 18, 14, 10, 9
  final double? goldGrams;
  // Credit card specific fields
  final String? cardHolderName;
  final String? cardNumberLast4;
  final String? cardExpiry;
  final int? statementDay;
  final int? dueDay;
  final double? creditLimit;
  final double? minPaymentAmount;
  final double? minPaymentPercent;
  final bool creditReminderEnabled;
  final String creditReminderTime;
  final bool creditEarlyReminderEnabled;
  final String? linkedAccountId;
  int orderIndex;
  // Wallet-specific: the mobile number attached to a wallet account.
  final String? walletPhone;
  // Savings-specific fields
  final double? savingsTarget;
  final double? savingsYield; // annual yield %
  final String? savingsLockUntil; // ISO date while funds are locked

  /// The statement figure, when one is known: the total the bank said was due
  /// on the closed statement, the day that statement closed, and where the
  /// figure came from - the bank's own message ('bank'), his typing ('typed')
  /// or the app working it out from the entries it holds ('calculated').
  ///
  /// One slot, three sources, on purpose: the card page reads one figure, and
  /// the row under it says which of the three it is. The engine prefers a
  /// stated figure while its date still matches the statement the card is on,
  /// and falls back to the calculation once the cycle has moved on - a
  /// statement amount that outlives its statement is a wrong number.
  final double? statementAmount;
  final String? statementAmountDate;
  final String? statementAmountSource;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.currency = 'EGP',
    required this.colorValue,
    this.excludeFromTotal = false,
    this.excludeFromBankTotal = false,
    bool? setAside,
    this.dontLinkToCard = false,
    DateTime? createdAt,
    this.goldKarat,
    this.goldGrams,
    this.cardHolderName,
    this.cardNumberLast4,
    this.cardExpiry,
    this.statementDay,
    this.dueDay,
    this.creditLimit,
    this.minPaymentAmount,
    this.minPaymentPercent,
    this.creditReminderEnabled = false,
    this.creditReminderTime = '09:00',
    this.creditEarlyReminderEnabled = false,
    this.linkedAccountId,
    this.orderIndex = 0,
    this.walletPhone,
    this.savingsTarget,
    this.savingsYield,
    this.savingsLockUntil,
    this.statementAmount,
    this.statementAmountDate,
    this.statementAmountSource,
  })  : setAside = setAside ?? (type == 'savings'),
        createdAt = createdAt ?? DateTime.now();

  /// True when this account tracks a physical gold holding.
  bool get isGold => type == 'gold';
  bool get isDebit => type == 'debit';
  bool get isCredit => type == 'credit';
  bool get isPrepaid => type == 'prepaid';

  /// Buy-now-pay-later provider account (Fawry+, Valu, ...). Behaves like a
  /// credit facility: limit, statement day and due day.
  bool get isPaylater => type == 'paylater';

  /// Credit cards and BNPL/paylater accounts share statement/limit logic.
  bool get isCreditLike => isCredit || isPaylater;
  bool get isCard => isDebit || isCredit || isPrepaid;

  /// Whether this account has a credit figure to show at all: a limit is set.
  /// A card with no limit has none - it used to print its own balance under a
  /// credit label, which is the fault he photographed on 1.22.11.4.158.
  ///
  /// Paylater accounts (Fawry+, Valu) are credit facilities in this app: they
  /// carry a limit, a statement day and a due day, and their balances count as
  /// owed in Available. So a paylater account with a limit keeps its figure.
  bool get showsCreditAvailable => (creditLimit ?? 0) > 0;

  /// Available credit for a credit card with a configured [creditLimit] (> 0).
  /// Null when there is no limit, because a card without one has no figure to
  /// report. It used to fall back to [balance], which put a number about money
  /// on a card page where that number meant nothing.
  double? get availableCredit {
    final limit = creditLimit ?? 0.0;
    if (limit <= 0) return null;
    final debt = balance < 0 ? -balance : 0.0;
    return (limit - debt).clamp(0.0, double.infinity);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'balance': balance,
        'currency': currency,
        'color_value': colorValue,
        'exclude_from_total': excludeFromTotal ? 1 : 0,
        'exclude_from_bank_total': excludeFromBankTotal ? 1 : 0,
        'set_aside': setAside ? 1 : 0,
        'dont_link_to_card': dontLinkToCard ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'gold_karat': goldKarat,
        'gold_grams': goldGrams,
        'card_holder_name': cardHolderName,
        'card_number_last4': cardNumberLast4,
        'card_expiry': cardExpiry,
        'statement_day': statementDay,
        'due_day': dueDay,
        'credit_limit': creditLimit,
        'min_payment_amount': minPaymentAmount,
        'min_payment_percent': minPaymentPercent,
        'credit_reminder_enabled': creditReminderEnabled ? 1 : 0,
        'credit_reminder_time': creditReminderTime,
        'credit_early_reminder_enabled': creditEarlyReminderEnabled ? 1 : 0,
        'linked_account_id': linkedAccountId,
        'order_index': orderIndex,
        'wallet_phone': walletPhone,
        'savings_target': savingsTarget,
        'savings_yield': savingsYield,
        'savings_lock_until': savingsLockUntil,
        'statement_amount': statementAmount,
        'statement_amount_date': statementAmountDate,
        'statement_amount_source': statementAmountSource,
      };

  static Account fromMap(Map<String, dynamic> m) => Account(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        type: (m['type'] as String?) ?? 'cash',
        balance: (m['balance'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        colorValue: (m['color_value'] as int?) ?? 0xFF6750A4,
        excludeFromTotal: (m['exclude_from_total'] as int? ?? 0) == 1,
        excludeFromBankTotal: (m['exclude_from_bank_total'] as int? ?? 0) == 1,
        setAside: m['set_aside'] == null
            ? null
            : (m['set_aside'] as int? ?? 0) == 1,
        dontLinkToCard: (m['dont_link_to_card'] as int? ?? 0) == 1,
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        goldKarat: m['gold_karat'] as int?,
        goldGrams: (m['gold_grams'] as num?)?.toDouble(),
        cardHolderName: m['card_holder_name'] as String?,
        cardNumberLast4: m['card_number_last4'] as String?,
        cardExpiry: m['card_expiry'] as String?,
        statementDay: m['statement_day'] as int?,
        dueDay: m['due_day'] as int?,
        creditLimit: (m['credit_limit'] as num?)?.toDouble(),
        minPaymentAmount: (m['min_payment_amount'] as num?)?.toDouble(),
        minPaymentPercent: (m['min_payment_percent'] as num?)?.toDouble(),
        creditReminderEnabled: (m['credit_reminder_enabled'] as int? ?? 0) == 1,
        creditReminderTime: m['credit_reminder_time'] as String? ?? '09:00',
        creditEarlyReminderEnabled:
            (m['credit_early_reminder_enabled'] as int? ?? 0) == 1,
        linkedAccountId: m['linked_account_id'] as String?,
        orderIndex: m['order_index'] as int? ?? 0,
        walletPhone: m['wallet_phone'] as String?,
        savingsTarget: (m['savings_target'] as num?)?.toDouble(),
        savingsYield: (m['savings_yield'] as num?)?.toDouble(),
        savingsLockUntil: m['savings_lock_until'] as String?,
        statementAmount: (m['statement_amount'] as num?)?.toDouble(),
        statementAmountDate: m['statement_amount_date'] as String?,
        statementAmountSource: m['statement_amount_source'] as String?,
      );

  Account copyWith({
    String? name,
    String? type,
    double? balance,
    String? currency,
    int? colorValue,
    bool? excludeFromTotal,
    bool? excludeFromBankTotal,
    bool? setAside,
    bool? dontLinkToCard,
    int? goldKarat,
    double? goldGrams,
    String? cardHolderName,
    String? cardNumberLast4,
    String? cardExpiry,
    int? statementDay,
    int? dueDay,
    double? creditLimit,
    double? minPaymentAmount,
    double? minPaymentPercent,
    bool? creditReminderEnabled,
    String? creditReminderTime,
    bool? creditEarlyReminderEnabled,
    String? linkedAccountId,
    int? orderIndex,
    String? walletPhone,
    double? savingsTarget,
    double? savingsYield,
    String? savingsLockUntil,
    double? statementAmount,
    String? statementAmountDate,
    String? statementAmountSource,
    bool clearStatement = false,
    bool clearGold = false,
    bool clearCredit = false,
    bool clearLinkedAccount = false,
    bool clearWalletPhone = false,
    bool clearSavings = false,
  }) =>
      Account(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        balance: balance ?? this.balance,
        currency: currency ?? this.currency,
        colorValue: colorValue ?? this.colorValue,
        excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
        excludeFromBankTotal: excludeFromBankTotal ?? this.excludeFromBankTotal,
        setAside: setAside ?? this.setAside,
        dontLinkToCard: dontLinkToCard ?? this.dontLinkToCard,
        createdAt: createdAt,
        goldKarat: clearGold ? null : (goldKarat ?? this.goldKarat),
        goldGrams: clearGold ? null : (goldGrams ?? this.goldGrams),
        cardHolderName:
            clearCredit ? null : (cardHolderName ?? this.cardHolderName),
        cardNumberLast4:
            clearCredit ? null : (cardNumberLast4 ?? this.cardNumberLast4),
        cardExpiry: clearCredit ? null : (cardExpiry ?? this.cardExpiry),
        statementDay: clearCredit ? null : (statementDay ?? this.statementDay),
        dueDay: clearCredit ? null : (dueDay ?? this.dueDay),
        creditLimit: clearCredit ? null : (creditLimit ?? this.creditLimit),
        minPaymentAmount:
            clearCredit ? null : (minPaymentAmount ?? this.minPaymentAmount),
        minPaymentPercent:
            clearCredit ? null : (minPaymentPercent ?? this.minPaymentPercent),
        creditReminderEnabled:
            creditReminderEnabled ?? this.creditReminderEnabled,
        creditReminderTime: creditReminderTime ?? this.creditReminderTime,
        creditEarlyReminderEnabled:
            creditEarlyReminderEnabled ?? this.creditEarlyReminderEnabled,
        linkedAccountId: clearLinkedAccount
            ? null
            : (linkedAccountId ?? this.linkedAccountId),
        walletPhone:
            clearWalletPhone ? null : (walletPhone ?? this.walletPhone),
        savingsTarget:
            clearSavings ? null : (savingsTarget ?? this.savingsTarget),
        savingsYield:
            clearSavings ? null : (savingsYield ?? this.savingsYield),
        savingsLockUntil:
            clearSavings ? null : (savingsLockUntil ?? this.savingsLockUntil),
        statementAmount:
            clearStatement ? null : (statementAmount ?? this.statementAmount),
        statementAmountDate: clearStatement
            ? null
            : (statementAmountDate ?? this.statementAmountDate),
        statementAmountSource: clearStatement
            ? null
            : (statementAmountSource ?? this.statementAmountSource),
        orderIndex: orderIndex ?? this.orderIndex,
      );
}

/// One line on a bill: someone else's part of it, and how that part was
/// settled. The bill itself stays one expense for its full amount, so the same
/// money is never counted twice: a part someone already paid lands in the
/// account it came into, and a part someone still owes becomes a receivable
/// against them rather than a discount on the bill.
class BillShare {
  final String id;
  final String transactionId;

  /// The person in People this line names, when it names one. A line typed
  /// fresh keeps a null id and only its [name].
  final String? personId;
  final String name;
  final double amount;

  /// [kBillSharePaid]: their part, already in his hand, in [accountId].
  /// [kBillShareOwed]: their part, still owed to him - a receivable.
  /// [kBillShareLoan]: their part, paid for him - money he owes them.
  final String kind;
  final String? accountId;

  /// The inflow this line wrote into [accountId], when it wrote one.
  final String? settledTransactionId;

  /// The receivable or payable this line wrote, when it wrote one.
  final String? lendedId;

  /// Optional: a receivable with no date is open-ended, which is the default.
  final String? dueDate;
  final String createdAt;

  const BillShare({
    required this.id,
    required this.transactionId,
    this.personId,
    this.name = '',
    required this.amount,
    this.kind = kBillSharePaid,
    this.accountId,
    this.settledTransactionId,
    this.lendedId,
    this.dueDate,
    this.createdAt = '',
  });

  bool get isPaid => kind == kBillSharePaid;
  bool get isOwed => kind == kBillShareOwed;
  bool get isLoan => kind == kBillShareLoan;

  BillShare copyWith({
    String? id,
    String? transactionId,
    String? personId,
    String? name,
    double? amount,
    String? kind,
    String? accountId,
    String? settledTransactionId,
    String? lendedId,
    String? dueDate,
    String? createdAt,
  }) =>
      BillShare(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        personId: personId ?? this.personId,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        kind: kind ?? this.kind,
        accountId: accountId ?? this.accountId,
        settledTransactionId:
            settledTransactionId ?? this.settledTransactionId,
        lendedId: lendedId ?? this.lendedId,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt ?? this.createdAt,
      );

  /// How much of the bill this line takes off his own share.
  double get share => amount;

  factory BillShare.fromMap(Map<String, dynamic> m) => BillShare(
        id: m['id'] as String,
        transactionId: (m['transaction_id'] ?? '') as String,
        personId: m['person_id'] as String?,
        name: (m['name'] ?? '') as String,
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        kind: (m['kind'] ?? kBillSharePaid) as String,
        accountId: m['account_id'] as String?,
        settledTransactionId: m['settled_transaction_id'] as String?,
        lendedId: m['lended_id'] as String?,
        dueDate: m['due_date'] as String?,
        createdAt: (m['created_at'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'transaction_id': transactionId,
        'person_id': personId,
        'name': name,
        'amount': amount,
        'kind': kind,
        'account_id': accountId,
        'settled_transaction_id': settledTransactionId,
        'lended_id': lendedId,
        'due_date': dueDate,
        'created_at': createdAt,
      };
}

const String kBillSharePaid = 'share';
const String kBillShareOwed = 'owed';
const String kBillShareLoan = 'loan';

class AppCategory {
  final String id;
  String name;

  /// The same category's name in Arabic. Optional and may be empty: English is
  /// the primary name, and whichever language the app is in shows its own
  /// field, falling back to the other one when that field is empty.
  String nameAr;
  String type; // income|expense
  int colorValue;

  /// Code point of the icon (Icons.xxx.codePoint). 0 = use name-based default.
  int iconCodePoint;

  /// The order in which the category should appear in lists.
  int orderIndex;

  /// Optional parent category ID for single-level subcategories.
  final String? parentId;

  bool get isSubcategory => parentId != null && parentId!.isNotEmpty;

  bool get isSystem =>
      id == 'sys_transfer' ||
      id == 'sys_investment' ||
      id == 'sys_transfer_fee' ||
      kNeutralFlowCategories.contains(id) ||
      type == 'transfer' ||
      type == 'investment';

  AppCategory(
      {required this.id,
      required this.name,
      this.nameAr = '',
      required this.type,
      required this.colorValue,
      this.iconCodePoint = 0,
      this.orderIndex = 0,
      this.parentId});

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'name_ar': nameAr,
        'type': type,
        'color_value': colorValue,
        'icon_code_point': iconCodePoint,
        'order_index': orderIndex,
        'parent_id': parentId,
      };

  static AppCategory fromMap(Map<String, dynamic> m) => AppCategory(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        nameAr: (m['name_ar'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'expense',
        colorValue: (m['color_value'] as int?) ?? 0xFF6750A4,
        iconCodePoint: m['icon_code_point'] as int? ?? 0,
        orderIndex: m['order_index'] as int? ?? 0,
        parentId: (m['parent_id'] as String?)?.isNotEmpty == true
            ? m['parent_id'] as String
            : null,
      );

  AppCategory copyWith(
          {String? name,
          String? nameAr,
          int? colorValue,
          int? iconCodePoint,
          int? orderIndex,
          String? parentId,
          bool clearParentId = false}) =>
      AppCategory(
          id: id,
          name: name ?? this.name,
          nameAr: nameAr ?? this.nameAr,
          type: type,
          colorValue: colorValue ?? this.colorValue,
          iconCodePoint: iconCodePoint ?? this.iconCodePoint,
          orderIndex: orderIndex ?? this.orderIndex,
          parentId: clearParentId ? null : (parentId ?? this.parentId));
}

const Set<String> kNeutralFlowCategories = {
  'sys_bill_share',
  'sys_deposit',
  'sys_withdraw',
  'sys_gam3ya_contribution',
  'sys_gam3ya_payout',
  'sys_loan_instalment',
  'sys_loan_disbursement',
};

class AppTransaction {
  final String id;
  String type; // income|expense
  double amount;
  String description;
  String accountId;
  String categoryId;
  DateTime date;
  String note;

  /// Currency the amount was entered in. Empty string = same as account currency.
  String currency;
  final String? transferGroupId;
  final String? paidViaAccountId;
  final String? certificateId;

  /// Set on a transfer-fee expense row: the transfer group this fee belongs
  /// to. Kept separate from [transferGroupId] so fees count as real expenses
  /// in statistics while still being deleted together with their transfer.
  final String? feeGroupId;

  /// The recurring plan this payment came from, when the app wrote it for one.
  /// The row draws its chip from this, so the description stays the plan's own
  /// name.
  final String? recurringId;

  /// False until the entry is paid: a future-dated entry starts unsettled and
  /// keeps its Pay button until it is paid, wherever its row is drawn.
  final bool settled;

  /// The import that wrote this row, when an import wrote it. Null on every
  /// row he entered himself, and on the rows an import wrote before batches
  /// existed. It is what lets a second import recognise the first instead of
  /// doubling it, and what lets him remove a whole import in one action.
  final String? importBatchId;

  /// The row's own content when it was written, so a removal can tell a row he
  /// has since edited from one he has not touched.
  final String? importRowHash;

  bool get isTransfer =>
      (transferGroupId != null && transferGroupId!.isNotEmpty) ||
      categoryId == 'sys_transfer' ||
      type == 'transfer' ||
      description == 'Transfer out' ||
      description == 'Transfer in' ||
      description.endsWith('(Transfer out)') ||
      description.endsWith('(Transfer in)') ||
      description.startsWith('Credit card bill payment');

  /// Money that moves between places without being real income or spending:
  /// deposits, withdrawals, gam3ya payouts, loan principal. They change
  /// balances and show in the log but stay out of the totals. Gam3ya
  /// contributions logged by a circle are excluded separately (by id, via
  /// FinancialAggregations.gam3yaLinkedTxIdsSource): a manual transaction
  /// filed under the Gam3ya category is a real expense and counts.
  bool get isNeutralFlow => kNeutralFlowCategories.contains(categoryId);

  /// A balance correction: the row a manual balance edit posts. It moves the
  /// account's balance and nothing else - it is not income, not spending, not
  /// a transfer - and its direction is its category: sys_deposit for money
  /// added, sys_withdraw for money taken out.
  bool get isCorrection => type == 'correction';

  /// Money added to the account rather than taken out of it.
  bool get isCorrectionDeposit =>
      isCorrection && categoryId != 'sys_withdraw';

  bool get isInvestment =>
      categoryId == 'sys_investment' ||
      certificateId != null ||
      note.contains('[cert:');

  AppTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.accountId,
    required this.categoryId,
    required this.date,
    this.note = '',
    this.currency = '',
    this.transferGroupId,
    this.paidViaAccountId,
    this.certificateId,
    this.feeGroupId,
    this.recurringId,
    this.settled = true,
    this.importBatchId,
    this.importRowHash,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'amount': amount,
        'description': description,
        'account_id': accountId,
        'category_id': categoryId,
        'date': date.toIso8601String(),
        'note': note,
        'currency': currency,
        'transfer_group_id': transferGroupId,
        'paid_via_account_id': paidViaAccountId,
        'certificate_id': certificateId,
        'fee_group_id': feeGroupId,
        'recurring_id': recurringId,
        'settled': settled ? 1 : 0,
        'import_batch_id': importBatchId,
        'import_row_hash': importRowHash,
      };

  static AppTransaction fromMap(Map<String, dynamic> m) => AppTransaction(
        id: (m['id'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'expense',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        description: (m['description'] as String?) ?? '',
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        note: (m['note'] as String?) ?? '',
        currency: (m['currency'] as String?) ?? '',
        transferGroupId: m['transfer_group_id'] as String?,
        paidViaAccountId: m['paid_via_account_id'] as String?,
        certificateId: m['certificate_id'] as String?,
        feeGroupId: m['fee_group_id'] as String?,
        recurringId: m['recurring_id'] as String?,
        importBatchId: m['import_batch_id'] as String?,
        importRowHash: m['import_row_hash'] as String?,
        settled: m['settled'] == null
            ? true
            : (m['settled'] is int
                ? (m['settled'] as int) != 0
                : m['settled'] == true),
      );

  AppTransaction copyWith({
    String? id,
    String? type,
    double? amount,
    String? description,
    String? accountId,
    String? categoryId,
    DateTime? date,
    String? note,
    String? currency,
    String? transferGroupId,
    String? paidViaAccountId,
    bool clearPaidViaAccountId = false,
    String? certificateId,
    bool clearCertificateId = false,
    String? feeGroupId,
    String? recurringId,
    bool? settled,
    String? importBatchId,
    String? importRowHash,
  }) =>
      AppTransaction(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        note: note ?? this.note,
        currency: currency ?? this.currency,
        transferGroupId: transferGroupId ?? this.transferGroupId,
        // The link that makes a fee belong to the payment that carried it.
        // Dropping it here turned a fee into a row of its own.
        feeGroupId: feeGroupId ?? this.feeGroupId,
        recurringId: recurringId ?? this.recurringId,
        settled: settled ?? this.settled,
        importBatchId: importBatchId ?? this.importBatchId,
        importRowHash: importRowHash ?? this.importRowHash,
        paidViaAccountId: clearPaidViaAccountId
            ? null
            : (paidViaAccountId ?? this.paidViaAccountId),
        certificateId: clearCertificateId
            ? null
            : (certificateId ?? this.certificateId),
      );
}

class RecurringPayment {
  final String id;
  String name;
  String accountId;
  String categoryId;
  double amount;
  String paymentType; // expense|income|transfer
  int freqVal;
  String freqUnit; // days|weeks|months|years
  DateTime startDate; // first payment
  DateTime nextDate;
  DateTime? endDate; // last payment (null = ongoing)
  int paidPayments;
  bool reminderEnabled;

  /// Time of day for the reminder in 'HH:mm' format, e.g. '09:00'.
  String reminderTime;

  /// When true, an additional notification fires 2 days before [nextDate]
  /// at the same [reminderTime]. Only meaningful when [reminderEnabled] is true.
  bool earlyReminderEnabled;
  String notes;
  String recurringType; // 'subscription' | 'installment'
  bool autoPayEnabled;
  String autoPayTime; // 'HH:mm'
  final String? toAccountId;
  final double? toAmount;

  /// The plan's interest: 'percent' of what is financed, or 'amount' financed
  /// and spread the same way. Null on a plan that carries none, and on every
  /// plan written before the plan kept its interest.
  final String? interestType;
  final double? interestValue;

  /// The extra fee charged today from an account, and the advance fees paid
  /// today with the down payment. Null when the plan carries none.
  final double? extraFeeAmount;
  final double? advanceFeeAmount;

  /// What the plan cost, so reopening it shows the price it was entered with.
  final double? price;

  bool get isTransfer => paymentType == 'transfer';
  bool get isInstallment => recurringType == 'installment';
  bool get isInstallmentEnded => endDate != null && remainingPayments == 0;

  RecurringPayment({
    required this.id,
    required this.name,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    this.paymentType = 'expense',
    required this.freqVal,
    required this.freqUnit,
    required this.startDate,
    required this.nextDate,
    this.endDate,
    this.paidPayments = 0,
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.earlyReminderEnabled = false,
    this.notes = '',
    this.recurringType = 'subscription',
    this.autoPayEnabled = false,
    this.autoPayTime = '09:00',
    this.toAccountId,
    this.toAmount,
    this.interestType,
    this.interestValue,
    this.extraFeeAmount,
    this.advanceFeeAmount,
    this.price,
  });

  // Inclusive count: first → last
  int? get totalPayments {
    if (endDate == null) return null;
    return _countPayments(startDate, endDate!);
  }

  int? get remainingPayments {
    if (endDate == null) return null;
    final rem = (totalPayments ?? 0) - paidPayments;
    return rem < 0 ? 0 : rem;
  }

  double get remainingAmount => (remainingPayments ?? 0) * amount;
  double get totalAmount => (totalPayments ?? 0) * amount;

  /// Localized frequency label for UI rendering.
  String localizedFrequencyLabel(AppLocalizations l10n) {
    if (freqVal == 1) {
      switch (freqUnit) {
        case 'days':
          return l10n.freq_daily;
        case 'weeks':
          return l10n.recurring_weekly;
        case 'months':
          return l10n.recurring_monthly;
        case 'years':
          return l10n.freq_yearly;
      }
    }
    final unit = switch (freqUnit) {
      'days' => l10n.recurring_days,
      'weeks' => l10n.recurring_weeks,
      'months' => l10n.recurring_months,
      'years' => l10n.recurring_years,
      _ => freqUnit,
    };
    return '${l10n.recurring_every}$freqVal $unit';
  }

  int _countPayments(DateTime first, DateTime last) {
    if (last.isBefore(first)) return 0;
    switch (freqUnit) {
      case 'days':
      case 'day':
        return (last.difference(first).inDays ~/ freqVal) + 1;
      case 'weeks':
      case 'week':
        return (last.difference(first).inDays ~/ (freqVal * 7)) + 1;
      case 'months':
      case 'month':
        final months = (last.year - first.year) * 12 + last.month - first.month;
        return (months ~/ freqVal) + 1;
      case 'years':
      case 'year':
        return ((last.year - first.year) ~/ freqVal) + 1;
      default:
        final months = (last.year - first.year) * 12 + last.month - first.month;
        return (months ~/ freqVal) + 1;
    }
  }

  // Advances [from] by one recurrence cycle, normalizing singular units and clamping month lengths.
  DateTime advanceDateFrom(DateTime from) {
    if (freqVal <= 0) return from.add(const Duration(days: 30));
    switch (freqUnit.toLowerCase()) {
      case 'days':
      case 'day':
        return from.add(Duration(days: freqVal));
      case 'weeks':
      case 'week':
        return from.add(Duration(days: freqVal * 7));
      case 'months':
      case 'month':
        // Anchor to the original start day so a clamped short month (e.g.
        // the 31st landing in February) doesn't permanently shift the
        // schedule: 31 Jan -> 28 Feb -> 31 Mar, not 28 Mar.
        // When the first payment was set on a different day than the plan's
        // start (start 1 Sep, first payment 29 Nov), the schedule follows
        // the first payment's day instead of snapping back to the start day.
        final lastOfFrom = DateTime(from.year, from.month + 1, 0).day;
        final onSchedule = from.day == startDate.day.clamp(1, lastOfFrom);
        final anchor = onSchedule ? startDate.day : from.day;
        final m = from.month + freqVal;
        final y = from.year + (m - 1) ~/ 12;
        final mon = ((m - 1) % 12) + 1;
        final day = anchor.clamp(1, DateTime(y, mon + 1, 0).day);
        return DateTime(y, mon, day);
      case 'years':
      case 'year':
        final anchor = startDate.day;
        final y = from.year + freqVal;
        final day = anchor.clamp(1, DateTime(y, from.month + 1, 0).day);
        return DateTime(y, from.month, day);
      default:
        return from.add(Duration(days: freqVal * 30));
    }
  }

  DateTime calcNextDate() => advanceDateFrom(nextDate);

  List<DateTime> get upcomingPaymentDates {
    if (endDate == null) return const [];
    final rem = remainingPayments ?? 0;
    if (rem <= 0 || freqVal <= 0) return const [];
    final dates = <DateTime>[];
    DateTime current = nextDate;
    final endDay = DateTime(endDate!.year, endDate!.month, endDate!.day, 23, 59, 59);
    while (!current.isAfter(endDay) && dates.length < rem) {
      dates.add(current);
      current = advanceDateFrom(current);
    }
    return dates;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'account_id': accountId,
        'category_id': categoryId,
        'amount': amount,
        'payment_type': paymentType,
        'freq_val': freqVal,
        'freq_unit': freqUnit,
        'start_date': startDate.toIso8601String(),
        'next_date': nextDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'paid_payments': paidPayments,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'early_reminder_enabled': earlyReminderEnabled ? 1 : 0,
        'notes': notes,
        'recurring_type': recurringType,
        'auto_pay_enabled': autoPayEnabled ? 1 : 0,
        'auto_pay_time': autoPayTime,
        'to_account_id': toAccountId,
        'to_amount': toAmount,
        'interest_type': interestType,
        'interest_value': interestValue,
        'extra_fee_amount': extraFeeAmount,
        'advance_fee_amount': advanceFeeAmount,
        'price': price,
      };

  static RecurringPayment fromMap(Map<String, dynamic> m) => RecurringPayment(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        paymentType: (m['payment_type'] as String?) ?? 'expense',
        freqVal: (m['freq_val'] as int?) ?? 1,
        freqUnit: (m['freq_unit'] as String?) ?? 'months',
        startDate: m['start_date'] != null
            ? DateTime.parse(m['start_date'] as String)
            : DateTime.now(),
        nextDate: m['next_date'] != null
            ? DateTime.parse(m['next_date'] as String)
            : DateTime.now(),
        endDate: m['end_date'] != null
            ? DateTime.parse(m['end_date'] as String)
            : null,
        paidPayments: m['paid_payments'] as int? ?? 0,
        reminderEnabled: (m['reminder_enabled'] as int? ?? 0) == 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        earlyReminderEnabled: (m['early_reminder_enabled'] as int? ?? 0) == 1,
        notes: (m['notes'] as String?) ?? '',
        recurringType: (m['recurring_type'] as String?) ?? 'subscription',
        autoPayEnabled: (m['auto_pay_enabled'] as int? ?? 0) == 1,
        autoPayTime: (m['auto_pay_time'] as String?) ?? '09:00',
        toAccountId: (m['to_account_id'] as String?)?.isNotEmpty == true
            ? m['to_account_id'] as String
            : null,
        toAmount: (m['to_amount'] as num?)?.toDouble(),
        interestType: (m['interest_type'] as String?)?.isNotEmpty == true
            ? m['interest_type'] as String
            : null,
        interestValue: (m['interest_value'] as num?)?.toDouble(),
        extraFeeAmount: (m['extra_fee_amount'] as num?)?.toDouble(),
        advanceFeeAmount: (m['advance_fee_amount'] as num?)?.toDouble(),
        price: (m['price'] as num?)?.toDouble(),
      );

  RecurringPayment copyWith({
    String? id,
    String? name,
    String? accountId,
    String? categoryId,
    double? amount,
    String? paymentType,
    int? freqVal,
    String? freqUnit,
    DateTime? startDate,
    DateTime? nextDate,
    DateTime? endDate,
    bool clearEndDate = false,
    int? paidPayments,
    bool? reminderEnabled,
    String? reminderTime,
    bool? earlyReminderEnabled,
    String? notes,
    String? recurringType,
    bool? autoPayEnabled,
    String? autoPayTime,
    String? toAccountId,
    bool clearToAccountId = false,
    double? toAmount,
    bool clearToAmount = false,
    String? interestType,
    double? interestValue,
    bool clearInterest = false,
    double? extraFeeAmount,
    double? advanceFeeAmount,
    bool clearCharges = false,
    double? price,
  }) =>
      RecurringPayment(
        id: id ?? this.id,
        name: name ?? this.name,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        paymentType: paymentType ?? this.paymentType,
        freqVal: freqVal ?? this.freqVal,
        freqUnit: freqUnit ?? this.freqUnit,
        startDate: startDate ?? this.startDate,
        nextDate: nextDate ?? this.nextDate,
        endDate: clearEndDate ? null : (endDate ?? this.endDate),
        paidPayments: paidPayments ?? this.paidPayments,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        earlyReminderEnabled: earlyReminderEnabled ?? this.earlyReminderEnabled,
        notes: notes ?? this.notes,
        recurringType: recurringType ?? this.recurringType,
        autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
        autoPayTime: autoPayTime ?? this.autoPayTime,
        toAccountId:
            clearToAccountId ? null : (toAccountId ?? this.toAccountId),
        toAmount: clearToAmount ? null : (toAmount ?? this.toAmount),
        interestType:
            clearInterest ? null : (interestType ?? this.interestType),
        interestValue:
            clearInterest ? null : (interestValue ?? this.interestValue),
        extraFeeAmount:
            clearCharges ? null : (extraFeeAmount ?? this.extraFeeAmount),
        advanceFeeAmount:
            clearCharges ? null : (advanceFeeAmount ?? this.advanceFeeAmount),
        price: price ?? this.price,
      );
}

class WishlistItem {
  final String id;
  String name;
  double targetPrice;
  String priority; // low|medium|high
  bool isPurchased;
  String notes;
  DateTime createdAt;
  String? goalId;

  WishlistItem({
    required this.id,
    required this.name,
    required this.targetPrice,
    required this.priority,
    this.isPurchased = false,
    this.notes = '',
    DateTime? createdAt,
    this.goalId,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'target_price': targetPrice,
        'priority': priority,
        'is_purchased': isPurchased ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'goal_id': goalId,
      };

  static WishlistItem fromMap(Map<String, dynamic> m) => WishlistItem(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        targetPrice: (m['target_price'] as num?)?.toDouble() ?? 0.0,
        priority: (m['priority'] as String?) ?? 'low',
        isPurchased: (m['is_purchased'] as int? ?? 0) == 1,
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        goalId: m['goal_id'] as String?,
      );

  WishlistItem copyWith({
    String? name,
    double? targetPrice,
    String? priority,
    bool? isPurchased,
    String? notes,
    String? goalId,
    bool clearGoalId = false,
  }) =>
      WishlistItem(
        id: id,
        name: name ?? this.name,
        targetPrice: targetPrice ?? this.targetPrice,
        priority: priority ?? this.priority,
        isPurchased: isPurchased ?? this.isPurchased,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        goalId: clearGoalId ? null : (goalId ?? this.goalId),
      );
}

/// A person with whom the user lends/borrows money. Acts like a lightweight
/// "account" that owns a history of [LendedMoney] entries. Not a real
/// [Account] — excluded from net-worth totals, transfer pickers, etc.
/// One deleted item waiting in the Trash. [payload] is the JSON needed to put it back.
class TrashEntry {
  final String id;
  final String kind; // transaction | transaction_group | recurring | lended_person | loan | gam3ya | account
  final String label;
  final String payload;
  final DateTime deletedAt;
  TrashEntry({
    required this.id,
    required this.kind,
    required this.label,
    required this.payload,
    DateTime? deletedAt,
  }) : deletedAt = deletedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'kind': kind,
        'label': label,
        'payload': payload,
        'deleted_at': deletedAt.toIso8601String(),
      };

  static TrashEntry fromMap(Map<String, dynamic> m) => TrashEntry(
        id: (m['id'] as String?) ?? '',
        kind: (m['kind'] as String?) ?? '',
        label: (m['label'] as String?) ?? '',
        payload: (m['payload'] as String?) ?? '{}',
        deletedAt: DateTime.tryParse((m['deleted_at'] as String?) ?? '') ??
            DateTime.now(),
      );
}

/// One row of the 24-hour activity log: what happened, to which kind of
/// record, its id, and the label it carried at the time. [action] is one of
/// added, edited, deleted, restored, imported, backup_restored, trash_emptied;
/// [kind] names the record family. The label is a picture of the object as it
/// was, so the row still says something after the object is gone.
class ActivityEntry {
  final String id;
  final DateTime at;
  final String action;
  final String kind;
  final String? objectId;
  final String label;
  final String detail;

  ActivityEntry({
    required this.id,
    required this.at,
    required this.action,
    required this.kind,
    this.objectId,
    required this.label,
    this.detail = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'at': at.toIso8601String(),
        'action': action,
        'kind': kind,
        'object_id': objectId,
        'label': label,
        'detail': detail,
      };

  static ActivityEntry fromMap(Map<String, dynamic> m) => ActivityEntry(
        id: (m['id'] as String?) ?? '',
        at: DateTime.tryParse((m['at'] as String?) ?? '') ?? DateTime.now(),
        action: (m['action'] as String?) ?? '',
        kind: (m['kind'] as String?) ?? '',
        objectId: m['object_id'] as String?,
        label: (m['label'] as String?) ?? '',
        detail: (m['detail'] as String?) ?? '',
      );
}

class LendedPerson {
  final String id;
  String name;
  int colorValue;
  String notes;
  DateTime createdAt;
  /// Optional folder name (e.g. "Family Home") that groups several people.
  String? folder;

  LendedPerson({
    required this.id,
    required this.name,
    required this.colorValue,
    this.notes = '',
    DateTime? createdAt,
    this.folder,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'color_value': colorValue,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'folder': folder,
      };

  static LendedPerson fromMap(Map<String, dynamic> m) => LendedPerson(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? 'Unknown',
        colorValue: (m['color_value'] as int?) ?? 0xFF6750A4,
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        folder: (m['folder'] as String?)?.trim().isEmpty ?? true
            ? null
            : (m['folder'] as String).trim(),
      );

  LendedPerson copyWith(
          {String? name,
          int? colorValue,
          String? notes,
          String? folder,
          bool clearFolder = false}) =>
      LendedPerson(
        id: id,
        name: name ?? this.name,
        colorValue: colorValue ?? this.colorValue,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        folder: clearFolder ? null : (folder ?? this.folder),
      );
}

/// A single lend/borrow entry belonging to a [LendedPerson]. Multiple entries
/// per person form that person's ledger history, the same way [AppTransaction]
/// rows form an [Account]'s history.
class LendedMoney {
  final String id;
  String personId;
  double amount;
  String type; // lent|borrowed
  String? accountId;
  bool isSettled;
  DateTime date;
  DateTime? dueDate;
  String notes;
  bool reminderEnabled;

  /// Time of day for the reminder, 'HH:mm' format.
  String reminderTime;
  String currency;

  /// How much of [amount] has already been paid back / repaid. Kept below
  /// [amount]; a full payment settles the entry instead.
  double paidAmount;

  LendedMoney({
    required this.id,
    required this.personId,
    required this.amount,
    required this.type,
    this.accountId,
    this.isSettled = false,
    required this.date,
    this.dueDate,
    this.notes = '',
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.currency = '',
    this.paidAmount = 0,
  });

  /// What is still owed on this entry.
  double get outstanding {
    final v = amount - paidAmount;
    return v < 0 ? 0 : v;
  }

  /// True when payments have covered the full amount.
  bool get isCleared => outstanding <= 0.005;

  bool get hasPartialPayments => paidAmount > 0.005 && !isCleared;

  Map<String, dynamic> toMap() => {
        'id': id,
        'person_id': personId,
        'amount': amount,
        'type': type,
        'account_id': accountId,
        'is_settled': isSettled ? 1 : 0,
        'date': date.toIso8601String(),
        'due_date': dueDate?.toIso8601String(),
        'notes': notes,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'currency': currency,
        'paid_amount': paidAmount,
      };

  static LendedMoney fromMap(Map<String, dynamic> m) => LendedMoney(
        id: (m['id'] as String?) ?? '',
        personId: (m['person_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        type: (m['type'] as String?) ?? 'lent',
        accountId: m['account_id'] as String?,
        isSettled: (m['is_settled'] as int? ?? 0) == 1,
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        dueDate: m['due_date'] != null
            ? DateTime.parse(m['due_date'] as String)
            : null,
        notes: (m['notes'] as String?) ?? '',
        reminderEnabled: (m['reminder_enabled'] as int? ?? 0) == 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        currency: (m['currency'] as String?) ?? '',
        paidAmount: (m['paid_amount'] as num?)?.toDouble() ?? 0.0,
      );

  LendedMoney copyWith({
    String? personId,
    double? amount,
    String? type,
    String? accountId,
    bool? isSettled,
    DateTime? date,
    DateTime? dueDate,
    String? notes,
    bool clearAccount = false,
    bool clearDueDate = false,
    bool? reminderEnabled,
    String? reminderTime,
    String? currency,
    double? paidAmount,
  }) =>
      LendedMoney(
        id: id,
        personId: personId ?? this.personId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        isSettled: isSettled ?? this.isSettled,
        date: date ?? this.date,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        notes: notes ?? this.notes,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        currency: currency ?? this.currency,
        paidAmount: paidAmount ?? this.paidAmount,
      );
}

/// One payment against a [LendedMoney] entry: money received back on a loan
/// the user gave, or money the user paid back on one they took.
class LendedPayment {
  final String id;
  final String lendedId;
  final double amount;
  final DateTime date;
  final String notes;
  final DateTime createdAt;
  // The account the payment actually moved (null = the entry's own account)
  // and whether it moved money at all, so deleting the entry reverses
  // exactly what recording it did.
  final String? accountId;
  final bool noTransaction;

  LendedPayment({
    required this.id,
    required this.lendedId,
    required this.amount,
    required this.date,
    this.notes = '',
    DateTime? createdAt,
    this.accountId,
    this.noTransaction = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'lended_id': lendedId,
        'amount': amount,
        'date': date.toIso8601String(),
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'account_id': accountId,
        'no_transaction': noTransaction ? 1 : 0,
      };

  static LendedPayment fromMap(Map<String, dynamic> m) => LendedPayment(
        id: (m['id'] as String?) ?? '',
        lendedId: (m['lended_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        accountId: m['account_id'] as String?,
        noTransaction: (m['no_transaction'] as num?) == 1,
      );
}

/// A single asset entry (product name + value).
class AssetItem {
  final String id;
  String name;
  double value;
  String currency;
  String notes;
  DateTime createdAt;

  AssetItem({
    required this.id,
    required this.name,
    required this.value,
    required this.currency,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'value': value,
        'currency': currency,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  static AssetItem fromMap(Map<String, dynamic> m) => AssetItem(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        value: (m['value'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
      );

  AssetItem copyWith({
    String? name,
    double? value,
    String? currency,
    String? notes,
  }) =>
      AssetItem(
        id: id,
        name: name ?? this.name,
        value: value ?? this.value,
        currency: currency ?? this.currency,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );
}

// ── Budget ────────────────────────────────────────────────────────────────────
class Budget {
  final String id;
  final String categoryId;
  final double amount;
  final String period; // 'monthly' | 'weekly'
  final DateTime createdAt;
  final bool allowRollover;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.period,
    required this.createdAt,
    this.allowRollover = false,
  });

  Budget copyWith({
    String? categoryId,
    double? amount,
    String? period,
    bool? allowRollover,
  }) =>
      Budget(
        id: id,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        period: period ?? this.period,
        createdAt: createdAt,
        allowRollover: allowRollover ?? this.allowRollover,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'category_id': categoryId,
        'amount': amount,
        'period': period,
        'created_at': createdAt.toIso8601String(),
        'allow_rollover': allowRollover ? 1 : 0,
      };

  static Budget fromMap(Map<String, dynamic> m) => Budget(
        id: (m['id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        period: (m['period'] as String?) ?? 'monthly',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        allowRollover: (m['allow_rollover'] as int? ?? 0) == 1,
      );
}

/// Pacing status of a budget relative to elapsed time in the period.
enum BudgetPacingStatus {
  /// Spending rate is equal to or slower than time elapsed (pacing ratio <= 1.0).
  onTrack,

  /// Spending rate is slightly faster than time elapsed (pacing ratio 1.01 - 1.25).
  caution,

  /// Spending rate is significantly faster than time elapsed (pacing ratio > 1.25).
  overPaced,

  /// Current spending has exceeded the total effective budget allowance.
  exceeded,
}

/// Computed daily pacing analysis for a budget or aggregated budgets.
class BudgetPacingInfo {
  final double safeDailyAllowance;
  final double pacingRatio;
  final int daysRemaining;
  final int totalDaysInPeriod;
  final int elapsedDays;
  final double spent;
  final double allowance;
  final double remainingAmount;

  /// Recurring bills that will still be taken before the period ends. Already
  /// spoken for, so the safe figure is what is left after them.
  final double committed;
  final BudgetPacingStatus status;

  const BudgetPacingInfo({
    required this.safeDailyAllowance,
    required this.pacingRatio,
    required this.daysRemaining,
    required this.totalDaysInPeriod,
    required this.elapsedDays,
    required this.spent,
    required this.allowance,
    required this.remainingAmount,
    this.committed = 0,
    required this.status,
  });

  bool get isOnTrack => status == BudgetPacingStatus.onTrack;
  bool get isCaution => status == BudgetPacingStatus.caution;
  bool get isOverPaced => status == BudgetPacingStatus.overPaced;
  bool get isExceeded => status == BudgetPacingStatus.exceeded;
}

class NetWorthSnapshot {
  final String id;
  final String date; // yyyy-MM-dd
  final double totalAccounts;
  final double totalAssets;
  final double netWorth;
  final String currency;

  const NetWorthSnapshot({
    required this.id,
    required this.date,
    required this.totalAccounts,
    required this.totalAssets,
    required this.netWorth,
    required this.currency,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'total_accounts': totalAccounts,
        'total_assets': totalAssets,
        'net_worth': netWorth,
        'currency': currency,
      };

  static NetWorthSnapshot fromMap(Map<String, dynamic> m) => NetWorthSnapshot(
        id: (m['id'] as String?) ?? '',
        date: (m['date'] as String?) ?? '',
        totalAccounts: (m['total_accounts'] as num?)?.toDouble() ?? 0.0,
        totalAssets: (m['total_assets'] as num?)?.toDouble() ?? 0.0,
        netWorth: (m['net_worth'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
      );
}

// ── Recurring History Entry ────────────────────────────────────────────────────
class RecurringHistoryEntry {
  final String id;
  final String recurringId;
  final String action; // 'paid' | 'skipped'
  final DateTime date;
  final double amount;
  final String currency;

  const RecurringHistoryEntry({
    required this.id,
    required this.recurringId,
    required this.action,
    required this.date,
    required this.amount,
    required this.currency,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'recurring_id': recurringId,
        'action': action,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
      };

  static RecurringHistoryEntry fromMap(Map<String, dynamic> m) =>
      RecurringHistoryEntry(
        id: (m['id'] as String?) ?? '',
        recurringId: (m['recurring_id'] as String?) ?? '',
        action: (m['action'] as String?) ?? 'paid',
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
      );
}

// ── Savings Goal ──────────────────────────────────────────────────────────────
class SavingsGoal {
  final String id;
  String name;
  double targetAmount;
  double currentAmount;
  String currency;
  DateTime? targetDate;
  /// What the user intends to put aside every month. When set, it wins over the
  /// amount derived from the target date in plans and forecasts.
  double? monthlyTarget;
  int colorValue;
  bool isCompleted;
  DateTime createdAt;
  DateTime? completedAt;
  String? wishlistItemId;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.currency,
    this.targetDate,
    this.monthlyTarget,
    required this.colorValue,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
    this.wishlistItemId,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'target_amount': targetAmount,
        'current_amount': currentAmount,
        'currency': currency,
        'target_date': targetDate?.toIso8601String(),
        'monthly_target': monthlyTarget,
        'color_value': colorValue,
        'is_completed': isCompleted ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'wishlist_item_id': wishlistItemId,
      };

  static SavingsGoal fromMap(Map<String, dynamic> m) => SavingsGoal(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        targetAmount: (m['target_amount'] as num?)?.toDouble() ?? 0.0,
        currentAmount: (m['current_amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        targetDate: m['target_date'] != null
            ? DateTime.parse(m['target_date'] as String)
            : null,
        monthlyTarget: (m['monthly_target'] as num?)?.toDouble(),
        colorValue: (m['color_value'] as int?) ?? 0xFF6750A4,
        isCompleted: (m['is_completed'] as int? ?? 0) == 1,
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        completedAt: m['completed_at'] != null
            ? DateTime.parse(m['completed_at'] as String)
            : null,
        wishlistItemId: m['wishlist_item_id'] as String?,
      );

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? currency,
    DateTime? targetDate,
    double? monthlyTarget,
    int? colorValue,
    bool? isCompleted,
    DateTime? completedAt,
    String? wishlistItemId,
    bool clearTargetDate = false,
    bool clearMonthlyTarget = false,
    bool clearCompletedAt = false,
    bool clearWishlistItemId = false,
  }) =>
      SavingsGoal(
        id: id,
        name: name ?? this.name,
        targetAmount: targetAmount ?? this.targetAmount,
        currentAmount: currentAmount ?? this.currentAmount,
        currency: currency ?? this.currency,
        targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
        monthlyTarget:
            clearMonthlyTarget ? null : (monthlyTarget ?? this.monthlyTarget),
        colorValue: colorValue ?? this.colorValue,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt,
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
        wishlistItemId: clearWishlistItemId
            ? null
            : (wishlistItemId ?? this.wishlistItemId),
      );
}

// ── Savings Contribution ──────────────────────────────────────────────────────
class SavingsContribution {
  final String id;
  String goalId;
  double amount;
  String accountId;
  String type; // 'contribution' | 'withdrawal'
  DateTime date;
  String note;

  SavingsContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.accountId,
    required this.type,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'goal_id': goalId,
        'amount': amount,
        'account_id': accountId,
        'type': type,
        'date': date.toIso8601String(),
        'note': note,
      };

  static SavingsContribution fromMap(Map<String, dynamic> m) =>
      SavingsContribution(
        id: (m['id'] as String?) ?? '',
        goalId: (m['goal_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        accountId: (m['account_id'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'contribution',
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        note: (m['note'] as String?) ?? '',
      );

  SavingsContribution copyWith({
    String? goalId,
    double? amount,
    String? accountId,
    String? type,
    DateTime? date,
    String? note,
  }) =>
      SavingsContribution(
        id: id,
        goalId: goalId ?? this.goalId,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        type: type ?? this.type,
        date: date ?? this.date,
        note: note ?? this.note,
      );
}

// ── Loans Models ─────────────────────────────────────────────────────────────

class Loan {
  final String id;
  String name;
  double principal;          // original loan amount
  String currency;
  DateTime startDate;
  DateTime endDate;           // duration is derived: endDate - startDate
  double? interestRate;       // annual %, nullable — optional field
  String? accountId;          // account the loan is tied to (nullable — "not linked")
  String? transferAccountId;  // account the loan principal is transferred to (nullable)
  bool reminderEnabled;
  int reminderDay;            // day-of-month (1-31) the payment is due
  String reminderTime;        // 'HH:mm'
  bool isSettled;             // manually markable "paid off" / or auto when totalPaid >= totalOwed
  String notes;
  DateTime createdAt;
  String interestMode;        // 'percent' | 'fixed'
  double? interestFixed;      // total interest as a fixed amount
  String interestTiming;      // 'amortized' | 'upfront' | 'deferred'

  Loan({
    required this.id,
    required this.name,
    required this.principal,
    this.currency = 'EGP',
    required this.startDate,
    required this.endDate,
    this.interestRate,
    this.accountId,
    this.transferAccountId,
    this.reminderEnabled = false,
    this.reminderDay = 1,
    this.reminderTime = '09:00',
    this.isSettled = false,
    this.notes = '',
    DateTime? createdAt,
    this.interestMode = 'percent',
    this.interestFixed,
    this.interestTiming = 'amortized',
  }) : createdAt = createdAt ?? DateTime.now();

  /// The next time this loan falls due, from its own reminder day. A loan
  /// says when the next payment is, not the term it was signed for.
  DateTime get nextDueDate {
    final now = DateTime.now();
    final day = reminderDay.clamp(1, 28);
    var d = DateTime(now.year, now.month, day);
    if (d.isBefore(DateTime(now.year, now.month, now.day))) {
      d = DateTime(now.year, now.month + 1, day);
    }
    return d;
  }

  /// The first month this loan can bill: its start month, unless the reminder
  /// day has already gone by when the loan began, in which case the first
  /// instalment is the following month. A loan entered on the 24th with the
  /// default day of 1 cannot have been due on the 1st, so it must not greet
  /// him as already behind.
  DateTime get firstInstalmentMonth {
    final lastDay = DateTime(startDate.year, startDate.month + 1, 0).day;
    final day = reminderDay.clamp(1, lastDay);
    final firstDue = DateTime(startDate.year, startDate.month, day);
    final began = DateTime(startDate.year, startDate.month, startDate.day);
    if (firstDue.isBefore(began)) {
      return DateTime(startDate.year, startDate.month + 1, 1);
    }
    return DateTime(startDate.year, startDate.month, 1);
  }

  /// The last month the schedule bills. It moves with [firstInstalmentMonth]:
  /// a schedule that starts a month late also ends a month late, so the term
  /// still holds the same number of instalments.
  DateTime get lastInstalmentMonth => DateTime(
      firstInstalmentMonth.year,
      firstInstalmentMonth.month + durationMonths - 1,
      1);

  /// Whole months between start and end, minimum 1, so a same-month
  /// loan never divides by zero.
  int get durationMonths {
    final months =
        (endDate.year - startDate.year) * 12 + (endDate.month - startDate.month);
    return months < 1 ? 1 : months;
  }

  /// Total interest over the loan's life: a fixed amount when
  /// [interestMode] is 'fixed', otherwise flat interest on the principal
  /// (principal * annualRate/100 * years).
  double get totalInterest {
    if (interestMode == 'fixed') {
      final f = interestFixed ?? 0;
      return f > 0 ? f : 0;
    }
    if (interestRate == null || interestRate == 0) return 0;
    final years = durationMonths / 12.0;
    return principal * (interestRate! / 100) * years;
  }

  /// Total payable: principal + total interest.
  double get totalPayable => principal + totalInterest;

  /// The regular monthly principal share (no interest).
  double get monthlyPrincipal => principal / durationMonths;

  /// Even-split monthly payment (principal + interest / months).
  double get monthlyPayment => totalPayable / durationMonths;

  /// Amount due for the payment at zero-based [index], honoring the chosen
  /// interest timing: 'amortized' splits interest across all payments,
  /// 'upfront' adds it all to the first, 'deferred' adds it all to the last.
  double paymentForMonth(int index) {
    final months = durationMonths;
    final base = monthlyPrincipal;
    final interest = totalInterest;
    if (interest <= 0) return base;
    switch (interestTiming) {
      case 'upfront':
        return index == 0 ? base + interest : base;
      case 'deferred':
        return index == months - 1 ? base + interest : base;
      case 'amortized':
      default:
        return base + interest / months;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'principal': principal,
        'currency': currency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'interest_rate': interestRate,
        'account_id': accountId,
        'transfer_account_id': transferAccountId,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_day': reminderDay,
        'reminder_time': reminderTime,
        'is_settled': isSettled ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'interest_mode': interestMode,
        'interest_fixed': interestFixed,
        'interest_timing': interestTiming,
      };

  static Loan fromMap(Map<String, dynamic> m) => Loan(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        principal: (m['principal'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        startDate: m['start_date'] != null
            ? DateTime.parse(m['start_date'] as String)
            : DateTime.now(),
        endDate: m['end_date'] != null
            ? DateTime.parse(m['end_date'] as String)
            : DateTime.now(),
        interestRate: (m['interest_rate'] as num?)?.toDouble(),
        accountId: m['account_id'] as String?,
        transferAccountId: m['transfer_account_id'] as String?,
        reminderEnabled: (m['reminder_enabled'] as int? ?? 0) == 1,
        reminderDay: m['reminder_day'] as int? ?? 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        isSettled: (m['is_settled'] as int? ?? 0) == 1,
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        interestMode: (m['interest_mode'] as String?) ?? 'percent',
        interestFixed: (m['interest_fixed'] as num?)?.toDouble(),
        interestTiming: (m['interest_timing'] as String?) ?? 'amortized',
      );

  Loan copyWith({
    String? name,
    double? principal,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    double? interestRate,
    String? interestMode,
    double? interestFixed,
    String? interestTiming,
    String? accountId,
    String? transferAccountId,
    bool? reminderEnabled,
    int? reminderDay,
    String? reminderTime,
    bool? isSettled,
    String? notes,
    bool clearInterestRate = false,
    bool clearAccount = false,
    bool clearTransferAccount = false,
  }) => Loan(
        id: id,
        name: name ?? this.name,
        principal: principal ?? this.principal,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate: clearInterestRate ? null : (interestRate ?? this.interestRate),
        interestMode: interestMode ?? this.interestMode,
        interestFixed: clearInterestRate
            ? null
            : (interestFixed ?? this.interestFixed),
        interestTiming: interestTiming ?? this.interestTiming,
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        transferAccountId: clearTransferAccount ? null : (transferAccountId ?? this.transferAccountId),
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderTime: reminderTime ?? this.reminderTime,
        isSettled: isSettled ?? this.isSettled,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );
}

class LoanPayment {
  final String id;
  final String loanId;
  final DateTime date;
  final double amount;
  final String currency;
  final String? accountId;   // account debited for this payment, if any
  final String notes;

  /// The schedule month this row settles, 'yyyy-MM'. Null on rows written
  /// before it was recorded, where the month is read from [date].
  final String? settledMonth;

  /// 'logged' when he recorded it, 'seeded' when the add form wrote it for
  /// instalments he said were already paid.
  final String origin;

  /// A skipped instalment is stored as a zero-amount payment. It advances
  /// the schedule but never counts toward paid progress.
  bool get isSkipped => amount <= 0;

  const LoanPayment({
    required this.id,
    required this.loanId,
    required this.date,
    required this.amount,
    required this.currency,
    this.accountId,
    this.notes = '',
    this.settledMonth,
    this.origin = 'logged',
  });

  LoanPayment copyWith({
    double? amount,
    DateTime? date,
    String? accountId,
    String? notes,
    String? settledMonth,
    String? origin,
  }) =>
      LoanPayment(
        id: id,
        loanId: loanId,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        currency: currency,
        accountId: accountId ?? this.accountId,
        notes: notes ?? this.notes,
        settledMonth: settledMonth ?? this.settledMonth,
        origin: origin ?? this.origin,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'loan_id': loanId,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
        'account_id': accountId,
        'notes': notes,
        'settled_month': settledMonth,
        'origin': origin,
      };

  static LoanPayment fromMap(Map<String, dynamic> m) => LoanPayment(
        id: (m['id'] as String?) ?? '',
        loanId: (m['loan_id'] as String?) ?? '',
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        accountId: m['account_id'] as String?,
        notes: (m['notes'] as String?) ?? '',
        settledMonth: m['settled_month'] as String?,
        origin: (m['origin'] as String?) ?? 'logged',
      );
}

class TransactionPreset {
  final String id;
  String title;
  String type; // expense | income | transfer
  double amount;
  String accountId;
  String categoryId;
  String currency;
  String note;
  int colorValue;
  int iconCodePoint;
  int orderIndex;
  DateTime createdAt;
  String? toAccountId;
  double? toAmount;

  /// 'fixed' logs [amount] on tap; 'ask' opens the entry screen so the amount
  /// is typed each time.
  String amountMode;
  DateTime? lastUsedAt;

  bool get isTransfer => type == 'transfer';
  bool get asksAmount => amountMode == 'ask';

  TransactionPreset({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    this.currency = '',
    this.note = '',
    required this.colorValue,
    this.iconCodePoint = 0,
    this.orderIndex = 0,
    DateTime? createdAt,
    this.toAccountId,
    this.toAmount,
    this.amountMode = 'fixed',
    this.lastUsedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type,
        'amount': amount,
        'account_id': accountId,
        'category_id': categoryId,
        'currency': currency,
        'note': note,
        'color_value': colorValue,
        'icon_code_point': iconCodePoint,
        'order_index': orderIndex,
        'created_at': createdAt.toIso8601String(),
        'to_account_id': toAccountId,
        'to_amount': toAmount,
        'amount_mode': amountMode,
        'last_used_at': lastUsedAt?.toIso8601String(),
      };

  static TransactionPreset fromMap(Map<String, dynamic> m) => TransactionPreset(
        id: (m['id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'expense',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        accountId: (m['account_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        currency: (m['currency'] as String?) ?? '',
        note: (m['note'] as String?) ?? '',
        colorValue: (m['color_value'] as int?) ?? 0xFF2196F3,
        iconCodePoint: (m['icon_code_point'] as int?) ?? 0,
        orderIndex: (m['order_index'] as int?) ?? 0,
        createdAt: m['created_at'] != null
            ? DateTime.tryParse(m['created_at'] as String) ?? DateTime.now()
            : DateTime.now(),
        toAccountId: (m['to_account_id'] as String?)?.isNotEmpty == true
            ? m['to_account_id'] as String
            : null,
        toAmount: (m['to_amount'] as num?)?.toDouble(),
        amountMode: (m['amount_mode'] as String?) == 'ask' ? 'ask' : 'fixed',
        lastUsedAt: m['last_used_at'] != null
            ? DateTime.tryParse(m['last_used_at'] as String)
            : null,
      );

  TransactionPreset copyWith({
    String? title,
    String? type,
    double? amount,
    String? accountId,
    String? categoryId,
    String? currency,
    String? note,
    int? colorValue,
    int? iconCodePoint,
    int? orderIndex,
    String? toAccountId,
    bool clearToAccountId = false,
    double? toAmount,
    bool clearToAmount = false,
    String? amountMode,
    DateTime? lastUsedAt,
  }) =>
      TransactionPreset(
        id: id,
        title: title ?? this.title,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        currency: currency ?? this.currency,
        note: note ?? this.note,
        colorValue: colorValue ?? this.colorValue,
        iconCodePoint: iconCodePoint ?? this.iconCodePoint,
        orderIndex: orderIndex ?? this.orderIndex,
        createdAt: createdAt,
        toAccountId:
            clearToAccountId ? null : (toAccountId ?? this.toAccountId),
        toAmount: clearToAmount ? null : (toAmount ?? this.toAmount),
        amountMode: amountMode ?? this.amountMode,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      );
}

class TransactionSplit {
  final String id;
  final String transactionId;
  final String categoryId;
  final double amount;
  final String note;

  const TransactionSplit({
    required this.id,
    required this.transactionId,
    required this.categoryId,
    required this.amount,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'transaction_id': transactionId,
        'category_id': categoryId,
        'amount': amount,
        'note': note,
      };

  static TransactionSplit fromMap(Map<String, dynamic> m) => TransactionSplit(
        id: (m['id'] as String?) ?? '',
        transactionId: (m['transaction_id'] as String?) ?? '',
        categoryId: (m['category_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        note: (m['note'] as String?) ?? '',
      );

  TransactionSplit copyWith({
    String? categoryId,
    double? amount,
    String? note,
  }) =>
      TransactionSplit(
        id: id,
        transactionId: transactionId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        note: note ?? this.note,
      );
}

/// One account's share of a transaction paid from several accounts.
class AccountSplit {
  final String id;
  final String transactionId;
  final String accountId;
  final double amount;

  const AccountSplit({
    required this.id,
    required this.transactionId,
    required this.accountId,
    required this.amount,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'transaction_id': transactionId,
        'account_id': accountId,
        'amount': amount,
      };

  static AccountSplit fromMap(Map<String, dynamic> m) => AccountSplit(
        id: (m['id'] as String?) ?? '',
        transactionId: (m['transaction_id'] as String?) ?? '',
        accountId: (m['account_id'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
      );

  AccountSplit copyWith({String? accountId, double? amount}) => AccountSplit(
        id: id,
        transactionId: transactionId,
        accountId: accountId ?? this.accountId,
        amount: amount ?? this.amount,
      );
}

/// Represents the calculated billing cycle, utilization, and settlement status for a credit card.
class CreditCardStatement {
  final Account account;
  final DateTime? statementDate;
  final DateTime? previousStatementDate;
  final DateTime? dueDate;
  final double statementBalance;

  /// Where [statementBalance] came from: the bank's own message he accepted,
  /// his typing, or the app's arithmetic. Drawn as a line under the figure, so
  /// a number he did not type and the app did not work out can never look like
  /// one it did.
  final StatementSource statementSource;
  final double unbilledBalance;
  final double totalOutstandingDebt;
  final double creditLimit;
  final double availableCredit;
  final double utilizationPercent;
  final double minPaymentAmount;
  final int? daysUntilDue;
  final bool isDueSoon;
  final bool isOverdue;
  final bool isFullyPaid;

  const CreditCardStatement({
    required this.account,
    this.statementDate,
    this.previousStatementDate,
    this.dueDate,
    required this.statementBalance,
    this.statementSource = StatementSource.calculated,
    required this.unbilledBalance,
    required this.totalOutstandingDebt,
    required this.creditLimit,
    required this.availableCredit,
    required this.utilizationPercent,
    required this.minPaymentAmount,
    this.daysUntilDue,
    required this.isDueSoon,
    required this.isOverdue,
    required this.isFullyPaid,
  });

  String get utilizationTier {
    if (utilizationPercent < 30.0) return 'low';
    if (utilizationPercent <= 70.0) return 'moderate';
    return 'high';
  }
}

/// Monthly story review / digest snapshot model for Expensy Wrapped.

// ── Gam3ya (rotating savings circle) ────────────────────────────────────────
/// A جمعية: everyone pays [monthlyAmount] for [durationMonths], and each member
/// takes the whole pot on their turn. This model only tracks the schedule; the
/// money itself still moves through ordinary transactions.
class Gam3ya {
  final String id;
  String name;
  double monthlyAmount;
  int durationMonths;
  DateTime startDate;
  int monthsPaid; // months already paid before the app started tracking
  int turnMonth; // 1-based month in which the pot is received
  // Whether turnMonth was actually chosen. Every circle created before build
  // 74 carries turn_month 1 from an old default that the app cannot tell
  // apart from a real month-1 turn, so a position is only trusted when this
  // flag says it was set. A stored 1 with the flag off reads as unset.
  bool turnMonthSet;
  String? accountId;
  String currency;
  bool payoutReceived;
  String notes;
  DateTime createdAt;
  int memberCount; // 0 = same as durationMonths (one slot per period)
  double? adminFee; // total admin/service fee deducted from the payout
  String frequency; // 'monthly' | 'biweekly' | 'weekly'
  bool reminderEnabled;
  int reminderDay;
  String reminderTime;
  bool autoPay;

  Gam3ya({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.durationMonths,
    required this.startDate,
    this.monthsPaid = 0,
    this.turnMonth = 1,
    this.turnMonthSet = false,
    this.accountId,
    this.currency = 'EGP',
    this.payoutReceived = false,
    this.notes = '',
    DateTime? createdAt,
    this.memberCount = 0,
    this.adminFee,
    this.frequency = 'monthly',
    this.reminderEnabled = false,
    this.reminderDay = 1,
    this.reminderTime = '09:00',
    this.autoPay = false,
  }) : createdAt = createdAt ?? DateTime.now();

  int get effectiveMemberCount =>
      memberCount > 0 ? memberCount : durationMonths;

  double get totalToPay => monthlyAmount * durationMonths;

  /// The pot the user receives on their turn: contribution x members,
  /// minus any admin/service fee.
  double get payoutAmount =>
      monthlyAmount * effectiveMemberCount - (adminFee ?? 0);

  /// The due date of the contribution period at [index] (0 based),
  /// stepping by the circle's frequency.
  DateTime dueDateForMonth(int index) {
    if (frequency == 'weekly') {
      return DateTime(startDate.year, startDate.month, startDate.day)
          .add(Duration(days: 7 * index));
    }
    if (frequency == 'biweekly') {
      return DateTime(startDate.year, startDate.month, startDate.day)
          .add(Duration(days: 14 * index));
    }
    final m = DateTime(startDate.year, startDate.month + index, 1);
    final lastDay = DateTime(m.year, m.month + 1, 0).day;
    final day = startDate.day < 1
        ? 1
        : (startDate.day > lastDay ? lastDay : startDate.day);
    return DateTime(m.year, m.month, day);
  }

  /// Circle months whose due date has already arrived by [today].
  int elapsedMonths(DateTime today) {
    final t = DateTime(today.year, today.month, today.day);
    var count = 0;
    for (var i = 0; i < durationMonths; i++) {
      if (dueDateForMonth(i).isAfter(t)) break;
      count++;
    }
    return count;
  }

  /// Contributions paid so far: [monthsPaid] entered manually for the
  /// pre-tracking period plus [tracked] payments recorded in the app
  /// (gam3ya_payments). Time passing never marks a contribution paid -
  /// only an actual payment does.
  int paidMonths(DateTime today, {int tracked = 0}) {
    final v = monthsPaid + tracked;
    return v < 0 ? 0 : (v > durationMonths ? durationMonths : v);
  }

  int remainingMonths(DateTime today, {int tracked = 0}) {
    final v = durationMonths - paidMonths(today, tracked: tracked);
    return v < 0 ? 0 : v;
  }

  double paidAmount(DateTime today, {int tracked = 0}) =>
      monthlyAmount * paidMonths(today, tracked: tracked);

  /// A turn of 0 means the circle has no position the app can trust yet. The
  /// forecast must not invent one: an unset turn is what the Outlook card
  /// names on its face instead of assuming a payout.
  bool get hasTurn =>
      turnMonthSet && turnMonth >= 1 && turnMonth <= durationMonths;

  DateTime? get payoutDate => hasTurn ? dueDateForMonth(turnMonth - 1) : null;

  /// The turn a recorded payout points at: the first period whose due date is
  /// on or after the day the pot arrived. Null when no payout date is known,
  /// which is the case for a circle marked received without a transaction.
  int? derivedTurnMonth(DateTime? paidOn) {
    if (paidOn == null || durationMonths < 1) return null;
    final day = DateTime(paidOn.year, paidOn.month, paidOn.day);
    for (var i = 0; i < durationMonths; i++) {
      if (!day.isAfter(dueDateForMonth(i))) return i + 1;
    }
    return durationMonths;
  }

  bool payoutDue(DateTime today) {
    if (payoutReceived) return false;
    final date = payoutDate;
    if (date == null) return false;
    final d = DateTime(date.year, date.month, date.day);
    final t = DateTime(today.year, today.month, today.day);
    return !t.isBefore(d);
  }

  bool isFinished(DateTime today, {int tracked = 0}) =>
      remainingMonths(today, tracked: tracked) == 0 && payoutReceived;

  DateTime? nextDueDate(DateTime today, {int tracked = 0}) {
    final paid = paidMonths(today, tracked: tracked);
    if (paid >= durationMonths) return null;
    return dueDateForMonth(paid);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'monthly_amount': monthlyAmount,
        'duration_months': durationMonths,
        'start_date': startDate.toIso8601String(),
        'months_paid': monthsPaid,
        'turn_month': turnMonth,
        'turn_month_set': turnMonthSet ? 1 : 0,
        'account_id': accountId,
        'currency': currency,
        'payout_received': payoutReceived ? 1 : 0,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'member_count': memberCount,
        'admin_fee': adminFee,
        'frequency': frequency,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_day': reminderDay,
        'reminder_time': reminderTime,
        'auto_pay': autoPay ? 1 : 0,
      };

  static Gam3ya fromMap(Map<String, dynamic> m) => Gam3ya(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        monthlyAmount: (m['monthly_amount'] as num?)?.toDouble() ?? 0.0,
        durationMonths: (m['duration_months'] as num?)?.toInt() ?? 1,
        startDate: m['start_date'] != null
            ? DateTime.parse(m['start_date'] as String)
            : DateTime.now(),
        monthsPaid: (m['months_paid'] as num?)?.toInt() ?? 0,
        turnMonth: (m['turn_month'] as num?)?.toInt() ?? 1,
        // Absent in rows and backups written before build 74: an old row's
        // turn_month is a default, not a position he chose.
        turnMonthSet: (m['turn_month_set'] as num?)?.toInt() == 1,
        accountId: m['account_id'] as String?,
        currency: (m['currency'] as String?) ?? 'EGP',
        payoutReceived: (m['payout_received'] as num?)?.toInt() == 1,
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : null,
        memberCount: (m['member_count'] as num?)?.toInt() ?? 0,
        adminFee: (m['admin_fee'] as num?)?.toDouble(),
        frequency: (m['frequency'] as String?) ?? 'monthly',
        reminderEnabled: (m['reminder_enabled'] as num?)?.toInt() == 1,
        reminderDay: (m['reminder_day'] as num?)?.toInt() ?? 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        autoPay: (m['auto_pay'] as num?)?.toInt() == 1,
      );

  Gam3ya copyWith({
    String? name,
    double? monthlyAmount,
    int? durationMonths,
    DateTime? startDate,
    int? monthsPaid,
    int? turnMonth,
    bool? turnMonthSet,
    String? accountId,
    String? currency,
    bool? payoutReceived,
    String? notes,
    int? memberCount,
    double? adminFee,
    String? frequency,
    bool? reminderEnabled,
    int? reminderDay,
    String? reminderTime,
    bool? autoPay,
    bool clearAccount = false,
    bool clearAdminFee = false,
  }) =>
      Gam3ya(
        id: id,
        name: name ?? this.name,
        monthlyAmount: monthlyAmount ?? this.monthlyAmount,
        durationMonths: durationMonths ?? this.durationMonths,
        startDate: startDate ?? this.startDate,
        monthsPaid: monthsPaid ?? this.monthsPaid,
        turnMonth: turnMonth ?? this.turnMonth,
        turnMonthSet: turnMonthSet ?? this.turnMonthSet,
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        currency: currency ?? this.currency,
        payoutReceived: payoutReceived ?? this.payoutReceived,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        memberCount: memberCount ?? this.memberCount,
        adminFee: clearAdminFee ? null : (adminFee ?? this.adminFee),
        frequency: frequency ?? this.frequency,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderTime: reminderTime ?? this.reminderTime,
        autoPay: autoPay ?? this.autoPay,
      );
}

/// One paid Gam3ya contribution. [transactionId] links the generated
/// expense transaction for two-way sync.
class Gam3yaPaymentRecord {
  final String id;
  final String gam3yaId;
  final int monthIndex; // 0-based contribution period
  final String? transactionId;
  DateTime date;
  double amount;
  String currency;
  String? accountId;
  String notes;
  DateTime createdAt;

  /// A skipped period: recorded, but no money moved.
  bool get isSkipped => transactionId == null && amount <= 0;

  Gam3yaPaymentRecord({
    required this.id,
    required this.gam3yaId,
    required this.monthIndex,
    this.transactionId,
    required this.date,
    required this.amount,
    this.currency = 'EGP',
    this.accountId,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'gam3ya_id': gam3yaId,
        'month_index': monthIndex,
        'transaction_id': transactionId,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
        'account_id': accountId,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  static Gam3yaPaymentRecord fromMap(Map<String, dynamic> m) => Gam3yaPaymentRecord(
        id: (m['id'] as String?) ?? '',
        gam3yaId: (m['gam3ya_id'] as String?) ?? '',
        monthIndex: (m['month_index'] as num?)?.toInt() ?? 0,
        transactionId: m['transaction_id'] as String?,
        date: m['date'] != null
            ? DateTime.parse(m['date'] as String)
            : DateTime.now(),
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        accountId: m['account_id'] as String?,
        notes: (m['notes'] as String?) ?? '',
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : null,
      );
}

class ExpensyWrappedData {
  final DateTime month;
  final double totalInflow;
  final double totalOutflow;
  final double netSaved;
  final double savingsRate;
  final String? topCategoryId;
  final double topCategoryAmount;
  final double topCategoryPercent;
  final AppTransaction? biggestSplurge;
  final double biggestSplurgeAmount;
  final int zeroSpendDays;
  final int totalDaysInMonth;

  const ExpensyWrappedData({
    required this.month,
    required this.totalInflow,
    required this.totalOutflow,
    required this.netSaved,
    required this.savingsRate,
    this.topCategoryId,
    this.topCategoryAmount = 0.0,
    this.topCategoryPercent = 0.0,
    this.biggestSplurge,
    this.biggestSplurgeAmount = 0.0,
    required this.zeroSpendDays,
    required this.totalDaysInMonth,
  });
}

class Certificate {
  final String id;
  String name;
  double amount;
  String currency;
  DateTime startDate;
  DateTime endDate;
  double interestRate;
  String collectionType; // daily | monthly | yearly
  int collectionDay;
  double? customPayoutAmount;
  String accountId;
  bool reminderEnabled;
  String reminderTime;
  bool reminderEarlyEnabled;
  String notes;
  bool isSettled;
  DateTime createdAt;
  DateTime? lastCollectedDate;
  double totalCollectedAmount;

  Certificate({
    required this.id,
    required this.name,
    required this.amount,
    this.currency = 'EGP',
    required this.startDate,
    required this.endDate,
    required this.interestRate,
    this.collectionType = 'monthly',
    this.collectionDay = 1,
    this.customPayoutAmount,
    required this.accountId,
    this.reminderEnabled = false,
    this.reminderTime = '09:00',
    this.reminderEarlyEnabled = false,
    this.notes = '',
    this.isSettled = false,
    DateTime? createdAt,
    this.lastCollectedDate,
    this.totalCollectedAmount = 0.0,
  }) : createdAt = createdAt ?? DateTime.now();

  double get periodicPayout {
    if (customPayoutAmount != null && customPayoutAmount! > 0) {
      return customPayoutAmount!;
    }
    final annualYield = amount * (interestRate / 100.0);
    switch (collectionType) {
      case 'daily':
        return annualYield / 365.0;
      case 'yearly':
        return annualYield;
      case 'monthly':
      default:
        return annualYield / 12.0;
    }
  }

  int get totalDays => endDate.difference(startDate).inDays.clamp(1, 36500);

  double get totalExpectedReturn {
    final annualYield = amount * (interestRate / 100.0);
    final days = endDate.difference(startDate).inDays;
    if (days <= 0) return 0.0;
    return (annualYield / 365.0) * days;
  }

  double get progress {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0;
    if (now.isAfter(endDate)) return 1.0;
    final totalMs = endDate.difference(startDate).inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final elapsedMs = now.difference(startDate).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  // Returns the single next uncollected period date after [lastCollectedDate ?? startDate]
  // without skipping elapsed cycles, enabling bounded catch-up in [checkAndProcessCertificates].
  DateTime? get nextUncollectedPeriodDate {
    if (isSettled) return null;
    final anchor = lastCollectedDate ?? startDate;
    final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    if (!anchorDay.isBefore(endDay)) return null;

    DateTime candidate;
    switch (collectionType) {
      case 'daily':
        candidate = anchorDay.add(const Duration(days: 1));
        break;
      case 'yearly':
        final year = anchor.year + 1;
        final maxDays = DateTime(year, anchor.month + 1, 0).day;
        candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        break;
      case 'monthly':
      default:
        int year = anchor.year;
        int month = anchor.month + 1;
        if (month > 12) {
          year++;
          month = 1;
        }
        final maxDays = DateTime(year, month + 1, 0).day;
        candidate = DateTime(year, month, collectionDay.clamp(1, maxDays));
        break;
    }

    if (candidate.isAfter(endDay)) return endDay;
    return candidate;
  }

  DateTime? get nextCollectionDate => nextCollectionDateAt(DateTime.now());

  // Computes the current/upcoming collection date relative to [nowOverride ?? DateTime.now()].
  // Uses date-only comparison so due-day checks at any time 00:00..23:59 return today.
  DateTime? nextCollectionDateAt([DateTime? nowOverride]) {
    if (isSettled) return null;
    final now = nowOverride ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    if (today.isAfter(endDay)) return null;
    final anchor = lastCollectedDate ?? startDate;

    DateTime candidate;
    switch (collectionType) {
      case 'daily':
        candidate = DateTime(anchor.year, anchor.month, anchor.day)
            .add(const Duration(days: 1));
        if (candidate.isBefore(today)) {
          candidate = today;
        }
        break;
      case 'yearly':
        int year = anchor.year + 1;
        int maxDays = DateTime(year, anchor.month + 1, 0).day;
        candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        while (candidate.isBefore(today)) {
          year++;
          maxDays = DateTime(year, anchor.month + 1, 0).day;
          candidate = DateTime(year, anchor.month, collectionDay.clamp(1, maxDays));
        }
        break;
      case 'monthly':
      default:
        int year = anchor.year;
        int month = anchor.month + 1;
        if (month > 12) {
          year++;
          month = 1;
        }
        final maxDays = DateTime(year, month + 1, 0).day;
        final day = collectionDay.clamp(1, maxDays);
        candidate = DateTime(year, month, day);
        while (candidate.isBefore(today)) {
          month++;
          if (month > 12) {
            year++;
            month = 1;
          }
          final mDays = DateTime(year, month + 1, 0).day;
          candidate = DateTime(year, month, collectionDay.clamp(1, mDays));
        }
        break;
    }

    if (candidate.isAfter(endDay)) return endDate;
    return candidate;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'currency': currency,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'interest_rate': interestRate,
        'collection_type': collectionType,
        'collection_day': collectionDay,
        'custom_payout_amount': customPayoutAmount,
        'account_id': accountId,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime,
        'reminder_early_enabled': reminderEarlyEnabled ? 1 : 0,
        'notes': notes,
        'is_settled': isSettled ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'last_collected_date': lastCollectedDate?.toIso8601String(),
        'total_collected_amount': totalCollectedAmount,
      };

  static Certificate fromMap(Map<String, dynamic> m) => Certificate(
        id: (m['id'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
        currency: (m['currency'] as String?) ?? 'EGP',
        startDate: m['start_date'] != null
            ? DateTime.parse(m['start_date'] as String)
            : DateTime.now(),
        endDate: m['end_date'] != null
            ? DateTime.parse(m['end_date'] as String)
            : DateTime.now().add(const Duration(days: 365)),
        interestRate: (m['interest_rate'] as num?)?.toDouble() ?? 0.0,
        collectionType: (m['collection_type'] as String?) ?? 'monthly',
        collectionDay: (m['collection_day'] as int?) ?? 1,
        customPayoutAmount: (m['custom_payout_amount'] as num?)?.toDouble(),
        accountId: (m['account_id'] as String?) ?? '',
        reminderEnabled: (m['reminder_enabled'] as int? ?? 0) == 1,
        reminderTime: (m['reminder_time'] as String?) ?? '09:00',
        reminderEarlyEnabled: (m['reminder_early_enabled'] as int? ?? 0) == 1,
        notes: (m['notes'] as String?) ?? '',
        isSettled: (m['is_settled'] as int? ?? 0) == 1,
        createdAt: m['created_at'] != null
            ? DateTime.parse(m['created_at'] as String)
            : DateTime.now(),
        lastCollectedDate: m['last_collected_date'] != null
            ? DateTime.parse(m['last_collected_date'] as String)
            : null,
        totalCollectedAmount:
            (m['total_collected_amount'] as num?)?.toDouble() ?? 0.0,
      );

  Certificate copyWith({
    String? name,
    double? amount,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    double? interestRate,
    String? collectionType,
    int? collectionDay,
    double? customPayoutAmount,
    String? accountId,
    bool? reminderEnabled,
    String? reminderTime,
    bool? reminderEarlyEnabled,
    String? notes,
    bool? isSettled,
    DateTime? lastCollectedDate,
    double? totalCollectedAmount,
    bool clearCustomPayout = false,
  }) =>
      Certificate(
        id: id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate: interestRate ?? this.interestRate,
        collectionType: collectionType ?? this.collectionType,
        collectionDay: collectionDay ?? this.collectionDay,
        customPayoutAmount: clearCustomPayout
            ? null
            : (customPayoutAmount ?? this.customPayoutAmount),
        accountId: accountId ?? this.accountId,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        reminderEarlyEnabled: reminderEarlyEnabled ?? this.reminderEarlyEnabled,
        notes: notes ?? this.notes,
        isSettled: isSettled ?? this.isSettled,
        createdAt: createdAt,
        lastCollectedDate: lastCollectedDate ?? this.lastCollectedDate,
        totalCollectedAmount: totalCollectedAmount ?? this.totalCollectedAmount,
      );
}



// ── Account activity ────────────────────────────────────────────────────────
/// Which family of record moved an account balance without being a
/// transaction row.
enum AccountMovementKind {
  loan,
  loanPayment,
  savingsContribution,
  savingsWithdrawal,
  lending,
}

/// One non-transaction movement that changed an account balance.
///
/// A balance is kept by transactions *and* by loans, loan payments, savings
/// contributions and lending entries. A screen that reads only `transactions`
/// shows a balance it cannot explain, so those movements are surfaced through
/// `AppProvider.accountMovements` and drawn next to the account's history.
class AccountMovement {
  final AccountMovementKind kind;
  final String label;
  final double amount; // signed: positive credits the account, negative debits
  final DateTime date;
  final String? refId;

  const AccountMovement({
    required this.kind,
    required this.label,
    required this.amount,
    required this.date,
    this.refId,
  });

  bool get isIncome => amount > 0;
  double get absAmount => amount.abs();
}

/// Where a recorded balance change came from.
enum BalanceEditSource {
  /// The balance field in the account or card editor.
  edit,

  /// The card's reconcile action, which sets the stored balance to the one
  /// its transactions add up to.
  reconcile,

  /// A gold account repriced from the live gold rate. Never something he did.
  gold;

  static BalanceEditSource parse(String raw) => switch (raw) {
        'reconcile' => BalanceEditSource.reconcile,
        'gold' => BalanceEditSource.gold,
        _ => BalanceEditSource.edit,
      };

  String get key => name;
}

/// One recorded balance change: what it was, what it became, when, and why.
///
/// This is the only trace a hand-edited balance leaves. It is not a
/// transaction and carries no category, so it never counts as income or
/// spending.
class BalanceEdit {
  final String id;
  final String accountId;
  final double oldBalance;
  final double newBalance;
  final double delta;
  final BalanceEditSource source;

  /// The entry this edit wrote, when it wrote one: the balance correction he
  /// can open from the tile. Null for an edit logged before build 123 and for
  /// a gold repricing, which writes no row.
  final String? transactionId;
  final String? note;
  final DateTime createdAt;

  const BalanceEdit({
    required this.id,
    required this.accountId,
    required this.oldBalance,
    required this.newBalance,
    required this.delta,
    required this.source,
    required this.createdAt,
    this.transactionId,
    this.note,
  });

  bool get isIncrease => delta > 0;
  double get absDelta => delta.abs();

  factory BalanceEdit.fromMap(Map<String, dynamic> m) => BalanceEdit(
        id: m['id'] as String,
        accountId: m['account_id'] as String,
        oldBalance: ((m['old_balance'] as num?) ?? 0).toDouble(),
        newBalance: ((m['new_balance'] as num?) ?? 0).toDouble(),
        delta: ((m['delta'] as num?) ?? 0).toDouble(),
        source: BalanceEditSource.parse((m['source'] as String?) ?? 'edit'),
        transactionId: m['transaction_id'] as String?,
        note: m['note'] as String?,
        createdAt: DateTime.tryParse((m['created_at'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'account_id': accountId,
        'old_balance': oldBalance,
        'new_balance': newBalance,
        'delta': delta,
        'source': source.key,
        'transaction_id': transactionId,
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };
}

// ── Bank reader ─────────────────────────────────────────────────────────────

/// Where a card's statement figure came from.
enum StatementSource {
  /// The bank said so, in a message he accepted.
  bank,

  /// He typed it.
  typed,

  /// The app worked it out from the entries it holds.
  calculated;

  static StatementSource parse(String? raw) =>
      StatementSource.values.firstWhere(
        (s) => s.name == raw,
        orElse: () => StatementSource.calculated,
      );

  String get key => name;
}

/// One message the bank sent, as the reader saw it: the raw text exactly as it
/// arrived, the parse kept beside it, and what he decided about it.
///
/// The raw text never leaves this row. A parse that turns out wrong can be
/// re-read, argued with and shown to him, and a message he rejected stays
/// rejected instead of coming back on the next scan.
class BankMessage {
  /// The phone's id for the message, or a digest of (sender, time, text) when
  /// the phone had none. Unique, so re-reading the inbox stores nothing twice.
  final String id;
  final String sender;
  final String body;
  final DateTime receivedAt;
  final DateTime storedAt;

  /// 'pending' until he decides, then 'accepted' or 'rejected'.
  final String state;
  final BankParse? parse;

  /// The entry acceptance wrote, when it wrote one.
  final String? transactionId;
  final DateTime? decidedAt;

  const BankMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.receivedAt,
    required this.storedAt,
    this.state = 'pending',
    this.parse,
    this.transactionId,
    this.decidedAt,
  });

  bool get isPending => state == 'pending';
  bool get isAccepted => state == 'accepted';
  bool get isRejected => state == 'rejected';

  BankMessage copyWith({
    String? state,
    BankParse? parse,
    String? transactionId,
    DateTime? decidedAt,
  }) =>
      BankMessage(
        id: id,
        sender: sender,
        body: body,
        receivedAt: receivedAt,
        storedAt: storedAt,
        state: state ?? this.state,
        parse: parse ?? this.parse,
        transactionId: transactionId ?? this.transactionId,
        decidedAt: decidedAt ?? this.decidedAt,
      );

  factory BankMessage.fromMap(Map<String, dynamic> m) => BankMessage(
        id: m['id'] as String,
        sender: (m['sender'] as String?) ?? '',
        body: (m['body'] as String?) ?? '',
        receivedAt: DateTime.tryParse((m['received_at'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        storedAt: DateTime.tryParse((m['stored_at'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        state: (m['state'] as String?) ?? 'pending',
        parse: BankParse.fromJsonString(m['parse_json'] as String?),
        transactionId: m['transaction_id'] as String?,
        decidedAt: DateTime.tryParse((m['decided_at'] as String?) ?? ''),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'sender': sender,
        'body': body,
        'received_at': receivedAt.toIso8601String(),
        'stored_at': storedAt.toIso8601String(),
        'state': state,
        'parse_json': parse == null ? null : _jsonOf(parse!),
        'transaction_id': transactionId,
        'decided_at': decidedAt?.toIso8601String(),
      };

  static String _jsonOf(BankParse p) => jsonEncode(p.toJson());
}
