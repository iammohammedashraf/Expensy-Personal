// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _balanceMeta =
      const VerificationMeta('balance');
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
      'balance', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _excludeFromTotalMeta =
      const VerificationMeta('excludeFromTotal');
  @override
  late final GeneratedColumn<int> excludeFromTotal = GeneratedColumn<int>(
      'exclude_from_total', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goldKaratMeta =
      const VerificationMeta('goldKarat');
  @override
  late final GeneratedColumn<int> goldKarat = GeneratedColumn<int>(
      'gold_karat', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _goldGramsMeta =
      const VerificationMeta('goldGrams');
  @override
  late final GeneratedColumn<double> goldGrams = GeneratedColumn<double>(
      'gold_grams', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _cardHolderNameMeta =
      const VerificationMeta('cardHolderName');
  @override
  late final GeneratedColumn<String> cardHolderName = GeneratedColumn<String>(
      'card_holder_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardNumberLast4Meta =
      const VerificationMeta('cardNumberLast4');
  @override
  late final GeneratedColumn<String> cardNumberLast4 = GeneratedColumn<String>(
      'card_number_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardExpiryMeta =
      const VerificationMeta('cardExpiry');
  @override
  late final GeneratedColumn<String> cardExpiry = GeneratedColumn<String>(
      'card_expiry', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statementDayMeta =
      const VerificationMeta('statementDay');
  @override
  late final GeneratedColumn<int> statementDay = GeneratedColumn<int>(
      'statement_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
      'due_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _minPaymentAmountMeta =
      const VerificationMeta('minPaymentAmount');
  @override
  late final GeneratedColumn<double> minPaymentAmount = GeneratedColumn<double>(
      'min_payment_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _minPaymentPercentMeta =
      const VerificationMeta('minPaymentPercent');
  @override
  late final GeneratedColumn<double> minPaymentPercent =
      GeneratedColumn<double>('min_payment_percent', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _creditReminderEnabledMeta =
      const VerificationMeta('creditReminderEnabled');
  @override
  late final GeneratedColumn<int> creditReminderEnabled = GeneratedColumn<int>(
      'credit_reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _creditReminderTimeMeta =
      const VerificationMeta('creditReminderTime');
  @override
  late final GeneratedColumn<String> creditReminderTime =
      GeneratedColumn<String>('credit_reminder_time', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('09:00'));
  static const VerificationMeta _creditEarlyReminderEnabledMeta =
      const VerificationMeta('creditEarlyReminderEnabled');
  @override
  late final GeneratedColumn<int> creditEarlyReminderEnabled =
      GeneratedColumn<int>('credit_early_reminder_enabled', aliasedName, true,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _linkedAccountIdMeta =
      const VerificationMeta('linkedAccountId');
  @override
  late final GeneratedColumn<String> linkedAccountId = GeneratedColumn<String>(
      'linked_account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _orderIndexMeta =
      const VerificationMeta('orderIndex');
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
      'order_index', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _excludeFromBankTotalMeta =
      const VerificationMeta('excludeFromBankTotal');
  @override
  late final GeneratedColumn<int> excludeFromBankTotal = GeneratedColumn<int>(
      'exclude_from_bank_total', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _setAsideMeta =
      const VerificationMeta('setAside');
  @override
  late final GeneratedColumn<int> setAside = GeneratedColumn<int>(
      'set_aside', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dontLinkToCardMeta =
      const VerificationMeta('dontLinkToCard');
  @override
  late final GeneratedColumn<int> dontLinkToCard = GeneratedColumn<int>(
      'dont_link_to_card', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _walletPhoneMeta =
      const VerificationMeta('walletPhone');
  @override
  late final GeneratedColumn<String> walletPhone = GeneratedColumn<String>(
      'wallet_phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _savingsTargetMeta =
      const VerificationMeta('savingsTarget');
  @override
  late final GeneratedColumn<double> savingsTarget = GeneratedColumn<double>(
      'savings_target', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _savingsYieldMeta =
      const VerificationMeta('savingsYield');
  @override
  late final GeneratedColumn<double> savingsYield = GeneratedColumn<double>(
      'savings_yield', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _savingsLockUntilMeta =
      const VerificationMeta('savingsLockUntil');
  @override
  late final GeneratedColumn<String> savingsLockUntil = GeneratedColumn<String>(
      'savings_lock_until', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statementAmountMeta =
      const VerificationMeta('statementAmount');
  @override
  late final GeneratedColumn<double> statementAmount = GeneratedColumn<double>(
      'statement_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _statementAmountDateMeta =
      const VerificationMeta('statementAmountDate');
  @override
  late final GeneratedColumn<String> statementAmountDate =
      GeneratedColumn<String>('statement_amount_date', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statementAmountSourceMeta =
      const VerificationMeta('statementAmountSource');
  @override
  late final GeneratedColumn<String> statementAmountSource =
      GeneratedColumn<String>('statement_amount_source', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        type,
        balance,
        currency,
        colorValue,
        excludeFromTotal,
        createdAt,
        goldKarat,
        goldGrams,
        cardHolderName,
        cardNumberLast4,
        cardExpiry,
        statementDay,
        dueDay,
        creditLimit,
        minPaymentAmount,
        minPaymentPercent,
        creditReminderEnabled,
        creditReminderTime,
        creditEarlyReminderEnabled,
        linkedAccountId,
        orderIndex,
        excludeFromBankTotal,
        setAside,
        dontLinkToCard,
        walletPhone,
        savingsTarget,
        savingsYield,
        savingsLockUntil,
        statementAmount,
        statementAmountDate,
        statementAmountSource
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(Insertable<AccountEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(_balanceMeta,
          balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta));
    } else if (isInserting) {
      context.missing(_balanceMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('exclude_from_total')) {
      context.handle(
          _excludeFromTotalMeta,
          excludeFromTotal.isAcceptableOrUnknown(
              data['exclude_from_total']!, _excludeFromTotalMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('gold_karat')) {
      context.handle(_goldKaratMeta,
          goldKarat.isAcceptableOrUnknown(data['gold_karat']!, _goldKaratMeta));
    }
    if (data.containsKey('gold_grams')) {
      context.handle(_goldGramsMeta,
          goldGrams.isAcceptableOrUnknown(data['gold_grams']!, _goldGramsMeta));
    }
    if (data.containsKey('card_holder_name')) {
      context.handle(
          _cardHolderNameMeta,
          cardHolderName.isAcceptableOrUnknown(
              data['card_holder_name']!, _cardHolderNameMeta));
    }
    if (data.containsKey('card_number_last4')) {
      context.handle(
          _cardNumberLast4Meta,
          cardNumberLast4.isAcceptableOrUnknown(
              data['card_number_last4']!, _cardNumberLast4Meta));
    }
    if (data.containsKey('card_expiry')) {
      context.handle(
          _cardExpiryMeta,
          cardExpiry.isAcceptableOrUnknown(
              data['card_expiry']!, _cardExpiryMeta));
    }
    if (data.containsKey('statement_day')) {
      context.handle(
          _statementDayMeta,
          statementDay.isAcceptableOrUnknown(
              data['statement_day']!, _statementDayMeta));
    }
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta,
          dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('min_payment_amount')) {
      context.handle(
          _minPaymentAmountMeta,
          minPaymentAmount.isAcceptableOrUnknown(
              data['min_payment_amount']!, _minPaymentAmountMeta));
    }
    if (data.containsKey('min_payment_percent')) {
      context.handle(
          _minPaymentPercentMeta,
          minPaymentPercent.isAcceptableOrUnknown(
              data['min_payment_percent']!, _minPaymentPercentMeta));
    }
    if (data.containsKey('credit_reminder_enabled')) {
      context.handle(
          _creditReminderEnabledMeta,
          creditReminderEnabled.isAcceptableOrUnknown(
              data['credit_reminder_enabled']!, _creditReminderEnabledMeta));
    }
    if (data.containsKey('credit_reminder_time')) {
      context.handle(
          _creditReminderTimeMeta,
          creditReminderTime.isAcceptableOrUnknown(
              data['credit_reminder_time']!, _creditReminderTimeMeta));
    }
    if (data.containsKey('credit_early_reminder_enabled')) {
      context.handle(
          _creditEarlyReminderEnabledMeta,
          creditEarlyReminderEnabled.isAcceptableOrUnknown(
              data['credit_early_reminder_enabled']!,
              _creditEarlyReminderEnabledMeta));
    }
    if (data.containsKey('linked_account_id')) {
      context.handle(
          _linkedAccountIdMeta,
          linkedAccountId.isAcceptableOrUnknown(
              data['linked_account_id']!, _linkedAccountIdMeta));
    }
    if (data.containsKey('order_index')) {
      context.handle(
          _orderIndexMeta,
          orderIndex.isAcceptableOrUnknown(
              data['order_index']!, _orderIndexMeta));
    }
    if (data.containsKey('exclude_from_bank_total')) {
      context.handle(
          _excludeFromBankTotalMeta,
          excludeFromBankTotal.isAcceptableOrUnknown(
              data['exclude_from_bank_total']!, _excludeFromBankTotalMeta));
    }
    if (data.containsKey('set_aside')) {
      context.handle(_setAsideMeta,
          setAside.isAcceptableOrUnknown(data['set_aside']!, _setAsideMeta));
    }
    if (data.containsKey('dont_link_to_card')) {
      context.handle(
          _dontLinkToCardMeta,
          dontLinkToCard.isAcceptableOrUnknown(
              data['dont_link_to_card']!, _dontLinkToCardMeta));
    }
    if (data.containsKey('wallet_phone')) {
      context.handle(
          _walletPhoneMeta,
          walletPhone.isAcceptableOrUnknown(
              data['wallet_phone']!, _walletPhoneMeta));
    }
    if (data.containsKey('savings_target')) {
      context.handle(
          _savingsTargetMeta,
          savingsTarget.isAcceptableOrUnknown(
              data['savings_target']!, _savingsTargetMeta));
    }
    if (data.containsKey('savings_yield')) {
      context.handle(
          _savingsYieldMeta,
          savingsYield.isAcceptableOrUnknown(
              data['savings_yield']!, _savingsYieldMeta));
    }
    if (data.containsKey('savings_lock_until')) {
      context.handle(
          _savingsLockUntilMeta,
          savingsLockUntil.isAcceptableOrUnknown(
              data['savings_lock_until']!, _savingsLockUntilMeta));
    }
    if (data.containsKey('statement_amount')) {
      context.handle(
          _statementAmountMeta,
          statementAmount.isAcceptableOrUnknown(
              data['statement_amount']!, _statementAmountMeta));
    }
    if (data.containsKey('statement_amount_date')) {
      context.handle(
          _statementAmountDateMeta,
          statementAmountDate.isAcceptableOrUnknown(
              data['statement_amount_date']!, _statementAmountDateMeta));
    }
    if (data.containsKey('statement_amount_source')) {
      context.handle(
          _statementAmountSourceMeta,
          statementAmountSource.isAcceptableOrUnknown(
              data['statement_amount_source']!, _statementAmountSourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      balance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}balance'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      excludeFromTotal: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}exclude_from_total'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      goldKarat: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gold_karat']),
      goldGrams: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}gold_grams']),
      cardHolderName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}card_holder_name']),
      cardNumberLast4: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}card_number_last4']),
      cardExpiry: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_expiry']),
      statementDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}statement_day']),
      dueDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}due_day']),
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit']),
      minPaymentAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}min_payment_amount']),
      minPaymentPercent: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}min_payment_percent']),
      creditReminderEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}credit_reminder_enabled'])!,
      creditReminderTime: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}credit_reminder_time']),
      creditEarlyReminderEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}credit_early_reminder_enabled']),
      linkedAccountId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}linked_account_id']),
      orderIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_index']),
      excludeFromBankTotal: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}exclude_from_bank_total'])!,
      setAside: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}set_aside'])!,
      dontLinkToCard: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dont_link_to_card'])!,
      walletPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallet_phone']),
      savingsTarget: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}savings_target']),
      savingsYield: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}savings_yield']),
      savingsLockUntil: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}savings_lock_until']),
      statementAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}statement_amount']),
      statementAmountDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}statement_amount_date']),
      statementAmountSource: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}statement_amount_source']),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class AccountEntry extends DataClass implements Insertable<AccountEntry> {
  final String id;
  final String name;
  final String type;
  final double balance;
  final String currency;
  final int colorValue;
  final int excludeFromTotal;
  final String createdAt;
  final int? goldKarat;
  final double? goldGrams;
  final String? cardHolderName;
  final String? cardNumberLast4;
  final String? cardExpiry;
  final int? statementDay;
  final int? dueDay;
  final double? creditLimit;
  final double? minPaymentAmount;
  final double? minPaymentPercent;
  final int creditReminderEnabled;
  final String? creditReminderTime;
  final int? creditEarlyReminderEnabled;
  final String? linkedAccountId;
  final int? orderIndex;
  final int excludeFromBankTotal;
  final int setAside;
  final int dontLinkToCard;
  final String? walletPhone;
  final double? savingsTarget;
  final double? savingsYield;
  final String? savingsLockUntil;

  /// The statement figure and the statement it belongs to, with where the
  /// figure came from: 'bank' (a message he accepted), 'typed' (his own
  /// number) or 'calculated' (the app's arithmetic). One slot, one row on the
  /// card page, and the source always visible beside it.
  final double? statementAmount;
  final String? statementAmountDate;
  final String? statementAmountSource;
  const AccountEntry(
      {required this.id,
      required this.name,
      required this.type,
      required this.balance,
      required this.currency,
      required this.colorValue,
      required this.excludeFromTotal,
      required this.createdAt,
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
      required this.creditReminderEnabled,
      this.creditReminderTime,
      this.creditEarlyReminderEnabled,
      this.linkedAccountId,
      this.orderIndex,
      required this.excludeFromBankTotal,
      required this.setAside,
      required this.dontLinkToCard,
      this.walletPhone,
      this.savingsTarget,
      this.savingsYield,
      this.savingsLockUntil,
      this.statementAmount,
      this.statementAmountDate,
      this.statementAmountSource});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['balance'] = Variable<double>(balance);
    map['currency'] = Variable<String>(currency);
    map['color_value'] = Variable<int>(colorValue);
    map['exclude_from_total'] = Variable<int>(excludeFromTotal);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || goldKarat != null) {
      map['gold_karat'] = Variable<int>(goldKarat);
    }
    if (!nullToAbsent || goldGrams != null) {
      map['gold_grams'] = Variable<double>(goldGrams);
    }
    if (!nullToAbsent || cardHolderName != null) {
      map['card_holder_name'] = Variable<String>(cardHolderName);
    }
    if (!nullToAbsent || cardNumberLast4 != null) {
      map['card_number_last4'] = Variable<String>(cardNumberLast4);
    }
    if (!nullToAbsent || cardExpiry != null) {
      map['card_expiry'] = Variable<String>(cardExpiry);
    }
    if (!nullToAbsent || statementDay != null) {
      map['statement_day'] = Variable<int>(statementDay);
    }
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<double>(creditLimit);
    }
    if (!nullToAbsent || minPaymentAmount != null) {
      map['min_payment_amount'] = Variable<double>(minPaymentAmount);
    }
    if (!nullToAbsent || minPaymentPercent != null) {
      map['min_payment_percent'] = Variable<double>(minPaymentPercent);
    }
    map['credit_reminder_enabled'] = Variable<int>(creditReminderEnabled);
    if (!nullToAbsent || creditReminderTime != null) {
      map['credit_reminder_time'] = Variable<String>(creditReminderTime);
    }
    if (!nullToAbsent || creditEarlyReminderEnabled != null) {
      map['credit_early_reminder_enabled'] =
          Variable<int>(creditEarlyReminderEnabled);
    }
    if (!nullToAbsent || linkedAccountId != null) {
      map['linked_account_id'] = Variable<String>(linkedAccountId);
    }
    if (!nullToAbsent || orderIndex != null) {
      map['order_index'] = Variable<int>(orderIndex);
    }
    map['exclude_from_bank_total'] = Variable<int>(excludeFromBankTotal);
    map['set_aside'] = Variable<int>(setAside);
    map['dont_link_to_card'] = Variable<int>(dontLinkToCard);
    if (!nullToAbsent || walletPhone != null) {
      map['wallet_phone'] = Variable<String>(walletPhone);
    }
    if (!nullToAbsent || savingsTarget != null) {
      map['savings_target'] = Variable<double>(savingsTarget);
    }
    if (!nullToAbsent || savingsYield != null) {
      map['savings_yield'] = Variable<double>(savingsYield);
    }
    if (!nullToAbsent || savingsLockUntil != null) {
      map['savings_lock_until'] = Variable<String>(savingsLockUntil);
    }
    if (!nullToAbsent || statementAmount != null) {
      map['statement_amount'] = Variable<double>(statementAmount);
    }
    if (!nullToAbsent || statementAmountDate != null) {
      map['statement_amount_date'] = Variable<String>(statementAmountDate);
    }
    if (!nullToAbsent || statementAmountSource != null) {
      map['statement_amount_source'] = Variable<String>(statementAmountSource);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      balance: Value(balance),
      currency: Value(currency),
      colorValue: Value(colorValue),
      excludeFromTotal: Value(excludeFromTotal),
      createdAt: Value(createdAt),
      goldKarat: goldKarat == null && nullToAbsent
          ? const Value.absent()
          : Value(goldKarat),
      goldGrams: goldGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(goldGrams),
      cardHolderName: cardHolderName == null && nullToAbsent
          ? const Value.absent()
          : Value(cardHolderName),
      cardNumberLast4: cardNumberLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(cardNumberLast4),
      cardExpiry: cardExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(cardExpiry),
      statementDay: statementDay == null && nullToAbsent
          ? const Value.absent()
          : Value(statementDay),
      dueDay:
          dueDay == null && nullToAbsent ? const Value.absent() : Value(dueDay),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      minPaymentAmount: minPaymentAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(minPaymentAmount),
      minPaymentPercent: minPaymentPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(minPaymentPercent),
      creditReminderEnabled: Value(creditReminderEnabled),
      creditReminderTime: creditReminderTime == null && nullToAbsent
          ? const Value.absent()
          : Value(creditReminderTime),
      creditEarlyReminderEnabled:
          creditEarlyReminderEnabled == null && nullToAbsent
              ? const Value.absent()
              : Value(creditEarlyReminderEnabled),
      linkedAccountId: linkedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountId),
      orderIndex: orderIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(orderIndex),
      excludeFromBankTotal: Value(excludeFromBankTotal),
      setAside: Value(setAside),
      dontLinkToCard: Value(dontLinkToCard),
      walletPhone: walletPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(walletPhone),
      savingsTarget: savingsTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsTarget),
      savingsYield: savingsYield == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsYield),
      savingsLockUntil: savingsLockUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsLockUntil),
      statementAmount: statementAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(statementAmount),
      statementAmountDate: statementAmountDate == null && nullToAbsent
          ? const Value.absent()
          : Value(statementAmountDate),
      statementAmountSource: statementAmountSource == null && nullToAbsent
          ? const Value.absent()
          : Value(statementAmountSource),
    );
  }

  factory AccountEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      balance: serializer.fromJson<double>(json['balance']),
      currency: serializer.fromJson<String>(json['currency']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      excludeFromTotal: serializer.fromJson<int>(json['excludeFromTotal']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      goldKarat: serializer.fromJson<int?>(json['goldKarat']),
      goldGrams: serializer.fromJson<double?>(json['goldGrams']),
      cardHolderName: serializer.fromJson<String?>(json['cardHolderName']),
      cardNumberLast4: serializer.fromJson<String?>(json['cardNumberLast4']),
      cardExpiry: serializer.fromJson<String?>(json['cardExpiry']),
      statementDay: serializer.fromJson<int?>(json['statementDay']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      creditLimit: serializer.fromJson<double?>(json['creditLimit']),
      minPaymentAmount: serializer.fromJson<double?>(json['minPaymentAmount']),
      minPaymentPercent:
          serializer.fromJson<double?>(json['minPaymentPercent']),
      creditReminderEnabled:
          serializer.fromJson<int>(json['creditReminderEnabled']),
      creditReminderTime:
          serializer.fromJson<String?>(json['creditReminderTime']),
      creditEarlyReminderEnabled:
          serializer.fromJson<int?>(json['creditEarlyReminderEnabled']),
      linkedAccountId: serializer.fromJson<String?>(json['linkedAccountId']),
      orderIndex: serializer.fromJson<int?>(json['orderIndex']),
      excludeFromBankTotal:
          serializer.fromJson<int>(json['excludeFromBankTotal']),
      setAside: serializer.fromJson<int>(json['setAside']),
      dontLinkToCard: serializer.fromJson<int>(json['dontLinkToCard']),
      walletPhone: serializer.fromJson<String?>(json['walletPhone']),
      savingsTarget: serializer.fromJson<double?>(json['savingsTarget']),
      savingsYield: serializer.fromJson<double?>(json['savingsYield']),
      savingsLockUntil: serializer.fromJson<String?>(json['savingsLockUntil']),
      statementAmount: serializer.fromJson<double?>(json['statementAmount']),
      statementAmountDate:
          serializer.fromJson<String?>(json['statementAmountDate']),
      statementAmountSource:
          serializer.fromJson<String?>(json['statementAmountSource']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'balance': serializer.toJson<double>(balance),
      'currency': serializer.toJson<String>(currency),
      'colorValue': serializer.toJson<int>(colorValue),
      'excludeFromTotal': serializer.toJson<int>(excludeFromTotal),
      'createdAt': serializer.toJson<String>(createdAt),
      'goldKarat': serializer.toJson<int?>(goldKarat),
      'goldGrams': serializer.toJson<double?>(goldGrams),
      'cardHolderName': serializer.toJson<String?>(cardHolderName),
      'cardNumberLast4': serializer.toJson<String?>(cardNumberLast4),
      'cardExpiry': serializer.toJson<String?>(cardExpiry),
      'statementDay': serializer.toJson<int?>(statementDay),
      'dueDay': serializer.toJson<int?>(dueDay),
      'creditLimit': serializer.toJson<double?>(creditLimit),
      'minPaymentAmount': serializer.toJson<double?>(minPaymentAmount),
      'minPaymentPercent': serializer.toJson<double?>(minPaymentPercent),
      'creditReminderEnabled': serializer.toJson<int>(creditReminderEnabled),
      'creditReminderTime': serializer.toJson<String?>(creditReminderTime),
      'creditEarlyReminderEnabled':
          serializer.toJson<int?>(creditEarlyReminderEnabled),
      'linkedAccountId': serializer.toJson<String?>(linkedAccountId),
      'orderIndex': serializer.toJson<int?>(orderIndex),
      'excludeFromBankTotal': serializer.toJson<int>(excludeFromBankTotal),
      'setAside': serializer.toJson<int>(setAside),
      'dontLinkToCard': serializer.toJson<int>(dontLinkToCard),
      'walletPhone': serializer.toJson<String?>(walletPhone),
      'savingsTarget': serializer.toJson<double?>(savingsTarget),
      'savingsYield': serializer.toJson<double?>(savingsYield),
      'savingsLockUntil': serializer.toJson<String?>(savingsLockUntil),
      'statementAmount': serializer.toJson<double?>(statementAmount),
      'statementAmountDate': serializer.toJson<String?>(statementAmountDate),
      'statementAmountSource':
          serializer.toJson<String?>(statementAmountSource),
    };
  }

  AccountEntry copyWith(
          {String? id,
          String? name,
          String? type,
          double? balance,
          String? currency,
          int? colorValue,
          int? excludeFromTotal,
          String? createdAt,
          Value<int?> goldKarat = const Value.absent(),
          Value<double?> goldGrams = const Value.absent(),
          Value<String?> cardHolderName = const Value.absent(),
          Value<String?> cardNumberLast4 = const Value.absent(),
          Value<String?> cardExpiry = const Value.absent(),
          Value<int?> statementDay = const Value.absent(),
          Value<int?> dueDay = const Value.absent(),
          Value<double?> creditLimit = const Value.absent(),
          Value<double?> minPaymentAmount = const Value.absent(),
          Value<double?> minPaymentPercent = const Value.absent(),
          int? creditReminderEnabled,
          Value<String?> creditReminderTime = const Value.absent(),
          Value<int?> creditEarlyReminderEnabled = const Value.absent(),
          Value<String?> linkedAccountId = const Value.absent(),
          Value<int?> orderIndex = const Value.absent(),
          int? excludeFromBankTotal,
          int? setAside,
          int? dontLinkToCard,
          Value<String?> walletPhone = const Value.absent(),
          Value<double?> savingsTarget = const Value.absent(),
          Value<double?> savingsYield = const Value.absent(),
          Value<String?> savingsLockUntil = const Value.absent(),
          Value<double?> statementAmount = const Value.absent(),
          Value<String?> statementAmountDate = const Value.absent(),
          Value<String?> statementAmountSource = const Value.absent()}) =>
      AccountEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        balance: balance ?? this.balance,
        currency: currency ?? this.currency,
        colorValue: colorValue ?? this.colorValue,
        excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
        createdAt: createdAt ?? this.createdAt,
        goldKarat: goldKarat.present ? goldKarat.value : this.goldKarat,
        goldGrams: goldGrams.present ? goldGrams.value : this.goldGrams,
        cardHolderName:
            cardHolderName.present ? cardHolderName.value : this.cardHolderName,
        cardNumberLast4: cardNumberLast4.present
            ? cardNumberLast4.value
            : this.cardNumberLast4,
        cardExpiry: cardExpiry.present ? cardExpiry.value : this.cardExpiry,
        statementDay:
            statementDay.present ? statementDay.value : this.statementDay,
        dueDay: dueDay.present ? dueDay.value : this.dueDay,
        creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
        minPaymentAmount: minPaymentAmount.present
            ? minPaymentAmount.value
            : this.minPaymentAmount,
        minPaymentPercent: minPaymentPercent.present
            ? minPaymentPercent.value
            : this.minPaymentPercent,
        creditReminderEnabled:
            creditReminderEnabled ?? this.creditReminderEnabled,
        creditReminderTime: creditReminderTime.present
            ? creditReminderTime.value
            : this.creditReminderTime,
        creditEarlyReminderEnabled: creditEarlyReminderEnabled.present
            ? creditEarlyReminderEnabled.value
            : this.creditEarlyReminderEnabled,
        linkedAccountId: linkedAccountId.present
            ? linkedAccountId.value
            : this.linkedAccountId,
        orderIndex: orderIndex.present ? orderIndex.value : this.orderIndex,
        excludeFromBankTotal: excludeFromBankTotal ?? this.excludeFromBankTotal,
        setAside: setAside ?? this.setAside,
        dontLinkToCard: dontLinkToCard ?? this.dontLinkToCard,
        walletPhone: walletPhone.present ? walletPhone.value : this.walletPhone,
        savingsTarget:
            savingsTarget.present ? savingsTarget.value : this.savingsTarget,
        savingsYield:
            savingsYield.present ? savingsYield.value : this.savingsYield,
        savingsLockUntil: savingsLockUntil.present
            ? savingsLockUntil.value
            : this.savingsLockUntil,
        statementAmount: statementAmount.present
            ? statementAmount.value
            : this.statementAmount,
        statementAmountDate: statementAmountDate.present
            ? statementAmountDate.value
            : this.statementAmountDate,
        statementAmountSource: statementAmountSource.present
            ? statementAmountSource.value
            : this.statementAmountSource,
      );
  AccountEntry copyWithCompanion(AccountsCompanion data) {
    return AccountEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      balance: data.balance.present ? data.balance.value : this.balance,
      currency: data.currency.present ? data.currency.value : this.currency,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      excludeFromTotal: data.excludeFromTotal.present
          ? data.excludeFromTotal.value
          : this.excludeFromTotal,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      goldKarat: data.goldKarat.present ? data.goldKarat.value : this.goldKarat,
      goldGrams: data.goldGrams.present ? data.goldGrams.value : this.goldGrams,
      cardHolderName: data.cardHolderName.present
          ? data.cardHolderName.value
          : this.cardHolderName,
      cardNumberLast4: data.cardNumberLast4.present
          ? data.cardNumberLast4.value
          : this.cardNumberLast4,
      cardExpiry:
          data.cardExpiry.present ? data.cardExpiry.value : this.cardExpiry,
      statementDay: data.statementDay.present
          ? data.statementDay.value
          : this.statementDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      minPaymentAmount: data.minPaymentAmount.present
          ? data.minPaymentAmount.value
          : this.minPaymentAmount,
      minPaymentPercent: data.minPaymentPercent.present
          ? data.minPaymentPercent.value
          : this.minPaymentPercent,
      creditReminderEnabled: data.creditReminderEnabled.present
          ? data.creditReminderEnabled.value
          : this.creditReminderEnabled,
      creditReminderTime: data.creditReminderTime.present
          ? data.creditReminderTime.value
          : this.creditReminderTime,
      creditEarlyReminderEnabled: data.creditEarlyReminderEnabled.present
          ? data.creditEarlyReminderEnabled.value
          : this.creditEarlyReminderEnabled,
      linkedAccountId: data.linkedAccountId.present
          ? data.linkedAccountId.value
          : this.linkedAccountId,
      orderIndex:
          data.orderIndex.present ? data.orderIndex.value : this.orderIndex,
      excludeFromBankTotal: data.excludeFromBankTotal.present
          ? data.excludeFromBankTotal.value
          : this.excludeFromBankTotal,
      setAside: data.setAside.present ? data.setAside.value : this.setAside,
      dontLinkToCard: data.dontLinkToCard.present
          ? data.dontLinkToCard.value
          : this.dontLinkToCard,
      walletPhone:
          data.walletPhone.present ? data.walletPhone.value : this.walletPhone,
      savingsTarget: data.savingsTarget.present
          ? data.savingsTarget.value
          : this.savingsTarget,
      savingsYield: data.savingsYield.present
          ? data.savingsYield.value
          : this.savingsYield,
      savingsLockUntil: data.savingsLockUntil.present
          ? data.savingsLockUntil.value
          : this.savingsLockUntil,
      statementAmount: data.statementAmount.present
          ? data.statementAmount.value
          : this.statementAmount,
      statementAmountDate: data.statementAmountDate.present
          ? data.statementAmountDate.value
          : this.statementAmountDate,
      statementAmountSource: data.statementAmountSource.present
          ? data.statementAmountSource.value
          : this.statementAmountSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('balance: $balance, ')
          ..write('currency: $currency, ')
          ..write('colorValue: $colorValue, ')
          ..write('excludeFromTotal: $excludeFromTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('goldKarat: $goldKarat, ')
          ..write('goldGrams: $goldGrams, ')
          ..write('cardHolderName: $cardHolderName, ')
          ..write('cardNumberLast4: $cardNumberLast4, ')
          ..write('cardExpiry: $cardExpiry, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('minPaymentAmount: $minPaymentAmount, ')
          ..write('minPaymentPercent: $minPaymentPercent, ')
          ..write('creditReminderEnabled: $creditReminderEnabled, ')
          ..write('creditReminderTime: $creditReminderTime, ')
          ..write('creditEarlyReminderEnabled: $creditEarlyReminderEnabled, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('excludeFromBankTotal: $excludeFromBankTotal, ')
          ..write('setAside: $setAside, ')
          ..write('dontLinkToCard: $dontLinkToCard, ')
          ..write('walletPhone: $walletPhone, ')
          ..write('savingsTarget: $savingsTarget, ')
          ..write('savingsYield: $savingsYield, ')
          ..write('savingsLockUntil: $savingsLockUntil, ')
          ..write('statementAmount: $statementAmount, ')
          ..write('statementAmountDate: $statementAmountDate, ')
          ..write('statementAmountSource: $statementAmountSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        type,
        balance,
        currency,
        colorValue,
        excludeFromTotal,
        createdAt,
        goldKarat,
        goldGrams,
        cardHolderName,
        cardNumberLast4,
        cardExpiry,
        statementDay,
        dueDay,
        creditLimit,
        minPaymentAmount,
        minPaymentPercent,
        creditReminderEnabled,
        creditReminderTime,
        creditEarlyReminderEnabled,
        linkedAccountId,
        orderIndex,
        excludeFromBankTotal,
        setAside,
        dontLinkToCard,
        walletPhone,
        savingsTarget,
        savingsYield,
        savingsLockUntil,
        statementAmount,
        statementAmountDate,
        statementAmountSource
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.balance == this.balance &&
          other.currency == this.currency &&
          other.colorValue == this.colorValue &&
          other.excludeFromTotal == this.excludeFromTotal &&
          other.createdAt == this.createdAt &&
          other.goldKarat == this.goldKarat &&
          other.goldGrams == this.goldGrams &&
          other.cardHolderName == this.cardHolderName &&
          other.cardNumberLast4 == this.cardNumberLast4 &&
          other.cardExpiry == this.cardExpiry &&
          other.statementDay == this.statementDay &&
          other.dueDay == this.dueDay &&
          other.creditLimit == this.creditLimit &&
          other.minPaymentAmount == this.minPaymentAmount &&
          other.minPaymentPercent == this.minPaymentPercent &&
          other.creditReminderEnabled == this.creditReminderEnabled &&
          other.creditReminderTime == this.creditReminderTime &&
          other.creditEarlyReminderEnabled == this.creditEarlyReminderEnabled &&
          other.linkedAccountId == this.linkedAccountId &&
          other.orderIndex == this.orderIndex &&
          other.excludeFromBankTotal == this.excludeFromBankTotal &&
          other.setAside == this.setAside &&
          other.dontLinkToCard == this.dontLinkToCard &&
          other.walletPhone == this.walletPhone &&
          other.savingsTarget == this.savingsTarget &&
          other.savingsYield == this.savingsYield &&
          other.savingsLockUntil == this.savingsLockUntil &&
          other.statementAmount == this.statementAmount &&
          other.statementAmountDate == this.statementAmountDate &&
          other.statementAmountSource == this.statementAmountSource);
}

class AccountsCompanion extends UpdateCompanion<AccountEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<double> balance;
  final Value<String> currency;
  final Value<int> colorValue;
  final Value<int> excludeFromTotal;
  final Value<String> createdAt;
  final Value<int?> goldKarat;
  final Value<double?> goldGrams;
  final Value<String?> cardHolderName;
  final Value<String?> cardNumberLast4;
  final Value<String?> cardExpiry;
  final Value<int?> statementDay;
  final Value<int?> dueDay;
  final Value<double?> creditLimit;
  final Value<double?> minPaymentAmount;
  final Value<double?> minPaymentPercent;
  final Value<int> creditReminderEnabled;
  final Value<String?> creditReminderTime;
  final Value<int?> creditEarlyReminderEnabled;
  final Value<String?> linkedAccountId;
  final Value<int?> orderIndex;
  final Value<int> excludeFromBankTotal;
  final Value<int> setAside;
  final Value<int> dontLinkToCard;
  final Value<String?> walletPhone;
  final Value<double?> savingsTarget;
  final Value<double?> savingsYield;
  final Value<String?> savingsLockUntil;
  final Value<double?> statementAmount;
  final Value<String?> statementAmountDate;
  final Value<String?> statementAmountSource;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.balance = const Value.absent(),
    this.currency = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.excludeFromTotal = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.goldKarat = const Value.absent(),
    this.goldGrams = const Value.absent(),
    this.cardHolderName = const Value.absent(),
    this.cardNumberLast4 = const Value.absent(),
    this.cardExpiry = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.minPaymentAmount = const Value.absent(),
    this.minPaymentPercent = const Value.absent(),
    this.creditReminderEnabled = const Value.absent(),
    this.creditReminderTime = const Value.absent(),
    this.creditEarlyReminderEnabled = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.excludeFromBankTotal = const Value.absent(),
    this.setAside = const Value.absent(),
    this.dontLinkToCard = const Value.absent(),
    this.walletPhone = const Value.absent(),
    this.savingsTarget = const Value.absent(),
    this.savingsYield = const Value.absent(),
    this.savingsLockUntil = const Value.absent(),
    this.statementAmount = const Value.absent(),
    this.statementAmountDate = const Value.absent(),
    this.statementAmountSource = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String name,
    required String type,
    required double balance,
    this.currency = const Value.absent(),
    required int colorValue,
    this.excludeFromTotal = const Value.absent(),
    required String createdAt,
    this.goldKarat = const Value.absent(),
    this.goldGrams = const Value.absent(),
    this.cardHolderName = const Value.absent(),
    this.cardNumberLast4 = const Value.absent(),
    this.cardExpiry = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.minPaymentAmount = const Value.absent(),
    this.minPaymentPercent = const Value.absent(),
    this.creditReminderEnabled = const Value.absent(),
    this.creditReminderTime = const Value.absent(),
    this.creditEarlyReminderEnabled = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.excludeFromBankTotal = const Value.absent(),
    this.setAside = const Value.absent(),
    this.dontLinkToCard = const Value.absent(),
    this.walletPhone = const Value.absent(),
    this.savingsTarget = const Value.absent(),
    this.savingsYield = const Value.absent(),
    this.savingsLockUntil = const Value.absent(),
    this.statementAmount = const Value.absent(),
    this.statementAmountDate = const Value.absent(),
    this.statementAmountSource = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        type = Value(type),
        balance = Value(balance),
        colorValue = Value(colorValue),
        createdAt = Value(createdAt);
  static Insertable<AccountEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<double>? balance,
    Expression<String>? currency,
    Expression<int>? colorValue,
    Expression<int>? excludeFromTotal,
    Expression<String>? createdAt,
    Expression<int>? goldKarat,
    Expression<double>? goldGrams,
    Expression<String>? cardHolderName,
    Expression<String>? cardNumberLast4,
    Expression<String>? cardExpiry,
    Expression<int>? statementDay,
    Expression<int>? dueDay,
    Expression<double>? creditLimit,
    Expression<double>? minPaymentAmount,
    Expression<double>? minPaymentPercent,
    Expression<int>? creditReminderEnabled,
    Expression<String>? creditReminderTime,
    Expression<int>? creditEarlyReminderEnabled,
    Expression<String>? linkedAccountId,
    Expression<int>? orderIndex,
    Expression<int>? excludeFromBankTotal,
    Expression<int>? setAside,
    Expression<int>? dontLinkToCard,
    Expression<String>? walletPhone,
    Expression<double>? savingsTarget,
    Expression<double>? savingsYield,
    Expression<String>? savingsLockUntil,
    Expression<double>? statementAmount,
    Expression<String>? statementAmountDate,
    Expression<String>? statementAmountSource,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (balance != null) 'balance': balance,
      if (currency != null) 'currency': currency,
      if (colorValue != null) 'color_value': colorValue,
      if (excludeFromTotal != null) 'exclude_from_total': excludeFromTotal,
      if (createdAt != null) 'created_at': createdAt,
      if (goldKarat != null) 'gold_karat': goldKarat,
      if (goldGrams != null) 'gold_grams': goldGrams,
      if (cardHolderName != null) 'card_holder_name': cardHolderName,
      if (cardNumberLast4 != null) 'card_number_last4': cardNumberLast4,
      if (cardExpiry != null) 'card_expiry': cardExpiry,
      if (statementDay != null) 'statement_day': statementDay,
      if (dueDay != null) 'due_day': dueDay,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (minPaymentAmount != null) 'min_payment_amount': minPaymentAmount,
      if (minPaymentPercent != null) 'min_payment_percent': minPaymentPercent,
      if (creditReminderEnabled != null)
        'credit_reminder_enabled': creditReminderEnabled,
      if (creditReminderTime != null)
        'credit_reminder_time': creditReminderTime,
      if (creditEarlyReminderEnabled != null)
        'credit_early_reminder_enabled': creditEarlyReminderEnabled,
      if (linkedAccountId != null) 'linked_account_id': linkedAccountId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (excludeFromBankTotal != null)
        'exclude_from_bank_total': excludeFromBankTotal,
      if (setAside != null) 'set_aside': setAside,
      if (dontLinkToCard != null) 'dont_link_to_card': dontLinkToCard,
      if (walletPhone != null) 'wallet_phone': walletPhone,
      if (savingsTarget != null) 'savings_target': savingsTarget,
      if (savingsYield != null) 'savings_yield': savingsYield,
      if (savingsLockUntil != null) 'savings_lock_until': savingsLockUntil,
      if (statementAmount != null) 'statement_amount': statementAmount,
      if (statementAmountDate != null)
        'statement_amount_date': statementAmountDate,
      if (statementAmountSource != null)
        'statement_amount_source': statementAmountSource,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? type,
      Value<double>? balance,
      Value<String>? currency,
      Value<int>? colorValue,
      Value<int>? excludeFromTotal,
      Value<String>? createdAt,
      Value<int?>? goldKarat,
      Value<double?>? goldGrams,
      Value<String?>? cardHolderName,
      Value<String?>? cardNumberLast4,
      Value<String?>? cardExpiry,
      Value<int?>? statementDay,
      Value<int?>? dueDay,
      Value<double?>? creditLimit,
      Value<double?>? minPaymentAmount,
      Value<double?>? minPaymentPercent,
      Value<int>? creditReminderEnabled,
      Value<String?>? creditReminderTime,
      Value<int?>? creditEarlyReminderEnabled,
      Value<String?>? linkedAccountId,
      Value<int?>? orderIndex,
      Value<int>? excludeFromBankTotal,
      Value<int>? setAside,
      Value<int>? dontLinkToCard,
      Value<String?>? walletPhone,
      Value<double?>? savingsTarget,
      Value<double?>? savingsYield,
      Value<String?>? savingsLockUntil,
      Value<double?>? statementAmount,
      Value<String?>? statementAmountDate,
      Value<String?>? statementAmountSource,
      Value<int>? rowid}) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      colorValue: colorValue ?? this.colorValue,
      excludeFromTotal: excludeFromTotal ?? this.excludeFromTotal,
      createdAt: createdAt ?? this.createdAt,
      goldKarat: goldKarat ?? this.goldKarat,
      goldGrams: goldGrams ?? this.goldGrams,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      cardNumberLast4: cardNumberLast4 ?? this.cardNumberLast4,
      cardExpiry: cardExpiry ?? this.cardExpiry,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      creditLimit: creditLimit ?? this.creditLimit,
      minPaymentAmount: minPaymentAmount ?? this.minPaymentAmount,
      minPaymentPercent: minPaymentPercent ?? this.minPaymentPercent,
      creditReminderEnabled:
          creditReminderEnabled ?? this.creditReminderEnabled,
      creditReminderTime: creditReminderTime ?? this.creditReminderTime,
      creditEarlyReminderEnabled:
          creditEarlyReminderEnabled ?? this.creditEarlyReminderEnabled,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      orderIndex: orderIndex ?? this.orderIndex,
      excludeFromBankTotal: excludeFromBankTotal ?? this.excludeFromBankTotal,
      setAside: setAside ?? this.setAside,
      dontLinkToCard: dontLinkToCard ?? this.dontLinkToCard,
      walletPhone: walletPhone ?? this.walletPhone,
      savingsTarget: savingsTarget ?? this.savingsTarget,
      savingsYield: savingsYield ?? this.savingsYield,
      savingsLockUntil: savingsLockUntil ?? this.savingsLockUntil,
      statementAmount: statementAmount ?? this.statementAmount,
      statementAmountDate: statementAmountDate ?? this.statementAmountDate,
      statementAmountSource:
          statementAmountSource ?? this.statementAmountSource,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (excludeFromTotal.present) {
      map['exclude_from_total'] = Variable<int>(excludeFromTotal.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (goldKarat.present) {
      map['gold_karat'] = Variable<int>(goldKarat.value);
    }
    if (goldGrams.present) {
      map['gold_grams'] = Variable<double>(goldGrams.value);
    }
    if (cardHolderName.present) {
      map['card_holder_name'] = Variable<String>(cardHolderName.value);
    }
    if (cardNumberLast4.present) {
      map['card_number_last4'] = Variable<String>(cardNumberLast4.value);
    }
    if (cardExpiry.present) {
      map['card_expiry'] = Variable<String>(cardExpiry.value);
    }
    if (statementDay.present) {
      map['statement_day'] = Variable<int>(statementDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (minPaymentAmount.present) {
      map['min_payment_amount'] = Variable<double>(minPaymentAmount.value);
    }
    if (minPaymentPercent.present) {
      map['min_payment_percent'] = Variable<double>(minPaymentPercent.value);
    }
    if (creditReminderEnabled.present) {
      map['credit_reminder_enabled'] =
          Variable<int>(creditReminderEnabled.value);
    }
    if (creditReminderTime.present) {
      map['credit_reminder_time'] = Variable<String>(creditReminderTime.value);
    }
    if (creditEarlyReminderEnabled.present) {
      map['credit_early_reminder_enabled'] =
          Variable<int>(creditEarlyReminderEnabled.value);
    }
    if (linkedAccountId.present) {
      map['linked_account_id'] = Variable<String>(linkedAccountId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (excludeFromBankTotal.present) {
      map['exclude_from_bank_total'] =
          Variable<int>(excludeFromBankTotal.value);
    }
    if (setAside.present) {
      map['set_aside'] = Variable<int>(setAside.value);
    }
    if (dontLinkToCard.present) {
      map['dont_link_to_card'] = Variable<int>(dontLinkToCard.value);
    }
    if (walletPhone.present) {
      map['wallet_phone'] = Variable<String>(walletPhone.value);
    }
    if (savingsTarget.present) {
      map['savings_target'] = Variable<double>(savingsTarget.value);
    }
    if (savingsYield.present) {
      map['savings_yield'] = Variable<double>(savingsYield.value);
    }
    if (savingsLockUntil.present) {
      map['savings_lock_until'] = Variable<String>(savingsLockUntil.value);
    }
    if (statementAmount.present) {
      map['statement_amount'] = Variable<double>(statementAmount.value);
    }
    if (statementAmountDate.present) {
      map['statement_amount_date'] =
          Variable<String>(statementAmountDate.value);
    }
    if (statementAmountSource.present) {
      map['statement_amount_source'] =
          Variable<String>(statementAmountSource.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('balance: $balance, ')
          ..write('currency: $currency, ')
          ..write('colorValue: $colorValue, ')
          ..write('excludeFromTotal: $excludeFromTotal, ')
          ..write('createdAt: $createdAt, ')
          ..write('goldKarat: $goldKarat, ')
          ..write('goldGrams: $goldGrams, ')
          ..write('cardHolderName: $cardHolderName, ')
          ..write('cardNumberLast4: $cardNumberLast4, ')
          ..write('cardExpiry: $cardExpiry, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('minPaymentAmount: $minPaymentAmount, ')
          ..write('minPaymentPercent: $minPaymentPercent, ')
          ..write('creditReminderEnabled: $creditReminderEnabled, ')
          ..write('creditReminderTime: $creditReminderTime, ')
          ..write('creditEarlyReminderEnabled: $creditEarlyReminderEnabled, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('excludeFromBankTotal: $excludeFromBankTotal, ')
          ..write('setAside: $setAside, ')
          ..write('dontLinkToCard: $dontLinkToCard, ')
          ..write('walletPhone: $walletPhone, ')
          ..write('savingsTarget: $savingsTarget, ')
          ..write('savingsYield: $savingsYield, ')
          ..write('savingsLockUntil: $savingsLockUntil, ')
          ..write('statementAmount: $statementAmount, ')
          ..write('statementAmountDate: $statementAmountDate, ')
          ..write('statementAmountSource: $statementAmountSource, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
      'name_ar', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _iconCodePointMeta =
      const VerificationMeta('iconCodePoint');
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
      'icon_code_point', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _orderIndexMeta =
      const VerificationMeta('orderIndex');
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
      'order_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, type, nameAr, colorValue, iconCodePoint, orderIndex, parentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(_nameArMeta,
          nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta));
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
          _iconCodePointMeta,
          iconCodePoint.isAcceptableOrUnknown(
              data['icon_code_point']!, _iconCodePointMeta));
    }
    if (data.containsKey('order_index')) {
      context.handle(
          _orderIndexMeta,
          orderIndex.isAcceptableOrUnknown(
              data['order_index']!, _orderIndexMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      nameAr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_ar'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      iconCodePoint: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}icon_code_point'])!,
      orderIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_index'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_id']),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryEntry extends DataClass implements Insertable<CategoryEntry> {
  final String id;
  final String name;
  final String type;
  final String nameAr;
  final int colorValue;
  final int iconCodePoint;
  final int orderIndex;
  final String? parentId;
  const CategoryEntry(
      {required this.id,
      required this.name,
      required this.type,
      required this.nameAr,
      required this.colorValue,
      required this.iconCodePoint,
      required this.orderIndex,
      this.parentId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['name_ar'] = Variable<String>(nameAr);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      nameAr: Value(nameAr),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      orderIndex: Value(orderIndex),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
    );
  }

  factory CategoryEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      parentId: serializer.fromJson<String?>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'nameAr': serializer.toJson<String>(nameAr),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'parentId': serializer.toJson<String?>(parentId),
    };
  }

  CategoryEntry copyWith(
          {String? id,
          String? name,
          String? type,
          String? nameAr,
          int? colorValue,
          int? iconCodePoint,
          int? orderIndex,
          Value<String?> parentId = const Value.absent()}) =>
      CategoryEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        nameAr: nameAr ?? this.nameAr,
        colorValue: colorValue ?? this.colorValue,
        iconCodePoint: iconCodePoint ?? this.iconCodePoint,
        orderIndex: orderIndex ?? this.orderIndex,
        parentId: parentId.present ? parentId.value : this.parentId,
      );
  CategoryEntry copyWithCompanion(CategoriesCompanion data) {
    return CategoryEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      orderIndex:
          data.orderIndex.present ? data.orderIndex.value : this.orderIndex,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('nameAr: $nameAr, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, type, nameAr, colorValue, iconCodePoint, orderIndex, parentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.nameAr == this.nameAr &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.orderIndex == this.orderIndex &&
          other.parentId == this.parentId);
}

class CategoriesCompanion extends UpdateCompanion<CategoryEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> nameAr;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<int> orderIndex;
  final Value<String?> parentId;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String type,
    this.nameAr = const Value.absent(),
    required int colorValue,
    this.iconCodePoint = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        type = Value(type),
        colorValue = Value(colorValue);
  static Insertable<CategoryEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? nameAr,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<int>? orderIndex,
    Expression<String>? parentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (nameAr != null) 'name_ar': nameAr,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (orderIndex != null) 'order_index': orderIndex,
      if (parentId != null) 'parent_id': parentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? type,
      Value<String>? nameAr,
      Value<int>? colorValue,
      Value<int>? iconCodePoint,
      Value<int>? orderIndex,
      Value<String?>? parentId,
      Value<int>? rowid}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      nameAr: nameAr ?? this.nameAr,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      orderIndex: orderIndex ?? this.orderIndex,
      parentId: parentId ?? this.parentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('nameAr: $nameAr, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentId: $parentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _transferGroupIdMeta =
      const VerificationMeta('transferGroupId');
  @override
  late final GeneratedColumn<String> transferGroupId = GeneratedColumn<String>(
      'transfer_group_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _paidViaAccountIdMeta =
      const VerificationMeta('paidViaAccountId');
  @override
  late final GeneratedColumn<String> paidViaAccountId = GeneratedColumn<String>(
      'paid_via_account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _certificateIdMeta =
      const VerificationMeta('certificateId');
  @override
  late final GeneratedColumn<String> certificateId = GeneratedColumn<String>(
      'certificate_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _feeGroupIdMeta =
      const VerificationMeta('feeGroupId');
  @override
  late final GeneratedColumn<String> feeGroupId = GeneratedColumn<String>(
      'fee_group_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recurringIdMeta =
      const VerificationMeta('recurringId');
  @override
  late final GeneratedColumn<String> recurringId = GeneratedColumn<String>(
      'recurring_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _settledMeta =
      const VerificationMeta('settled');
  @override
  late final GeneratedColumn<bool> settled = GeneratedColumn<bool>(
      'settled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("settled" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        type,
        amount,
        description,
        accountId,
        categoryId,
        date,
        note,
        currency,
        transferGroupId,
        paidViaAccountId,
        certificateId,
        feeGroupId,
        recurringId,
        settled
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<TransactionEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('transfer_group_id')) {
      context.handle(
          _transferGroupIdMeta,
          transferGroupId.isAcceptableOrUnknown(
              data['transfer_group_id']!, _transferGroupIdMeta));
    }
    if (data.containsKey('paid_via_account_id')) {
      context.handle(
          _paidViaAccountIdMeta,
          paidViaAccountId.isAcceptableOrUnknown(
              data['paid_via_account_id']!, _paidViaAccountIdMeta));
    }
    if (data.containsKey('certificate_id')) {
      context.handle(
          _certificateIdMeta,
          certificateId.isAcceptableOrUnknown(
              data['certificate_id']!, _certificateIdMeta));
    }
    if (data.containsKey('fee_group_id')) {
      context.handle(
          _feeGroupIdMeta,
          feeGroupId.isAcceptableOrUnknown(
              data['fee_group_id']!, _feeGroupIdMeta));
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
          _recurringIdMeta,
          recurringId.isAcceptableOrUnknown(
              data['recurring_id']!, _recurringIdMeta));
    }
    if (data.containsKey('settled')) {
      context.handle(_settledMeta,
          settled.isAcceptableOrUnknown(data['settled']!, _settledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      transferGroupId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transfer_group_id']),
      paidViaAccountId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}paid_via_account_id']),
      certificateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}certificate_id']),
      feeGroupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fee_group_id']),
      recurringId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurring_id']),
      settled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}settled'])!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TransactionEntry extends DataClass
    implements Insertable<TransactionEntry> {
  final String id;
  final String type;
  final double amount;
  final String description;
  final String accountId;
  final String categoryId;
  final String date;
  final String note;
  final String currency;
  final String? transferGroupId;
  final String? paidViaAccountId;
  final String? certificateId;
  final String? feeGroupId;

  /// The recurring plan a payment came from. A payment the app writes for a
  /// plan used to say "<plan name> (recurring)" in [description]; the suffix
  /// is gone from the stored text and the link lives here instead, so the row
  /// can draw a chip from the record rather than parse a string.
  final String? recurringId;

  /// False until the entry is paid. A future-dated entry starts unsettled, and
  /// its Pay button stays wherever it sits - the card, today, or a past day -
  /// until it is paid. Paying is what settles it, not the calendar.
  final bool settled;
  const TransactionEntry(
      {required this.id,
      required this.type,
      required this.amount,
      required this.description,
      required this.accountId,
      required this.categoryId,
      required this.date,
      required this.note,
      required this.currency,
      this.transferGroupId,
      this.paidViaAccountId,
      this.certificateId,
      this.feeGroupId,
      this.recurringId,
      required this.settled});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['description'] = Variable<String>(description);
    map['account_id'] = Variable<String>(accountId);
    map['category_id'] = Variable<String>(categoryId);
    map['date'] = Variable<String>(date);
    map['note'] = Variable<String>(note);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || transferGroupId != null) {
      map['transfer_group_id'] = Variable<String>(transferGroupId);
    }
    if (!nullToAbsent || paidViaAccountId != null) {
      map['paid_via_account_id'] = Variable<String>(paidViaAccountId);
    }
    if (!nullToAbsent || certificateId != null) {
      map['certificate_id'] = Variable<String>(certificateId);
    }
    if (!nullToAbsent || feeGroupId != null) {
      map['fee_group_id'] = Variable<String>(feeGroupId);
    }
    if (!nullToAbsent || recurringId != null) {
      map['recurring_id'] = Variable<String>(recurringId);
    }
    map['settled'] = Variable<bool>(settled);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      type: Value(type),
      amount: Value(amount),
      description: Value(description),
      accountId: Value(accountId),
      categoryId: Value(categoryId),
      date: Value(date),
      note: Value(note),
      currency: Value(currency),
      transferGroupId: transferGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferGroupId),
      paidViaAccountId: paidViaAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(paidViaAccountId),
      certificateId: certificateId == null && nullToAbsent
          ? const Value.absent()
          : Value(certificateId),
      feeGroupId: feeGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(feeGroupId),
      recurringId: recurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringId),
      settled: Value(settled),
    );
  }

  factory TransactionEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionEntry(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      accountId: serializer.fromJson<String>(json['accountId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      date: serializer.fromJson<String>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      currency: serializer.fromJson<String>(json['currency']),
      transferGroupId: serializer.fromJson<String?>(json['transferGroupId']),
      paidViaAccountId: serializer.fromJson<String?>(json['paidViaAccountId']),
      certificateId: serializer.fromJson<String?>(json['certificateId']),
      feeGroupId: serializer.fromJson<String?>(json['feeGroupId']),
      recurringId: serializer.fromJson<String?>(json['recurringId']),
      settled: serializer.fromJson<bool>(json['settled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'description': serializer.toJson<String>(description),
      'accountId': serializer.toJson<String>(accountId),
      'categoryId': serializer.toJson<String>(categoryId),
      'date': serializer.toJson<String>(date),
      'note': serializer.toJson<String>(note),
      'currency': serializer.toJson<String>(currency),
      'transferGroupId': serializer.toJson<String?>(transferGroupId),
      'paidViaAccountId': serializer.toJson<String?>(paidViaAccountId),
      'certificateId': serializer.toJson<String?>(certificateId),
      'feeGroupId': serializer.toJson<String?>(feeGroupId),
      'recurringId': serializer.toJson<String?>(recurringId),
      'settled': serializer.toJson<bool>(settled),
    };
  }

  TransactionEntry copyWith(
          {String? id,
          String? type,
          double? amount,
          String? description,
          String? accountId,
          String? categoryId,
          String? date,
          String? note,
          String? currency,
          Value<String?> transferGroupId = const Value.absent(),
          Value<String?> paidViaAccountId = const Value.absent(),
          Value<String?> certificateId = const Value.absent(),
          Value<String?> feeGroupId = const Value.absent(),
          Value<String?> recurringId = const Value.absent(),
          bool? settled}) =>
      TransactionEntry(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        accountId: accountId ?? this.accountId,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        note: note ?? this.note,
        currency: currency ?? this.currency,
        transferGroupId: transferGroupId.present
            ? transferGroupId.value
            : this.transferGroupId,
        paidViaAccountId: paidViaAccountId.present
            ? paidViaAccountId.value
            : this.paidViaAccountId,
        certificateId:
            certificateId.present ? certificateId.value : this.certificateId,
        feeGroupId: feeGroupId.present ? feeGroupId.value : this.feeGroupId,
        recurringId: recurringId.present ? recurringId.value : this.recurringId,
        settled: settled ?? this.settled,
      );
  TransactionEntry copyWithCompanion(TransactionsCompanion data) {
    return TransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      description:
          data.description.present ? data.description.value : this.description,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      currency: data.currency.present ? data.currency.value : this.currency,
      transferGroupId: data.transferGroupId.present
          ? data.transferGroupId.value
          : this.transferGroupId,
      paidViaAccountId: data.paidViaAccountId.present
          ? data.paidViaAccountId.value
          : this.paidViaAccountId,
      certificateId: data.certificateId.present
          ? data.certificateId.value
          : this.certificateId,
      feeGroupId:
          data.feeGroupId.present ? data.feeGroupId.value : this.feeGroupId,
      recurringId:
          data.recurringId.present ? data.recurringId.value : this.recurringId,
      settled: data.settled.present ? data.settled.value : this.settled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntry(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('currency: $currency, ')
          ..write('transferGroupId: $transferGroupId, ')
          ..write('paidViaAccountId: $paidViaAccountId, ')
          ..write('certificateId: $certificateId, ')
          ..write('feeGroupId: $feeGroupId, ')
          ..write('recurringId: $recurringId, ')
          ..write('settled: $settled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      type,
      amount,
      description,
      accountId,
      categoryId,
      date,
      note,
      currency,
      transferGroupId,
      paidViaAccountId,
      certificateId,
      feeGroupId,
      recurringId,
      settled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionEntry &&
          other.id == this.id &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.note == this.note &&
          other.currency == this.currency &&
          other.transferGroupId == this.transferGroupId &&
          other.paidViaAccountId == this.paidViaAccountId &&
          other.certificateId == this.certificateId &&
          other.feeGroupId == this.feeGroupId &&
          other.recurringId == this.recurringId &&
          other.settled == this.settled);
}

class TransactionsCompanion extends UpdateCompanion<TransactionEntry> {
  final Value<String> id;
  final Value<String> type;
  final Value<double> amount;
  final Value<String> description;
  final Value<String> accountId;
  final Value<String> categoryId;
  final Value<String> date;
  final Value<String> note;
  final Value<String> currency;
  final Value<String?> transferGroupId;
  final Value<String?> paidViaAccountId;
  final Value<String?> certificateId;
  final Value<String?> feeGroupId;
  final Value<String?> recurringId;
  final Value<bool> settled;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.currency = const Value.absent(),
    this.transferGroupId = const Value.absent(),
    this.paidViaAccountId = const Value.absent(),
    this.certificateId = const Value.absent(),
    this.feeGroupId = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.settled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String type,
    required double amount,
    required String description,
    required String accountId,
    required String categoryId,
    required String date,
    this.note = const Value.absent(),
    this.currency = const Value.absent(),
    this.transferGroupId = const Value.absent(),
    this.paidViaAccountId = const Value.absent(),
    this.certificateId = const Value.absent(),
    this.feeGroupId = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.settled = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        type = Value(type),
        amount = Value(amount),
        description = Value(description),
        accountId = Value(accountId),
        categoryId = Value(categoryId),
        date = Value(date);
  static Insertable<TransactionEntry> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? description,
    Expression<String>? accountId,
    Expression<String>? categoryId,
    Expression<String>? date,
    Expression<String>? note,
    Expression<String>? currency,
    Expression<String>? transferGroupId,
    Expression<String>? paidViaAccountId,
    Expression<String>? certificateId,
    Expression<String>? feeGroupId,
    Expression<String>? recurringId,
    Expression<bool>? settled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (currency != null) 'currency': currency,
      if (transferGroupId != null) 'transfer_group_id': transferGroupId,
      if (paidViaAccountId != null) 'paid_via_account_id': paidViaAccountId,
      if (certificateId != null) 'certificate_id': certificateId,
      if (feeGroupId != null) 'fee_group_id': feeGroupId,
      if (recurringId != null) 'recurring_id': recurringId,
      if (settled != null) 'settled': settled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<double>? amount,
      Value<String>? description,
      Value<String>? accountId,
      Value<String>? categoryId,
      Value<String>? date,
      Value<String>? note,
      Value<String>? currency,
      Value<String?>? transferGroupId,
      Value<String?>? paidViaAccountId,
      Value<String?>? certificateId,
      Value<String?>? feeGroupId,
      Value<String?>? recurringId,
      Value<bool>? settled,
      Value<int>? rowid}) {
    return TransactionsCompanion(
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
      paidViaAccountId: paidViaAccountId ?? this.paidViaAccountId,
      certificateId: certificateId ?? this.certificateId,
      feeGroupId: feeGroupId ?? this.feeGroupId,
      recurringId: recurringId ?? this.recurringId,
      settled: settled ?? this.settled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (transferGroupId.present) {
      map['transfer_group_id'] = Variable<String>(transferGroupId.value);
    }
    if (paidViaAccountId.present) {
      map['paid_via_account_id'] = Variable<String>(paidViaAccountId.value);
    }
    if (certificateId.present) {
      map['certificate_id'] = Variable<String>(certificateId.value);
    }
    if (feeGroupId.present) {
      map['fee_group_id'] = Variable<String>(feeGroupId.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<String>(recurringId.value);
    }
    if (settled.present) {
      map['settled'] = Variable<bool>(settled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('currency: $currency, ')
          ..write('transferGroupId: $transferGroupId, ')
          ..write('paidViaAccountId: $paidViaAccountId, ')
          ..write('certificateId: $certificateId, ')
          ..write('feeGroupId: $feeGroupId, ')
          ..write('recurringId: $recurringId, ')
          ..write('settled: $settled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringPaymentsTable extends RecurringPayments
    with TableInfo<$RecurringPaymentsTable, RecurringPaymentEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _paymentTypeMeta =
      const VerificationMeta('paymentType');
  @override
  late final GeneratedColumn<String> paymentType = GeneratedColumn<String>(
      'payment_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('expense'));
  static const VerificationMeta _freqValMeta =
      const VerificationMeta('freqVal');
  @override
  late final GeneratedColumn<int> freqVal = GeneratedColumn<int>(
      'freq_val', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _freqUnitMeta =
      const VerificationMeta('freqUnit');
  @override
  late final GeneratedColumn<String> freqUnit = GeneratedColumn<String>(
      'freq_unit', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('months'));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nextDateMeta =
      const VerificationMeta('nextDate');
  @override
  late final GeneratedColumn<String> nextDate = GeneratedColumn<String>(
      'next_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _paidPaymentsMeta =
      const VerificationMeta('paidPayments');
  @override
  late final GeneratedColumn<int> paidPayments = GeneratedColumn<int>(
      'paid_payments', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<int> reminderEnabled = GeneratedColumn<int>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderTimeMeta =
      const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
      'reminder_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _earlyReminderEnabledMeta =
      const VerificationMeta('earlyReminderEnabled');
  @override
  late final GeneratedColumn<int> earlyReminderEnabled = GeneratedColumn<int>(
      'early_reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _recurringTypeMeta =
      const VerificationMeta('recurringType');
  @override
  late final GeneratedColumn<String> recurringType = GeneratedColumn<String>(
      'recurring_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('subscription'));
  static const VerificationMeta _autoPayEnabledMeta =
      const VerificationMeta('autoPayEnabled');
  @override
  late final GeneratedColumn<int> autoPayEnabled = GeneratedColumn<int>(
      'auto_pay_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _autoPayTimeMeta =
      const VerificationMeta('autoPayTime');
  @override
  late final GeneratedColumn<String> autoPayTime = GeneratedColumn<String>(
      'auto_pay_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
      'to_account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toAmountMeta =
      const VerificationMeta('toAmount');
  @override
  late final GeneratedColumn<double> toAmount = GeneratedColumn<double>(
      'to_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _interestTypeMeta =
      const VerificationMeta('interestType');
  @override
  late final GeneratedColumn<String> interestType = GeneratedColumn<String>(
      'interest_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _interestValueMeta =
      const VerificationMeta('interestValue');
  @override
  late final GeneratedColumn<double> interestValue = GeneratedColumn<double>(
      'interest_value', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _extraFeeAmountMeta =
      const VerificationMeta('extraFeeAmount');
  @override
  late final GeneratedColumn<double> extraFeeAmount = GeneratedColumn<double>(
      'extra_fee_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _advanceFeeAmountMeta =
      const VerificationMeta('advanceFeeAmount');
  @override
  late final GeneratedColumn<double> advanceFeeAmount = GeneratedColumn<double>(
      'advance_fee_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        accountId,
        categoryId,
        amount,
        paymentType,
        freqVal,
        freqUnit,
        startDate,
        nextDate,
        endDate,
        paidPayments,
        reminderEnabled,
        reminderTime,
        earlyReminderEnabled,
        notes,
        recurringType,
        autoPayEnabled,
        autoPayTime,
        toAccountId,
        toAmount,
        interestType,
        interestValue,
        extraFeeAmount,
        advanceFeeAmount,
        price
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_payments';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecurringPaymentEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('payment_type')) {
      context.handle(
          _paymentTypeMeta,
          paymentType.isAcceptableOrUnknown(
              data['payment_type']!, _paymentTypeMeta));
    }
    if (data.containsKey('freq_val')) {
      context.handle(_freqValMeta,
          freqVal.isAcceptableOrUnknown(data['freq_val']!, _freqValMeta));
    }
    if (data.containsKey('freq_unit')) {
      context.handle(_freqUnitMeta,
          freqUnit.isAcceptableOrUnknown(data['freq_unit']!, _freqUnitMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('next_date')) {
      context.handle(_nextDateMeta,
          nextDate.isAcceptableOrUnknown(data['next_date']!, _nextDateMeta));
    } else if (isInserting) {
      context.missing(_nextDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('paid_payments')) {
      context.handle(
          _paidPaymentsMeta,
          paidPayments.isAcceptableOrUnknown(
              data['paid_payments']!, _paidPaymentsMeta));
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
          _reminderTimeMeta,
          reminderTime.isAcceptableOrUnknown(
              data['reminder_time']!, _reminderTimeMeta));
    }
    if (data.containsKey('early_reminder_enabled')) {
      context.handle(
          _earlyReminderEnabledMeta,
          earlyReminderEnabled.isAcceptableOrUnknown(
              data['early_reminder_enabled']!, _earlyReminderEnabledMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('recurring_type')) {
      context.handle(
          _recurringTypeMeta,
          recurringType.isAcceptableOrUnknown(
              data['recurring_type']!, _recurringTypeMeta));
    }
    if (data.containsKey('auto_pay_enabled')) {
      context.handle(
          _autoPayEnabledMeta,
          autoPayEnabled.isAcceptableOrUnknown(
              data['auto_pay_enabled']!, _autoPayEnabledMeta));
    }
    if (data.containsKey('auto_pay_time')) {
      context.handle(
          _autoPayTimeMeta,
          autoPayTime.isAcceptableOrUnknown(
              data['auto_pay_time']!, _autoPayTimeMeta));
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('to_amount')) {
      context.handle(_toAmountMeta,
          toAmount.isAcceptableOrUnknown(data['to_amount']!, _toAmountMeta));
    }
    if (data.containsKey('interest_type')) {
      context.handle(
          _interestTypeMeta,
          interestType.isAcceptableOrUnknown(
              data['interest_type']!, _interestTypeMeta));
    }
    if (data.containsKey('interest_value')) {
      context.handle(
          _interestValueMeta,
          interestValue.isAcceptableOrUnknown(
              data['interest_value']!, _interestValueMeta));
    }
    if (data.containsKey('extra_fee_amount')) {
      context.handle(
          _extraFeeAmountMeta,
          extraFeeAmount.isAcceptableOrUnknown(
              data['extra_fee_amount']!, _extraFeeAmountMeta));
    }
    if (data.containsKey('advance_fee_amount')) {
      context.handle(
          _advanceFeeAmountMeta,
          advanceFeeAmount.isAcceptableOrUnknown(
              data['advance_fee_amount']!, _advanceFeeAmountMeta));
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringPaymentEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringPaymentEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      paymentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_type'])!,
      freqVal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}freq_val'])!,
      freqUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}freq_unit'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      nextDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}next_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date']),
      paidPayments: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_payments'])!,
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_enabled'])!,
      reminderTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_time'])!,
      earlyReminderEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}early_reminder_enabled'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      recurringType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurring_type'])!,
      autoPayEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}auto_pay_enabled'])!,
      autoPayTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}auto_pay_time'])!,
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_account_id']),
      toAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}to_amount']),
      interestType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}interest_type']),
      interestValue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interest_value']),
      extraFeeAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}extra_fee_amount']),
      advanceFeeAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}advance_fee_amount']),
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price']),
    );
  }

  @override
  $RecurringPaymentsTable createAlias(String alias) {
    return $RecurringPaymentsTable(attachedDatabase, alias);
  }
}

class RecurringPaymentEntry extends DataClass
    implements Insertable<RecurringPaymentEntry> {
  final String id;
  final String name;
  final String accountId;
  final String categoryId;
  final double amount;
  final String paymentType;
  final int freqVal;
  final String freqUnit;
  final String startDate;
  final String nextDate;
  final String? endDate;
  final int paidPayments;
  final int reminderEnabled;
  final String reminderTime;
  final int earlyReminderEnabled;
  final String notes;
  final String recurringType;
  final int autoPayEnabled;
  final String autoPayTime;
  final String? toAccountId;
  final double? toAmount;

  /// The instalment plan's interest: 'percent' of what is financed, or
  /// 'amount' financed and spread the same way. Null on every plan written
  /// before the plan kept its interest.
  final String? interestType;
  final double? interestValue;

  /// The extra fee charged today from an account, and the advance fees paid
  /// today with the down payment. Null on every plan written before the plan
  /// kept its charges.
  final double? extraFeeAmount;
  final double? advanceFeeAmount;

  /// What the plan cost, so reopening it shows the price it was entered with
  /// rather than a zero in the amount hero. Null on plans written before the
  /// plan kept its price.
  final double? price;
  const RecurringPaymentEntry(
      {required this.id,
      required this.name,
      required this.accountId,
      required this.categoryId,
      required this.amount,
      required this.paymentType,
      required this.freqVal,
      required this.freqUnit,
      required this.startDate,
      required this.nextDate,
      this.endDate,
      required this.paidPayments,
      required this.reminderEnabled,
      required this.reminderTime,
      required this.earlyReminderEnabled,
      required this.notes,
      required this.recurringType,
      required this.autoPayEnabled,
      required this.autoPayTime,
      this.toAccountId,
      this.toAmount,
      this.interestType,
      this.interestValue,
      this.extraFeeAmount,
      this.advanceFeeAmount,
      this.price});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['account_id'] = Variable<String>(accountId);
    map['category_id'] = Variable<String>(categoryId);
    map['amount'] = Variable<double>(amount);
    map['payment_type'] = Variable<String>(paymentType);
    map['freq_val'] = Variable<int>(freqVal);
    map['freq_unit'] = Variable<String>(freqUnit);
    map['start_date'] = Variable<String>(startDate);
    map['next_date'] = Variable<String>(nextDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['paid_payments'] = Variable<int>(paidPayments);
    map['reminder_enabled'] = Variable<int>(reminderEnabled);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['early_reminder_enabled'] = Variable<int>(earlyReminderEnabled);
    map['notes'] = Variable<String>(notes);
    map['recurring_type'] = Variable<String>(recurringType);
    map['auto_pay_enabled'] = Variable<int>(autoPayEnabled);
    map['auto_pay_time'] = Variable<String>(autoPayTime);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    if (!nullToAbsent || toAmount != null) {
      map['to_amount'] = Variable<double>(toAmount);
    }
    if (!nullToAbsent || interestType != null) {
      map['interest_type'] = Variable<String>(interestType);
    }
    if (!nullToAbsent || interestValue != null) {
      map['interest_value'] = Variable<double>(interestValue);
    }
    if (!nullToAbsent || extraFeeAmount != null) {
      map['extra_fee_amount'] = Variable<double>(extraFeeAmount);
    }
    if (!nullToAbsent || advanceFeeAmount != null) {
      map['advance_fee_amount'] = Variable<double>(advanceFeeAmount);
    }
    if (!nullToAbsent || price != null) {
      map['price'] = Variable<double>(price);
    }
    return map;
  }

  RecurringPaymentsCompanion toCompanion(bool nullToAbsent) {
    return RecurringPaymentsCompanion(
      id: Value(id),
      name: Value(name),
      accountId: Value(accountId),
      categoryId: Value(categoryId),
      amount: Value(amount),
      paymentType: Value(paymentType),
      freqVal: Value(freqVal),
      freqUnit: Value(freqUnit),
      startDate: Value(startDate),
      nextDate: Value(nextDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      paidPayments: Value(paidPayments),
      reminderEnabled: Value(reminderEnabled),
      reminderTime: Value(reminderTime),
      earlyReminderEnabled: Value(earlyReminderEnabled),
      notes: Value(notes),
      recurringType: Value(recurringType),
      autoPayEnabled: Value(autoPayEnabled),
      autoPayTime: Value(autoPayTime),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      toAmount: toAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(toAmount),
      interestType: interestType == null && nullToAbsent
          ? const Value.absent()
          : Value(interestType),
      interestValue: interestValue == null && nullToAbsent
          ? const Value.absent()
          : Value(interestValue),
      extraFeeAmount: extraFeeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(extraFeeAmount),
      advanceFeeAmount: advanceFeeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(advanceFeeAmount),
      price:
          price == null && nullToAbsent ? const Value.absent() : Value(price),
    );
  }

  factory RecurringPaymentEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringPaymentEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      accountId: serializer.fromJson<String>(json['accountId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      amount: serializer.fromJson<double>(json['amount']),
      paymentType: serializer.fromJson<String>(json['paymentType']),
      freqVal: serializer.fromJson<int>(json['freqVal']),
      freqUnit: serializer.fromJson<String>(json['freqUnit']),
      startDate: serializer.fromJson<String>(json['startDate']),
      nextDate: serializer.fromJson<String>(json['nextDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      paidPayments: serializer.fromJson<int>(json['paidPayments']),
      reminderEnabled: serializer.fromJson<int>(json['reminderEnabled']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      earlyReminderEnabled:
          serializer.fromJson<int>(json['earlyReminderEnabled']),
      notes: serializer.fromJson<String>(json['notes']),
      recurringType: serializer.fromJson<String>(json['recurringType']),
      autoPayEnabled: serializer.fromJson<int>(json['autoPayEnabled']),
      autoPayTime: serializer.fromJson<String>(json['autoPayTime']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
      toAmount: serializer.fromJson<double?>(json['toAmount']),
      interestType: serializer.fromJson<String?>(json['interestType']),
      interestValue: serializer.fromJson<double?>(json['interestValue']),
      extraFeeAmount: serializer.fromJson<double?>(json['extraFeeAmount']),
      advanceFeeAmount: serializer.fromJson<double?>(json['advanceFeeAmount']),
      price: serializer.fromJson<double?>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'accountId': serializer.toJson<String>(accountId),
      'categoryId': serializer.toJson<String>(categoryId),
      'amount': serializer.toJson<double>(amount),
      'paymentType': serializer.toJson<String>(paymentType),
      'freqVal': serializer.toJson<int>(freqVal),
      'freqUnit': serializer.toJson<String>(freqUnit),
      'startDate': serializer.toJson<String>(startDate),
      'nextDate': serializer.toJson<String>(nextDate),
      'endDate': serializer.toJson<String?>(endDate),
      'paidPayments': serializer.toJson<int>(paidPayments),
      'reminderEnabled': serializer.toJson<int>(reminderEnabled),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'earlyReminderEnabled': serializer.toJson<int>(earlyReminderEnabled),
      'notes': serializer.toJson<String>(notes),
      'recurringType': serializer.toJson<String>(recurringType),
      'autoPayEnabled': serializer.toJson<int>(autoPayEnabled),
      'autoPayTime': serializer.toJson<String>(autoPayTime),
      'toAccountId': serializer.toJson<String?>(toAccountId),
      'toAmount': serializer.toJson<double?>(toAmount),
      'interestType': serializer.toJson<String?>(interestType),
      'interestValue': serializer.toJson<double?>(interestValue),
      'extraFeeAmount': serializer.toJson<double?>(extraFeeAmount),
      'advanceFeeAmount': serializer.toJson<double?>(advanceFeeAmount),
      'price': serializer.toJson<double?>(price),
    };
  }

  RecurringPaymentEntry copyWith(
          {String? id,
          String? name,
          String? accountId,
          String? categoryId,
          double? amount,
          String? paymentType,
          int? freqVal,
          String? freqUnit,
          String? startDate,
          String? nextDate,
          Value<String?> endDate = const Value.absent(),
          int? paidPayments,
          int? reminderEnabled,
          String? reminderTime,
          int? earlyReminderEnabled,
          String? notes,
          String? recurringType,
          int? autoPayEnabled,
          String? autoPayTime,
          Value<String?> toAccountId = const Value.absent(),
          Value<double?> toAmount = const Value.absent(),
          Value<String?> interestType = const Value.absent(),
          Value<double?> interestValue = const Value.absent(),
          Value<double?> extraFeeAmount = const Value.absent(),
          Value<double?> advanceFeeAmount = const Value.absent(),
          Value<double?> price = const Value.absent()}) =>
      RecurringPaymentEntry(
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
        endDate: endDate.present ? endDate.value : this.endDate,
        paidPayments: paidPayments ?? this.paidPayments,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        earlyReminderEnabled: earlyReminderEnabled ?? this.earlyReminderEnabled,
        notes: notes ?? this.notes,
        recurringType: recurringType ?? this.recurringType,
        autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
        autoPayTime: autoPayTime ?? this.autoPayTime,
        toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
        toAmount: toAmount.present ? toAmount.value : this.toAmount,
        interestType:
            interestType.present ? interestType.value : this.interestType,
        interestValue:
            interestValue.present ? interestValue.value : this.interestValue,
        extraFeeAmount:
            extraFeeAmount.present ? extraFeeAmount.value : this.extraFeeAmount,
        advanceFeeAmount: advanceFeeAmount.present
            ? advanceFeeAmount.value
            : this.advanceFeeAmount,
        price: price.present ? price.value : this.price,
      );
  RecurringPaymentEntry copyWithCompanion(RecurringPaymentsCompanion data) {
    return RecurringPaymentEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      paymentType:
          data.paymentType.present ? data.paymentType.value : this.paymentType,
      freqVal: data.freqVal.present ? data.freqVal.value : this.freqVal,
      freqUnit: data.freqUnit.present ? data.freqUnit.value : this.freqUnit,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      nextDate: data.nextDate.present ? data.nextDate.value : this.nextDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      paidPayments: data.paidPayments.present
          ? data.paidPayments.value
          : this.paidPayments,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      earlyReminderEnabled: data.earlyReminderEnabled.present
          ? data.earlyReminderEnabled.value
          : this.earlyReminderEnabled,
      notes: data.notes.present ? data.notes.value : this.notes,
      recurringType: data.recurringType.present
          ? data.recurringType.value
          : this.recurringType,
      autoPayEnabled: data.autoPayEnabled.present
          ? data.autoPayEnabled.value
          : this.autoPayEnabled,
      autoPayTime:
          data.autoPayTime.present ? data.autoPayTime.value : this.autoPayTime,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      toAmount: data.toAmount.present ? data.toAmount.value : this.toAmount,
      interestType: data.interestType.present
          ? data.interestType.value
          : this.interestType,
      interestValue: data.interestValue.present
          ? data.interestValue.value
          : this.interestValue,
      extraFeeAmount: data.extraFeeAmount.present
          ? data.extraFeeAmount.value
          : this.extraFeeAmount,
      advanceFeeAmount: data.advanceFeeAmount.present
          ? data.advanceFeeAmount.value
          : this.advanceFeeAmount,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringPaymentEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('paymentType: $paymentType, ')
          ..write('freqVal: $freqVal, ')
          ..write('freqUnit: $freqUnit, ')
          ..write('startDate: $startDate, ')
          ..write('nextDate: $nextDate, ')
          ..write('endDate: $endDate, ')
          ..write('paidPayments: $paidPayments, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('earlyReminderEnabled: $earlyReminderEnabled, ')
          ..write('notes: $notes, ')
          ..write('recurringType: $recurringType, ')
          ..write('autoPayEnabled: $autoPayEnabled, ')
          ..write('autoPayTime: $autoPayTime, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAmount: $toAmount, ')
          ..write('interestType: $interestType, ')
          ..write('interestValue: $interestValue, ')
          ..write('extraFeeAmount: $extraFeeAmount, ')
          ..write('advanceFeeAmount: $advanceFeeAmount, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        accountId,
        categoryId,
        amount,
        paymentType,
        freqVal,
        freqUnit,
        startDate,
        nextDate,
        endDate,
        paidPayments,
        reminderEnabled,
        reminderTime,
        earlyReminderEnabled,
        notes,
        recurringType,
        autoPayEnabled,
        autoPayTime,
        toAccountId,
        toAmount,
        interestType,
        interestValue,
        extraFeeAmount,
        advanceFeeAmount,
        price
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringPaymentEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.amount == this.amount &&
          other.paymentType == this.paymentType &&
          other.freqVal == this.freqVal &&
          other.freqUnit == this.freqUnit &&
          other.startDate == this.startDate &&
          other.nextDate == this.nextDate &&
          other.endDate == this.endDate &&
          other.paidPayments == this.paidPayments &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderTime == this.reminderTime &&
          other.earlyReminderEnabled == this.earlyReminderEnabled &&
          other.notes == this.notes &&
          other.recurringType == this.recurringType &&
          other.autoPayEnabled == this.autoPayEnabled &&
          other.autoPayTime == this.autoPayTime &&
          other.toAccountId == this.toAccountId &&
          other.toAmount == this.toAmount &&
          other.interestType == this.interestType &&
          other.interestValue == this.interestValue &&
          other.extraFeeAmount == this.extraFeeAmount &&
          other.advanceFeeAmount == this.advanceFeeAmount &&
          other.price == this.price);
}

class RecurringPaymentsCompanion
    extends UpdateCompanion<RecurringPaymentEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> accountId;
  final Value<String> categoryId;
  final Value<double> amount;
  final Value<String> paymentType;
  final Value<int> freqVal;
  final Value<String> freqUnit;
  final Value<String> startDate;
  final Value<String> nextDate;
  final Value<String?> endDate;
  final Value<int> paidPayments;
  final Value<int> reminderEnabled;
  final Value<String> reminderTime;
  final Value<int> earlyReminderEnabled;
  final Value<String> notes;
  final Value<String> recurringType;
  final Value<int> autoPayEnabled;
  final Value<String> autoPayTime;
  final Value<String?> toAccountId;
  final Value<double?> toAmount;
  final Value<String?> interestType;
  final Value<double?> interestValue;
  final Value<double?> extraFeeAmount;
  final Value<double?> advanceFeeAmount;
  final Value<double?> price;
  final Value<int> rowid;
  const RecurringPaymentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.paymentType = const Value.absent(),
    this.freqVal = const Value.absent(),
    this.freqUnit = const Value.absent(),
    this.startDate = const Value.absent(),
    this.nextDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.paidPayments = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.earlyReminderEnabled = const Value.absent(),
    this.notes = const Value.absent(),
    this.recurringType = const Value.absent(),
    this.autoPayEnabled = const Value.absent(),
    this.autoPayTime = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.toAmount = const Value.absent(),
    this.interestType = const Value.absent(),
    this.interestValue = const Value.absent(),
    this.extraFeeAmount = const Value.absent(),
    this.advanceFeeAmount = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringPaymentsCompanion.insert({
    required String id,
    required String name,
    required String accountId,
    required String categoryId,
    required double amount,
    this.paymentType = const Value.absent(),
    this.freqVal = const Value.absent(),
    this.freqUnit = const Value.absent(),
    required String startDate,
    required String nextDate,
    this.endDate = const Value.absent(),
    this.paidPayments = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.earlyReminderEnabled = const Value.absent(),
    this.notes = const Value.absent(),
    this.recurringType = const Value.absent(),
    this.autoPayEnabled = const Value.absent(),
    this.autoPayTime = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.toAmount = const Value.absent(),
    this.interestType = const Value.absent(),
    this.interestValue = const Value.absent(),
    this.extraFeeAmount = const Value.absent(),
    this.advanceFeeAmount = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        accountId = Value(accountId),
        categoryId = Value(categoryId),
        amount = Value(amount),
        startDate = Value(startDate),
        nextDate = Value(nextDate);
  static Insertable<RecurringPaymentEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? accountId,
    Expression<String>? categoryId,
    Expression<double>? amount,
    Expression<String>? paymentType,
    Expression<int>? freqVal,
    Expression<String>? freqUnit,
    Expression<String>? startDate,
    Expression<String>? nextDate,
    Expression<String>? endDate,
    Expression<int>? paidPayments,
    Expression<int>? reminderEnabled,
    Expression<String>? reminderTime,
    Expression<int>? earlyReminderEnabled,
    Expression<String>? notes,
    Expression<String>? recurringType,
    Expression<int>? autoPayEnabled,
    Expression<String>? autoPayTime,
    Expression<String>? toAccountId,
    Expression<double>? toAmount,
    Expression<String>? interestType,
    Expression<double>? interestValue,
    Expression<double>? extraFeeAmount,
    Expression<double>? advanceFeeAmount,
    Expression<double>? price,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (amount != null) 'amount': amount,
      if (paymentType != null) 'payment_type': paymentType,
      if (freqVal != null) 'freq_val': freqVal,
      if (freqUnit != null) 'freq_unit': freqUnit,
      if (startDate != null) 'start_date': startDate,
      if (nextDate != null) 'next_date': nextDate,
      if (endDate != null) 'end_date': endDate,
      if (paidPayments != null) 'paid_payments': paidPayments,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (earlyReminderEnabled != null)
        'early_reminder_enabled': earlyReminderEnabled,
      if (notes != null) 'notes': notes,
      if (recurringType != null) 'recurring_type': recurringType,
      if (autoPayEnabled != null) 'auto_pay_enabled': autoPayEnabled,
      if (autoPayTime != null) 'auto_pay_time': autoPayTime,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (toAmount != null) 'to_amount': toAmount,
      if (interestType != null) 'interest_type': interestType,
      if (interestValue != null) 'interest_value': interestValue,
      if (extraFeeAmount != null) 'extra_fee_amount': extraFeeAmount,
      if (advanceFeeAmount != null) 'advance_fee_amount': advanceFeeAmount,
      if (price != null) 'price': price,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringPaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? accountId,
      Value<String>? categoryId,
      Value<double>? amount,
      Value<String>? paymentType,
      Value<int>? freqVal,
      Value<String>? freqUnit,
      Value<String>? startDate,
      Value<String>? nextDate,
      Value<String?>? endDate,
      Value<int>? paidPayments,
      Value<int>? reminderEnabled,
      Value<String>? reminderTime,
      Value<int>? earlyReminderEnabled,
      Value<String>? notes,
      Value<String>? recurringType,
      Value<int>? autoPayEnabled,
      Value<String>? autoPayTime,
      Value<String?>? toAccountId,
      Value<double?>? toAmount,
      Value<String?>? interestType,
      Value<double?>? interestValue,
      Value<double?>? extraFeeAmount,
      Value<double?>? advanceFeeAmount,
      Value<double?>? price,
      Value<int>? rowid}) {
    return RecurringPaymentsCompanion(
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
      endDate: endDate ?? this.endDate,
      paidPayments: paidPayments ?? this.paidPayments,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      earlyReminderEnabled: earlyReminderEnabled ?? this.earlyReminderEnabled,
      notes: notes ?? this.notes,
      recurringType: recurringType ?? this.recurringType,
      autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
      autoPayTime: autoPayTime ?? this.autoPayTime,
      toAccountId: toAccountId ?? this.toAccountId,
      toAmount: toAmount ?? this.toAmount,
      interestType: interestType ?? this.interestType,
      interestValue: interestValue ?? this.interestValue,
      extraFeeAmount: extraFeeAmount ?? this.extraFeeAmount,
      advanceFeeAmount: advanceFeeAmount ?? this.advanceFeeAmount,
      price: price ?? this.price,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paymentType.present) {
      map['payment_type'] = Variable<String>(paymentType.value);
    }
    if (freqVal.present) {
      map['freq_val'] = Variable<int>(freqVal.value);
    }
    if (freqUnit.present) {
      map['freq_unit'] = Variable<String>(freqUnit.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (nextDate.present) {
      map['next_date'] = Variable<String>(nextDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (paidPayments.present) {
      map['paid_payments'] = Variable<int>(paidPayments.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<int>(reminderEnabled.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (earlyReminderEnabled.present) {
      map['early_reminder_enabled'] = Variable<int>(earlyReminderEnabled.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recurringType.present) {
      map['recurring_type'] = Variable<String>(recurringType.value);
    }
    if (autoPayEnabled.present) {
      map['auto_pay_enabled'] = Variable<int>(autoPayEnabled.value);
    }
    if (autoPayTime.present) {
      map['auto_pay_time'] = Variable<String>(autoPayTime.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (toAmount.present) {
      map['to_amount'] = Variable<double>(toAmount.value);
    }
    if (interestType.present) {
      map['interest_type'] = Variable<String>(interestType.value);
    }
    if (interestValue.present) {
      map['interest_value'] = Variable<double>(interestValue.value);
    }
    if (extraFeeAmount.present) {
      map['extra_fee_amount'] = Variable<double>(extraFeeAmount.value);
    }
    if (advanceFeeAmount.present) {
      map['advance_fee_amount'] = Variable<double>(advanceFeeAmount.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('paymentType: $paymentType, ')
          ..write('freqVal: $freqVal, ')
          ..write('freqUnit: $freqUnit, ')
          ..write('startDate: $startDate, ')
          ..write('nextDate: $nextDate, ')
          ..write('endDate: $endDate, ')
          ..write('paidPayments: $paidPayments, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('earlyReminderEnabled: $earlyReminderEnabled, ')
          ..write('notes: $notes, ')
          ..write('recurringType: $recurringType, ')
          ..write('autoPayEnabled: $autoPayEnabled, ')
          ..write('autoPayTime: $autoPayTime, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAmount: $toAmount, ')
          ..write('interestType: $interestType, ')
          ..write('interestValue: $interestValue, ')
          ..write('extraFeeAmount: $extraFeeAmount, ')
          ..write('advanceFeeAmount: $advanceFeeAmount, ')
          ..write('price: $price, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishlistTable extends Wishlist
    with TableInfo<$WishlistTable, WishlistEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishlistTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetPriceMeta =
      const VerificationMeta('targetPrice');
  @override
  late final GeneratedColumn<double> targetPrice = GeneratedColumn<double>(
      'target_price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
      'priority', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isPurchasedMeta =
      const VerificationMeta('isPurchased');
  @override
  late final GeneratedColumn<int> isPurchased = GeneratedColumn<int>(
      'is_purchased', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, targetPrice, priority, isPurchased, notes, createdAt, goalId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishlist';
  @override
  VerificationContext validateIntegrity(Insertable<WishlistEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_price')) {
      context.handle(
          _targetPriceMeta,
          targetPrice.isAcceptableOrUnknown(
              data['target_price']!, _targetPriceMeta));
    } else if (isInserting) {
      context.missing(_targetPriceMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('is_purchased')) {
      context.handle(
          _isPurchasedMeta,
          isPurchased.isAcceptableOrUnknown(
              data['is_purchased']!, _isPurchasedMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WishlistEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishlistEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      targetPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}target_price'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}priority'])!,
      isPurchased: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_purchased'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id']),
    );
  }

  @override
  $WishlistTable createAlias(String alias) {
    return $WishlistTable(attachedDatabase, alias);
  }
}

class WishlistEntry extends DataClass implements Insertable<WishlistEntry> {
  final String id;
  final String name;
  final double targetPrice;
  final String priority;
  final int isPurchased;
  final String notes;
  final String createdAt;
  final String? goalId;
  const WishlistEntry(
      {required this.id,
      required this.name,
      required this.targetPrice,
      required this.priority,
      required this.isPurchased,
      required this.notes,
      required this.createdAt,
      this.goalId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['target_price'] = Variable<double>(targetPrice);
    map['priority'] = Variable<String>(priority);
    map['is_purchased'] = Variable<int>(isPurchased);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    return map;
  }

  WishlistCompanion toCompanion(bool nullToAbsent) {
    return WishlistCompanion(
      id: Value(id),
      name: Value(name),
      targetPrice: Value(targetPrice),
      priority: Value(priority),
      isPurchased: Value(isPurchased),
      notes: Value(notes),
      createdAt: Value(createdAt),
      goalId:
          goalId == null && nullToAbsent ? const Value.absent() : Value(goalId),
    );
  }

  factory WishlistEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishlistEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetPrice: serializer.fromJson<double>(json['targetPrice']),
      priority: serializer.fromJson<String>(json['priority']),
      isPurchased: serializer.fromJson<int>(json['isPurchased']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      goalId: serializer.fromJson<String?>(json['goalId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'targetPrice': serializer.toJson<double>(targetPrice),
      'priority': serializer.toJson<String>(priority),
      'isPurchased': serializer.toJson<int>(isPurchased),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'goalId': serializer.toJson<String?>(goalId),
    };
  }

  WishlistEntry copyWith(
          {String? id,
          String? name,
          double? targetPrice,
          String? priority,
          int? isPurchased,
          String? notes,
          String? createdAt,
          Value<String?> goalId = const Value.absent()}) =>
      WishlistEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        targetPrice: targetPrice ?? this.targetPrice,
        priority: priority ?? this.priority,
        isPurchased: isPurchased ?? this.isPurchased,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        goalId: goalId.present ? goalId.value : this.goalId,
      );
  WishlistEntry copyWithCompanion(WishlistCompanion data) {
    return WishlistEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetPrice:
          data.targetPrice.present ? data.targetPrice.value : this.targetPrice,
      priority: data.priority.present ? data.priority.value : this.priority,
      isPurchased:
          data.isPurchased.present ? data.isPurchased.value : this.isPurchased,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishlistEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPrice: $targetPrice, ')
          ..write('priority: $priority, ')
          ..write('isPurchased: $isPurchased, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('goalId: $goalId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, targetPrice, priority, isPurchased, notes, createdAt, goalId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishlistEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetPrice == this.targetPrice &&
          other.priority == this.priority &&
          other.isPurchased == this.isPurchased &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.goalId == this.goalId);
}

class WishlistCompanion extends UpdateCompanion<WishlistEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> targetPrice;
  final Value<String> priority;
  final Value<int> isPurchased;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<String?> goalId;
  final Value<int> rowid;
  const WishlistCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetPrice = const Value.absent(),
    this.priority = const Value.absent(),
    this.isPurchased = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishlistCompanion.insert({
    required String id,
    required String name,
    required double targetPrice,
    required String priority,
    this.isPurchased = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.goalId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        targetPrice = Value(targetPrice),
        priority = Value(priority),
        createdAt = Value(createdAt);
  static Insertable<WishlistEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? targetPrice,
    Expression<String>? priority,
    Expression<int>? isPurchased,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? goalId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetPrice != null) 'target_price': targetPrice,
      if (priority != null) 'priority': priority,
      if (isPurchased != null) 'is_purchased': isPurchased,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (goalId != null) 'goal_id': goalId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishlistCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? targetPrice,
      Value<String>? priority,
      Value<int>? isPurchased,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<String?>? goalId,
      Value<int>? rowid}) {
    return WishlistCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetPrice: targetPrice ?? this.targetPrice,
      priority: priority ?? this.priority,
      isPurchased: isPurchased ?? this.isPurchased,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      goalId: goalId ?? this.goalId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetPrice.present) {
      map['target_price'] = Variable<double>(targetPrice.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (isPurchased.present) {
      map['is_purchased'] = Variable<int>(isPurchased.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishlistCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPrice: $targetPrice, ')
          ..write('priority: $priority, ')
          ..write('isPurchased: $isPurchased, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('goalId: $goalId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetItemsTable extends AssetItems
    with TableInfo<$AssetItemsTable, AssetItemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
      'value', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, value, colorValue, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_items';
  @override
  VerificationContext validateIntegrity(Insertable<AssetItemEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetItemEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetItemEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}value'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AssetItemsTable createAlias(String alias) {
    return $AssetItemsTable(attachedDatabase, alias);
  }
}

class AssetItemEntry extends DataClass implements Insertable<AssetItemEntry> {
  final String id;
  final String name;
  final double value;
  final int colorValue;
  final String? notes;
  final String createdAt;
  const AssetItemEntry(
      {required this.id,
      required this.name,
      required this.value,
      required this.colorValue,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['color_value'] = Variable<int>(colorValue);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  AssetItemsCompanion toCompanion(bool nullToAbsent) {
    return AssetItemsCompanion(
      id: Value(id),
      name: Value(name),
      value: Value(value),
      colorValue: Value(colorValue),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory AssetItemEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetItemEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'colorValue': serializer.toJson<int>(colorValue),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  AssetItemEntry copyWith(
          {String? id,
          String? name,
          double? value,
          int? colorValue,
          Value<String?> notes = const Value.absent(),
          String? createdAt}) =>
      AssetItemEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        value: value ?? this.value,
        colorValue: colorValue ?? this.colorValue,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  AssetItemEntry copyWithCompanion(AssetItemsCompanion data) {
    return AssetItemEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetItemEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, value, colorValue, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetItemEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.value == this.value &&
          other.colorValue == this.colorValue &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AssetItemsCompanion extends UpdateCompanion<AssetItemEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> value;
  final Value<int> colorValue;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const AssetItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetItemsCompanion.insert({
    required String id,
    required String name,
    required double value,
    required int colorValue,
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        value = Value(value),
        colorValue = Value(colorValue),
        createdAt = Value(createdAt);
  static Insertable<AssetItemEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? value,
    Expression<int>? colorValue,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (colorValue != null) 'color_value': colorValue,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? value,
      Value<int>? colorValue,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return AssetItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      colorValue: colorValue ?? this.colorValue,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NetWorthSnapshotsTable extends NetWorthSnapshots
    with TableInfo<$NetWorthSnapshotsTable, NetWorthSnapshotEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetWorthSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalAccountsMeta =
      const VerificationMeta('totalAccounts');
  @override
  late final GeneratedColumn<double> totalAccounts = GeneratedColumn<double>(
      'total_accounts', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalAssetsMeta =
      const VerificationMeta('totalAssets');
  @override
  late final GeneratedColumn<double> totalAssets = GeneratedColumn<double>(
      'total_assets', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _netWorthMeta =
      const VerificationMeta('netWorth');
  @override
  late final GeneratedColumn<double> netWorth = GeneratedColumn<double>(
      'net_worth', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, totalAccounts, totalAssets, netWorth, currency];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'net_worth_snapshots';
  @override
  VerificationContext validateIntegrity(
      Insertable<NetWorthSnapshotEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('total_accounts')) {
      context.handle(
          _totalAccountsMeta,
          totalAccounts.isAcceptableOrUnknown(
              data['total_accounts']!, _totalAccountsMeta));
    } else if (isInserting) {
      context.missing(_totalAccountsMeta);
    }
    if (data.containsKey('total_assets')) {
      context.handle(
          _totalAssetsMeta,
          totalAssets.isAcceptableOrUnknown(
              data['total_assets']!, _totalAssetsMeta));
    } else if (isInserting) {
      context.missing(_totalAssetsMeta);
    }
    if (data.containsKey('net_worth')) {
      context.handle(_netWorthMeta,
          netWorth.isAcceptableOrUnknown(data['net_worth']!, _netWorthMeta));
    } else if (isInserting) {
      context.missing(_netWorthMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetWorthSnapshotEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetWorthSnapshotEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      totalAccounts: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_accounts'])!,
      totalAssets: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_assets'])!,
      netWorth: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}net_worth'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
    );
  }

  @override
  $NetWorthSnapshotsTable createAlias(String alias) {
    return $NetWorthSnapshotsTable(attachedDatabase, alias);
  }
}

class NetWorthSnapshotEntry extends DataClass
    implements Insertable<NetWorthSnapshotEntry> {
  final String id;
  final String date;
  final double totalAccounts;
  final double totalAssets;
  final double netWorth;
  final String currency;
  const NetWorthSnapshotEntry(
      {required this.id,
      required this.date,
      required this.totalAccounts,
      required this.totalAssets,
      required this.netWorth,
      required this.currency});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['total_accounts'] = Variable<double>(totalAccounts);
    map['total_assets'] = Variable<double>(totalAssets);
    map['net_worth'] = Variable<double>(netWorth);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  NetWorthSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return NetWorthSnapshotsCompanion(
      id: Value(id),
      date: Value(date),
      totalAccounts: Value(totalAccounts),
      totalAssets: Value(totalAssets),
      netWorth: Value(netWorth),
      currency: Value(currency),
    );
  }

  factory NetWorthSnapshotEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetWorthSnapshotEntry(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      totalAccounts: serializer.fromJson<double>(json['totalAccounts']),
      totalAssets: serializer.fromJson<double>(json['totalAssets']),
      netWorth: serializer.fromJson<double>(json['netWorth']),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'totalAccounts': serializer.toJson<double>(totalAccounts),
      'totalAssets': serializer.toJson<double>(totalAssets),
      'netWorth': serializer.toJson<double>(netWorth),
      'currency': serializer.toJson<String>(currency),
    };
  }

  NetWorthSnapshotEntry copyWith(
          {String? id,
          String? date,
          double? totalAccounts,
          double? totalAssets,
          double? netWorth,
          String? currency}) =>
      NetWorthSnapshotEntry(
        id: id ?? this.id,
        date: date ?? this.date,
        totalAccounts: totalAccounts ?? this.totalAccounts,
        totalAssets: totalAssets ?? this.totalAssets,
        netWorth: netWorth ?? this.netWorth,
        currency: currency ?? this.currency,
      );
  NetWorthSnapshotEntry copyWithCompanion(NetWorthSnapshotsCompanion data) {
    return NetWorthSnapshotEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      totalAccounts: data.totalAccounts.present
          ? data.totalAccounts.value
          : this.totalAccounts,
      totalAssets:
          data.totalAssets.present ? data.totalAssets.value : this.totalAssets,
      netWorth: data.netWorth.present ? data.netWorth.value : this.netWorth,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalAccounts: $totalAccounts, ')
          ..write('totalAssets: $totalAssets, ')
          ..write('netWorth: $netWorth, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, totalAccounts, totalAssets, netWorth, currency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetWorthSnapshotEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.totalAccounts == this.totalAccounts &&
          other.totalAssets == this.totalAssets &&
          other.netWorth == this.netWorth &&
          other.currency == this.currency);
}

class NetWorthSnapshotsCompanion
    extends UpdateCompanion<NetWorthSnapshotEntry> {
  final Value<String> id;
  final Value<String> date;
  final Value<double> totalAccounts;
  final Value<double> totalAssets;
  final Value<double> netWorth;
  final Value<String> currency;
  final Value<int> rowid;
  const NetWorthSnapshotsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.totalAccounts = const Value.absent(),
    this.totalAssets = const Value.absent(),
    this.netWorth = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NetWorthSnapshotsCompanion.insert({
    required String id,
    required String date,
    required double totalAccounts,
    required double totalAssets,
    required double netWorth,
    required String currency,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        totalAccounts = Value(totalAccounts),
        totalAssets = Value(totalAssets),
        netWorth = Value(netWorth),
        currency = Value(currency);
  static Insertable<NetWorthSnapshotEntry> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? totalAccounts,
    Expression<double>? totalAssets,
    Expression<double>? netWorth,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (totalAccounts != null) 'total_accounts': totalAccounts,
      if (totalAssets != null) 'total_assets': totalAssets,
      if (netWorth != null) 'net_worth': netWorth,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NetWorthSnapshotsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<double>? totalAccounts,
      Value<double>? totalAssets,
      Value<double>? netWorth,
      Value<String>? currency,
      Value<int>? rowid}) {
    return NetWorthSnapshotsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      totalAccounts: totalAccounts ?? this.totalAccounts,
      totalAssets: totalAssets ?? this.totalAssets,
      netWorth: netWorth ?? this.netWorth,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (totalAccounts.present) {
      map['total_accounts'] = Variable<double>(totalAccounts.value);
    }
    if (totalAssets.present) {
      map['total_assets'] = Variable<double>(totalAssets.value);
    }
    if (netWorth.present) {
      map['net_worth'] = Variable<double>(netWorth.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalAccounts: $totalAccounts, ')
          ..write('totalAssets: $totalAssets, ')
          ..write('netWorth: $netWorth, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LendedPeopleTable extends LendedPeople
    with TableInfo<$LendedPeopleTable, LendedPersonEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LendedPeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  @override
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
      'folder', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, colorValue, notes, createdAt, folder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lended_people';
  @override
  VerificationContext validateIntegrity(Insertable<LendedPersonEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('folder')) {
      context.handle(_folderMeta,
          folder.isAcceptableOrUnknown(data['folder']!, _folderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LendedPersonEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LendedPersonEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      folder: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}folder']),
    );
  }

  @override
  $LendedPeopleTable createAlias(String alias) {
    return $LendedPeopleTable(attachedDatabase, alias);
  }
}

class LendedPersonEntry extends DataClass
    implements Insertable<LendedPersonEntry> {
  final String id;
  final String name;
  final int colorValue;
  final String notes;
  final String createdAt;
  final String? folder;
  const LendedPersonEntry(
      {required this.id,
      required this.name,
      required this.colorValue,
      required this.notes,
      required this.createdAt,
      this.folder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_value'] = Variable<int>(colorValue);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || folder != null) {
      map['folder'] = Variable<String>(folder);
    }
    return map;
  }

  LendedPeopleCompanion toCompanion(bool nullToAbsent) {
    return LendedPeopleCompanion(
      id: Value(id),
      name: Value(name),
      colorValue: Value(colorValue),
      notes: Value(notes),
      createdAt: Value(createdAt),
      folder:
          folder == null && nullToAbsent ? const Value.absent() : Value(folder),
    );
  }

  factory LendedPersonEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LendedPersonEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      folder: serializer.fromJson<String?>(json['folder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorValue': serializer.toJson<int>(colorValue),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'folder': serializer.toJson<String?>(folder),
    };
  }

  LendedPersonEntry copyWith(
          {String? id,
          String? name,
          int? colorValue,
          String? notes,
          String? createdAt,
          Value<String?> folder = const Value.absent()}) =>
      LendedPersonEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        colorValue: colorValue ?? this.colorValue,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        folder: folder.present ? folder.value : this.folder,
      );
  LendedPersonEntry copyWithCompanion(LendedPeopleCompanion data) {
    return LendedPersonEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      folder: data.folder.present ? data.folder.value : this.folder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LendedPersonEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('folder: $folder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, colorValue, notes, createdAt, folder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LendedPersonEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorValue == this.colorValue &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.folder == this.folder);
}

class LendedPeopleCompanion extends UpdateCompanion<LendedPersonEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> colorValue;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<String?> folder;
  final Value<int> rowid;
  const LendedPeopleCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.folder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LendedPeopleCompanion.insert({
    required String id,
    required String name,
    required int colorValue,
    this.notes = const Value.absent(),
    required String createdAt,
    this.folder = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        colorValue = Value(colorValue),
        createdAt = Value(createdAt);
  static Insertable<LendedPersonEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? colorValue,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? folder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorValue != null) 'color_value': colorValue,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (folder != null) 'folder': folder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LendedPeopleCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<int>? colorValue,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<String?>? folder,
      Value<int>? rowid}) {
    return LendedPeopleCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      folder: folder ?? this.folder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LendedPeopleCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('folder: $folder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrashItemsTable extends TrashItems
    with TableInfo<$TrashItemsTable, TrashItemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrashItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, kind, label, payload, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trash_items';
  @override
  VerificationContext validateIntegrity(Insertable<TrashItemEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrashItemEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrashItemEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at'])!,
    );
  }

  @override
  $TrashItemsTable createAlias(String alias) {
    return $TrashItemsTable(attachedDatabase, alias);
  }
}

class TrashItemEntry extends DataClass implements Insertable<TrashItemEntry> {
  final String id;
  final String kind;
  final String label;
  final String payload;
  final String deletedAt;
  const TrashItemEntry(
      {required this.id,
      required this.kind,
      required this.label,
      required this.payload,
      required this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['payload'] = Variable<String>(payload);
    map['deleted_at'] = Variable<String>(deletedAt);
    return map;
  }

  TrashItemsCompanion toCompanion(bool nullToAbsent) {
    return TrashItemsCompanion(
      id: Value(id),
      kind: Value(kind),
      label: Value(label),
      payload: Value(payload),
      deletedAt: Value(deletedAt),
    );
  }

  factory TrashItemEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrashItemEntry(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      payload: serializer.fromJson<String>(json['payload']),
      deletedAt: serializer.fromJson<String>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'payload': serializer.toJson<String>(payload),
      'deletedAt': serializer.toJson<String>(deletedAt),
    };
  }

  TrashItemEntry copyWith(
          {String? id,
          String? kind,
          String? label,
          String? payload,
          String? deletedAt}) =>
      TrashItemEntry(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        label: label ?? this.label,
        payload: payload ?? this.payload,
        deletedAt: deletedAt ?? this.deletedAt,
      );
  TrashItemEntry copyWithCompanion(TrashItemsCompanion data) {
    return TrashItemEntry(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      payload: data.payload.present ? data.payload.value : this.payload,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrashItemEntry(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('payload: $payload, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, label, payload, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrashItemEntry &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.payload == this.payload &&
          other.deletedAt == this.deletedAt);
}

class TrashItemsCompanion extends UpdateCompanion<TrashItemEntry> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> payload;
  final Value<String> deletedAt;
  final Value<int> rowid;
  const TrashItemsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.payload = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrashItemsCompanion.insert({
    required String id,
    required String kind,
    required String label,
    required String payload,
    required String deletedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        kind = Value(kind),
        label = Value(label),
        payload = Value(payload),
        deletedAt = Value(deletedAt);
  static Insertable<TrashItemEntry> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? payload,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (payload != null) 'payload': payload,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrashItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? kind,
      Value<String>? label,
      Value<String>? payload,
      Value<String>? deletedAt,
      Value<int>? rowid}) {
    return TrashItemsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      payload: payload ?? this.payload,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrashItemsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('payload: $payload, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LendedMoneyTableTable extends LendedMoneyTable
    with TableInfo<$LendedMoneyTableTable, LendedMoneyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LendedMoneyTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _personIdMeta =
      const VerificationMeta('personId');
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
      'person_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isSettledMeta =
      const VerificationMeta('isSettled');
  @override
  late final GeneratedColumn<int> isSettled = GeneratedColumn<int>(
      'is_settled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<int> reminderEnabled = GeneratedColumn<int>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderTimeMeta =
      const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
      'reminder_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paidAmountMeta =
      const VerificationMeta('paidAmount');
  @override
  late final GeneratedColumn<double> paidAmount = GeneratedColumn<double>(
      'paid_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        personId,
        amount,
        type,
        accountId,
        isSettled,
        date,
        dueDate,
        notes,
        reminderEnabled,
        reminderTime,
        currency,
        paidAmount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lended_money';
  @override
  VerificationContext validateIntegrity(Insertable<LendedMoneyEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(_personIdMeta,
          personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta));
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('is_settled')) {
      context.handle(_isSettledMeta,
          isSettled.isAcceptableOrUnknown(data['is_settled']!, _isSettledMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
          _reminderTimeMeta,
          reminderTime.isAcceptableOrUnknown(
              data['reminder_time']!, _reminderTimeMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('paid_amount')) {
      context.handle(
          _paidAmountMeta,
          paidAmount.isAcceptableOrUnknown(
              data['paid_amount']!, _paidAmountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LendedMoneyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LendedMoneyEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      personId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}person_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      isSettled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_settled'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_enabled'])!,
      reminderTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_time'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      paidAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}paid_amount'])!,
    );
  }

  @override
  $LendedMoneyTableTable createAlias(String alias) {
    return $LendedMoneyTableTable(attachedDatabase, alias);
  }
}

class LendedMoneyEntry extends DataClass
    implements Insertable<LendedMoneyEntry> {
  final String id;
  final String personId;
  final double amount;
  final String type;
  final String? accountId;
  final int isSettled;
  final String date;
  final String? dueDate;
  final String notes;
  final int reminderEnabled;
  final String reminderTime;
  final String currency;
  final double paidAmount;
  const LendedMoneyEntry(
      {required this.id,
      required this.personId,
      required this.amount,
      required this.type,
      this.accountId,
      required this.isSettled,
      required this.date,
      this.dueDate,
      required this.notes,
      required this.reminderEnabled,
      required this.reminderTime,
      required this.currency,
      required this.paidAmount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['person_id'] = Variable<String>(personId);
    map['amount'] = Variable<double>(amount);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['is_settled'] = Variable<int>(isSettled);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['notes'] = Variable<String>(notes);
    map['reminder_enabled'] = Variable<int>(reminderEnabled);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['currency'] = Variable<String>(currency);
    map['paid_amount'] = Variable<double>(paidAmount);
    return map;
  }

  LendedMoneyTableCompanion toCompanion(bool nullToAbsent) {
    return LendedMoneyTableCompanion(
      id: Value(id),
      personId: Value(personId),
      amount: Value(amount),
      type: Value(type),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      isSettled: Value(isSettled),
      date: Value(date),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      notes: Value(notes),
      reminderEnabled: Value(reminderEnabled),
      reminderTime: Value(reminderTime),
      currency: Value(currency),
      paidAmount: Value(paidAmount),
    );
  }

  factory LendedMoneyEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LendedMoneyEntry(
      id: serializer.fromJson<String>(json['id']),
      personId: serializer.fromJson<String>(json['personId']),
      amount: serializer.fromJson<double>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      isSettled: serializer.fromJson<int>(json['isSettled']),
      date: serializer.fromJson<String>(json['date']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      notes: serializer.fromJson<String>(json['notes']),
      reminderEnabled: serializer.fromJson<int>(json['reminderEnabled']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      currency: serializer.fromJson<String>(json['currency']),
      paidAmount: serializer.fromJson<double>(json['paidAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personId': serializer.toJson<String>(personId),
      'amount': serializer.toJson<double>(amount),
      'type': serializer.toJson<String>(type),
      'accountId': serializer.toJson<String?>(accountId),
      'isSettled': serializer.toJson<int>(isSettled),
      'date': serializer.toJson<String>(date),
      'dueDate': serializer.toJson<String?>(dueDate),
      'notes': serializer.toJson<String>(notes),
      'reminderEnabled': serializer.toJson<int>(reminderEnabled),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'currency': serializer.toJson<String>(currency),
      'paidAmount': serializer.toJson<double>(paidAmount),
    };
  }

  LendedMoneyEntry copyWith(
          {String? id,
          String? personId,
          double? amount,
          String? type,
          Value<String?> accountId = const Value.absent(),
          int? isSettled,
          String? date,
          Value<String?> dueDate = const Value.absent(),
          String? notes,
          int? reminderEnabled,
          String? reminderTime,
          String? currency,
          double? paidAmount}) =>
      LendedMoneyEntry(
        id: id ?? this.id,
        personId: personId ?? this.personId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        accountId: accountId.present ? accountId.value : this.accountId,
        isSettled: isSettled ?? this.isSettled,
        date: date ?? this.date,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        notes: notes ?? this.notes,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        currency: currency ?? this.currency,
        paidAmount: paidAmount ?? this.paidAmount,
      );
  LendedMoneyEntry copyWithCompanion(LendedMoneyTableCompanion data) {
    return LendedMoneyEntry(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
      date: data.date.present ? data.date.value : this.date,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      currency: data.currency.present ? data.currency.value : this.currency,
      paidAmount:
          data.paidAmount.present ? data.paidAmount.value : this.paidAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LendedMoneyEntry(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('accountId: $accountId, ')
          ..write('isSettled: $isSettled, ')
          ..write('date: $date, ')
          ..write('dueDate: $dueDate, ')
          ..write('notes: $notes, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('currency: $currency, ')
          ..write('paidAmount: $paidAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      personId,
      amount,
      type,
      accountId,
      isSettled,
      date,
      dueDate,
      notes,
      reminderEnabled,
      reminderTime,
      currency,
      paidAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LendedMoneyEntry &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.accountId == this.accountId &&
          other.isSettled == this.isSettled &&
          other.date == this.date &&
          other.dueDate == this.dueDate &&
          other.notes == this.notes &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderTime == this.reminderTime &&
          other.currency == this.currency &&
          other.paidAmount == this.paidAmount);
}

class LendedMoneyTableCompanion extends UpdateCompanion<LendedMoneyEntry> {
  final Value<String> id;
  final Value<String> personId;
  final Value<double> amount;
  final Value<String> type;
  final Value<String?> accountId;
  final Value<int> isSettled;
  final Value<String> date;
  final Value<String?> dueDate;
  final Value<String> notes;
  final Value<int> reminderEnabled;
  final Value<String> reminderTime;
  final Value<String> currency;
  final Value<double> paidAmount;
  final Value<int> rowid;
  const LendedMoneyTableCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.accountId = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.date = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.currency = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LendedMoneyTableCompanion.insert({
    required String id,
    required String personId,
    required double amount,
    required String type,
    this.accountId = const Value.absent(),
    this.isSettled = const Value.absent(),
    required String date,
    this.dueDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.currency = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        personId = Value(personId),
        amount = Value(amount),
        type = Value(type),
        date = Value(date);
  static Insertable<LendedMoneyEntry> custom({
    Expression<String>? id,
    Expression<String>? personId,
    Expression<double>? amount,
    Expression<String>? type,
    Expression<String>? accountId,
    Expression<int>? isSettled,
    Expression<String>? date,
    Expression<String>? dueDate,
    Expression<String>? notes,
    Expression<int>? reminderEnabled,
    Expression<String>? reminderTime,
    Expression<String>? currency,
    Expression<double>? paidAmount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (accountId != null) 'account_id': accountId,
      if (isSettled != null) 'is_settled': isSettled,
      if (date != null) 'date': date,
      if (dueDate != null) 'due_date': dueDate,
      if (notes != null) 'notes': notes,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (currency != null) 'currency': currency,
      if (paidAmount != null) 'paid_amount': paidAmount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LendedMoneyTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? personId,
      Value<double>? amount,
      Value<String>? type,
      Value<String?>? accountId,
      Value<int>? isSettled,
      Value<String>? date,
      Value<String?>? dueDate,
      Value<String>? notes,
      Value<int>? reminderEnabled,
      Value<String>? reminderTime,
      Value<String>? currency,
      Value<double>? paidAmount,
      Value<int>? rowid}) {
    return LendedMoneyTableCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      accountId: accountId ?? this.accountId,
      isSettled: isSettled ?? this.isSettled,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      currency: currency ?? this.currency,
      paidAmount: paidAmount ?? this.paidAmount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (isSettled.present) {
      map['is_settled'] = Variable<int>(isSettled.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<int>(reminderEnabled.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<double>(paidAmount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LendedMoneyTableCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('accountId: $accountId, ')
          ..write('isSettled: $isSettled, ')
          ..write('date: $date, ')
          ..write('dueDate: $dueDate, ')
          ..write('notes: $notes, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('currency: $currency, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, AssetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
      'value', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, value, currency, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(Insertable<AssetEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}value'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }
}

class AssetEntry extends DataClass implements Insertable<AssetEntry> {
  final String id;
  final String name;
  final double value;
  final String currency;
  final String notes;
  final String createdAt;
  const AssetEntry(
      {required this.id,
      required this.name,
      required this.value,
      required this.currency,
      required this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['currency'] = Variable<String>(currency);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      name: Value(name),
      value: Value(value),
      currency: Value(currency),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory AssetEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      currency: serializer.fromJson<String>(json['currency']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'currency': serializer.toJson<String>(currency),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  AssetEntry copyWith(
          {String? id,
          String? name,
          double? value,
          String? currency,
          String? notes,
          String? createdAt}) =>
      AssetEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        value: value ?? this.value,
        currency: currency ?? this.currency,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  AssetEntry copyWithCompanion(AssetsCompanion data) {
    return AssetEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      currency: data.currency.present ? data.currency.value : this.currency,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, value, currency, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.value == this.value &&
          other.currency == this.currency &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AssetsCompanion extends UpdateCompanion<AssetEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> value;
  final Value<String> currency;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.currency = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String name,
    required double value,
    this.currency = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        value = Value(value),
        createdAt = Value(createdAt);
  static Insertable<AssetEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? value,
    Expression<String>? currency,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (currency != null) 'currency': currency,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? value,
      Value<String>? currency,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return AssetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('currency: $currency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, BudgetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
      'period', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _allowRolloverMeta =
      const VerificationMeta('allowRollover');
  @override
  late final GeneratedColumn<int> allowRollover = GeneratedColumn<int>(
      'allow_rollover', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, categoryId, amount, period, createdAt, allowRollover];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('period')) {
      context.handle(_periodMeta,
          period.isAcceptableOrUnknown(data['period']!, _periodMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('allow_rollover')) {
      context.handle(
          _allowRolloverMeta,
          allowRollover.isAcceptableOrUnknown(
              data['allow_rollover']!, _allowRolloverMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      period: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      allowRollover: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}allow_rollover'])!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class BudgetEntry extends DataClass implements Insertable<BudgetEntry> {
  final String id;
  final String categoryId;
  final double amount;
  final String period;
  final String createdAt;
  final int allowRollover;
  const BudgetEntry(
      {required this.id,
      required this.categoryId,
      required this.amount,
      required this.period,
      required this.createdAt,
      required this.allowRollover});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['amount'] = Variable<double>(amount);
    map['period'] = Variable<String>(period);
    map['created_at'] = Variable<String>(createdAt);
    map['allow_rollover'] = Variable<int>(allowRollover);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      amount: Value(amount),
      period: Value(period),
      createdAt: Value(createdAt),
      allowRollover: Value(allowRollover),
    );
  }

  factory BudgetEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetEntry(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      amount: serializer.fromJson<double>(json['amount']),
      period: serializer.fromJson<String>(json['period']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      allowRollover: serializer.fromJson<int>(json['allowRollover']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'amount': serializer.toJson<double>(amount),
      'period': serializer.toJson<String>(period),
      'createdAt': serializer.toJson<String>(createdAt),
      'allowRollover': serializer.toJson<int>(allowRollover),
    };
  }

  BudgetEntry copyWith(
          {String? id,
          String? categoryId,
          double? amount,
          String? period,
          String? createdAt,
          int? allowRollover}) =>
      BudgetEntry(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        period: period ?? this.period,
        createdAt: createdAt ?? this.createdAt,
        allowRollover: allowRollover ?? this.allowRollover,
      );
  BudgetEntry copyWithCompanion(BudgetsCompanion data) {
    return BudgetEntry(
      id: data.id.present ? data.id.value : this.id,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      period: data.period.present ? data.period.value : this.period,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      allowRollover: data.allowRollover.present
          ? data.allowRollover.value
          : this.allowRollover,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEntry(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('period: $period, ')
          ..write('createdAt: $createdAt, ')
          ..write('allowRollover: $allowRollover')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, amount, period, createdAt, allowRollover);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetEntry &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.amount == this.amount &&
          other.period == this.period &&
          other.createdAt == this.createdAt &&
          other.allowRollover == this.allowRollover);
}

class BudgetsCompanion extends UpdateCompanion<BudgetEntry> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<double> amount;
  final Value<String> period;
  final Value<String> createdAt;
  final Value<int> allowRollover;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.period = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.allowRollover = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String id,
    required String categoryId,
    required double amount,
    this.period = const Value.absent(),
    required String createdAt,
    this.allowRollover = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        categoryId = Value(categoryId),
        amount = Value(amount),
        createdAt = Value(createdAt);
  static Insertable<BudgetEntry> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<double>? amount,
    Expression<String>? period,
    Expression<String>? createdAt,
    Expression<int>? allowRollover,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (amount != null) 'amount': amount,
      if (period != null) 'period': period,
      if (createdAt != null) 'created_at': createdAt,
      if (allowRollover != null) 'allow_rollover': allowRollover,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? categoryId,
      Value<double>? amount,
      Value<String>? period,
      Value<String>? createdAt,
      Value<int>? allowRollover,
      Value<int>? rowid}) {
    return BudgetsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      createdAt: createdAt ?? this.createdAt,
      allowRollover: allowRollover ?? this.allowRollover,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (allowRollover.present) {
      map['allow_rollover'] = Variable<int>(allowRollover.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('period: $period, ')
          ..write('createdAt: $createdAt, ')
          ..write('allowRollover: $allowRollover, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringHistoryTable extends RecurringHistory
    with TableInfo<$RecurringHistoryTable, RecurringHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recurringIdMeta =
      const VerificationMeta('recurringId');
  @override
  late final GeneratedColumn<String> recurringId = GeneratedColumn<String>(
      'recurring_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, recurringId, action, date, amount, currency];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecurringHistoryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
          _recurringIdMeta,
          recurringId.isAcceptableOrUnknown(
              data['recurring_id']!, _recurringIdMeta));
    } else if (isInserting) {
      context.missing(_recurringIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringHistoryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      recurringId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recurring_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
    );
  }

  @override
  $RecurringHistoryTable createAlias(String alias) {
    return $RecurringHistoryTable(attachedDatabase, alias);
  }
}

class RecurringHistoryRow extends DataClass
    implements Insertable<RecurringHistoryRow> {
  final String id;
  final String recurringId;
  final String action;
  final String date;
  final double amount;
  final String currency;
  const RecurringHistoryRow(
      {required this.id,
      required this.recurringId,
      required this.action,
      required this.date,
      required this.amount,
      required this.currency});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recurring_id'] = Variable<String>(recurringId);
    map['action'] = Variable<String>(action);
    map['date'] = Variable<String>(date);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  RecurringHistoryCompanion toCompanion(bool nullToAbsent) {
    return RecurringHistoryCompanion(
      id: Value(id),
      recurringId: Value(recurringId),
      action: Value(action),
      date: Value(date),
      amount: Value(amount),
      currency: Value(currency),
    );
  }

  factory RecurringHistoryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringHistoryRow(
      id: serializer.fromJson<String>(json['id']),
      recurringId: serializer.fromJson<String>(json['recurringId']),
      action: serializer.fromJson<String>(json['action']),
      date: serializer.fromJson<String>(json['date']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recurringId': serializer.toJson<String>(recurringId),
      'action': serializer.toJson<String>(action),
      'date': serializer.toJson<String>(date),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
    };
  }

  RecurringHistoryRow copyWith(
          {String? id,
          String? recurringId,
          String? action,
          String? date,
          double? amount,
          String? currency}) =>
      RecurringHistoryRow(
        id: id ?? this.id,
        recurringId: recurringId ?? this.recurringId,
        action: action ?? this.action,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
      );
  RecurringHistoryRow copyWithCompanion(RecurringHistoryCompanion data) {
    return RecurringHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      recurringId:
          data.recurringId.present ? data.recurringId.value : this.recurringId,
      action: data.action.present ? data.action.value : this.action,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringHistoryRow(')
          ..write('id: $id, ')
          ..write('recurringId: $recurringId, ')
          ..write('action: $action, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, recurringId, action, date, amount, currency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringHistoryRow &&
          other.id == this.id &&
          other.recurringId == this.recurringId &&
          other.action == this.action &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.currency == this.currency);
}

class RecurringHistoryCompanion extends UpdateCompanion<RecurringHistoryRow> {
  final Value<String> id;
  final Value<String> recurringId;
  final Value<String> action;
  final Value<String> date;
  final Value<double> amount;
  final Value<String> currency;
  final Value<int> rowid;
  const RecurringHistoryCompanion({
    this.id = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.action = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringHistoryCompanion.insert({
    required String id,
    required String recurringId,
    required String action,
    required String date,
    required double amount,
    required String currency,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        recurringId = Value(recurringId),
        action = Value(action),
        date = Value(date),
        amount = Value(amount),
        currency = Value(currency);
  static Insertable<RecurringHistoryRow> custom({
    Expression<String>? id,
    Expression<String>? recurringId,
    Expression<String>? action,
    Expression<String>? date,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recurringId != null) 'recurring_id': recurringId,
      if (action != null) 'action': action,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringHistoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? recurringId,
      Value<String>? action,
      Value<String>? date,
      Value<double>? amount,
      Value<String>? currency,
      Value<int>? rowid}) {
    return RecurringHistoryCompanion(
      id: id ?? this.id,
      recurringId: recurringId ?? this.recurringId,
      action: action ?? this.action,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<String>(recurringId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringHistoryCompanion(')
          ..write('id: $id, ')
          ..write('recurringId: $recurringId, ')
          ..write('action: $action, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsGoalsTable extends SavingsGoals
    with TableInfo<$SavingsGoalsTable, SavingsGoalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetAmountMeta =
      const VerificationMeta('targetAmount');
  @override
  late final GeneratedColumn<double> targetAmount = GeneratedColumn<double>(
      'target_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currentAmountMeta =
      const VerificationMeta('currentAmount');
  @override
  late final GeneratedColumn<double> currentAmount = GeneratedColumn<double>(
      'current_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetDateMeta =
      const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
      'target_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isCompletedMeta =
      const VerificationMeta('isCompleted');
  @override
  late final GeneratedColumn<int> isCompleted = GeneratedColumn<int>(
      'is_completed', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<String> completedAt = GeneratedColumn<String>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _wishlistItemIdMeta =
      const VerificationMeta('wishlistItemId');
  @override
  late final GeneratedColumn<String> wishlistItemId = GeneratedColumn<String>(
      'wishlist_item_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _monthlyTargetMeta =
      const VerificationMeta('monthlyTarget');
  @override
  late final GeneratedColumn<double> monthlyTarget = GeneratedColumn<double>(
      'monthly_target', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        targetAmount,
        currentAmount,
        currency,
        targetDate,
        colorValue,
        isCompleted,
        createdAt,
        completedAt,
        wishlistItemId,
        monthlyTarget
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_goals';
  @override
  VerificationContext validateIntegrity(Insertable<SavingsGoalEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
          _targetAmountMeta,
          targetAmount.isAcceptableOrUnknown(
              data['target_amount']!, _targetAmountMeta));
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('current_amount')) {
      context.handle(
          _currentAmountMeta,
          currentAmount.isAcceptableOrUnknown(
              data['current_amount']!, _currentAmountMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
          _targetDateMeta,
          targetDate.isAcceptableOrUnknown(
              data['target_date']!, _targetDateMeta));
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
          _isCompletedMeta,
          isCompleted.isAcceptableOrUnknown(
              data['is_completed']!, _isCompletedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('wishlist_item_id')) {
      context.handle(
          _wishlistItemIdMeta,
          wishlistItemId.isAcceptableOrUnknown(
              data['wishlist_item_id']!, _wishlistItemIdMeta));
    }
    if (data.containsKey('monthly_target')) {
      context.handle(
          _monthlyTargetMeta,
          monthlyTarget.isAcceptableOrUnknown(
              data['monthly_target']!, _monthlyTargetMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsGoalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsGoalEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      targetAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}target_amount'])!,
      currentAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}current_amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      targetDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_date']),
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      isCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_completed'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}completed_at']),
      wishlistItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}wishlist_item_id']),
      monthlyTarget: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}monthly_target']),
    );
  }

  @override
  $SavingsGoalsTable createAlias(String alias) {
    return $SavingsGoalsTable(attachedDatabase, alias);
  }
}

class SavingsGoalEntry extends DataClass
    implements Insertable<SavingsGoalEntry> {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String currency;
  final String? targetDate;
  final int colorValue;
  final int isCompleted;
  final String createdAt;
  final String? completedAt;
  final String? wishlistItemId;
  final double? monthlyTarget;
  const SavingsGoalEntry(
      {required this.id,
      required this.name,
      required this.targetAmount,
      required this.currentAmount,
      required this.currency,
      this.targetDate,
      required this.colorValue,
      required this.isCompleted,
      required this.createdAt,
      this.completedAt,
      this.wishlistItemId,
      this.monthlyTarget});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['target_amount'] = Variable<double>(targetAmount);
    map['current_amount'] = Variable<double>(currentAmount);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    map['color_value'] = Variable<int>(colorValue);
    map['is_completed'] = Variable<int>(isCompleted);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<String>(completedAt);
    }
    if (!nullToAbsent || wishlistItemId != null) {
      map['wishlist_item_id'] = Variable<String>(wishlistItemId);
    }
    if (!nullToAbsent || monthlyTarget != null) {
      map['monthly_target'] = Variable<double>(monthlyTarget);
    }
    return map;
  }

  SavingsGoalsCompanion toCompanion(bool nullToAbsent) {
    return SavingsGoalsCompanion(
      id: Value(id),
      name: Value(name),
      targetAmount: Value(targetAmount),
      currentAmount: Value(currentAmount),
      currency: Value(currency),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      colorValue: Value(colorValue),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      wishlistItemId: wishlistItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(wishlistItemId),
      monthlyTarget: monthlyTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyTarget),
    );
  }

  factory SavingsGoalEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsGoalEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetAmount: serializer.fromJson<double>(json['targetAmount']),
      currentAmount: serializer.fromJson<double>(json['currentAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      isCompleted: serializer.fromJson<int>(json['isCompleted']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      completedAt: serializer.fromJson<String?>(json['completedAt']),
      wishlistItemId: serializer.fromJson<String?>(json['wishlistItemId']),
      monthlyTarget: serializer.fromJson<double?>(json['monthlyTarget']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'targetAmount': serializer.toJson<double>(targetAmount),
      'currentAmount': serializer.toJson<double>(currentAmount),
      'currency': serializer.toJson<String>(currency),
      'targetDate': serializer.toJson<String?>(targetDate),
      'colorValue': serializer.toJson<int>(colorValue),
      'isCompleted': serializer.toJson<int>(isCompleted),
      'createdAt': serializer.toJson<String>(createdAt),
      'completedAt': serializer.toJson<String?>(completedAt),
      'wishlistItemId': serializer.toJson<String?>(wishlistItemId),
      'monthlyTarget': serializer.toJson<double?>(monthlyTarget),
    };
  }

  SavingsGoalEntry copyWith(
          {String? id,
          String? name,
          double? targetAmount,
          double? currentAmount,
          String? currency,
          Value<String?> targetDate = const Value.absent(),
          int? colorValue,
          int? isCompleted,
          String? createdAt,
          Value<String?> completedAt = const Value.absent(),
          Value<String?> wishlistItemId = const Value.absent(),
          Value<double?> monthlyTarget = const Value.absent()}) =>
      SavingsGoalEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        targetAmount: targetAmount ?? this.targetAmount,
        currentAmount: currentAmount ?? this.currentAmount,
        currency: currency ?? this.currency,
        targetDate: targetDate.present ? targetDate.value : this.targetDate,
        colorValue: colorValue ?? this.colorValue,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt ?? this.createdAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        wishlistItemId:
            wishlistItemId.present ? wishlistItemId.value : this.wishlistItemId,
        monthlyTarget:
            monthlyTarget.present ? monthlyTarget.value : this.monthlyTarget,
      );
  SavingsGoalEntry copyWithCompanion(SavingsGoalsCompanion data) {
    return SavingsGoalEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      currentAmount: data.currentAmount.present
          ? data.currentAmount.value
          : this.currentAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      targetDate:
          data.targetDate.present ? data.targetDate.value : this.targetDate,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      isCompleted:
          data.isCompleted.present ? data.isCompleted.value : this.isCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      wishlistItemId: data.wishlistItemId.present
          ? data.wishlistItemId.value
          : this.wishlistItemId,
      monthlyTarget: data.monthlyTarget.present
          ? data.monthlyTarget.value
          : this.monthlyTarget,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('currency: $currency, ')
          ..write('targetDate: $targetDate, ')
          ..write('colorValue: $colorValue, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('wishlistItemId: $wishlistItemId, ')
          ..write('monthlyTarget: $monthlyTarget')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      targetAmount,
      currentAmount,
      currency,
      targetDate,
      colorValue,
      isCompleted,
      createdAt,
      completedAt,
      wishlistItemId,
      monthlyTarget);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsGoalEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetAmount == this.targetAmount &&
          other.currentAmount == this.currentAmount &&
          other.currency == this.currency &&
          other.targetDate == this.targetDate &&
          other.colorValue == this.colorValue &&
          other.isCompleted == this.isCompleted &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt &&
          other.wishlistItemId == this.wishlistItemId &&
          other.monthlyTarget == this.monthlyTarget);
}

class SavingsGoalsCompanion extends UpdateCompanion<SavingsGoalEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> targetAmount;
  final Value<double> currentAmount;
  final Value<String> currency;
  final Value<String?> targetDate;
  final Value<int> colorValue;
  final Value<int> isCompleted;
  final Value<String> createdAt;
  final Value<String?> completedAt;
  final Value<String?> wishlistItemId;
  final Value<double?> monthlyTarget;
  final Value<int> rowid;
  const SavingsGoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.currentAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.wishlistItemId = const Value.absent(),
    this.monthlyTarget = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavingsGoalsCompanion.insert({
    required String id,
    required String name,
    required double targetAmount,
    this.currentAmount = const Value.absent(),
    required String currency,
    this.targetDate = const Value.absent(),
    required int colorValue,
    this.isCompleted = const Value.absent(),
    required String createdAt,
    this.completedAt = const Value.absent(),
    this.wishlistItemId = const Value.absent(),
    this.monthlyTarget = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        targetAmount = Value(targetAmount),
        currency = Value(currency),
        colorValue = Value(colorValue),
        createdAt = Value(createdAt);
  static Insertable<SavingsGoalEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? targetAmount,
    Expression<double>? currentAmount,
    Expression<String>? currency,
    Expression<String>? targetDate,
    Expression<int>? colorValue,
    Expression<int>? isCompleted,
    Expression<String>? createdAt,
    Expression<String>? completedAt,
    Expression<String>? wishlistItemId,
    Expression<double>? monthlyTarget,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (currentAmount != null) 'current_amount': currentAmount,
      if (currency != null) 'currency': currency,
      if (targetDate != null) 'target_date': targetDate,
      if (colorValue != null) 'color_value': colorValue,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (wishlistItemId != null) 'wishlist_item_id': wishlistItemId,
      if (monthlyTarget != null) 'monthly_target': monthlyTarget,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavingsGoalsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? targetAmount,
      Value<double>? currentAmount,
      Value<String>? currency,
      Value<String?>? targetDate,
      Value<int>? colorValue,
      Value<int>? isCompleted,
      Value<String>? createdAt,
      Value<String?>? completedAt,
      Value<String?>? wishlistItemId,
      Value<double?>? monthlyTarget,
      Value<int>? rowid}) {
    return SavingsGoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      currency: currency ?? this.currency,
      targetDate: targetDate ?? this.targetDate,
      colorValue: colorValue ?? this.colorValue,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      wishlistItemId: wishlistItemId ?? this.wishlistItemId,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<double>(targetAmount.value);
    }
    if (currentAmount.present) {
      map['current_amount'] = Variable<double>(currentAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<int>(isCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(completedAt.value);
    }
    if (wishlistItemId.present) {
      map['wishlist_item_id'] = Variable<String>(wishlistItemId.value);
    }
    if (monthlyTarget.present) {
      map['monthly_target'] = Variable<double>(monthlyTarget.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsGoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('currency: $currency, ')
          ..write('targetDate: $targetDate, ')
          ..write('colorValue: $colorValue, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('wishlistItemId: $wishlistItemId, ')
          ..write('monthlyTarget: $monthlyTarget, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsContributionsTable extends SavingsContributions
    with TableInfo<$SavingsContributionsTable, SavingsContributionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsContributionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, goalId, amount, accountId, type, date, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_contributions';
  @override
  VerificationContext validateIntegrity(
      Insertable<SavingsContributionEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsContributionEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsContributionEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
    );
  }

  @override
  $SavingsContributionsTable createAlias(String alias) {
    return $SavingsContributionsTable(attachedDatabase, alias);
  }
}

class SavingsContributionEntry extends DataClass
    implements Insertable<SavingsContributionEntry> {
  final String id;
  final String goalId;
  final double amount;
  final String accountId;
  final String type;
  final String date;
  final String note;
  const SavingsContributionEntry(
      {required this.id,
      required this.goalId,
      required this.amount,
      required this.accountId,
      required this.type,
      required this.date,
      required this.note});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    map['amount'] = Variable<double>(amount);
    map['account_id'] = Variable<String>(accountId);
    map['type'] = Variable<String>(type);
    map['date'] = Variable<String>(date);
    map['note'] = Variable<String>(note);
    return map;
  }

  SavingsContributionsCompanion toCompanion(bool nullToAbsent) {
    return SavingsContributionsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      amount: Value(amount),
      accountId: Value(accountId),
      type: Value(type),
      date: Value(date),
      note: Value(note),
    );
  }

  factory SavingsContributionEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsContributionEntry(
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      amount: serializer.fromJson<double>(json['amount']),
      accountId: serializer.fromJson<String>(json['accountId']),
      type: serializer.fromJson<String>(json['type']),
      date: serializer.fromJson<String>(json['date']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'amount': serializer.toJson<double>(amount),
      'accountId': serializer.toJson<String>(accountId),
      'type': serializer.toJson<String>(type),
      'date': serializer.toJson<String>(date),
      'note': serializer.toJson<String>(note),
    };
  }

  SavingsContributionEntry copyWith(
          {String? id,
          String? goalId,
          double? amount,
          String? accountId,
          String? type,
          String? date,
          String? note}) =>
      SavingsContributionEntry(
        id: id ?? this.id,
        goalId: goalId ?? this.goalId,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        type: type ?? this.type,
        date: date ?? this.date,
        note: note ?? this.note,
      );
  SavingsContributionEntry copyWithCompanion(
      SavingsContributionsCompanion data) {
    return SavingsContributionEntry(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      amount: data.amount.present ? data.amount.value : this.amount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsContributionEntry(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, goalId, amount, accountId, type, date, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsContributionEntry &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.amount == this.amount &&
          other.accountId == this.accountId &&
          other.type == this.type &&
          other.date == this.date &&
          other.note == this.note);
}

class SavingsContributionsCompanion
    extends UpdateCompanion<SavingsContributionEntry> {
  final Value<String> id;
  final Value<String> goalId;
  final Value<double> amount;
  final Value<String> accountId;
  final Value<String> type;
  final Value<String> date;
  final Value<String> note;
  final Value<int> rowid;
  const SavingsContributionsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.amount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavingsContributionsCompanion.insert({
    required String id,
    required String goalId,
    required double amount,
    required String accountId,
    required String type,
    required String date,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        goalId = Value(goalId),
        amount = Value(amount),
        accountId = Value(accountId),
        type = Value(type),
        date = Value(date);
  static Insertable<SavingsContributionEntry> custom({
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<double>? amount,
    Expression<String>? accountId,
    Expression<String>? type,
    Expression<String>? date,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (amount != null) 'amount': amount,
      if (accountId != null) 'account_id': accountId,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavingsContributionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? goalId,
      Value<double>? amount,
      Value<String>? accountId,
      Value<String>? type,
      Value<String>? date,
      Value<String>? note,
      Value<int>? rowid}) {
    return SavingsContributionsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      accountId: accountId ?? this.accountId,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsContributionsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, LoanEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _principalMeta =
      const VerificationMeta('principal');
  @override
  late final GeneratedColumn<double> principal = GeneratedColumn<double>(
      'principal', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _interestRateMeta =
      const VerificationMeta('interestRate');
  @override
  late final GeneratedColumn<double> interestRate = GeneratedColumn<double>(
      'interest_rate', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _transferAccountIdMeta =
      const VerificationMeta('transferAccountId');
  @override
  late final GeneratedColumn<String> transferAccountId =
      GeneratedColumn<String>('transfer_account_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<int> reminderEnabled = GeneratedColumn<int>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderDayMeta =
      const VerificationMeta('reminderDay');
  @override
  late final GeneratedColumn<int> reminderDay = GeneratedColumn<int>(
      'reminder_day', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _reminderTimeMeta =
      const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
      'reminder_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _isSettledMeta =
      const VerificationMeta('isSettled');
  @override
  late final GeneratedColumn<int> isSettled = GeneratedColumn<int>(
      'is_settled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _interestModeMeta =
      const VerificationMeta('interestMode');
  @override
  late final GeneratedColumn<String> interestMode = GeneratedColumn<String>(
      'interest_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('percent'));
  static const VerificationMeta _interestFixedMeta =
      const VerificationMeta('interestFixed');
  @override
  late final GeneratedColumn<double> interestFixed = GeneratedColumn<double>(
      'interest_fixed', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _interestTimingMeta =
      const VerificationMeta('interestTiming');
  @override
  late final GeneratedColumn<String> interestTiming = GeneratedColumn<String>(
      'interest_timing', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('amortized'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        principal,
        currency,
        startDate,
        endDate,
        interestRate,
        accountId,
        transferAccountId,
        reminderEnabled,
        reminderDay,
        reminderTime,
        isSettled,
        notes,
        createdAt,
        interestMode,
        interestFixed,
        interestTiming
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(Insertable<LoanEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('principal')) {
      context.handle(_principalMeta,
          principal.isAcceptableOrUnknown(data['principal']!, _principalMeta));
    } else if (isInserting) {
      context.missing(_principalMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('interest_rate')) {
      context.handle(
          _interestRateMeta,
          interestRate.isAcceptableOrUnknown(
              data['interest_rate']!, _interestRateMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('transfer_account_id')) {
      context.handle(
          _transferAccountIdMeta,
          transferAccountId.isAcceptableOrUnknown(
              data['transfer_account_id']!, _transferAccountIdMeta));
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('reminder_day')) {
      context.handle(
          _reminderDayMeta,
          reminderDay.isAcceptableOrUnknown(
              data['reminder_day']!, _reminderDayMeta));
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
          _reminderTimeMeta,
          reminderTime.isAcceptableOrUnknown(
              data['reminder_time']!, _reminderTimeMeta));
    }
    if (data.containsKey('is_settled')) {
      context.handle(_isSettledMeta,
          isSettled.isAcceptableOrUnknown(data['is_settled']!, _isSettledMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('interest_mode')) {
      context.handle(
          _interestModeMeta,
          interestMode.isAcceptableOrUnknown(
              data['interest_mode']!, _interestModeMeta));
    }
    if (data.containsKey('interest_fixed')) {
      context.handle(
          _interestFixedMeta,
          interestFixed.isAcceptableOrUnknown(
              data['interest_fixed']!, _interestFixedMeta));
    }
    if (data.containsKey('interest_timing')) {
      context.handle(
          _interestTimingMeta,
          interestTiming.isAcceptableOrUnknown(
              data['interest_timing']!, _interestTimingMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      principal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}principal'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date'])!,
      interestRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interest_rate']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      transferAccountId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transfer_account_id']),
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_enabled'])!,
      reminderDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_day'])!,
      reminderTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_time'])!,
      isSettled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_settled'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      interestMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}interest_mode'])!,
      interestFixed: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interest_fixed']),
      interestTiming: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}interest_timing'])!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }
}

class LoanEntry extends DataClass implements Insertable<LoanEntry> {
  final String id;
  final String name;
  final double principal;
  final String currency;
  final String startDate;
  final String endDate;
  final double? interestRate;
  final String? accountId;
  final String? transferAccountId;
  final int reminderEnabled;
  final int reminderDay;
  final String reminderTime;
  final int isSettled;
  final String notes;
  final String createdAt;
  final String interestMode;
  final double? interestFixed;
  final String interestTiming;
  const LoanEntry(
      {required this.id,
      required this.name,
      required this.principal,
      required this.currency,
      required this.startDate,
      required this.endDate,
      this.interestRate,
      this.accountId,
      this.transferAccountId,
      required this.reminderEnabled,
      required this.reminderDay,
      required this.reminderTime,
      required this.isSettled,
      required this.notes,
      required this.createdAt,
      required this.interestMode,
      this.interestFixed,
      required this.interestTiming});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['principal'] = Variable<double>(principal);
    map['currency'] = Variable<String>(currency);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    if (!nullToAbsent || interestRate != null) {
      map['interest_rate'] = Variable<double>(interestRate);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || transferAccountId != null) {
      map['transfer_account_id'] = Variable<String>(transferAccountId);
    }
    map['reminder_enabled'] = Variable<int>(reminderEnabled);
    map['reminder_day'] = Variable<int>(reminderDay);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['is_settled'] = Variable<int>(isSettled);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    map['interest_mode'] = Variable<String>(interestMode);
    if (!nullToAbsent || interestFixed != null) {
      map['interest_fixed'] = Variable<double>(interestFixed);
    }
    map['interest_timing'] = Variable<String>(interestTiming);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      id: Value(id),
      name: Value(name),
      principal: Value(principal),
      currency: Value(currency),
      startDate: Value(startDate),
      endDate: Value(endDate),
      interestRate: interestRate == null && nullToAbsent
          ? const Value.absent()
          : Value(interestRate),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      transferAccountId: transferAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferAccountId),
      reminderEnabled: Value(reminderEnabled),
      reminderDay: Value(reminderDay),
      reminderTime: Value(reminderTime),
      isSettled: Value(isSettled),
      notes: Value(notes),
      createdAt: Value(createdAt),
      interestMode: Value(interestMode),
      interestFixed: interestFixed == null && nullToAbsent
          ? const Value.absent()
          : Value(interestFixed),
      interestTiming: Value(interestTiming),
    );
  }

  factory LoanEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      principal: serializer.fromJson<double>(json['principal']),
      currency: serializer.fromJson<String>(json['currency']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      interestRate: serializer.fromJson<double?>(json['interestRate']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      transferAccountId:
          serializer.fromJson<String?>(json['transferAccountId']),
      reminderEnabled: serializer.fromJson<int>(json['reminderEnabled']),
      reminderDay: serializer.fromJson<int>(json['reminderDay']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      isSettled: serializer.fromJson<int>(json['isSettled']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      interestMode: serializer.fromJson<String>(json['interestMode']),
      interestFixed: serializer.fromJson<double?>(json['interestFixed']),
      interestTiming: serializer.fromJson<String>(json['interestTiming']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'principal': serializer.toJson<double>(principal),
      'currency': serializer.toJson<String>(currency),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'interestRate': serializer.toJson<double?>(interestRate),
      'accountId': serializer.toJson<String?>(accountId),
      'transferAccountId': serializer.toJson<String?>(transferAccountId),
      'reminderEnabled': serializer.toJson<int>(reminderEnabled),
      'reminderDay': serializer.toJson<int>(reminderDay),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'isSettled': serializer.toJson<int>(isSettled),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'interestMode': serializer.toJson<String>(interestMode),
      'interestFixed': serializer.toJson<double?>(interestFixed),
      'interestTiming': serializer.toJson<String>(interestTiming),
    };
  }

  LoanEntry copyWith(
          {String? id,
          String? name,
          double? principal,
          String? currency,
          String? startDate,
          String? endDate,
          Value<double?> interestRate = const Value.absent(),
          Value<String?> accountId = const Value.absent(),
          Value<String?> transferAccountId = const Value.absent(),
          int? reminderEnabled,
          int? reminderDay,
          String? reminderTime,
          int? isSettled,
          String? notes,
          String? createdAt,
          String? interestMode,
          Value<double?> interestFixed = const Value.absent(),
          String? interestTiming}) =>
      LoanEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        principal: principal ?? this.principal,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate:
            interestRate.present ? interestRate.value : this.interestRate,
        accountId: accountId.present ? accountId.value : this.accountId,
        transferAccountId: transferAccountId.present
            ? transferAccountId.value
            : this.transferAccountId,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderTime: reminderTime ?? this.reminderTime,
        isSettled: isSettled ?? this.isSettled,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        interestMode: interestMode ?? this.interestMode,
        interestFixed:
            interestFixed.present ? interestFixed.value : this.interestFixed,
        interestTiming: interestTiming ?? this.interestTiming,
      );
  LoanEntry copyWithCompanion(LoansCompanion data) {
    return LoanEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      principal: data.principal.present ? data.principal.value : this.principal,
      currency: data.currency.present ? data.currency.value : this.currency,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      interestRate: data.interestRate.present
          ? data.interestRate.value
          : this.interestRate,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      transferAccountId: data.transferAccountId.present
          ? data.transferAccountId.value
          : this.transferAccountId,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderDay:
          data.reminderDay.present ? data.reminderDay.value : this.reminderDay,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      interestMode: data.interestMode.present
          ? data.interestMode.value
          : this.interestMode,
      interestFixed: data.interestFixed.present
          ? data.interestFixed.value
          : this.interestFixed,
      interestTiming: data.interestTiming.present
          ? data.interestTiming.value
          : this.interestTiming,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('principal: $principal, ')
          ..write('currency: $currency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('interestRate: $interestRate, ')
          ..write('accountId: $accountId, ')
          ..write('transferAccountId: $transferAccountId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDay: $reminderDay, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('isSettled: $isSettled, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('interestMode: $interestMode, ')
          ..write('interestFixed: $interestFixed, ')
          ..write('interestTiming: $interestTiming')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      principal,
      currency,
      startDate,
      endDate,
      interestRate,
      accountId,
      transferAccountId,
      reminderEnabled,
      reminderDay,
      reminderTime,
      isSettled,
      notes,
      createdAt,
      interestMode,
      interestFixed,
      interestTiming);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.principal == this.principal &&
          other.currency == this.currency &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.interestRate == this.interestRate &&
          other.accountId == this.accountId &&
          other.transferAccountId == this.transferAccountId &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderDay == this.reminderDay &&
          other.reminderTime == this.reminderTime &&
          other.isSettled == this.isSettled &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.interestMode == this.interestMode &&
          other.interestFixed == this.interestFixed &&
          other.interestTiming == this.interestTiming);
}

class LoansCompanion extends UpdateCompanion<LoanEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> principal;
  final Value<String> currency;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<double?> interestRate;
  final Value<String?> accountId;
  final Value<String?> transferAccountId;
  final Value<int> reminderEnabled;
  final Value<int> reminderDay;
  final Value<String> reminderTime;
  final Value<int> isSettled;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<String> interestMode;
  final Value<double?> interestFixed;
  final Value<String> interestTiming;
  final Value<int> rowid;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.principal = const Value.absent(),
    this.currency = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.interestRate = const Value.absent(),
    this.accountId = const Value.absent(),
    this.transferAccountId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDay = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.interestMode = const Value.absent(),
    this.interestFixed = const Value.absent(),
    this.interestTiming = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoansCompanion.insert({
    required String id,
    required String name,
    required double principal,
    this.currency = const Value.absent(),
    required String startDate,
    required String endDate,
    this.interestRate = const Value.absent(),
    this.accountId = const Value.absent(),
    this.transferAccountId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDay = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.interestMode = const Value.absent(),
    this.interestFixed = const Value.absent(),
    this.interestTiming = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        principal = Value(principal),
        startDate = Value(startDate),
        endDate = Value(endDate),
        createdAt = Value(createdAt);
  static Insertable<LoanEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? principal,
    Expression<String>? currency,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<double>? interestRate,
    Expression<String>? accountId,
    Expression<String>? transferAccountId,
    Expression<int>? reminderEnabled,
    Expression<int>? reminderDay,
    Expression<String>? reminderTime,
    Expression<int>? isSettled,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? interestMode,
    Expression<double>? interestFixed,
    Expression<String>? interestTiming,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (principal != null) 'principal': principal,
      if (currency != null) 'currency': currency,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (interestRate != null) 'interest_rate': interestRate,
      if (accountId != null) 'account_id': accountId,
      if (transferAccountId != null) 'transfer_account_id': transferAccountId,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderDay != null) 'reminder_day': reminderDay,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (isSettled != null) 'is_settled': isSettled,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (interestMode != null) 'interest_mode': interestMode,
      if (interestFixed != null) 'interest_fixed': interestFixed,
      if (interestTiming != null) 'interest_timing': interestTiming,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoansCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? principal,
      Value<String>? currency,
      Value<String>? startDate,
      Value<String>? endDate,
      Value<double?>? interestRate,
      Value<String?>? accountId,
      Value<String?>? transferAccountId,
      Value<int>? reminderEnabled,
      Value<int>? reminderDay,
      Value<String>? reminderTime,
      Value<int>? isSettled,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<String>? interestMode,
      Value<double?>? interestFixed,
      Value<String>? interestTiming,
      Value<int>? rowid}) {
    return LoansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      principal: principal ?? this.principal,
      currency: currency ?? this.currency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      interestRate: interestRate ?? this.interestRate,
      accountId: accountId ?? this.accountId,
      transferAccountId: transferAccountId ?? this.transferAccountId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDay: reminderDay ?? this.reminderDay,
      reminderTime: reminderTime ?? this.reminderTime,
      isSettled: isSettled ?? this.isSettled,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      interestMode: interestMode ?? this.interestMode,
      interestFixed: interestFixed ?? this.interestFixed,
      interestTiming: interestTiming ?? this.interestTiming,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (principal.present) {
      map['principal'] = Variable<double>(principal.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (interestRate.present) {
      map['interest_rate'] = Variable<double>(interestRate.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (transferAccountId.present) {
      map['transfer_account_id'] = Variable<String>(transferAccountId.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<int>(reminderEnabled.value);
    }
    if (reminderDay.present) {
      map['reminder_day'] = Variable<int>(reminderDay.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (isSettled.present) {
      map['is_settled'] = Variable<int>(isSettled.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (interestMode.present) {
      map['interest_mode'] = Variable<String>(interestMode.value);
    }
    if (interestFixed.present) {
      map['interest_fixed'] = Variable<double>(interestFixed.value);
    }
    if (interestTiming.present) {
      map['interest_timing'] = Variable<String>(interestTiming.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('principal: $principal, ')
          ..write('currency: $currency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('interestRate: $interestRate, ')
          ..write('accountId: $accountId, ')
          ..write('transferAccountId: $transferAccountId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDay: $reminderDay, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('isSettled: $isSettled, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('interestMode: $interestMode, ')
          ..write('interestFixed: $interestFixed, ')
          ..write('interestTiming: $interestTiming, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoanPaymentsTable extends LoanPayments
    with TableInfo<$LoanPaymentsTable, LoanPaymentEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<String> loanId = GeneratedColumn<String>(
      'loan_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _settledMonthMeta =
      const VerificationMeta('settledMonth');
  @override
  late final GeneratedColumn<String> settledMonth = GeneratedColumn<String>(
      'settled_month', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
      'origin', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('logged'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        loanId,
        date,
        amount,
        currency,
        accountId,
        notes,
        settledMonth,
        origin
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_payments';
  @override
  VerificationContext validateIntegrity(Insertable<LoanPaymentEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('loan_id')) {
      context.handle(_loanIdMeta,
          loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta));
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('settled_month')) {
      context.handle(
          _settledMonthMeta,
          settledMonth.isAcceptableOrUnknown(
              data['settled_month']!, _settledMonthMeta));
    }
    if (data.containsKey('origin')) {
      context.handle(_originMeta,
          origin.isAcceptableOrUnknown(data['origin']!, _originMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanPaymentEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanPaymentEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      loanId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}loan_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      settledMonth: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}settled_month']),
      origin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}origin'])!,
    );
  }

  @override
  $LoanPaymentsTable createAlias(String alias) {
    return $LoanPaymentsTable(attachedDatabase, alias);
  }
}

class LoanPaymentEntry extends DataClass
    implements Insertable<LoanPaymentEntry> {
  final String id;
  final String loanId;
  final String date;
  final double amount;
  final String currency;
  final String? accountId;
  final String notes;

  /// The month of the loan's schedule this row settles, as 'yyyy-MM'. A
  /// payment made early or late still belongs to the instalment it paid, so
  /// the settled month is the instalment's month, not the payment date's.
  /// A month is a fact about what he paid; a position in the schedule is not,
  /// because editing the loan's dates moves every position with it.
  final String? settledMonth;

  /// Who wrote this row: 'logged' when he recorded the payment, 'seeded' when
  /// the add form wrote it for instalments he said were already paid. The log
  /// draws them differently, so it never claims he did something he did not.
  final String origin;
  const LoanPaymentEntry(
      {required this.id,
      required this.loanId,
      required this.date,
      required this.amount,
      required this.currency,
      this.accountId,
      required this.notes,
      this.settledMonth,
      required this.origin});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['loan_id'] = Variable<String>(loanId);
    map['date'] = Variable<String>(date);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || settledMonth != null) {
      map['settled_month'] = Variable<String>(settledMonth);
    }
    map['origin'] = Variable<String>(origin);
    return map;
  }

  LoanPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LoanPaymentsCompanion(
      id: Value(id),
      loanId: Value(loanId),
      date: Value(date),
      amount: Value(amount),
      currency: Value(currency),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      notes: Value(notes),
      settledMonth: settledMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(settledMonth),
      origin: Value(origin),
    );
  }

  factory LoanPaymentEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanPaymentEntry(
      id: serializer.fromJson<String>(json['id']),
      loanId: serializer.fromJson<String>(json['loanId']),
      date: serializer.fromJson<String>(json['date']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      notes: serializer.fromJson<String>(json['notes']),
      settledMonth: serializer.fromJson<String?>(json['settledMonth']),
      origin: serializer.fromJson<String>(json['origin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loanId': serializer.toJson<String>(loanId),
      'date': serializer.toJson<String>(date),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'accountId': serializer.toJson<String?>(accountId),
      'notes': serializer.toJson<String>(notes),
      'settledMonth': serializer.toJson<String?>(settledMonth),
      'origin': serializer.toJson<String>(origin),
    };
  }

  LoanPaymentEntry copyWith(
          {String? id,
          String? loanId,
          String? date,
          double? amount,
          String? currency,
          Value<String?> accountId = const Value.absent(),
          String? notes,
          Value<String?> settledMonth = const Value.absent(),
          String? origin}) =>
      LoanPaymentEntry(
        id: id ?? this.id,
        loanId: loanId ?? this.loanId,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        accountId: accountId.present ? accountId.value : this.accountId,
        notes: notes ?? this.notes,
        settledMonth:
            settledMonth.present ? settledMonth.value : this.settledMonth,
        origin: origin ?? this.origin,
      );
  LoanPaymentEntry copyWithCompanion(LoanPaymentsCompanion data) {
    return LoanPaymentEntry(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      notes: data.notes.present ? data.notes.value : this.notes,
      settledMonth: data.settledMonth.present
          ? data.settledMonth.value
          : this.settledMonth,
      origin: data.origin.present ? data.origin.value : this.origin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanPaymentEntry(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('notes: $notes, ')
          ..write('settledMonth: $settledMonth, ')
          ..write('origin: $origin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, loanId, date, amount, currency, accountId,
      notes, settledMonth, origin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanPaymentEntry &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.accountId == this.accountId &&
          other.notes == this.notes &&
          other.settledMonth == this.settledMonth &&
          other.origin == this.origin);
}

class LoanPaymentsCompanion extends UpdateCompanion<LoanPaymentEntry> {
  final Value<String> id;
  final Value<String> loanId;
  final Value<String> date;
  final Value<double> amount;
  final Value<String> currency;
  final Value<String?> accountId;
  final Value<String> notes;
  final Value<String?> settledMonth;
  final Value<String> origin;
  final Value<int> rowid;
  const LoanPaymentsCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.accountId = const Value.absent(),
    this.notes = const Value.absent(),
    this.settledMonth = const Value.absent(),
    this.origin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoanPaymentsCompanion.insert({
    required String id,
    required String loanId,
    required String date,
    required double amount,
    required String currency,
    this.accountId = const Value.absent(),
    this.notes = const Value.absent(),
    this.settledMonth = const Value.absent(),
    this.origin = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        loanId = Value(loanId),
        date = Value(date),
        amount = Value(amount),
        currency = Value(currency);
  static Insertable<LoanPaymentEntry> custom({
    Expression<String>? id,
    Expression<String>? loanId,
    Expression<String>? date,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<String>? accountId,
    Expression<String>? notes,
    Expression<String>? settledMonth,
    Expression<String>? origin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (accountId != null) 'account_id': accountId,
      if (notes != null) 'notes': notes,
      if (settledMonth != null) 'settled_month': settledMonth,
      if (origin != null) 'origin': origin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoanPaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? loanId,
      Value<String>? date,
      Value<double>? amount,
      Value<String>? currency,
      Value<String?>? accountId,
      Value<String>? notes,
      Value<String?>? settledMonth,
      Value<String>? origin,
      Value<int>? rowid}) {
    return LoanPaymentsCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      accountId: accountId ?? this.accountId,
      notes: notes ?? this.notes,
      settledMonth: settledMonth ?? this.settledMonth,
      origin: origin ?? this.origin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<String>(loanId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (settledMonth.present) {
      map['settled_month'] = Variable<String>(settledMonth.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('notes: $notes, ')
          ..write('settledMonth: $settledMonth, ')
          ..write('origin: $origin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionPresetsTable extends TransactionPresets
    with TableInfo<$TransactionPresetsTable, TransactionPresetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionPresetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _iconCodePointMeta =
      const VerificationMeta('iconCodePoint');
  @override
  late final GeneratedColumn<int> iconCodePoint = GeneratedColumn<int>(
      'icon_code_point', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _orderIndexMeta =
      const VerificationMeta('orderIndex');
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
      'order_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
      'to_account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _toAmountMeta =
      const VerificationMeta('toAmount');
  @override
  late final GeneratedColumn<double> toAmount = GeneratedColumn<double>(
      'to_amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _amountModeMeta =
      const VerificationMeta('amountMode');
  @override
  late final GeneratedColumn<String> amountMode = GeneratedColumn<String>(
      'amount_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('fixed'));
  static const VerificationMeta _lastUsedAtMeta =
      const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<String> lastUsedAt = GeneratedColumn<String>(
      'last_used_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        type,
        amount,
        accountId,
        categoryId,
        currency,
        note,
        colorValue,
        iconCodePoint,
        orderIndex,
        createdAt,
        toAccountId,
        toAmount,
        amountMode,
        lastUsedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_presets';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionPresetEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('icon_code_point')) {
      context.handle(
          _iconCodePointMeta,
          iconCodePoint.isAcceptableOrUnknown(
              data['icon_code_point']!, _iconCodePointMeta));
    }
    if (data.containsKey('order_index')) {
      context.handle(
          _orderIndexMeta,
          orderIndex.isAcceptableOrUnknown(
              data['order_index']!, _orderIndexMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('to_amount')) {
      context.handle(_toAmountMeta,
          toAmount.isAcceptableOrUnknown(data['to_amount']!, _toAmountMeta));
    }
    if (data.containsKey('amount_mode')) {
      context.handle(
          _amountModeMeta,
          amountMode.isAcceptableOrUnknown(
              data['amount_mode']!, _amountModeMeta));
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
          _lastUsedAtMeta,
          lastUsedAt.isAcceptableOrUnknown(
              data['last_used_at']!, _lastUsedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionPresetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionPresetEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      iconCodePoint: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}icon_code_point'])!,
      orderIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_index'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_account_id']),
      toAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}to_amount']),
      amountMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount_mode'])!,
      lastUsedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_used_at']),
    );
  }

  @override
  $TransactionPresetsTable createAlias(String alias) {
    return $TransactionPresetsTable(attachedDatabase, alias);
  }
}

class TransactionPresetEntry extends DataClass
    implements Insertable<TransactionPresetEntry> {
  final String id;
  final String title;
  final String type;
  final double amount;
  final String accountId;
  final String categoryId;
  final String currency;
  final String note;
  final int colorValue;
  final int iconCodePoint;
  final int orderIndex;
  final String createdAt;
  final String? toAccountId;
  final double? toAmount;

  /// 'fixed' logs the saved amount on tap; 'ask' opens the entry screen with
  /// everything but the amount filled in. Every existing row is 'fixed'.
  final String amountMode;

  /// Set by logPreset and shown on the manager row only.
  final String? lastUsedAt;
  const TransactionPresetEntry(
      {required this.id,
      required this.title,
      required this.type,
      required this.amount,
      required this.accountId,
      required this.categoryId,
      required this.currency,
      required this.note,
      required this.colorValue,
      required this.iconCodePoint,
      required this.orderIndex,
      required this.createdAt,
      this.toAccountId,
      this.toAmount,
      required this.amountMode,
      this.lastUsedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['account_id'] = Variable<String>(accountId);
    map['category_id'] = Variable<String>(categoryId);
    map['currency'] = Variable<String>(currency);
    map['note'] = Variable<String>(note);
    map['color_value'] = Variable<int>(colorValue);
    map['icon_code_point'] = Variable<int>(iconCodePoint);
    map['order_index'] = Variable<int>(orderIndex);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    if (!nullToAbsent || toAmount != null) {
      map['to_amount'] = Variable<double>(toAmount);
    }
    map['amount_mode'] = Variable<String>(amountMode);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<String>(lastUsedAt);
    }
    return map;
  }

  TransactionPresetsCompanion toCompanion(bool nullToAbsent) {
    return TransactionPresetsCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      amount: Value(amount),
      accountId: Value(accountId),
      categoryId: Value(categoryId),
      currency: Value(currency),
      note: Value(note),
      colorValue: Value(colorValue),
      iconCodePoint: Value(iconCodePoint),
      orderIndex: Value(orderIndex),
      createdAt: Value(createdAt),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      toAmount: toAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(toAmount),
      amountMode: Value(amountMode),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
    );
  }

  factory TransactionPresetEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionPresetEntry(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      accountId: serializer.fromJson<String>(json['accountId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      currency: serializer.fromJson<String>(json['currency']),
      note: serializer.fromJson<String>(json['note']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      iconCodePoint: serializer.fromJson<int>(json['iconCodePoint']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
      toAmount: serializer.fromJson<double?>(json['toAmount']),
      amountMode: serializer.fromJson<String>(json['amountMode']),
      lastUsedAt: serializer.fromJson<String?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'accountId': serializer.toJson<String>(accountId),
      'categoryId': serializer.toJson<String>(categoryId),
      'currency': serializer.toJson<String>(currency),
      'note': serializer.toJson<String>(note),
      'colorValue': serializer.toJson<int>(colorValue),
      'iconCodePoint': serializer.toJson<int>(iconCodePoint),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'createdAt': serializer.toJson<String>(createdAt),
      'toAccountId': serializer.toJson<String?>(toAccountId),
      'toAmount': serializer.toJson<double?>(toAmount),
      'amountMode': serializer.toJson<String>(amountMode),
      'lastUsedAt': serializer.toJson<String?>(lastUsedAt),
    };
  }

  TransactionPresetEntry copyWith(
          {String? id,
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
          String? createdAt,
          Value<String?> toAccountId = const Value.absent(),
          Value<double?> toAmount = const Value.absent(),
          String? amountMode,
          Value<String?> lastUsedAt = const Value.absent()}) =>
      TransactionPresetEntry(
        id: id ?? this.id,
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
        createdAt: createdAt ?? this.createdAt,
        toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
        toAmount: toAmount.present ? toAmount.value : this.toAmount,
        amountMode: amountMode ?? this.amountMode,
        lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
      );
  TransactionPresetEntry copyWithCompanion(TransactionPresetsCompanion data) {
    return TransactionPresetEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      currency: data.currency.present ? data.currency.value : this.currency,
      note: data.note.present ? data.note.value : this.note,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      iconCodePoint: data.iconCodePoint.present
          ? data.iconCodePoint.value
          : this.iconCodePoint,
      orderIndex:
          data.orderIndex.present ? data.orderIndex.value : this.orderIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      toAmount: data.toAmount.present ? data.toAmount.value : this.toAmount,
      amountMode:
          data.amountMode.present ? data.amountMode.value : this.amountMode,
      lastUsedAt:
          data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionPresetEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAmount: $toAmount, ')
          ..write('amountMode: $amountMode, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      type,
      amount,
      accountId,
      categoryId,
      currency,
      note,
      colorValue,
      iconCodePoint,
      orderIndex,
      createdAt,
      toAccountId,
      toAmount,
      amountMode,
      lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionPresetEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.currency == this.currency &&
          other.note == this.note &&
          other.colorValue == this.colorValue &&
          other.iconCodePoint == this.iconCodePoint &&
          other.orderIndex == this.orderIndex &&
          other.createdAt == this.createdAt &&
          other.toAccountId == this.toAccountId &&
          other.toAmount == this.toAmount &&
          other.amountMode == this.amountMode &&
          other.lastUsedAt == this.lastUsedAt);
}

class TransactionPresetsCompanion
    extends UpdateCompanion<TransactionPresetEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> type;
  final Value<double> amount;
  final Value<String> accountId;
  final Value<String> categoryId;
  final Value<String> currency;
  final Value<String> note;
  final Value<int> colorValue;
  final Value<int> iconCodePoint;
  final Value<int> orderIndex;
  final Value<String> createdAt;
  final Value<String?> toAccountId;
  final Value<double?> toAmount;
  final Value<String> amountMode;
  final Value<String?> lastUsedAt;
  final Value<int> rowid;
  const TransactionPresetsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.iconCodePoint = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.toAmount = const Value.absent(),
    this.amountMode = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionPresetsCompanion.insert({
    required String id,
    required String title,
    required String type,
    required double amount,
    required String accountId,
    required String categoryId,
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    required int colorValue,
    this.iconCodePoint = const Value.absent(),
    this.orderIndex = const Value.absent(),
    required String createdAt,
    this.toAccountId = const Value.absent(),
    this.toAmount = const Value.absent(),
    this.amountMode = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        type = Value(type),
        amount = Value(amount),
        accountId = Value(accountId),
        categoryId = Value(categoryId),
        colorValue = Value(colorValue),
        createdAt = Value(createdAt);
  static Insertable<TransactionPresetEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? accountId,
    Expression<String>? categoryId,
    Expression<String>? currency,
    Expression<String>? note,
    Expression<int>? colorValue,
    Expression<int>? iconCodePoint,
    Expression<int>? orderIndex,
    Expression<String>? createdAt,
    Expression<String>? toAccountId,
    Expression<double>? toAmount,
    Expression<String>? amountMode,
    Expression<String>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (currency != null) 'currency': currency,
      if (note != null) 'note': note,
      if (colorValue != null) 'color_value': colorValue,
      if (iconCodePoint != null) 'icon_code_point': iconCodePoint,
      if (orderIndex != null) 'order_index': orderIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (toAmount != null) 'to_amount': toAmount,
      if (amountMode != null) 'amount_mode': amountMode,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionPresetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? type,
      Value<double>? amount,
      Value<String>? accountId,
      Value<String>? categoryId,
      Value<String>? currency,
      Value<String>? note,
      Value<int>? colorValue,
      Value<int>? iconCodePoint,
      Value<int>? orderIndex,
      Value<String>? createdAt,
      Value<String?>? toAccountId,
      Value<double?>? toAmount,
      Value<String>? amountMode,
      Value<String?>? lastUsedAt,
      Value<int>? rowid}) {
    return TransactionPresetsCompanion(
      id: id ?? this.id,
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
      createdAt: createdAt ?? this.createdAt,
      toAccountId: toAccountId ?? this.toAccountId,
      toAmount: toAmount ?? this.toAmount,
      amountMode: amountMode ?? this.amountMode,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (iconCodePoint.present) {
      map['icon_code_point'] = Variable<int>(iconCodePoint.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (toAmount.present) {
      map['to_amount'] = Variable<double>(toAmount.value);
    }
    if (amountMode.present) {
      map['amount_mode'] = Variable<String>(amountMode.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<String>(lastUsedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionPresetsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('colorValue: $colorValue, ')
          ..write('iconCodePoint: $iconCodePoint, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('toAmount: $toAmount, ')
          ..write('amountMode: $amountMode, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionSplitsTable extends TransactionSplits
    with TableInfo<$TransactionSplitsTable, TransactionSplitEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionSplitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, transactionId, categoryId, amount, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_splits';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionSplitEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionSplitEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionSplitEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
    );
  }

  @override
  $TransactionSplitsTable createAlias(String alias) {
    return $TransactionSplitsTable(attachedDatabase, alias);
  }
}

class TransactionSplitEntry extends DataClass
    implements Insertable<TransactionSplitEntry> {
  final String id;
  final String transactionId;
  final String categoryId;
  final double amount;
  final String note;
  const TransactionSplitEntry(
      {required this.id,
      required this.transactionId,
      required this.categoryId,
      required this.amount,
      required this.note});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['category_id'] = Variable<String>(categoryId);
    map['amount'] = Variable<double>(amount);
    map['note'] = Variable<String>(note);
    return map;
  }

  TransactionSplitsCompanion toCompanion(bool nullToAbsent) {
    return TransactionSplitsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      categoryId: Value(categoryId),
      amount: Value(amount),
      note: Value(note),
    );
  }

  factory TransactionSplitEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionSplitEntry(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      amount: serializer.fromJson<double>(json['amount']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'categoryId': serializer.toJson<String>(categoryId),
      'amount': serializer.toJson<double>(amount),
      'note': serializer.toJson<String>(note),
    };
  }

  TransactionSplitEntry copyWith(
          {String? id,
          String? transactionId,
          String? categoryId,
          double? amount,
          String? note}) =>
      TransactionSplitEntry(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        note: note ?? this.note,
      );
  TransactionSplitEntry copyWithCompanion(TransactionSplitsCompanion data) {
    return TransactionSplitEntry(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplitEntry(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, categoryId, amount, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionSplitEntry &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.categoryId == this.categoryId &&
          other.amount == this.amount &&
          other.note == this.note);
}

class TransactionSplitsCompanion
    extends UpdateCompanion<TransactionSplitEntry> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> categoryId;
  final Value<double> amount;
  final Value<String> note;
  final Value<int> rowid;
  const TransactionSplitsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionSplitsCompanion.insert({
    required String id,
    required String transactionId,
    required String categoryId,
    required double amount,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        transactionId = Value(transactionId),
        categoryId = Value(categoryId),
        amount = Value(amount);
  static Insertable<TransactionSplitEntry> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? categoryId,
    Expression<double>? amount,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (categoryId != null) 'category_id': categoryId,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionSplitsCompanion copyWith(
      {Value<String>? id,
      Value<String>? transactionId,
      Value<String>? categoryId,
      Value<double>? amount,
      Value<String>? note,
      Value<int>? rowid}) {
    return TransactionSplitsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionSplitsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionAccountSplitsTable extends TransactionAccountSplits
    with
        TableInfo<$TransactionAccountSplitsTable,
            TransactionAccountSplitEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionAccountSplitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, transactionId, accountId, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_account_splits';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionAccountSplitEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionAccountSplitEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionAccountSplitEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
    );
  }

  @override
  $TransactionAccountSplitsTable createAlias(String alias) {
    return $TransactionAccountSplitsTable(attachedDatabase, alias);
  }
}

class TransactionAccountSplitEntry extends DataClass
    implements Insertable<TransactionAccountSplitEntry> {
  final String id;
  final String transactionId;
  final String accountId;
  final double amount;
  const TransactionAccountSplitEntry(
      {required this.id,
      required this.transactionId,
      required this.accountId,
      required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['account_id'] = Variable<String>(accountId);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  TransactionAccountSplitsCompanion toCompanion(bool nullToAbsent) {
    return TransactionAccountSplitsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      accountId: Value(accountId),
      amount: Value(amount),
    );
  }

  factory TransactionAccountSplitEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionAccountSplitEntry(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'accountId': serializer.toJson<String>(accountId),
      'amount': serializer.toJson<double>(amount),
    };
  }

  TransactionAccountSplitEntry copyWith(
          {String? id,
          String? transactionId,
          String? accountId,
          double? amount}) =>
      TransactionAccountSplitEntry(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        accountId: accountId ?? this.accountId,
        amount: amount ?? this.amount,
      );
  TransactionAccountSplitEntry copyWithCompanion(
      TransactionAccountSplitsCompanion data) {
    return TransactionAccountSplitEntry(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAccountSplitEntry(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, accountId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionAccountSplitEntry &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.accountId == this.accountId &&
          other.amount == this.amount);
}

class TransactionAccountSplitsCompanion
    extends UpdateCompanion<TransactionAccountSplitEntry> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> accountId;
  final Value<double> amount;
  final Value<int> rowid;
  const TransactionAccountSplitsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionAccountSplitsCompanion.insert({
    required String id,
    required String transactionId,
    required String accountId,
    required double amount,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        transactionId = Value(transactionId),
        accountId = Value(accountId),
        amount = Value(amount);
  static Insertable<TransactionAccountSplitEntry> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? accountId,
    Expression<double>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (accountId != null) 'account_id': accountId,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionAccountSplitsCompanion copyWith(
      {Value<String>? id,
      Value<String>? transactionId,
      Value<String>? accountId,
      Value<double>? amount,
      Value<int>? rowid}) {
    return TransactionAccountSplitsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      accountId: accountId ?? this.accountId,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionAccountSplitsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CertificatesTable extends Certificates
    with TableInfo<$CertificatesTable, CertificateEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CertificatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _interestRateMeta =
      const VerificationMeta('interestRate');
  @override
  late final GeneratedColumn<double> interestRate = GeneratedColumn<double>(
      'interest_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _collectionTypeMeta =
      const VerificationMeta('collectionType');
  @override
  late final GeneratedColumn<String> collectionType = GeneratedColumn<String>(
      'collection_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _collectionDayMeta =
      const VerificationMeta('collectionDay');
  @override
  late final GeneratedColumn<int> collectionDay = GeneratedColumn<int>(
      'collection_day', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _customPayoutAmountMeta =
      const VerificationMeta('customPayoutAmount');
  @override
  late final GeneratedColumn<double> customPayoutAmount =
      GeneratedColumn<double>('custom_payout_amount', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<int> reminderEnabled = GeneratedColumn<int>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderTimeMeta =
      const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
      'reminder_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _reminderEarlyEnabledMeta =
      const VerificationMeta('reminderEarlyEnabled');
  @override
  late final GeneratedColumn<int> reminderEarlyEnabled = GeneratedColumn<int>(
      'reminder_early_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isSettledMeta =
      const VerificationMeta('isSettled');
  @override
  late final GeneratedColumn<int> isSettled = GeneratedColumn<int>(
      'is_settled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastCollectedDateMeta =
      const VerificationMeta('lastCollectedDate');
  @override
  late final GeneratedColumn<String> lastCollectedDate =
      GeneratedColumn<String>('last_collected_date', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _totalCollectedAmountMeta =
      const VerificationMeta('totalCollectedAmount');
  @override
  late final GeneratedColumn<double> totalCollectedAmount =
      GeneratedColumn<double>('total_collected_amount', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        amount,
        currency,
        startDate,
        endDate,
        interestRate,
        collectionType,
        collectionDay,
        customPayoutAmount,
        accountId,
        reminderEnabled,
        reminderTime,
        reminderEarlyEnabled,
        notes,
        isSettled,
        createdAt,
        lastCollectedDate,
        totalCollectedAmount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'certificates';
  @override
  VerificationContext validateIntegrity(Insertable<CertificateEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('interest_rate')) {
      context.handle(
          _interestRateMeta,
          interestRate.isAcceptableOrUnknown(
              data['interest_rate']!, _interestRateMeta));
    } else if (isInserting) {
      context.missing(_interestRateMeta);
    }
    if (data.containsKey('collection_type')) {
      context.handle(
          _collectionTypeMeta,
          collectionType.isAcceptableOrUnknown(
              data['collection_type']!, _collectionTypeMeta));
    }
    if (data.containsKey('collection_day')) {
      context.handle(
          _collectionDayMeta,
          collectionDay.isAcceptableOrUnknown(
              data['collection_day']!, _collectionDayMeta));
    }
    if (data.containsKey('custom_payout_amount')) {
      context.handle(
          _customPayoutAmountMeta,
          customPayoutAmount.isAcceptableOrUnknown(
              data['custom_payout_amount']!, _customPayoutAmountMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
          _reminderTimeMeta,
          reminderTime.isAcceptableOrUnknown(
              data['reminder_time']!, _reminderTimeMeta));
    }
    if (data.containsKey('reminder_early_enabled')) {
      context.handle(
          _reminderEarlyEnabledMeta,
          reminderEarlyEnabled.isAcceptableOrUnknown(
              data['reminder_early_enabled']!, _reminderEarlyEnabledMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_settled')) {
      context.handle(_isSettledMeta,
          isSettled.isAcceptableOrUnknown(data['is_settled']!, _isSettledMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_collected_date')) {
      context.handle(
          _lastCollectedDateMeta,
          lastCollectedDate.isAcceptableOrUnknown(
              data['last_collected_date']!, _lastCollectedDateMeta));
    }
    if (data.containsKey('total_collected_amount')) {
      context.handle(
          _totalCollectedAmountMeta,
          totalCollectedAmount.isAcceptableOrUnknown(
              data['total_collected_amount']!, _totalCollectedAmountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CertificateEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CertificateEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date'])!,
      interestRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interest_rate'])!,
      collectionType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}collection_type'])!,
      collectionDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}collection_day'])!,
      customPayoutAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}custom_payout_amount']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_enabled'])!,
      reminderTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_time'])!,
      reminderEarlyEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}reminder_early_enabled'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      isSettled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}is_settled'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      lastCollectedDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_collected_date']),
      totalCollectedAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}total_collected_amount'])!,
    );
  }

  @override
  $CertificatesTable createAlias(String alias) {
    return $CertificatesTable(attachedDatabase, alias);
  }
}

class CertificateEntry extends DataClass
    implements Insertable<CertificateEntry> {
  final String id;
  final String name;
  final double amount;
  final String currency;
  final String startDate;
  final String endDate;
  final double interestRate;
  final String collectionType;
  final int collectionDay;
  final double? customPayoutAmount;
  final String accountId;
  final int reminderEnabled;
  final String reminderTime;
  final int reminderEarlyEnabled;
  final String notes;
  final int isSettled;
  final String createdAt;
  final String? lastCollectedDate;
  final double totalCollectedAmount;
  const CertificateEntry(
      {required this.id,
      required this.name,
      required this.amount,
      required this.currency,
      required this.startDate,
      required this.endDate,
      required this.interestRate,
      required this.collectionType,
      required this.collectionDay,
      this.customPayoutAmount,
      required this.accountId,
      required this.reminderEnabled,
      required this.reminderTime,
      required this.reminderEarlyEnabled,
      required this.notes,
      required this.isSettled,
      required this.createdAt,
      this.lastCollectedDate,
      required this.totalCollectedAmount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    map['interest_rate'] = Variable<double>(interestRate);
    map['collection_type'] = Variable<String>(collectionType);
    map['collection_day'] = Variable<int>(collectionDay);
    if (!nullToAbsent || customPayoutAmount != null) {
      map['custom_payout_amount'] = Variable<double>(customPayoutAmount);
    }
    map['account_id'] = Variable<String>(accountId);
    map['reminder_enabled'] = Variable<int>(reminderEnabled);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['reminder_early_enabled'] = Variable<int>(reminderEarlyEnabled);
    map['notes'] = Variable<String>(notes);
    map['is_settled'] = Variable<int>(isSettled);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || lastCollectedDate != null) {
      map['last_collected_date'] = Variable<String>(lastCollectedDate);
    }
    map['total_collected_amount'] = Variable<double>(totalCollectedAmount);
    return map;
  }

  CertificatesCompanion toCompanion(bool nullToAbsent) {
    return CertificatesCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      currency: Value(currency),
      startDate: Value(startDate),
      endDate: Value(endDate),
      interestRate: Value(interestRate),
      collectionType: Value(collectionType),
      collectionDay: Value(collectionDay),
      customPayoutAmount: customPayoutAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(customPayoutAmount),
      accountId: Value(accountId),
      reminderEnabled: Value(reminderEnabled),
      reminderTime: Value(reminderTime),
      reminderEarlyEnabled: Value(reminderEarlyEnabled),
      notes: Value(notes),
      isSettled: Value(isSettled),
      createdAt: Value(createdAt),
      lastCollectedDate: lastCollectedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCollectedDate),
      totalCollectedAmount: Value(totalCollectedAmount),
    );
  }

  factory CertificateEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CertificateEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
      interestRate: serializer.fromJson<double>(json['interestRate']),
      collectionType: serializer.fromJson<String>(json['collectionType']),
      collectionDay: serializer.fromJson<int>(json['collectionDay']),
      customPayoutAmount:
          serializer.fromJson<double?>(json['customPayoutAmount']),
      accountId: serializer.fromJson<String>(json['accountId']),
      reminderEnabled: serializer.fromJson<int>(json['reminderEnabled']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      reminderEarlyEnabled:
          serializer.fromJson<int>(json['reminderEarlyEnabled']),
      notes: serializer.fromJson<String>(json['notes']),
      isSettled: serializer.fromJson<int>(json['isSettled']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      lastCollectedDate:
          serializer.fromJson<String?>(json['lastCollectedDate']),
      totalCollectedAmount:
          serializer.fromJson<double>(json['totalCollectedAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
      'interestRate': serializer.toJson<double>(interestRate),
      'collectionType': serializer.toJson<String>(collectionType),
      'collectionDay': serializer.toJson<int>(collectionDay),
      'customPayoutAmount': serializer.toJson<double?>(customPayoutAmount),
      'accountId': serializer.toJson<String>(accountId),
      'reminderEnabled': serializer.toJson<int>(reminderEnabled),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'reminderEarlyEnabled': serializer.toJson<int>(reminderEarlyEnabled),
      'notes': serializer.toJson<String>(notes),
      'isSettled': serializer.toJson<int>(isSettled),
      'createdAt': serializer.toJson<String>(createdAt),
      'lastCollectedDate': serializer.toJson<String?>(lastCollectedDate),
      'totalCollectedAmount': serializer.toJson<double>(totalCollectedAmount),
    };
  }

  CertificateEntry copyWith(
          {String? id,
          String? name,
          double? amount,
          String? currency,
          String? startDate,
          String? endDate,
          double? interestRate,
          String? collectionType,
          int? collectionDay,
          Value<double?> customPayoutAmount = const Value.absent(),
          String? accountId,
          int? reminderEnabled,
          String? reminderTime,
          int? reminderEarlyEnabled,
          String? notes,
          int? isSettled,
          String? createdAt,
          Value<String?> lastCollectedDate = const Value.absent(),
          double? totalCollectedAmount}) =>
      CertificateEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        interestRate: interestRate ?? this.interestRate,
        collectionType: collectionType ?? this.collectionType,
        collectionDay: collectionDay ?? this.collectionDay,
        customPayoutAmount: customPayoutAmount.present
            ? customPayoutAmount.value
            : this.customPayoutAmount,
        accountId: accountId ?? this.accountId,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        reminderEarlyEnabled: reminderEarlyEnabled ?? this.reminderEarlyEnabled,
        notes: notes ?? this.notes,
        isSettled: isSettled ?? this.isSettled,
        createdAt: createdAt ?? this.createdAt,
        lastCollectedDate: lastCollectedDate.present
            ? lastCollectedDate.value
            : this.lastCollectedDate,
        totalCollectedAmount: totalCollectedAmount ?? this.totalCollectedAmount,
      );
  CertificateEntry copyWithCompanion(CertificatesCompanion data) {
    return CertificateEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      interestRate: data.interestRate.present
          ? data.interestRate.value
          : this.interestRate,
      collectionType: data.collectionType.present
          ? data.collectionType.value
          : this.collectionType,
      collectionDay: data.collectionDay.present
          ? data.collectionDay.value
          : this.collectionDay,
      customPayoutAmount: data.customPayoutAmount.present
          ? data.customPayoutAmount.value
          : this.customPayoutAmount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      reminderEarlyEnabled: data.reminderEarlyEnabled.present
          ? data.reminderEarlyEnabled.value
          : this.reminderEarlyEnabled,
      notes: data.notes.present ? data.notes.value : this.notes,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastCollectedDate: data.lastCollectedDate.present
          ? data.lastCollectedDate.value
          : this.lastCollectedDate,
      totalCollectedAmount: data.totalCollectedAmount.present
          ? data.totalCollectedAmount.value
          : this.totalCollectedAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CertificateEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('interestRate: $interestRate, ')
          ..write('collectionType: $collectionType, ')
          ..write('collectionDay: $collectionDay, ')
          ..write('customPayoutAmount: $customPayoutAmount, ')
          ..write('accountId: $accountId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('reminderEarlyEnabled: $reminderEarlyEnabled, ')
          ..write('notes: $notes, ')
          ..write('isSettled: $isSettled, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastCollectedDate: $lastCollectedDate, ')
          ..write('totalCollectedAmount: $totalCollectedAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      amount,
      currency,
      startDate,
      endDate,
      interestRate,
      collectionType,
      collectionDay,
      customPayoutAmount,
      accountId,
      reminderEnabled,
      reminderTime,
      reminderEarlyEnabled,
      notes,
      isSettled,
      createdAt,
      lastCollectedDate,
      totalCollectedAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CertificateEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.interestRate == this.interestRate &&
          other.collectionType == this.collectionType &&
          other.collectionDay == this.collectionDay &&
          other.customPayoutAmount == this.customPayoutAmount &&
          other.accountId == this.accountId &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderTime == this.reminderTime &&
          other.reminderEarlyEnabled == this.reminderEarlyEnabled &&
          other.notes == this.notes &&
          other.isSettled == this.isSettled &&
          other.createdAt == this.createdAt &&
          other.lastCollectedDate == this.lastCollectedDate &&
          other.totalCollectedAmount == this.totalCollectedAmount);
}

class CertificatesCompanion extends UpdateCompanion<CertificateEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> amount;
  final Value<String> currency;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<double> interestRate;
  final Value<String> collectionType;
  final Value<int> collectionDay;
  final Value<double?> customPayoutAmount;
  final Value<String> accountId;
  final Value<int> reminderEnabled;
  final Value<String> reminderTime;
  final Value<int> reminderEarlyEnabled;
  final Value<String> notes;
  final Value<int> isSettled;
  final Value<String> createdAt;
  final Value<String?> lastCollectedDate;
  final Value<double> totalCollectedAmount;
  final Value<int> rowid;
  const CertificatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.interestRate = const Value.absent(),
    this.collectionType = const Value.absent(),
    this.collectionDay = const Value.absent(),
    this.customPayoutAmount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.reminderEarlyEnabled = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastCollectedDate = const Value.absent(),
    this.totalCollectedAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CertificatesCompanion.insert({
    required String id,
    required String name,
    required double amount,
    this.currency = const Value.absent(),
    required String startDate,
    required String endDate,
    required double interestRate,
    this.collectionType = const Value.absent(),
    this.collectionDay = const Value.absent(),
    this.customPayoutAmount = const Value.absent(),
    required String accountId,
    this.reminderEnabled = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.reminderEarlyEnabled = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSettled = const Value.absent(),
    required String createdAt,
    this.lastCollectedDate = const Value.absent(),
    this.totalCollectedAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        amount = Value(amount),
        startDate = Value(startDate),
        endDate = Value(endDate),
        interestRate = Value(interestRate),
        accountId = Value(accountId),
        createdAt = Value(createdAt);
  static Insertable<CertificateEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<double>? interestRate,
    Expression<String>? collectionType,
    Expression<int>? collectionDay,
    Expression<double>? customPayoutAmount,
    Expression<String>? accountId,
    Expression<int>? reminderEnabled,
    Expression<String>? reminderTime,
    Expression<int>? reminderEarlyEnabled,
    Expression<String>? notes,
    Expression<int>? isSettled,
    Expression<String>? createdAt,
    Expression<String>? lastCollectedDate,
    Expression<double>? totalCollectedAmount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (interestRate != null) 'interest_rate': interestRate,
      if (collectionType != null) 'collection_type': collectionType,
      if (collectionDay != null) 'collection_day': collectionDay,
      if (customPayoutAmount != null)
        'custom_payout_amount': customPayoutAmount,
      if (accountId != null) 'account_id': accountId,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (reminderEarlyEnabled != null)
        'reminder_early_enabled': reminderEarlyEnabled,
      if (notes != null) 'notes': notes,
      if (isSettled != null) 'is_settled': isSettled,
      if (createdAt != null) 'created_at': createdAt,
      if (lastCollectedDate != null) 'last_collected_date': lastCollectedDate,
      if (totalCollectedAmount != null)
        'total_collected_amount': totalCollectedAmount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CertificatesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? amount,
      Value<String>? currency,
      Value<String>? startDate,
      Value<String>? endDate,
      Value<double>? interestRate,
      Value<String>? collectionType,
      Value<int>? collectionDay,
      Value<double?>? customPayoutAmount,
      Value<String>? accountId,
      Value<int>? reminderEnabled,
      Value<String>? reminderTime,
      Value<int>? reminderEarlyEnabled,
      Value<String>? notes,
      Value<int>? isSettled,
      Value<String>? createdAt,
      Value<String?>? lastCollectedDate,
      Value<double>? totalCollectedAmount,
      Value<int>? rowid}) {
    return CertificatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      interestRate: interestRate ?? this.interestRate,
      collectionType: collectionType ?? this.collectionType,
      collectionDay: collectionDay ?? this.collectionDay,
      customPayoutAmount: customPayoutAmount ?? this.customPayoutAmount,
      accountId: accountId ?? this.accountId,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderEarlyEnabled: reminderEarlyEnabled ?? this.reminderEarlyEnabled,
      notes: notes ?? this.notes,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
      lastCollectedDate: lastCollectedDate ?? this.lastCollectedDate,
      totalCollectedAmount: totalCollectedAmount ?? this.totalCollectedAmount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (interestRate.present) {
      map['interest_rate'] = Variable<double>(interestRate.value);
    }
    if (collectionType.present) {
      map['collection_type'] = Variable<String>(collectionType.value);
    }
    if (collectionDay.present) {
      map['collection_day'] = Variable<int>(collectionDay.value);
    }
    if (customPayoutAmount.present) {
      map['custom_payout_amount'] = Variable<double>(customPayoutAmount.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<int>(reminderEnabled.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (reminderEarlyEnabled.present) {
      map['reminder_early_enabled'] = Variable<int>(reminderEarlyEnabled.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isSettled.present) {
      map['is_settled'] = Variable<int>(isSettled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (lastCollectedDate.present) {
      map['last_collected_date'] = Variable<String>(lastCollectedDate.value);
    }
    if (totalCollectedAmount.present) {
      map['total_collected_amount'] =
          Variable<double>(totalCollectedAmount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CertificatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('interestRate: $interestRate, ')
          ..write('collectionType: $collectionType, ')
          ..write('collectionDay: $collectionDay, ')
          ..write('customPayoutAmount: $customPayoutAmount, ')
          ..write('accountId: $accountId, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('reminderEarlyEnabled: $reminderEarlyEnabled, ')
          ..write('notes: $notes, ')
          ..write('isSettled: $isSettled, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastCollectedDate: $lastCollectedDate, ')
          ..write('totalCollectedAmount: $totalCollectedAmount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $Gam3yasTable extends Gam3yas with TableInfo<$Gam3yasTable, Gam3yaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $Gam3yasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthlyAmountMeta =
      const VerificationMeta('monthlyAmount');
  @override
  late final GeneratedColumn<double> monthlyAmount = GeneratedColumn<double>(
      'monthly_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _durationMonthsMeta =
      const VerificationMeta('durationMonths');
  @override
  late final GeneratedColumn<int> durationMonths = GeneratedColumn<int>(
      'duration_months', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthsPaidMeta =
      const VerificationMeta('monthsPaid');
  @override
  late final GeneratedColumn<int> monthsPaid = GeneratedColumn<int>(
      'months_paid', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _turnMonthMeta =
      const VerificationMeta('turnMonth');
  @override
  late final GeneratedColumn<int> turnMonth = GeneratedColumn<int>(
      'turn_month', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _turnMonthSetMeta =
      const VerificationMeta('turnMonthSet');
  @override
  late final GeneratedColumn<int> turnMonthSet = GeneratedColumn<int>(
      'turn_month_set', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _payoutReceivedMeta =
      const VerificationMeta('payoutReceived');
  @override
  late final GeneratedColumn<int> payoutReceived = GeneratedColumn<int>(
      'payout_received', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _memberCountMeta =
      const VerificationMeta('memberCount');
  @override
  late final GeneratedColumn<int> memberCount = GeneratedColumn<int>(
      'member_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _adminFeeMeta =
      const VerificationMeta('adminFee');
  @override
  late final GeneratedColumn<double> adminFee = GeneratedColumn<double>(
      'admin_fee', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _reminderEnabledMeta =
      const VerificationMeta('reminderEnabled');
  @override
  late final GeneratedColumn<int> reminderEnabled = GeneratedColumn<int>(
      'reminder_enabled', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reminderDayMeta =
      const VerificationMeta('reminderDay');
  @override
  late final GeneratedColumn<int> reminderDay = GeneratedColumn<int>(
      'reminder_day', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _reminderTimeMeta =
      const VerificationMeta('reminderTime');
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
      'reminder_time', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('09:00'));
  static const VerificationMeta _autoPayMeta =
      const VerificationMeta('autoPay');
  @override
  late final GeneratedColumn<int> autoPay = GeneratedColumn<int>(
      'auto_pay', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        monthlyAmount,
        durationMonths,
        startDate,
        monthsPaid,
        turnMonth,
        turnMonthSet,
        accountId,
        currency,
        payoutReceived,
        notes,
        createdAt,
        memberCount,
        adminFee,
        frequency,
        reminderEnabled,
        reminderDay,
        reminderTime,
        autoPay
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gam3yas';
  @override
  VerificationContext validateIntegrity(Insertable<Gam3yaEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('monthly_amount')) {
      context.handle(
          _monthlyAmountMeta,
          monthlyAmount.isAcceptableOrUnknown(
              data['monthly_amount']!, _monthlyAmountMeta));
    } else if (isInserting) {
      context.missing(_monthlyAmountMeta);
    }
    if (data.containsKey('duration_months')) {
      context.handle(
          _durationMonthsMeta,
          durationMonths.isAcceptableOrUnknown(
              data['duration_months']!, _durationMonthsMeta));
    } else if (isInserting) {
      context.missing(_durationMonthsMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('months_paid')) {
      context.handle(
          _monthsPaidMeta,
          monthsPaid.isAcceptableOrUnknown(
              data['months_paid']!, _monthsPaidMeta));
    }
    if (data.containsKey('turn_month')) {
      context.handle(_turnMonthMeta,
          turnMonth.isAcceptableOrUnknown(data['turn_month']!, _turnMonthMeta));
    }
    if (data.containsKey('turn_month_set')) {
      context.handle(
          _turnMonthSetMeta,
          turnMonthSet.isAcceptableOrUnknown(
              data['turn_month_set']!, _turnMonthSetMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('payout_received')) {
      context.handle(
          _payoutReceivedMeta,
          payoutReceived.isAcceptableOrUnknown(
              data['payout_received']!, _payoutReceivedMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('member_count')) {
      context.handle(
          _memberCountMeta,
          memberCount.isAcceptableOrUnknown(
              data['member_count']!, _memberCountMeta));
    }
    if (data.containsKey('admin_fee')) {
      context.handle(_adminFeeMeta,
          adminFee.isAcceptableOrUnknown(data['admin_fee']!, _adminFeeMeta));
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
          _reminderEnabledMeta,
          reminderEnabled.isAcceptableOrUnknown(
              data['reminder_enabled']!, _reminderEnabledMeta));
    }
    if (data.containsKey('reminder_day')) {
      context.handle(
          _reminderDayMeta,
          reminderDay.isAcceptableOrUnknown(
              data['reminder_day']!, _reminderDayMeta));
    }
    if (data.containsKey('reminder_time')) {
      context.handle(
          _reminderTimeMeta,
          reminderTime.isAcceptableOrUnknown(
              data['reminder_time']!, _reminderTimeMeta));
    }
    if (data.containsKey('auto_pay')) {
      context.handle(_autoPayMeta,
          autoPay.isAcceptableOrUnknown(data['auto_pay']!, _autoPayMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gam3yaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gam3yaEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      monthlyAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}monthly_amount'])!,
      durationMonths: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_months'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      monthsPaid: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}months_paid'])!,
      turnMonth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}turn_month'])!,
      turnMonthSet: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}turn_month_set'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      payoutReceived: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}payout_received'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      memberCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_count'])!,
      adminFee: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}admin_fee']),
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      reminderEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_enabled'])!,
      reminderDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reminder_day'])!,
      reminderTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reminder_time'])!,
      autoPay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}auto_pay'])!,
    );
  }

  @override
  $Gam3yasTable createAlias(String alias) {
    return $Gam3yasTable(attachedDatabase, alias);
  }
}

class Gam3yaEntry extends DataClass implements Insertable<Gam3yaEntry> {
  final String id;
  final String name;
  final double monthlyAmount;
  final int durationMonths;
  final String startDate;
  final int monthsPaid;
  final int turnMonth;

  /// Whether [turnMonth] was chosen rather than left at the old default of 1.
  /// Rows written before this column existed default to 0, which reads as an
  /// unset turn: the forecast must not place a payout nobody chose.
  final int turnMonthSet;
  final String? accountId;
  final String currency;
  final int payoutReceived;
  final String notes;
  final String createdAt;
  final int memberCount;
  final double? adminFee;
  final String frequency;
  final int reminderEnabled;
  final int reminderDay;
  final String reminderTime;
  final int autoPay;
  const Gam3yaEntry(
      {required this.id,
      required this.name,
      required this.monthlyAmount,
      required this.durationMonths,
      required this.startDate,
      required this.monthsPaid,
      required this.turnMonth,
      required this.turnMonthSet,
      this.accountId,
      required this.currency,
      required this.payoutReceived,
      required this.notes,
      required this.createdAt,
      required this.memberCount,
      this.adminFee,
      required this.frequency,
      required this.reminderEnabled,
      required this.reminderDay,
      required this.reminderTime,
      required this.autoPay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['monthly_amount'] = Variable<double>(monthlyAmount);
    map['duration_months'] = Variable<int>(durationMonths);
    map['start_date'] = Variable<String>(startDate);
    map['months_paid'] = Variable<int>(monthsPaid);
    map['turn_month'] = Variable<int>(turnMonth);
    map['turn_month_set'] = Variable<int>(turnMonthSet);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['currency'] = Variable<String>(currency);
    map['payout_received'] = Variable<int>(payoutReceived);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    map['member_count'] = Variable<int>(memberCount);
    if (!nullToAbsent || adminFee != null) {
      map['admin_fee'] = Variable<double>(adminFee);
    }
    map['frequency'] = Variable<String>(frequency);
    map['reminder_enabled'] = Variable<int>(reminderEnabled);
    map['reminder_day'] = Variable<int>(reminderDay);
    map['reminder_time'] = Variable<String>(reminderTime);
    map['auto_pay'] = Variable<int>(autoPay);
    return map;
  }

  Gam3yasCompanion toCompanion(bool nullToAbsent) {
    return Gam3yasCompanion(
      id: Value(id),
      name: Value(name),
      monthlyAmount: Value(monthlyAmount),
      durationMonths: Value(durationMonths),
      startDate: Value(startDate),
      monthsPaid: Value(monthsPaid),
      turnMonth: Value(turnMonth),
      turnMonthSet: Value(turnMonthSet),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      currency: Value(currency),
      payoutReceived: Value(payoutReceived),
      notes: Value(notes),
      createdAt: Value(createdAt),
      memberCount: Value(memberCount),
      adminFee: adminFee == null && nullToAbsent
          ? const Value.absent()
          : Value(adminFee),
      frequency: Value(frequency),
      reminderEnabled: Value(reminderEnabled),
      reminderDay: Value(reminderDay),
      reminderTime: Value(reminderTime),
      autoPay: Value(autoPay),
    );
  }

  factory Gam3yaEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gam3yaEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      monthlyAmount: serializer.fromJson<double>(json['monthlyAmount']),
      durationMonths: serializer.fromJson<int>(json['durationMonths']),
      startDate: serializer.fromJson<String>(json['startDate']),
      monthsPaid: serializer.fromJson<int>(json['monthsPaid']),
      turnMonth: serializer.fromJson<int>(json['turnMonth']),
      turnMonthSet: serializer.fromJson<int>(json['turnMonthSet']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      currency: serializer.fromJson<String>(json['currency']),
      payoutReceived: serializer.fromJson<int>(json['payoutReceived']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      memberCount: serializer.fromJson<int>(json['memberCount']),
      adminFee: serializer.fromJson<double?>(json['adminFee']),
      frequency: serializer.fromJson<String>(json['frequency']),
      reminderEnabled: serializer.fromJson<int>(json['reminderEnabled']),
      reminderDay: serializer.fromJson<int>(json['reminderDay']),
      reminderTime: serializer.fromJson<String>(json['reminderTime']),
      autoPay: serializer.fromJson<int>(json['autoPay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'monthlyAmount': serializer.toJson<double>(monthlyAmount),
      'durationMonths': serializer.toJson<int>(durationMonths),
      'startDate': serializer.toJson<String>(startDate),
      'monthsPaid': serializer.toJson<int>(monthsPaid),
      'turnMonth': serializer.toJson<int>(turnMonth),
      'turnMonthSet': serializer.toJson<int>(turnMonthSet),
      'accountId': serializer.toJson<String?>(accountId),
      'currency': serializer.toJson<String>(currency),
      'payoutReceived': serializer.toJson<int>(payoutReceived),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'memberCount': serializer.toJson<int>(memberCount),
      'adminFee': serializer.toJson<double?>(adminFee),
      'frequency': serializer.toJson<String>(frequency),
      'reminderEnabled': serializer.toJson<int>(reminderEnabled),
      'reminderDay': serializer.toJson<int>(reminderDay),
      'reminderTime': serializer.toJson<String>(reminderTime),
      'autoPay': serializer.toJson<int>(autoPay),
    };
  }

  Gam3yaEntry copyWith(
          {String? id,
          String? name,
          double? monthlyAmount,
          int? durationMonths,
          String? startDate,
          int? monthsPaid,
          int? turnMonth,
          int? turnMonthSet,
          Value<String?> accountId = const Value.absent(),
          String? currency,
          int? payoutReceived,
          String? notes,
          String? createdAt,
          int? memberCount,
          Value<double?> adminFee = const Value.absent(),
          String? frequency,
          int? reminderEnabled,
          int? reminderDay,
          String? reminderTime,
          int? autoPay}) =>
      Gam3yaEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        monthlyAmount: monthlyAmount ?? this.monthlyAmount,
        durationMonths: durationMonths ?? this.durationMonths,
        startDate: startDate ?? this.startDate,
        monthsPaid: monthsPaid ?? this.monthsPaid,
        turnMonth: turnMonth ?? this.turnMonth,
        turnMonthSet: turnMonthSet ?? this.turnMonthSet,
        accountId: accountId.present ? accountId.value : this.accountId,
        currency: currency ?? this.currency,
        payoutReceived: payoutReceived ?? this.payoutReceived,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        memberCount: memberCount ?? this.memberCount,
        adminFee: adminFee.present ? adminFee.value : this.adminFee,
        frequency: frequency ?? this.frequency,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderTime: reminderTime ?? this.reminderTime,
        autoPay: autoPay ?? this.autoPay,
      );
  Gam3yaEntry copyWithCompanion(Gam3yasCompanion data) {
    return Gam3yaEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      monthlyAmount: data.monthlyAmount.present
          ? data.monthlyAmount.value
          : this.monthlyAmount,
      durationMonths: data.durationMonths.present
          ? data.durationMonths.value
          : this.durationMonths,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      monthsPaid:
          data.monthsPaid.present ? data.monthsPaid.value : this.monthsPaid,
      turnMonth: data.turnMonth.present ? data.turnMonth.value : this.turnMonth,
      turnMonthSet: data.turnMonthSet.present
          ? data.turnMonthSet.value
          : this.turnMonthSet,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      currency: data.currency.present ? data.currency.value : this.currency,
      payoutReceived: data.payoutReceived.present
          ? data.payoutReceived.value
          : this.payoutReceived,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      memberCount:
          data.memberCount.present ? data.memberCount.value : this.memberCount,
      adminFee: data.adminFee.present ? data.adminFee.value : this.adminFee,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderDay:
          data.reminderDay.present ? data.reminderDay.value : this.reminderDay,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      autoPay: data.autoPay.present ? data.autoPay.value : this.autoPay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gam3yaEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('monthlyAmount: $monthlyAmount, ')
          ..write('durationMonths: $durationMonths, ')
          ..write('startDate: $startDate, ')
          ..write('monthsPaid: $monthsPaid, ')
          ..write('turnMonth: $turnMonth, ')
          ..write('turnMonthSet: $turnMonthSet, ')
          ..write('accountId: $accountId, ')
          ..write('currency: $currency, ')
          ..write('payoutReceived: $payoutReceived, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('memberCount: $memberCount, ')
          ..write('adminFee: $adminFee, ')
          ..write('frequency: $frequency, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDay: $reminderDay, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('autoPay: $autoPay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      monthlyAmount,
      durationMonths,
      startDate,
      monthsPaid,
      turnMonth,
      turnMonthSet,
      accountId,
      currency,
      payoutReceived,
      notes,
      createdAt,
      memberCount,
      adminFee,
      frequency,
      reminderEnabled,
      reminderDay,
      reminderTime,
      autoPay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gam3yaEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.monthlyAmount == this.monthlyAmount &&
          other.durationMonths == this.durationMonths &&
          other.startDate == this.startDate &&
          other.monthsPaid == this.monthsPaid &&
          other.turnMonth == this.turnMonth &&
          other.turnMonthSet == this.turnMonthSet &&
          other.accountId == this.accountId &&
          other.currency == this.currency &&
          other.payoutReceived == this.payoutReceived &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.memberCount == this.memberCount &&
          other.adminFee == this.adminFee &&
          other.frequency == this.frequency &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderDay == this.reminderDay &&
          other.reminderTime == this.reminderTime &&
          other.autoPay == this.autoPay);
}

class Gam3yasCompanion extends UpdateCompanion<Gam3yaEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> monthlyAmount;
  final Value<int> durationMonths;
  final Value<String> startDate;
  final Value<int> monthsPaid;
  final Value<int> turnMonth;
  final Value<int> turnMonthSet;
  final Value<String?> accountId;
  final Value<String> currency;
  final Value<int> payoutReceived;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<int> memberCount;
  final Value<double?> adminFee;
  final Value<String> frequency;
  final Value<int> reminderEnabled;
  final Value<int> reminderDay;
  final Value<String> reminderTime;
  final Value<int> autoPay;
  final Value<int> rowid;
  const Gam3yasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.monthlyAmount = const Value.absent(),
    this.durationMonths = const Value.absent(),
    this.startDate = const Value.absent(),
    this.monthsPaid = const Value.absent(),
    this.turnMonth = const Value.absent(),
    this.turnMonthSet = const Value.absent(),
    this.accountId = const Value.absent(),
    this.currency = const Value.absent(),
    this.payoutReceived = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.memberCount = const Value.absent(),
    this.adminFee = const Value.absent(),
    this.frequency = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDay = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.autoPay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  Gam3yasCompanion.insert({
    required String id,
    required String name,
    required double monthlyAmount,
    required int durationMonths,
    required String startDate,
    this.monthsPaid = const Value.absent(),
    this.turnMonth = const Value.absent(),
    this.turnMonthSet = const Value.absent(),
    this.accountId = const Value.absent(),
    this.currency = const Value.absent(),
    this.payoutReceived = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.memberCount = const Value.absent(),
    this.adminFee = const Value.absent(),
    this.frequency = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderDay = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.autoPay = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        monthlyAmount = Value(monthlyAmount),
        durationMonths = Value(durationMonths),
        startDate = Value(startDate),
        createdAt = Value(createdAt);
  static Insertable<Gam3yaEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? monthlyAmount,
    Expression<int>? durationMonths,
    Expression<String>? startDate,
    Expression<int>? monthsPaid,
    Expression<int>? turnMonth,
    Expression<int>? turnMonthSet,
    Expression<String>? accountId,
    Expression<String>? currency,
    Expression<int>? payoutReceived,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? memberCount,
    Expression<double>? adminFee,
    Expression<String>? frequency,
    Expression<int>? reminderEnabled,
    Expression<int>? reminderDay,
    Expression<String>? reminderTime,
    Expression<int>? autoPay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (monthlyAmount != null) 'monthly_amount': monthlyAmount,
      if (durationMonths != null) 'duration_months': durationMonths,
      if (startDate != null) 'start_date': startDate,
      if (monthsPaid != null) 'months_paid': monthsPaid,
      if (turnMonth != null) 'turn_month': turnMonth,
      if (turnMonthSet != null) 'turn_month_set': turnMonthSet,
      if (accountId != null) 'account_id': accountId,
      if (currency != null) 'currency': currency,
      if (payoutReceived != null) 'payout_received': payoutReceived,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (memberCount != null) 'member_count': memberCount,
      if (adminFee != null) 'admin_fee': adminFee,
      if (frequency != null) 'frequency': frequency,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderDay != null) 'reminder_day': reminderDay,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (autoPay != null) 'auto_pay': autoPay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  Gam3yasCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<double>? monthlyAmount,
      Value<int>? durationMonths,
      Value<String>? startDate,
      Value<int>? monthsPaid,
      Value<int>? turnMonth,
      Value<int>? turnMonthSet,
      Value<String?>? accountId,
      Value<String>? currency,
      Value<int>? payoutReceived,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<int>? memberCount,
      Value<double?>? adminFee,
      Value<String>? frequency,
      Value<int>? reminderEnabled,
      Value<int>? reminderDay,
      Value<String>? reminderTime,
      Value<int>? autoPay,
      Value<int>? rowid}) {
    return Gam3yasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      monthlyAmount: monthlyAmount ?? this.monthlyAmount,
      durationMonths: durationMonths ?? this.durationMonths,
      startDate: startDate ?? this.startDate,
      monthsPaid: monthsPaid ?? this.monthsPaid,
      turnMonth: turnMonth ?? this.turnMonth,
      turnMonthSet: turnMonthSet ?? this.turnMonthSet,
      accountId: accountId ?? this.accountId,
      currency: currency ?? this.currency,
      payoutReceived: payoutReceived ?? this.payoutReceived,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      memberCount: memberCount ?? this.memberCount,
      adminFee: adminFee ?? this.adminFee,
      frequency: frequency ?? this.frequency,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDay: reminderDay ?? this.reminderDay,
      reminderTime: reminderTime ?? this.reminderTime,
      autoPay: autoPay ?? this.autoPay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (monthlyAmount.present) {
      map['monthly_amount'] = Variable<double>(monthlyAmount.value);
    }
    if (durationMonths.present) {
      map['duration_months'] = Variable<int>(durationMonths.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (monthsPaid.present) {
      map['months_paid'] = Variable<int>(monthsPaid.value);
    }
    if (turnMonth.present) {
      map['turn_month'] = Variable<int>(turnMonth.value);
    }
    if (turnMonthSet.present) {
      map['turn_month_set'] = Variable<int>(turnMonthSet.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (payoutReceived.present) {
      map['payout_received'] = Variable<int>(payoutReceived.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (memberCount.present) {
      map['member_count'] = Variable<int>(memberCount.value);
    }
    if (adminFee.present) {
      map['admin_fee'] = Variable<double>(adminFee.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<int>(reminderEnabled.value);
    }
    if (reminderDay.present) {
      map['reminder_day'] = Variable<int>(reminderDay.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (autoPay.present) {
      map['auto_pay'] = Variable<int>(autoPay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('Gam3yasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('monthlyAmount: $monthlyAmount, ')
          ..write('durationMonths: $durationMonths, ')
          ..write('startDate: $startDate, ')
          ..write('monthsPaid: $monthsPaid, ')
          ..write('turnMonth: $turnMonth, ')
          ..write('turnMonthSet: $turnMonthSet, ')
          ..write('accountId: $accountId, ')
          ..write('currency: $currency, ')
          ..write('payoutReceived: $payoutReceived, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('memberCount: $memberCount, ')
          ..write('adminFee: $adminFee, ')
          ..write('frequency: $frequency, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderDay: $reminderDay, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('autoPay: $autoPay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $Gam3yaPaymentsTable extends Gam3yaPayments
    with TableInfo<$Gam3yaPaymentsTable, Gam3yaPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $Gam3yaPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _gam3yaIdMeta =
      const VerificationMeta('gam3yaId');
  @override
  late final GeneratedColumn<String> gam3yaId = GeneratedColumn<String>(
      'gam3ya_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthIndexMeta =
      const VerificationMeta('monthIndex');
  @override
  late final GeneratedColumn<int> monthIndex = GeneratedColumn<int>(
      'month_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('EGP'));
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        gam3yaId,
        monthIndex,
        transactionId,
        date,
        amount,
        currency,
        accountId,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gam3ya_payments';
  @override
  VerificationContext validateIntegrity(Insertable<Gam3yaPayment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('gam3ya_id')) {
      context.handle(_gam3yaIdMeta,
          gam3yaId.isAcceptableOrUnknown(data['gam3ya_id']!, _gam3yaIdMeta));
    } else if (isInserting) {
      context.missing(_gam3yaIdMeta);
    }
    if (data.containsKey('month_index')) {
      context.handle(
          _monthIndexMeta,
          monthIndex.isAcceptableOrUnknown(
              data['month_index']!, _monthIndexMeta));
    } else if (isInserting) {
      context.missing(_monthIndexMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gam3yaPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gam3yaPayment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      gam3yaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gam3ya_id'])!,
      monthIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}month_index'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id']),
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $Gam3yaPaymentsTable createAlias(String alias) {
    return $Gam3yaPaymentsTable(attachedDatabase, alias);
  }
}

class Gam3yaPayment extends DataClass implements Insertable<Gam3yaPayment> {
  final String id;
  final String gam3yaId;
  final int monthIndex;
  final String? transactionId;
  final String date;
  final double amount;
  final String currency;
  final String? accountId;
  final String notes;
  final String createdAt;
  const Gam3yaPayment(
      {required this.id,
      required this.gam3yaId,
      required this.monthIndex,
      this.transactionId,
      required this.date,
      required this.amount,
      required this.currency,
      this.accountId,
      required this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['gam3ya_id'] = Variable<String>(gam3yaId);
    map['month_index'] = Variable<int>(monthIndex);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    map['date'] = Variable<String>(date);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  Gam3yaPaymentsCompanion toCompanion(bool nullToAbsent) {
    return Gam3yaPaymentsCompanion(
      id: Value(id),
      gam3yaId: Value(gam3yaId),
      monthIndex: Value(monthIndex),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      date: Value(date),
      amount: Value(amount),
      currency: Value(currency),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      notes: Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Gam3yaPayment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gam3yaPayment(
      id: serializer.fromJson<String>(json['id']),
      gam3yaId: serializer.fromJson<String>(json['gam3yaId']),
      monthIndex: serializer.fromJson<int>(json['monthIndex']),
      transactionId: serializer.fromJson<String?>(json['transactionId']),
      date: serializer.fromJson<String>(json['date']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gam3yaId': serializer.toJson<String>(gam3yaId),
      'monthIndex': serializer.toJson<int>(monthIndex),
      'transactionId': serializer.toJson<String?>(transactionId),
      'date': serializer.toJson<String>(date),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'accountId': serializer.toJson<String?>(accountId),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Gam3yaPayment copyWith(
          {String? id,
          String? gam3yaId,
          int? monthIndex,
          Value<String?> transactionId = const Value.absent(),
          String? date,
          double? amount,
          String? currency,
          Value<String?> accountId = const Value.absent(),
          String? notes,
          String? createdAt}) =>
      Gam3yaPayment(
        id: id ?? this.id,
        gam3yaId: gam3yaId ?? this.gam3yaId,
        monthIndex: monthIndex ?? this.monthIndex,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        accountId: accountId.present ? accountId.value : this.accountId,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  Gam3yaPayment copyWithCompanion(Gam3yaPaymentsCompanion data) {
    return Gam3yaPayment(
      id: data.id.present ? data.id.value : this.id,
      gam3yaId: data.gam3yaId.present ? data.gam3yaId.value : this.gam3yaId,
      monthIndex:
          data.monthIndex.present ? data.monthIndex.value : this.monthIndex,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gam3yaPayment(')
          ..write('id: $id, ')
          ..write('gam3yaId: $gam3yaId, ')
          ..write('monthIndex: $monthIndex, ')
          ..write('transactionId: $transactionId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, gam3yaId, monthIndex, transactionId, date,
      amount, currency, accountId, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gam3yaPayment &&
          other.id == this.id &&
          other.gam3yaId == this.gam3yaId &&
          other.monthIndex == this.monthIndex &&
          other.transactionId == this.transactionId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.accountId == this.accountId &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class Gam3yaPaymentsCompanion extends UpdateCompanion<Gam3yaPayment> {
  final Value<String> id;
  final Value<String> gam3yaId;
  final Value<int> monthIndex;
  final Value<String?> transactionId;
  final Value<String> date;
  final Value<double> amount;
  final Value<String> currency;
  final Value<String?> accountId;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<int> rowid;
  const Gam3yaPaymentsCompanion({
    this.id = const Value.absent(),
    this.gam3yaId = const Value.absent(),
    this.monthIndex = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.accountId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  Gam3yaPaymentsCompanion.insert({
    required String id,
    required String gam3yaId,
    required int monthIndex,
    this.transactionId = const Value.absent(),
    required String date,
    required double amount,
    this.currency = const Value.absent(),
    this.accountId = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        gam3yaId = Value(gam3yaId),
        monthIndex = Value(monthIndex),
        date = Value(date),
        amount = Value(amount),
        createdAt = Value(createdAt);
  static Insertable<Gam3yaPayment> custom({
    Expression<String>? id,
    Expression<String>? gam3yaId,
    Expression<int>? monthIndex,
    Expression<String>? transactionId,
    Expression<String>? date,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<String>? accountId,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gam3yaId != null) 'gam3ya_id': gam3yaId,
      if (monthIndex != null) 'month_index': monthIndex,
      if (transactionId != null) 'transaction_id': transactionId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (accountId != null) 'account_id': accountId,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  Gam3yaPaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? gam3yaId,
      Value<int>? monthIndex,
      Value<String?>? transactionId,
      Value<String>? date,
      Value<double>? amount,
      Value<String>? currency,
      Value<String?>? accountId,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return Gam3yaPaymentsCompanion(
      id: id ?? this.id,
      gam3yaId: gam3yaId ?? this.gam3yaId,
      monthIndex: monthIndex ?? this.monthIndex,
      transactionId: transactionId ?? this.transactionId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      accountId: accountId ?? this.accountId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gam3yaId.present) {
      map['gam3ya_id'] = Variable<String>(gam3yaId.value);
    }
    if (monthIndex.present) {
      map['month_index'] = Variable<int>(monthIndex.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('Gam3yaPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('gam3yaId: $gam3yaId, ')
          ..write('monthIndex: $monthIndex, ')
          ..write('transactionId: $transactionId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LendedPaymentsTable extends LendedPayments
    with TableInfo<$LendedPaymentsTable, LendedPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LendedPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lendedIdMeta =
      const VerificationMeta('lendedId');
  @override
  late final GeneratedColumn<String> lendedId = GeneratedColumn<String>(
      'lended_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noTransactionMeta =
      const VerificationMeta('noTransaction');
  @override
  late final GeneratedColumn<bool> noTransaction = GeneratedColumn<bool>(
      'no_transaction', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("no_transaction" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, lendedId, amount, date, notes, createdAt, accountId, noTransaction];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lended_payments';
  @override
  VerificationContext validateIntegrity(Insertable<LendedPaymentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lended_id')) {
      context.handle(_lendedIdMeta,
          lendedId.isAcceptableOrUnknown(data['lended_id']!, _lendedIdMeta));
    } else if (isInserting) {
      context.missing(_lendedIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('no_transaction')) {
      context.handle(
          _noTransactionMeta,
          noTransaction.isAcceptableOrUnknown(
              data['no_transaction']!, _noTransactionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LendedPaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LendedPaymentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      lendedId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lended_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      noTransaction: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}no_transaction'])!,
    );
  }

  @override
  $LendedPaymentsTable createAlias(String alias) {
    return $LendedPaymentsTable(attachedDatabase, alias);
  }
}

class LendedPaymentRow extends DataClass
    implements Insertable<LendedPaymentRow> {
  final String id;
  final String lendedId;
  final double amount;
  final String date;
  final String notes;
  final String createdAt;
  final String? accountId;
  final bool noTransaction;
  const LendedPaymentRow(
      {required this.id,
      required this.lendedId,
      required this.amount,
      required this.date,
      required this.notes,
      required this.createdAt,
      this.accountId,
      required this.noTransaction});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lended_id'] = Variable<String>(lendedId);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<String>(date);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['no_transaction'] = Variable<bool>(noTransaction);
    return map;
  }

  LendedPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LendedPaymentsCompanion(
      id: Value(id),
      lendedId: Value(lendedId),
      amount: Value(amount),
      date: Value(date),
      notes: Value(notes),
      createdAt: Value(createdAt),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      noTransaction: Value(noTransaction),
    );
  }

  factory LendedPaymentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LendedPaymentRow(
      id: serializer.fromJson<String>(json['id']),
      lendedId: serializer.fromJson<String>(json['lendedId']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<String>(json['date']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      noTransaction: serializer.fromJson<bool>(json['noTransaction']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'lendedId': serializer.toJson<String>(lendedId),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<String>(date),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'accountId': serializer.toJson<String?>(accountId),
      'noTransaction': serializer.toJson<bool>(noTransaction),
    };
  }

  LendedPaymentRow copyWith(
          {String? id,
          String? lendedId,
          double? amount,
          String? date,
          String? notes,
          String? createdAt,
          Value<String?> accountId = const Value.absent(),
          bool? noTransaction}) =>
      LendedPaymentRow(
        id: id ?? this.id,
        lendedId: lendedId ?? this.lendedId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        accountId: accountId.present ? accountId.value : this.accountId,
        noTransaction: noTransaction ?? this.noTransaction,
      );
  LendedPaymentRow copyWithCompanion(LendedPaymentsCompanion data) {
    return LendedPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      lendedId: data.lendedId.present ? data.lendedId.value : this.lendedId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      noTransaction: data.noTransaction.present
          ? data.noTransaction.value
          : this.noTransaction,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LendedPaymentRow(')
          ..write('id: $id, ')
          ..write('lendedId: $lendedId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('accountId: $accountId, ')
          ..write('noTransaction: $noTransaction')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, lendedId, amount, date, notes, createdAt, accountId, noTransaction);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LendedPaymentRow &&
          other.id == this.id &&
          other.lendedId == this.lendedId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.accountId == this.accountId &&
          other.noTransaction == this.noTransaction);
}

class LendedPaymentsCompanion extends UpdateCompanion<LendedPaymentRow> {
  final Value<String> id;
  final Value<String> lendedId;
  final Value<double> amount;
  final Value<String> date;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<String?> accountId;
  final Value<bool> noTransaction;
  final Value<int> rowid;
  const LendedPaymentsCompanion({
    this.id = const Value.absent(),
    this.lendedId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.accountId = const Value.absent(),
    this.noTransaction = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LendedPaymentsCompanion.insert({
    required String id,
    required String lendedId,
    required double amount,
    required String date,
    this.notes = const Value.absent(),
    required String createdAt,
    this.accountId = const Value.absent(),
    this.noTransaction = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        lendedId = Value(lendedId),
        amount = Value(amount),
        date = Value(date),
        createdAt = Value(createdAt);
  static Insertable<LendedPaymentRow> custom({
    Expression<String>? id,
    Expression<String>? lendedId,
    Expression<double>? amount,
    Expression<String>? date,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? accountId,
    Expression<bool>? noTransaction,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lendedId != null) 'lended_id': lendedId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (accountId != null) 'account_id': accountId,
      if (noTransaction != null) 'no_transaction': noTransaction,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LendedPaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? lendedId,
      Value<double>? amount,
      Value<String>? date,
      Value<String>? notes,
      Value<String>? createdAt,
      Value<String?>? accountId,
      Value<bool>? noTransaction,
      Value<int>? rowid}) {
    return LendedPaymentsCompanion(
      id: id ?? this.id,
      lendedId: lendedId ?? this.lendedId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      accountId: accountId ?? this.accountId,
      noTransaction: noTransaction ?? this.noTransaction,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lendedId.present) {
      map['lended_id'] = Variable<String>(lendedId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (noTransaction.present) {
      map['no_transaction'] = Variable<bool>(noTransaction.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LendedPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('lendedId: $lendedId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('accountId: $accountId, ')
          ..write('noTransaction: $noTransaction, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BalanceEditsTable extends BalanceEdits
    with TableInfo<$BalanceEditsTable, BalanceEditEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BalanceEditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _oldBalanceMeta =
      const VerificationMeta('oldBalance');
  @override
  late final GeneratedColumn<double> oldBalance = GeneratedColumn<double>(
      'old_balance', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _newBalanceMeta =
      const VerificationMeta('newBalance');
  @override
  late final GeneratedColumn<double> newBalance = GeneratedColumn<double>(
      'new_balance', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<double> delta = GeneratedColumn<double>(
      'delta', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        accountId,
        oldBalance,
        newBalance,
        delta,
        source,
        transactionId,
        note,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balance_edits';
  @override
  VerificationContext validateIntegrity(Insertable<BalanceEditEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('old_balance')) {
      context.handle(
          _oldBalanceMeta,
          oldBalance.isAcceptableOrUnknown(
              data['old_balance']!, _oldBalanceMeta));
    } else if (isInserting) {
      context.missing(_oldBalanceMeta);
    }
    if (data.containsKey('new_balance')) {
      context.handle(
          _newBalanceMeta,
          newBalance.isAcceptableOrUnknown(
              data['new_balance']!, _newBalanceMeta));
    } else if (isInserting) {
      context.missing(_newBalanceMeta);
    }
    if (data.containsKey('delta')) {
      context.handle(
          _deltaMeta, delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta));
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BalanceEditEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceEditEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      oldBalance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}old_balance'])!,
      newBalance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}new_balance'])!,
      delta: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}delta'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BalanceEditsTable createAlias(String alias) {
    return $BalanceEditsTable(attachedDatabase, alias);
  }
}

class BalanceEditEntry extends DataClass
    implements Insertable<BalanceEditEntry> {
  final String id;
  final String accountId;
  final double oldBalance;
  final double newBalance;
  final double delta;
  final String source;

  /// The entry this edit wrote, when it wrote one. Null for a hand edit
  /// logged before build 123 and for a gold repricing, which moves the value
  /// of the gold but not money he moved, so it writes no row.
  final String? transactionId;
  final String? note;
  final String createdAt;
  const BalanceEditEntry(
      {required this.id,
      required this.accountId,
      required this.oldBalance,
      required this.newBalance,
      required this.delta,
      required this.source,
      this.transactionId,
      this.note,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['old_balance'] = Variable<double>(oldBalance);
    map['new_balance'] = Variable<double>(newBalance);
    map['delta'] = Variable<double>(delta);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  BalanceEditsCompanion toCompanion(bool nullToAbsent) {
    return BalanceEditsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      oldBalance: Value(oldBalance),
      newBalance: Value(newBalance),
      delta: Value(delta),
      source: Value(source),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BalanceEditEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceEditEntry(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      oldBalance: serializer.fromJson<double>(json['oldBalance']),
      newBalance: serializer.fromJson<double>(json['newBalance']),
      delta: serializer.fromJson<double>(json['delta']),
      source: serializer.fromJson<String>(json['source']),
      transactionId: serializer.fromJson<String?>(json['transactionId']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'oldBalance': serializer.toJson<double>(oldBalance),
      'newBalance': serializer.toJson<double>(newBalance),
      'delta': serializer.toJson<double>(delta),
      'source': serializer.toJson<String>(source),
      'transactionId': serializer.toJson<String?>(transactionId),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  BalanceEditEntry copyWith(
          {String? id,
          String? accountId,
          double? oldBalance,
          double? newBalance,
          double? delta,
          String? source,
          Value<String?> transactionId = const Value.absent(),
          Value<String?> note = const Value.absent(),
          String? createdAt}) =>
      BalanceEditEntry(
        id: id ?? this.id,
        accountId: accountId ?? this.accountId,
        oldBalance: oldBalance ?? this.oldBalance,
        newBalance: newBalance ?? this.newBalance,
        delta: delta ?? this.delta,
        source: source ?? this.source,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
      );
  BalanceEditEntry copyWithCompanion(BalanceEditsCompanion data) {
    return BalanceEditEntry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      oldBalance:
          data.oldBalance.present ? data.oldBalance.value : this.oldBalance,
      newBalance:
          data.newBalance.present ? data.newBalance.value : this.newBalance,
      delta: data.delta.present ? data.delta.value : this.delta,
      source: data.source.present ? data.source.value : this.source,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceEditEntry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('oldBalance: $oldBalance, ')
          ..write('newBalance: $newBalance, ')
          ..write('delta: $delta, ')
          ..write('source: $source, ')
          ..write('transactionId: $transactionId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, accountId, oldBalance, newBalance, delta,
      source, transactionId, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceEditEntry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.oldBalance == this.oldBalance &&
          other.newBalance == this.newBalance &&
          other.delta == this.delta &&
          other.source == this.source &&
          other.transactionId == this.transactionId &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BalanceEditsCompanion extends UpdateCompanion<BalanceEditEntry> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<double> oldBalance;
  final Value<double> newBalance;
  final Value<double> delta;
  final Value<String> source;
  final Value<String?> transactionId;
  final Value<String?> note;
  final Value<String> createdAt;
  final Value<int> rowid;
  const BalanceEditsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.oldBalance = const Value.absent(),
    this.newBalance = const Value.absent(),
    this.delta = const Value.absent(),
    this.source = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BalanceEditsCompanion.insert({
    required String id,
    required String accountId,
    required double oldBalance,
    required double newBalance,
    required double delta,
    required String source,
    this.transactionId = const Value.absent(),
    this.note = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        accountId = Value(accountId),
        oldBalance = Value(oldBalance),
        newBalance = Value(newBalance),
        delta = Value(delta),
        source = Value(source),
        createdAt = Value(createdAt);
  static Insertable<BalanceEditEntry> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<double>? oldBalance,
    Expression<double>? newBalance,
    Expression<double>? delta,
    Expression<String>? source,
    Expression<String>? transactionId,
    Expression<String>? note,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (oldBalance != null) 'old_balance': oldBalance,
      if (newBalance != null) 'new_balance': newBalance,
      if (delta != null) 'delta': delta,
      if (source != null) 'source': source,
      if (transactionId != null) 'transaction_id': transactionId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BalanceEditsCompanion copyWith(
      {Value<String>? id,
      Value<String>? accountId,
      Value<double>? oldBalance,
      Value<double>? newBalance,
      Value<double>? delta,
      Value<String>? source,
      Value<String?>? transactionId,
      Value<String?>? note,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return BalanceEditsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      oldBalance: oldBalance ?? this.oldBalance,
      newBalance: newBalance ?? this.newBalance,
      delta: delta ?? this.delta,
      source: source ?? this.source,
      transactionId: transactionId ?? this.transactionId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (oldBalance.present) {
      map['old_balance'] = Variable<double>(oldBalance.value);
    }
    if (newBalance.present) {
      map['new_balance'] = Variable<double>(newBalance.value);
    }
    if (delta.present) {
      map['delta'] = Variable<double>(delta.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceEditsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('oldBalance: $oldBalance, ')
          ..write('newBalance: $newBalance, ')
          ..write('delta: $delta, ')
          ..write('source: $source, ')
          ..write('transactionId: $transactionId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillSharesTable extends BillShares
    with TableInfo<$BillSharesTable, BillShareEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillSharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _personIdMeta =
      const VerificationMeta('personId');
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
      'person_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('share'));
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _settledTransactionIdMeta =
      const VerificationMeta('settledTransactionId');
  @override
  late final GeneratedColumn<String> settledTransactionId =
      GeneratedColumn<String>('settled_transaction_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lendedIdMeta =
      const VerificationMeta('lendedId');
  @override
  late final GeneratedColumn<String> lendedId = GeneratedColumn<String>(
      'lended_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        transactionId,
        personId,
        name,
        amount,
        kind,
        accountId,
        settledTransactionId,
        lendedId,
        dueDate,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_shares';
  @override
  VerificationContext validateIntegrity(Insertable<BillShareEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(_personIdMeta,
          personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('settled_transaction_id')) {
      context.handle(
          _settledTransactionIdMeta,
          settledTransactionId.isAcceptableOrUnknown(
              data['settled_transaction_id']!, _settledTransactionIdMeta));
    }
    if (data.containsKey('lended_id')) {
      context.handle(_lendedIdMeta,
          lendedId.isAcceptableOrUnknown(data['lended_id']!, _lendedIdMeta));
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillShareEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillShareEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      personId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}person_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      settledTransactionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}settled_transaction_id']),
      lendedId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lended_id']),
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BillSharesTable createAlias(String alias) {
    return $BillSharesTable(attachedDatabase, alias);
  }
}

class BillShareEntry extends DataClass implements Insertable<BillShareEntry> {
  final String id;
  final String transactionId;
  final String? personId;
  final String name;
  final double amount;
  final String kind;
  final String? accountId;
  final String? settledTransactionId;
  final String? lendedId;
  final String? dueDate;
  final String createdAt;
  const BillShareEntry(
      {required this.id,
      required this.transactionId,
      this.personId,
      required this.name,
      required this.amount,
      required this.kind,
      this.accountId,
      this.settledTransactionId,
      this.lendedId,
      this.dueDate,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || settledTransactionId != null) {
      map['settled_transaction_id'] = Variable<String>(settledTransactionId);
    }
    if (!nullToAbsent || lendedId != null) {
      map['lended_id'] = Variable<String>(lendedId);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  BillSharesCompanion toCompanion(bool nullToAbsent) {
    return BillSharesCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      personId: personId == null && nullToAbsent
          ? const Value.absent()
          : Value(personId),
      name: Value(name),
      amount: Value(amount),
      kind: Value(kind),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      settledTransactionId: settledTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(settledTransactionId),
      lendedId: lendedId == null && nullToAbsent
          ? const Value.absent()
          : Value(lendedId),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      createdAt: Value(createdAt),
    );
  }

  factory BillShareEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillShareEntry(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      personId: serializer.fromJson<String?>(json['personId']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      kind: serializer.fromJson<String>(json['kind']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      settledTransactionId:
          serializer.fromJson<String?>(json['settledTransactionId']),
      lendedId: serializer.fromJson<String?>(json['lendedId']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transactionId': serializer.toJson<String>(transactionId),
      'personId': serializer.toJson<String?>(personId),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'kind': serializer.toJson<String>(kind),
      'accountId': serializer.toJson<String?>(accountId),
      'settledTransactionId': serializer.toJson<String?>(settledTransactionId),
      'lendedId': serializer.toJson<String?>(lendedId),
      'dueDate': serializer.toJson<String?>(dueDate),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  BillShareEntry copyWith(
          {String? id,
          String? transactionId,
          Value<String?> personId = const Value.absent(),
          String? name,
          double? amount,
          String? kind,
          Value<String?> accountId = const Value.absent(),
          Value<String?> settledTransactionId = const Value.absent(),
          Value<String?> lendedId = const Value.absent(),
          Value<String?> dueDate = const Value.absent(),
          String? createdAt}) =>
      BillShareEntry(
        id: id ?? this.id,
        transactionId: transactionId ?? this.transactionId,
        personId: personId.present ? personId.value : this.personId,
        name: name ?? this.name,
        amount: amount ?? this.amount,
        kind: kind ?? this.kind,
        accountId: accountId.present ? accountId.value : this.accountId,
        settledTransactionId: settledTransactionId.present
            ? settledTransactionId.value
            : this.settledTransactionId,
        lendedId: lendedId.present ? lendedId.value : this.lendedId,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        createdAt: createdAt ?? this.createdAt,
      );
  BillShareEntry copyWithCompanion(BillSharesCompanion data) {
    return BillShareEntry(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      personId: data.personId.present ? data.personId.value : this.personId,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      kind: data.kind.present ? data.kind.value : this.kind,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      settledTransactionId: data.settledTransactionId.present
          ? data.settledTransactionId.value
          : this.settledTransactionId,
      lendedId: data.lendedId.present ? data.lendedId.value : this.lendedId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillShareEntry(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('accountId: $accountId, ')
          ..write('settledTransactionId: $settledTransactionId, ')
          ..write('lendedId: $lendedId, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, personId, name, amount,
      kind, accountId, settledTransactionId, lendedId, dueDate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillShareEntry &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.personId == this.personId &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.kind == this.kind &&
          other.accountId == this.accountId &&
          other.settledTransactionId == this.settledTransactionId &&
          other.lendedId == this.lendedId &&
          other.dueDate == this.dueDate &&
          other.createdAt == this.createdAt);
}

class BillSharesCompanion extends UpdateCompanion<BillShareEntry> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String?> personId;
  final Value<String> name;
  final Value<double> amount;
  final Value<String> kind;
  final Value<String?> accountId;
  final Value<String?> settledTransactionId;
  final Value<String?> lendedId;
  final Value<String?> dueDate;
  final Value<String> createdAt;
  final Value<int> rowid;
  const BillSharesCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.personId = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.kind = const Value.absent(),
    this.accountId = const Value.absent(),
    this.settledTransactionId = const Value.absent(),
    this.lendedId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillSharesCompanion.insert({
    required String id,
    required String transactionId,
    this.personId = const Value.absent(),
    this.name = const Value.absent(),
    required double amount,
    this.kind = const Value.absent(),
    this.accountId = const Value.absent(),
    this.settledTransactionId = const Value.absent(),
    this.lendedId = const Value.absent(),
    this.dueDate = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        transactionId = Value(transactionId),
        amount = Value(amount),
        createdAt = Value(createdAt);
  static Insertable<BillShareEntry> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? personId,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? kind,
    Expression<String>? accountId,
    Expression<String>? settledTransactionId,
    Expression<String>? lendedId,
    Expression<String>? dueDate,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (personId != null) 'person_id': personId,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (kind != null) 'kind': kind,
      if (accountId != null) 'account_id': accountId,
      if (settledTransactionId != null)
        'settled_transaction_id': settledTransactionId,
      if (lendedId != null) 'lended_id': lendedId,
      if (dueDate != null) 'due_date': dueDate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillSharesCompanion copyWith(
      {Value<String>? id,
      Value<String>? transactionId,
      Value<String?>? personId,
      Value<String>? name,
      Value<double>? amount,
      Value<String>? kind,
      Value<String?>? accountId,
      Value<String?>? settledTransactionId,
      Value<String?>? lendedId,
      Value<String?>? dueDate,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return BillSharesCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      personId: personId ?? this.personId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      kind: kind ?? this.kind,
      accountId: accountId ?? this.accountId,
      settledTransactionId: settledTransactionId ?? this.settledTransactionId,
      lendedId: lendedId ?? this.lendedId,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (settledTransactionId.present) {
      map['settled_transaction_id'] =
          Variable<String>(settledTransactionId.value);
    }
    if (lendedId.present) {
      map['lended_id'] = Variable<String>(lendedId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillSharesCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('accountId: $accountId, ')
          ..write('settledTransactionId: $settledTransactionId, ')
          ..write('lendedId: $lendedId, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogTable extends ActivityLog
    with TableInfo<$ActivityLogTable, ActivityLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
      'at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _objectIdMeta =
      const VerificationMeta('objectId');
  @override
  late final GeneratedColumn<String> objectId = GeneratedColumn<String>(
      'object_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
      'detail', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, at, action, kind, objectId, label, detail];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_log';
  @override
  VerificationContext validateIntegrity(Insertable<ActivityLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('object_id')) {
      context.handle(_objectIdMeta,
          objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta,
          detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLogEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}at'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      objectId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}object_id']),
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      detail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail'])!,
    );
  }

  @override
  $ActivityLogTable createAlias(String alias) {
    return $ActivityLogTable(attachedDatabase, alias);
  }
}

class ActivityLogEntry extends DataClass
    implements Insertable<ActivityLogEntry> {
  final String id;
  final String at;
  final String action;
  final String kind;
  final String? objectId;
  final String label;
  final String detail;
  const ActivityLogEntry(
      {required this.id,
      required this.at,
      required this.action,
      required this.kind,
      this.objectId,
      required this.label,
      required this.detail});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<String>(at);
    map['action'] = Variable<String>(action);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || objectId != null) {
      map['object_id'] = Variable<String>(objectId);
    }
    map['label'] = Variable<String>(label);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  ActivityLogCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogCompanion(
      id: Value(id),
      at: Value(at),
      action: Value(action),
      kind: Value(kind),
      objectId: objectId == null && nullToAbsent
          ? const Value.absent()
          : Value(objectId),
      label: Value(label),
      detail: Value(detail),
    );
  }

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLogEntry(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<String>(json['at']),
      action: serializer.fromJson<String>(json['action']),
      kind: serializer.fromJson<String>(json['kind']),
      objectId: serializer.fromJson<String?>(json['objectId']),
      label: serializer.fromJson<String>(json['label']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<String>(at),
      'action': serializer.toJson<String>(action),
      'kind': serializer.toJson<String>(kind),
      'objectId': serializer.toJson<String?>(objectId),
      'label': serializer.toJson<String>(label),
      'detail': serializer.toJson<String>(detail),
    };
  }

  ActivityLogEntry copyWith(
          {String? id,
          String? at,
          String? action,
          String? kind,
          Value<String?> objectId = const Value.absent(),
          String? label,
          String? detail}) =>
      ActivityLogEntry(
        id: id ?? this.id,
        at: at ?? this.at,
        action: action ?? this.action,
        kind: kind ?? this.kind,
        objectId: objectId.present ? objectId.value : this.objectId,
        label: label ?? this.label,
        detail: detail ?? this.detail,
      );
  ActivityLogEntry copyWithCompanion(ActivityLogCompanion data) {
    return ActivityLogEntry(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      kind: data.kind.present ? data.kind.value : this.kind,
      objectId: data.objectId.present ? data.objectId.value : this.objectId,
      label: data.label.present ? data.label.value : this.label,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogEntry(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('kind: $kind, ')
          ..write('objectId: $objectId, ')
          ..write('label: $label, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, action, kind, objectId, label, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLogEntry &&
          other.id == this.id &&
          other.at == this.at &&
          other.action == this.action &&
          other.kind == this.kind &&
          other.objectId == this.objectId &&
          other.label == this.label &&
          other.detail == this.detail);
}

class ActivityLogCompanion extends UpdateCompanion<ActivityLogEntry> {
  final Value<String> id;
  final Value<String> at;
  final Value<String> action;
  final Value<String> kind;
  final Value<String?> objectId;
  final Value<String> label;
  final Value<String> detail;
  final Value<int> rowid;
  const ActivityLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.kind = const Value.absent(),
    this.objectId = const Value.absent(),
    this.label = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityLogCompanion.insert({
    required String id,
    required String at,
    required String action,
    required String kind,
    this.objectId = const Value.absent(),
    required String label,
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        at = Value(at),
        action = Value(action),
        kind = Value(kind),
        label = Value(label);
  static Insertable<ActivityLogEntry> custom({
    Expression<String>? id,
    Expression<String>? at,
    Expression<String>? action,
    Expression<String>? kind,
    Expression<String>? objectId,
    Expression<String>? label,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (kind != null) 'kind': kind,
      if (objectId != null) 'object_id': objectId,
      if (label != null) 'label': label,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityLogCompanion copyWith(
      {Value<String>? id,
      Value<String>? at,
      Value<String>? action,
      Value<String>? kind,
      Value<String?>? objectId,
      Value<String>? label,
      Value<String>? detail,
      Value<int>? rowid}) {
    return ActivityLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      action: action ?? this.action,
      kind: kind ?? this.kind,
      objectId: objectId ?? this.objectId,
      label: label ?? this.label,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (objectId.present) {
      map['object_id'] = Variable<String>(objectId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('kind: $kind, ')
          ..write('objectId: $objectId, ')
          ..write('label: $label, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankMessagesTable extends BankMessages
    with TableInfo<$BankMessagesTable, BankMessageEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
      'sender', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _receivedAtMeta =
      const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<String> receivedAt = GeneratedColumn<String>(
      'received_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _storedAtMeta =
      const VerificationMeta('storedAt');
  @override
  late final GeneratedColumn<String> storedAt = GeneratedColumn<String>(
      'stored_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _parseJsonMeta =
      const VerificationMeta('parseJson');
  @override
  late final GeneratedColumn<String> parseJson = GeneratedColumn<String>(
      'parse_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _transactionIdMeta =
      const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
      'transaction_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _decidedAtMeta =
      const VerificationMeta('decidedAt');
  @override
  late final GeneratedColumn<String> decidedAt = GeneratedColumn<String>(
      'decided_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sender,
        body,
        receivedAt,
        storedAt,
        state,
        parseJson,
        transactionId,
        decidedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_messages';
  @override
  VerificationContext validateIntegrity(Insertable<BankMessageEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(_senderMeta,
          sender.isAcceptableOrUnknown(data['sender']!, _senderMeta));
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
          _receivedAtMeta,
          receivedAt.isAcceptableOrUnknown(
              data['received_at']!, _receivedAtMeta));
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('stored_at')) {
      context.handle(_storedAtMeta,
          storedAt.isAcceptableOrUnknown(data['stored_at']!, _storedAtMeta));
    } else if (isInserting) {
      context.missing(_storedAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('parse_json')) {
      context.handle(_parseJsonMeta,
          parseJson.isAcceptableOrUnknown(data['parse_json']!, _parseJsonMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
          _transactionIdMeta,
          transactionId.isAcceptableOrUnknown(
              data['transaction_id']!, _transactionIdMeta));
    }
    if (data.containsKey('decided_at')) {
      context.handle(_decidedAtMeta,
          decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankMessageEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankMessageEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      receivedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}received_at'])!,
      storedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stored_at'])!,
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      parseJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parse_json']),
      transactionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}transaction_id']),
      decidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}decided_at']),
    );
  }

  @override
  $BankMessagesTable createAlias(String alias) {
    return $BankMessagesTable(attachedDatabase, alias);
  }
}

class BankMessageEntry extends DataClass
    implements Insertable<BankMessageEntry> {
  /// The phone's own id for the message, or a digest of (sender, time, text)
  /// when the phone had none. The primary key, so one message is one row
  /// however often the inbox is read.
  final String id;
  final String sender;
  final String body;

  /// When the phone received it, and when this app first stored it.
  final String receivedAt;
  final String storedAt;

  /// 'pending' until he decides, then 'accepted' or 'rejected'.
  final String state;

  /// The parse, as JSON: kind, amount, currency, last4, merchant, date and the
  /// statement figures. Null when the reader understood nothing.
  final String? parseJson;

  /// The entry acceptance wrote, when it wrote one. Null on a rejected
  /// message and on one whose kind writes nothing.
  final String? transactionId;
  final String? decidedAt;
  const BankMessageEntry(
      {required this.id,
      required this.sender,
      required this.body,
      required this.receivedAt,
      required this.storedAt,
      required this.state,
      this.parseJson,
      this.transactionId,
      this.decidedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender'] = Variable<String>(sender);
    map['body'] = Variable<String>(body);
    map['received_at'] = Variable<String>(receivedAt);
    map['stored_at'] = Variable<String>(storedAt);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || parseJson != null) {
      map['parse_json'] = Variable<String>(parseJson);
    }
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<String>(decidedAt);
    }
    return map;
  }

  BankMessagesCompanion toCompanion(bool nullToAbsent) {
    return BankMessagesCompanion(
      id: Value(id),
      sender: Value(sender),
      body: Value(body),
      receivedAt: Value(receivedAt),
      storedAt: Value(storedAt),
      state: Value(state),
      parseJson: parseJson == null && nullToAbsent
          ? const Value.absent()
          : Value(parseJson),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
    );
  }

  factory BankMessageEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankMessageEntry(
      id: serializer.fromJson<String>(json['id']),
      sender: serializer.fromJson<String>(json['sender']),
      body: serializer.fromJson<String>(json['body']),
      receivedAt: serializer.fromJson<String>(json['receivedAt']),
      storedAt: serializer.fromJson<String>(json['storedAt']),
      state: serializer.fromJson<String>(json['state']),
      parseJson: serializer.fromJson<String?>(json['parseJson']),
      transactionId: serializer.fromJson<String?>(json['transactionId']),
      decidedAt: serializer.fromJson<String?>(json['decidedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sender': serializer.toJson<String>(sender),
      'body': serializer.toJson<String>(body),
      'receivedAt': serializer.toJson<String>(receivedAt),
      'storedAt': serializer.toJson<String>(storedAt),
      'state': serializer.toJson<String>(state),
      'parseJson': serializer.toJson<String?>(parseJson),
      'transactionId': serializer.toJson<String?>(transactionId),
      'decidedAt': serializer.toJson<String?>(decidedAt),
    };
  }

  BankMessageEntry copyWith(
          {String? id,
          String? sender,
          String? body,
          String? receivedAt,
          String? storedAt,
          String? state,
          Value<String?> parseJson = const Value.absent(),
          Value<String?> transactionId = const Value.absent(),
          Value<String?> decidedAt = const Value.absent()}) =>
      BankMessageEntry(
        id: id ?? this.id,
        sender: sender ?? this.sender,
        body: body ?? this.body,
        receivedAt: receivedAt ?? this.receivedAt,
        storedAt: storedAt ?? this.storedAt,
        state: state ?? this.state,
        parseJson: parseJson.present ? parseJson.value : this.parseJson,
        transactionId:
            transactionId.present ? transactionId.value : this.transactionId,
        decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
      );
  BankMessageEntry copyWithCompanion(BankMessagesCompanion data) {
    return BankMessageEntry(
      id: data.id.present ? data.id.value : this.id,
      sender: data.sender.present ? data.sender.value : this.sender,
      body: data.body.present ? data.body.value : this.body,
      receivedAt:
          data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
      storedAt: data.storedAt.present ? data.storedAt.value : this.storedAt,
      state: data.state.present ? data.state.value : this.state,
      parseJson: data.parseJson.present ? data.parseJson.value : this.parseJson,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankMessageEntry(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('storedAt: $storedAt, ')
          ..write('state: $state, ')
          ..write('parseJson: $parseJson, ')
          ..write('transactionId: $transactionId, ')
          ..write('decidedAt: $decidedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sender, body, receivedAt, storedAt, state,
      parseJson, transactionId, decidedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankMessageEntry &&
          other.id == this.id &&
          other.sender == this.sender &&
          other.body == this.body &&
          other.receivedAt == this.receivedAt &&
          other.storedAt == this.storedAt &&
          other.state == this.state &&
          other.parseJson == this.parseJson &&
          other.transactionId == this.transactionId &&
          other.decidedAt == this.decidedAt);
}

class BankMessagesCompanion extends UpdateCompanion<BankMessageEntry> {
  final Value<String> id;
  final Value<String> sender;
  final Value<String> body;
  final Value<String> receivedAt;
  final Value<String> storedAt;
  final Value<String> state;
  final Value<String?> parseJson;
  final Value<String?> transactionId;
  final Value<String?> decidedAt;
  final Value<int> rowid;
  const BankMessagesCompanion({
    this.id = const Value.absent(),
    this.sender = const Value.absent(),
    this.body = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.storedAt = const Value.absent(),
    this.state = const Value.absent(),
    this.parseJson = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankMessagesCompanion.insert({
    required String id,
    required String sender,
    required String body,
    required String receivedAt,
    required String storedAt,
    this.state = const Value.absent(),
    this.parseJson = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        sender = Value(sender),
        body = Value(body),
        receivedAt = Value(receivedAt),
        storedAt = Value(storedAt);
  static Insertable<BankMessageEntry> custom({
    Expression<String>? id,
    Expression<String>? sender,
    Expression<String>? body,
    Expression<String>? receivedAt,
    Expression<String>? storedAt,
    Expression<String>? state,
    Expression<String>? parseJson,
    Expression<String>? transactionId,
    Expression<String>? decidedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sender != null) 'sender': sender,
      if (body != null) 'body': body,
      if (receivedAt != null) 'received_at': receivedAt,
      if (storedAt != null) 'stored_at': storedAt,
      if (state != null) 'state': state,
      if (parseJson != null) 'parse_json': parseJson,
      if (transactionId != null) 'transaction_id': transactionId,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankMessagesCompanion copyWith(
      {Value<String>? id,
      Value<String>? sender,
      Value<String>? body,
      Value<String>? receivedAt,
      Value<String>? storedAt,
      Value<String>? state,
      Value<String?>? parseJson,
      Value<String?>? transactionId,
      Value<String?>? decidedAt,
      Value<int>? rowid}) {
    return BankMessagesCompanion(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      receivedAt: receivedAt ?? this.receivedAt,
      storedAt: storedAt ?? this.storedAt,
      state: state ?? this.state,
      parseJson: parseJson ?? this.parseJson,
      transactionId: transactionId ?? this.transactionId,
      decidedAt: decidedAt ?? this.decidedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<String>(receivedAt.value);
    }
    if (storedAt.present) {
      map['stored_at'] = Variable<String>(storedAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (parseJson.present) {
      map['parse_json'] = Variable<String>(parseJson.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<String>(decidedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('storedAt: $storedAt, ')
          ..write('state: $state, ')
          ..write('parseJson: $parseJson, ')
          ..write('transactionId: $transactionId, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $RecurringPaymentsTable recurringPayments =
      $RecurringPaymentsTable(this);
  late final $WishlistTable wishlist = $WishlistTable(this);
  late final $AssetItemsTable assetItems = $AssetItemsTable(this);
  late final $NetWorthSnapshotsTable netWorthSnapshots =
      $NetWorthSnapshotsTable(this);
  late final $LendedPeopleTable lendedPeople = $LendedPeopleTable(this);
  late final $TrashItemsTable trashItems = $TrashItemsTable(this);
  late final $LendedMoneyTableTable lendedMoneyTable =
      $LendedMoneyTableTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $RecurringHistoryTable recurringHistory =
      $RecurringHistoryTable(this);
  late final $SavingsGoalsTable savingsGoals = $SavingsGoalsTable(this);
  late final $SavingsContributionsTable savingsContributions =
      $SavingsContributionsTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $LoanPaymentsTable loanPayments = $LoanPaymentsTable(this);
  late final $TransactionPresetsTable transactionPresets =
      $TransactionPresetsTable(this);
  late final $TransactionSplitsTable transactionSplits =
      $TransactionSplitsTable(this);
  late final $TransactionAccountSplitsTable transactionAccountSplits =
      $TransactionAccountSplitsTable(this);
  late final $CertificatesTable certificates = $CertificatesTable(this);
  late final $Gam3yasTable gam3yas = $Gam3yasTable(this);
  late final $Gam3yaPaymentsTable gam3yaPayments = $Gam3yaPaymentsTable(this);
  late final $LendedPaymentsTable lendedPayments = $LendedPaymentsTable(this);
  late final $BalanceEditsTable balanceEdits = $BalanceEditsTable(this);
  late final $BillSharesTable billShares = $BillSharesTable(this);
  late final $ActivityLogTable activityLog = $ActivityLogTable(this);
  late final $BankMessagesTable bankMessages = $BankMessagesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        accounts,
        categories,
        transactions,
        recurringPayments,
        wishlist,
        assetItems,
        netWorthSnapshots,
        lendedPeople,
        trashItems,
        lendedMoneyTable,
        assets,
        budgets,
        recurringHistory,
        savingsGoals,
        savingsContributions,
        loans,
        loanPayments,
        transactionPresets,
        transactionSplits,
        transactionAccountSplits,
        certificates,
        gam3yas,
        gam3yaPayments,
        lendedPayments,
        balanceEdits,
        billShares,
        activityLog,
        bankMessages
      ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String name,
  required String type,
  required double balance,
  Value<String> currency,
  required int colorValue,
  Value<int> excludeFromTotal,
  required String createdAt,
  Value<int?> goldKarat,
  Value<double?> goldGrams,
  Value<String?> cardHolderName,
  Value<String?> cardNumberLast4,
  Value<String?> cardExpiry,
  Value<int?> statementDay,
  Value<int?> dueDay,
  Value<double?> creditLimit,
  Value<double?> minPaymentAmount,
  Value<double?> minPaymentPercent,
  Value<int> creditReminderEnabled,
  Value<String?> creditReminderTime,
  Value<int?> creditEarlyReminderEnabled,
  Value<String?> linkedAccountId,
  Value<int?> orderIndex,
  Value<int> excludeFromBankTotal,
  Value<int> setAside,
  Value<int> dontLinkToCard,
  Value<String?> walletPhone,
  Value<double?> savingsTarget,
  Value<double?> savingsYield,
  Value<String?> savingsLockUntil,
  Value<double?> statementAmount,
  Value<String?> statementAmountDate,
  Value<String?> statementAmountSource,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<double> balance,
  Value<String> currency,
  Value<int> colorValue,
  Value<int> excludeFromTotal,
  Value<String> createdAt,
  Value<int?> goldKarat,
  Value<double?> goldGrams,
  Value<String?> cardHolderName,
  Value<String?> cardNumberLast4,
  Value<String?> cardExpiry,
  Value<int?> statementDay,
  Value<int?> dueDay,
  Value<double?> creditLimit,
  Value<double?> minPaymentAmount,
  Value<double?> minPaymentPercent,
  Value<int> creditReminderEnabled,
  Value<String?> creditReminderTime,
  Value<int?> creditEarlyReminderEnabled,
  Value<String?> linkedAccountId,
  Value<int?> orderIndex,
  Value<int> excludeFromBankTotal,
  Value<int> setAside,
  Value<int> dontLinkToCard,
  Value<String?> walletPhone,
  Value<double?> savingsTarget,
  Value<double?> savingsYield,
  Value<String?> savingsLockUntil,
  Value<double?> statementAmount,
  Value<String?> statementAmountDate,
  Value<String?> statementAmountSource,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get balance => $composableBuilder(
      column: $table.balance, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get goldKarat => $composableBuilder(
      column: $table.goldKarat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get goldGrams => $composableBuilder(
      column: $table.goldGrams, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardHolderName => $composableBuilder(
      column: $table.cardHolderName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardNumberLast4 => $composableBuilder(
      column: $table.cardNumberLast4,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardExpiry => $composableBuilder(
      column: $table.cardExpiry, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get statementDay => $composableBuilder(
      column: $table.statementDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dueDay => $composableBuilder(
      column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minPaymentAmount => $composableBuilder(
      column: $table.minPaymentAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minPaymentPercent => $composableBuilder(
      column: $table.minPaymentPercent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creditReminderEnabled => $composableBuilder(
      column: $table.creditReminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get creditReminderTime => $composableBuilder(
      column: $table.creditReminderTime,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creditEarlyReminderEnabled => $composableBuilder(
      column: $table.creditEarlyReminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get excludeFromBankTotal => $composableBuilder(
      column: $table.excludeFromBankTotal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get setAside => $composableBuilder(
      column: $table.setAside, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dontLinkToCard => $composableBuilder(
      column: $table.dontLinkToCard,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get walletPhone => $composableBuilder(
      column: $table.walletPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get savingsTarget => $composableBuilder(
      column: $table.savingsTarget, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get savingsYield => $composableBuilder(
      column: $table.savingsYield, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get savingsLockUntil => $composableBuilder(
      column: $table.savingsLockUntil,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get statementAmount => $composableBuilder(
      column: $table.statementAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statementAmountDate => $composableBuilder(
      column: $table.statementAmountDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statementAmountSource => $composableBuilder(
      column: $table.statementAmountSource,
      builder: (column) => ColumnFilters(column));
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get balance => $composableBuilder(
      column: $table.balance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get goldKarat => $composableBuilder(
      column: $table.goldKarat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get goldGrams => $composableBuilder(
      column: $table.goldGrams, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardHolderName => $composableBuilder(
      column: $table.cardHolderName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardNumberLast4 => $composableBuilder(
      column: $table.cardNumberLast4,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardExpiry => $composableBuilder(
      column: $table.cardExpiry, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get statementDay => $composableBuilder(
      column: $table.statementDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueDay => $composableBuilder(
      column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minPaymentAmount => $composableBuilder(
      column: $table.minPaymentAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minPaymentPercent => $composableBuilder(
      column: $table.minPaymentPercent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creditReminderEnabled => $composableBuilder(
      column: $table.creditReminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get creditReminderTime => $composableBuilder(
      column: $table.creditReminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creditEarlyReminderEnabled => $composableBuilder(
      column: $table.creditEarlyReminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get excludeFromBankTotal => $composableBuilder(
      column: $table.excludeFromBankTotal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get setAside => $composableBuilder(
      column: $table.setAside, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dontLinkToCard => $composableBuilder(
      column: $table.dontLinkToCard,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get walletPhone => $composableBuilder(
      column: $table.walletPhone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get savingsTarget => $composableBuilder(
      column: $table.savingsTarget,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get savingsYield => $composableBuilder(
      column: $table.savingsYield,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get savingsLockUntil => $composableBuilder(
      column: $table.savingsLockUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get statementAmount => $composableBuilder(
      column: $table.statementAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statementAmountDate => $composableBuilder(
      column: $table.statementAmountDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statementAmountSource => $composableBuilder(
      column: $table.statementAmountSource,
      builder: (column) => ColumnOrderings(column));
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<int> get excludeFromTotal => $composableBuilder(
      column: $table.excludeFromTotal, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get goldKarat =>
      $composableBuilder(column: $table.goldKarat, builder: (column) => column);

  GeneratedColumn<double> get goldGrams =>
      $composableBuilder(column: $table.goldGrams, builder: (column) => column);

  GeneratedColumn<String> get cardHolderName => $composableBuilder(
      column: $table.cardHolderName, builder: (column) => column);

  GeneratedColumn<String> get cardNumberLast4 => $composableBuilder(
      column: $table.cardNumberLast4, builder: (column) => column);

  GeneratedColumn<String> get cardExpiry => $composableBuilder(
      column: $table.cardExpiry, builder: (column) => column);

  GeneratedColumn<int> get statementDay => $composableBuilder(
      column: $table.statementDay, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<double> get minPaymentAmount => $composableBuilder(
      column: $table.minPaymentAmount, builder: (column) => column);

  GeneratedColumn<double> get minPaymentPercent => $composableBuilder(
      column: $table.minPaymentPercent, builder: (column) => column);

  GeneratedColumn<int> get creditReminderEnabled => $composableBuilder(
      column: $table.creditReminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get creditReminderTime => $composableBuilder(
      column: $table.creditReminderTime, builder: (column) => column);

  GeneratedColumn<int> get creditEarlyReminderEnabled => $composableBuilder(
      column: $table.creditEarlyReminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get linkedAccountId => $composableBuilder(
      column: $table.linkedAccountId, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => column);

  GeneratedColumn<int> get excludeFromBankTotal => $composableBuilder(
      column: $table.excludeFromBankTotal, builder: (column) => column);

  GeneratedColumn<int> get setAside =>
      $composableBuilder(column: $table.setAside, builder: (column) => column);

  GeneratedColumn<int> get dontLinkToCard => $composableBuilder(
      column: $table.dontLinkToCard, builder: (column) => column);

  GeneratedColumn<String> get walletPhone => $composableBuilder(
      column: $table.walletPhone, builder: (column) => column);

  GeneratedColumn<double> get savingsTarget => $composableBuilder(
      column: $table.savingsTarget, builder: (column) => column);

  GeneratedColumn<double> get savingsYield => $composableBuilder(
      column: $table.savingsYield, builder: (column) => column);

  GeneratedColumn<String> get savingsLockUntil => $composableBuilder(
      column: $table.savingsLockUntil, builder: (column) => column);

  GeneratedColumn<double> get statementAmount => $composableBuilder(
      column: $table.statementAmount, builder: (column) => column);

  GeneratedColumn<String> get statementAmountDate => $composableBuilder(
      column: $table.statementAmountDate, builder: (column) => column);

  GeneratedColumn<String> get statementAmountSource => $composableBuilder(
      column: $table.statementAmountSource, builder: (column) => column);
}

class $$AccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AccountsTable,
    AccountEntry,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (AccountEntry, BaseReferences<_$AppDatabase, $AccountsTable, AccountEntry>),
    AccountEntry,
    PrefetchHooks Function()> {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> balance = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<int> excludeFromTotal = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int?> goldKarat = const Value.absent(),
            Value<double?> goldGrams = const Value.absent(),
            Value<String?> cardHolderName = const Value.absent(),
            Value<String?> cardNumberLast4 = const Value.absent(),
            Value<String?> cardExpiry = const Value.absent(),
            Value<int?> statementDay = const Value.absent(),
            Value<int?> dueDay = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<double?> minPaymentAmount = const Value.absent(),
            Value<double?> minPaymentPercent = const Value.absent(),
            Value<int> creditReminderEnabled = const Value.absent(),
            Value<String?> creditReminderTime = const Value.absent(),
            Value<int?> creditEarlyReminderEnabled = const Value.absent(),
            Value<String?> linkedAccountId = const Value.absent(),
            Value<int?> orderIndex = const Value.absent(),
            Value<int> excludeFromBankTotal = const Value.absent(),
            Value<int> setAside = const Value.absent(),
            Value<int> dontLinkToCard = const Value.absent(),
            Value<String?> walletPhone = const Value.absent(),
            Value<double?> savingsTarget = const Value.absent(),
            Value<double?> savingsYield = const Value.absent(),
            Value<String?> savingsLockUntil = const Value.absent(),
            Value<double?> statementAmount = const Value.absent(),
            Value<String?> statementAmountDate = const Value.absent(),
            Value<String?> statementAmountSource = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AccountsCompanion(
            id: id,
            name: name,
            type: type,
            balance: balance,
            currency: currency,
            colorValue: colorValue,
            excludeFromTotal: excludeFromTotal,
            createdAt: createdAt,
            goldKarat: goldKarat,
            goldGrams: goldGrams,
            cardHolderName: cardHolderName,
            cardNumberLast4: cardNumberLast4,
            cardExpiry: cardExpiry,
            statementDay: statementDay,
            dueDay: dueDay,
            creditLimit: creditLimit,
            minPaymentAmount: minPaymentAmount,
            minPaymentPercent: minPaymentPercent,
            creditReminderEnabled: creditReminderEnabled,
            creditReminderTime: creditReminderTime,
            creditEarlyReminderEnabled: creditEarlyReminderEnabled,
            linkedAccountId: linkedAccountId,
            orderIndex: orderIndex,
            excludeFromBankTotal: excludeFromBankTotal,
            setAside: setAside,
            dontLinkToCard: dontLinkToCard,
            walletPhone: walletPhone,
            savingsTarget: savingsTarget,
            savingsYield: savingsYield,
            savingsLockUntil: savingsLockUntil,
            statementAmount: statementAmount,
            statementAmountDate: statementAmountDate,
            statementAmountSource: statementAmountSource,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String type,
            required double balance,
            Value<String> currency = const Value.absent(),
            required int colorValue,
            Value<int> excludeFromTotal = const Value.absent(),
            required String createdAt,
            Value<int?> goldKarat = const Value.absent(),
            Value<double?> goldGrams = const Value.absent(),
            Value<String?> cardHolderName = const Value.absent(),
            Value<String?> cardNumberLast4 = const Value.absent(),
            Value<String?> cardExpiry = const Value.absent(),
            Value<int?> statementDay = const Value.absent(),
            Value<int?> dueDay = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<double?> minPaymentAmount = const Value.absent(),
            Value<double?> minPaymentPercent = const Value.absent(),
            Value<int> creditReminderEnabled = const Value.absent(),
            Value<String?> creditReminderTime = const Value.absent(),
            Value<int?> creditEarlyReminderEnabled = const Value.absent(),
            Value<String?> linkedAccountId = const Value.absent(),
            Value<int?> orderIndex = const Value.absent(),
            Value<int> excludeFromBankTotal = const Value.absent(),
            Value<int> setAside = const Value.absent(),
            Value<int> dontLinkToCard = const Value.absent(),
            Value<String?> walletPhone = const Value.absent(),
            Value<double?> savingsTarget = const Value.absent(),
            Value<double?> savingsYield = const Value.absent(),
            Value<String?> savingsLockUntil = const Value.absent(),
            Value<double?> statementAmount = const Value.absent(),
            Value<String?> statementAmountDate = const Value.absent(),
            Value<String?> statementAmountSource = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AccountsCompanion.insert(
            id: id,
            name: name,
            type: type,
            balance: balance,
            currency: currency,
            colorValue: colorValue,
            excludeFromTotal: excludeFromTotal,
            createdAt: createdAt,
            goldKarat: goldKarat,
            goldGrams: goldGrams,
            cardHolderName: cardHolderName,
            cardNumberLast4: cardNumberLast4,
            cardExpiry: cardExpiry,
            statementDay: statementDay,
            dueDay: dueDay,
            creditLimit: creditLimit,
            minPaymentAmount: minPaymentAmount,
            minPaymentPercent: minPaymentPercent,
            creditReminderEnabled: creditReminderEnabled,
            creditReminderTime: creditReminderTime,
            creditEarlyReminderEnabled: creditEarlyReminderEnabled,
            linkedAccountId: linkedAccountId,
            orderIndex: orderIndex,
            excludeFromBankTotal: excludeFromBankTotal,
            setAside: setAside,
            dontLinkToCard: dontLinkToCard,
            walletPhone: walletPhone,
            savingsTarget: savingsTarget,
            savingsYield: savingsYield,
            savingsLockUntil: savingsLockUntil,
            statementAmount: statementAmount,
            statementAmountDate: statementAmountDate,
            statementAmountSource: statementAmountSource,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AccountsTable, AccountEntry>(table),
                    BaseReferences<_$AppDatabase, $AccountsTable, AccountEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AccountsTable,
    AccountEntry,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (AccountEntry, BaseReferences<_$AppDatabase, $AccountsTable, AccountEntry>),
    AccountEntry,
    PrefetchHooks Function()>;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  required String type,
  Value<String> nameAr,
  required int colorValue,
  Value<int> iconCodePoint,
  Value<int> orderIndex,
  Value<String?> parentId,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<String> nameAr,
  Value<int> colorValue,
  Value<int> iconCodePoint,
  Value<int> orderIndex,
  Value<String?> parentId,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnFilters(column));
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryEntry,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (
      CategoryEntry,
      BaseReferences<_$AppDatabase, $CategoriesTable, CategoryEntry>
    ),
    CategoryEntry,
    PrefetchHooks Function()> {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> nameAr = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<int> iconCodePoint = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
            Value<String?> parentId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            name: name,
            type: type,
            nameAr: nameAr,
            colorValue: colorValue,
            iconCodePoint: iconCodePoint,
            orderIndex: orderIndex,
            parentId: parentId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String type,
            Value<String> nameAr = const Value.absent(),
            required int colorValue,
            Value<int> iconCodePoint = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
            Value<String?> parentId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            name: name,
            type: type,
            nameAr: nameAr,
            colorValue: colorValue,
            iconCodePoint: iconCodePoint,
            orderIndex: orderIndex,
            parentId: parentId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CategoriesTable, CategoryEntry>(table),
                    BaseReferences<_$AppDatabase, $CategoriesTable,
                        CategoryEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryEntry,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (
      CategoryEntry,
      BaseReferences<_$AppDatabase, $CategoriesTable, CategoryEntry>
    ),
    CategoryEntry,
    PrefetchHooks Function()>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  required String id,
  required String type,
  required double amount,
  required String description,
  required String accountId,
  required String categoryId,
  required String date,
  Value<String> note,
  Value<String> currency,
  Value<String?> transferGroupId,
  Value<String?> paidViaAccountId,
  Value<String?> certificateId,
  Value<String?> feeGroupId,
  Value<String?> recurringId,
  Value<bool> settled,
  Value<int> rowid,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<String> id,
  Value<String> type,
  Value<double> amount,
  Value<String> description,
  Value<String> accountId,
  Value<String> categoryId,
  Value<String> date,
  Value<String> note,
  Value<String> currency,
  Value<String?> transferGroupId,
  Value<String?> paidViaAccountId,
  Value<String?> certificateId,
  Value<String?> feeGroupId,
  Value<String?> recurringId,
  Value<bool> settled,
  Value<int> rowid,
});

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transferGroupId => $composableBuilder(
      column: $table.transferGroupId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paidViaAccountId => $composableBuilder(
      column: $table.paidViaAccountId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get certificateId => $composableBuilder(
      column: $table.certificateId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get feeGroupId => $composableBuilder(
      column: $table.feeGroupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get settled => $composableBuilder(
      column: $table.settled, builder: (column) => ColumnFilters(column));
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transferGroupId => $composableBuilder(
      column: $table.transferGroupId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paidViaAccountId => $composableBuilder(
      column: $table.paidViaAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get certificateId => $composableBuilder(
      column: $table.certificateId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get feeGroupId => $composableBuilder(
      column: $table.feeGroupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get settled => $composableBuilder(
      column: $table.settled, builder: (column) => ColumnOrderings(column));
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get transferGroupId => $composableBuilder(
      column: $table.transferGroupId, builder: (column) => column);

  GeneratedColumn<String> get paidViaAccountId => $composableBuilder(
      column: $table.paidViaAccountId, builder: (column) => column);

  GeneratedColumn<String> get certificateId => $composableBuilder(
      column: $table.certificateId, builder: (column) => column);

  GeneratedColumn<String> get feeGroupId => $composableBuilder(
      column: $table.feeGroupId, builder: (column) => column);

  GeneratedColumn<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => column);

  GeneratedColumn<bool> get settled =>
      $composableBuilder(column: $table.settled, builder: (column) => column);
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionEntry,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      TransactionEntry,
      BaseReferences<_$AppDatabase, $TransactionsTable, TransactionEntry>
    ),
    TransactionEntry,
    PrefetchHooks Function()> {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> transferGroupId = const Value.absent(),
            Value<String?> paidViaAccountId = const Value.absent(),
            Value<String?> certificateId = const Value.absent(),
            Value<String?> feeGroupId = const Value.absent(),
            Value<String?> recurringId = const Value.absent(),
            Value<bool> settled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            type: type,
            amount: amount,
            description: description,
            accountId: accountId,
            categoryId: categoryId,
            date: date,
            note: note,
            currency: currency,
            transferGroupId: transferGroupId,
            paidViaAccountId: paidViaAccountId,
            certificateId: certificateId,
            feeGroupId: feeGroupId,
            recurringId: recurringId,
            settled: settled,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String type,
            required double amount,
            required String description,
            required String accountId,
            required String categoryId,
            required String date,
            Value<String> note = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> transferGroupId = const Value.absent(),
            Value<String?> paidViaAccountId = const Value.absent(),
            Value<String?> certificateId = const Value.absent(),
            Value<String?> feeGroupId = const Value.absent(),
            Value<String?> recurringId = const Value.absent(),
            Value<bool> settled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            type: type,
            amount: amount,
            description: description,
            accountId: accountId,
            categoryId: categoryId,
            date: date,
            note: note,
            currency: currency,
            transferGroupId: transferGroupId,
            paidViaAccountId: paidViaAccountId,
            certificateId: certificateId,
            feeGroupId: feeGroupId,
            recurringId: recurringId,
            settled: settled,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionsTable, TransactionEntry>(table),
                    BaseReferences<_$AppDatabase, $TransactionsTable,
                        TransactionEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionEntry,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      TransactionEntry,
      BaseReferences<_$AppDatabase, $TransactionsTable, TransactionEntry>
    ),
    TransactionEntry,
    PrefetchHooks Function()>;
typedef $$RecurringPaymentsTableCreateCompanionBuilder
    = RecurringPaymentsCompanion Function({
  required String id,
  required String name,
  required String accountId,
  required String categoryId,
  required double amount,
  Value<String> paymentType,
  Value<int> freqVal,
  Value<String> freqUnit,
  required String startDate,
  required String nextDate,
  Value<String?> endDate,
  Value<int> paidPayments,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<int> earlyReminderEnabled,
  Value<String> notes,
  Value<String> recurringType,
  Value<int> autoPayEnabled,
  Value<String> autoPayTime,
  Value<String?> toAccountId,
  Value<double?> toAmount,
  Value<String?> interestType,
  Value<double?> interestValue,
  Value<double?> extraFeeAmount,
  Value<double?> advanceFeeAmount,
  Value<double?> price,
  Value<int> rowid,
});
typedef $$RecurringPaymentsTableUpdateCompanionBuilder
    = RecurringPaymentsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> accountId,
  Value<String> categoryId,
  Value<double> amount,
  Value<String> paymentType,
  Value<int> freqVal,
  Value<String> freqUnit,
  Value<String> startDate,
  Value<String> nextDate,
  Value<String?> endDate,
  Value<int> paidPayments,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<int> earlyReminderEnabled,
  Value<String> notes,
  Value<String> recurringType,
  Value<int> autoPayEnabled,
  Value<String> autoPayTime,
  Value<String?> toAccountId,
  Value<double?> toAmount,
  Value<String?> interestType,
  Value<double?> interestValue,
  Value<double?> extraFeeAmount,
  Value<double?> advanceFeeAmount,
  Value<double?> price,
  Value<int> rowid,
});

class $$RecurringPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringPaymentsTable> {
  $$RecurringPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentType => $composableBuilder(
      column: $table.paymentType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get freqVal => $composableBuilder(
      column: $table.freqVal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get freqUnit => $composableBuilder(
      column: $table.freqUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextDate => $composableBuilder(
      column: $table.nextDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paidPayments => $composableBuilder(
      column: $table.paidPayments, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earlyReminderEnabled => $composableBuilder(
      column: $table.earlyReminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recurringType => $composableBuilder(
      column: $table.recurringType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoPayEnabled => $composableBuilder(
      column: $table.autoPayEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get autoPayTime => $composableBuilder(
      column: $table.autoPayTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get toAmount => $composableBuilder(
      column: $table.toAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get interestType => $composableBuilder(
      column: $table.interestType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get interestValue => $composableBuilder(
      column: $table.interestValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get extraFeeAmount => $composableBuilder(
      column: $table.extraFeeAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get advanceFeeAmount => $composableBuilder(
      column: $table.advanceFeeAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));
}

class $$RecurringPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringPaymentsTable> {
  $$RecurringPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentType => $composableBuilder(
      column: $table.paymentType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get freqVal => $composableBuilder(
      column: $table.freqVal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get freqUnit => $composableBuilder(
      column: $table.freqUnit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextDate => $composableBuilder(
      column: $table.nextDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paidPayments => $composableBuilder(
      column: $table.paidPayments,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earlyReminderEnabled => $composableBuilder(
      column: $table.earlyReminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurringType => $composableBuilder(
      column: $table.recurringType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoPayEnabled => $composableBuilder(
      column: $table.autoPayEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get autoPayTime => $composableBuilder(
      column: $table.autoPayTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get toAmount => $composableBuilder(
      column: $table.toAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get interestType => $composableBuilder(
      column: $table.interestType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get interestValue => $composableBuilder(
      column: $table.interestValue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get extraFeeAmount => $composableBuilder(
      column: $table.extraFeeAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get advanceFeeAmount => $composableBuilder(
      column: $table.advanceFeeAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));
}

class $$RecurringPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringPaymentsTable> {
  $$RecurringPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get paymentType => $composableBuilder(
      column: $table.paymentType, builder: (column) => column);

  GeneratedColumn<int> get freqVal =>
      $composableBuilder(column: $table.freqVal, builder: (column) => column);

  GeneratedColumn<String> get freqUnit =>
      $composableBuilder(column: $table.freqUnit, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get nextDate =>
      $composableBuilder(column: $table.nextDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get paidPayments => $composableBuilder(
      column: $table.paidPayments, builder: (column) => column);

  GeneratedColumn<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<int> get earlyReminderEnabled => $composableBuilder(
      column: $table.earlyReminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get recurringType => $composableBuilder(
      column: $table.recurringType, builder: (column) => column);

  GeneratedColumn<int> get autoPayEnabled => $composableBuilder(
      column: $table.autoPayEnabled, builder: (column) => column);

  GeneratedColumn<String> get autoPayTime => $composableBuilder(
      column: $table.autoPayTime, builder: (column) => column);

  GeneratedColumn<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<double> get toAmount =>
      $composableBuilder(column: $table.toAmount, builder: (column) => column);

  GeneratedColumn<String> get interestType => $composableBuilder(
      column: $table.interestType, builder: (column) => column);

  GeneratedColumn<double> get interestValue => $composableBuilder(
      column: $table.interestValue, builder: (column) => column);

  GeneratedColumn<double> get extraFeeAmount => $composableBuilder(
      column: $table.extraFeeAmount, builder: (column) => column);

  GeneratedColumn<double> get advanceFeeAmount => $composableBuilder(
      column: $table.advanceFeeAmount, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);
}

class $$RecurringPaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecurringPaymentsTable,
    RecurringPaymentEntry,
    $$RecurringPaymentsTableFilterComposer,
    $$RecurringPaymentsTableOrderingComposer,
    $$RecurringPaymentsTableAnnotationComposer,
    $$RecurringPaymentsTableCreateCompanionBuilder,
    $$RecurringPaymentsTableUpdateCompanionBuilder,
    (
      RecurringPaymentEntry,
      BaseReferences<_$AppDatabase, $RecurringPaymentsTable,
          RecurringPaymentEntry>
    ),
    RecurringPaymentEntry,
    PrefetchHooks Function()> {
  $$RecurringPaymentsTableTableManager(
      _$AppDatabase db, $RecurringPaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringPaymentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> paymentType = const Value.absent(),
            Value<int> freqVal = const Value.absent(),
            Value<String> freqUnit = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String> nextDate = const Value.absent(),
            Value<String?> endDate = const Value.absent(),
            Value<int> paidPayments = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> earlyReminderEnabled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> recurringType = const Value.absent(),
            Value<int> autoPayEnabled = const Value.absent(),
            Value<String> autoPayTime = const Value.absent(),
            Value<String?> toAccountId = const Value.absent(),
            Value<double?> toAmount = const Value.absent(),
            Value<String?> interestType = const Value.absent(),
            Value<double?> interestValue = const Value.absent(),
            Value<double?> extraFeeAmount = const Value.absent(),
            Value<double?> advanceFeeAmount = const Value.absent(),
            Value<double?> price = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringPaymentsCompanion(
            id: id,
            name: name,
            accountId: accountId,
            categoryId: categoryId,
            amount: amount,
            paymentType: paymentType,
            freqVal: freqVal,
            freqUnit: freqUnit,
            startDate: startDate,
            nextDate: nextDate,
            endDate: endDate,
            paidPayments: paidPayments,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            earlyReminderEnabled: earlyReminderEnabled,
            notes: notes,
            recurringType: recurringType,
            autoPayEnabled: autoPayEnabled,
            autoPayTime: autoPayTime,
            toAccountId: toAccountId,
            toAmount: toAmount,
            interestType: interestType,
            interestValue: interestValue,
            extraFeeAmount: extraFeeAmount,
            advanceFeeAmount: advanceFeeAmount,
            price: price,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String accountId,
            required String categoryId,
            required double amount,
            Value<String> paymentType = const Value.absent(),
            Value<int> freqVal = const Value.absent(),
            Value<String> freqUnit = const Value.absent(),
            required String startDate,
            required String nextDate,
            Value<String?> endDate = const Value.absent(),
            Value<int> paidPayments = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> earlyReminderEnabled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> recurringType = const Value.absent(),
            Value<int> autoPayEnabled = const Value.absent(),
            Value<String> autoPayTime = const Value.absent(),
            Value<String?> toAccountId = const Value.absent(),
            Value<double?> toAmount = const Value.absent(),
            Value<String?> interestType = const Value.absent(),
            Value<double?> interestValue = const Value.absent(),
            Value<double?> extraFeeAmount = const Value.absent(),
            Value<double?> advanceFeeAmount = const Value.absent(),
            Value<double?> price = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringPaymentsCompanion.insert(
            id: id,
            name: name,
            accountId: accountId,
            categoryId: categoryId,
            amount: amount,
            paymentType: paymentType,
            freqVal: freqVal,
            freqUnit: freqUnit,
            startDate: startDate,
            nextDate: nextDate,
            endDate: endDate,
            paidPayments: paidPayments,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            earlyReminderEnabled: earlyReminderEnabled,
            notes: notes,
            recurringType: recurringType,
            autoPayEnabled: autoPayEnabled,
            autoPayTime: autoPayTime,
            toAccountId: toAccountId,
            toAmount: toAmount,
            interestType: interestType,
            interestValue: interestValue,
            extraFeeAmount: extraFeeAmount,
            advanceFeeAmount: advanceFeeAmount,
            price: price,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RecurringPaymentsTable, RecurringPaymentEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $RecurringPaymentsTable,
                        RecurringPaymentEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RecurringPaymentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RecurringPaymentsTable,
    RecurringPaymentEntry,
    $$RecurringPaymentsTableFilterComposer,
    $$RecurringPaymentsTableOrderingComposer,
    $$RecurringPaymentsTableAnnotationComposer,
    $$RecurringPaymentsTableCreateCompanionBuilder,
    $$RecurringPaymentsTableUpdateCompanionBuilder,
    (
      RecurringPaymentEntry,
      BaseReferences<_$AppDatabase, $RecurringPaymentsTable,
          RecurringPaymentEntry>
    ),
    RecurringPaymentEntry,
    PrefetchHooks Function()>;
typedef $$WishlistTableCreateCompanionBuilder = WishlistCompanion Function({
  required String id,
  required String name,
  required double targetPrice,
  required String priority,
  Value<int> isPurchased,
  Value<String> notes,
  required String createdAt,
  Value<String?> goalId,
  Value<int> rowid,
});
typedef $$WishlistTableUpdateCompanionBuilder = WishlistCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> targetPrice,
  Value<String> priority,
  Value<int> isPurchased,
  Value<String> notes,
  Value<String> createdAt,
  Value<String?> goalId,
  Value<int> rowid,
});

class $$WishlistTableFilterComposer
    extends Composer<_$AppDatabase, $WishlistTable> {
  $$WishlistTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetPrice => $composableBuilder(
      column: $table.targetPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnFilters(column));
}

class $$WishlistTableOrderingComposer
    extends Composer<_$AppDatabase, $WishlistTable> {
  $$WishlistTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetPrice => $composableBuilder(
      column: $table.targetPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnOrderings(column));
}

class $$WishlistTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishlistTable> {
  $$WishlistTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get targetPrice => $composableBuilder(
      column: $table.targetPrice, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get isPurchased => $composableBuilder(
      column: $table.isPurchased, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);
}

class $$WishlistTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WishlistTable,
    WishlistEntry,
    $$WishlistTableFilterComposer,
    $$WishlistTableOrderingComposer,
    $$WishlistTableAnnotationComposer,
    $$WishlistTableCreateCompanionBuilder,
    $$WishlistTableUpdateCompanionBuilder,
    (
      WishlistEntry,
      BaseReferences<_$AppDatabase, $WishlistTable, WishlistEntry>
    ),
    WishlistEntry,
    PrefetchHooks Function()> {
  $$WishlistTableTableManager(_$AppDatabase db, $WishlistTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishlistTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishlistTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishlistTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> targetPrice = const Value.absent(),
            Value<String> priority = const Value.absent(),
            Value<int> isPurchased = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> goalId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WishlistCompanion(
            id: id,
            name: name,
            targetPrice: targetPrice,
            priority: priority,
            isPurchased: isPurchased,
            notes: notes,
            createdAt: createdAt,
            goalId: goalId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double targetPrice,
            required String priority,
            Value<int> isPurchased = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<String?> goalId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WishlistCompanion.insert(
            id: id,
            name: name,
            targetPrice: targetPrice,
            priority: priority,
            isPurchased: isPurchased,
            notes: notes,
            createdAt: createdAt,
            goalId: goalId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$WishlistTable, WishlistEntry>(table),
                    BaseReferences<_$AppDatabase, $WishlistTable,
                        WishlistEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WishlistTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WishlistTable,
    WishlistEntry,
    $$WishlistTableFilterComposer,
    $$WishlistTableOrderingComposer,
    $$WishlistTableAnnotationComposer,
    $$WishlistTableCreateCompanionBuilder,
    $$WishlistTableUpdateCompanionBuilder,
    (
      WishlistEntry,
      BaseReferences<_$AppDatabase, $WishlistTable, WishlistEntry>
    ),
    WishlistEntry,
    PrefetchHooks Function()>;
typedef $$AssetItemsTableCreateCompanionBuilder = AssetItemsCompanion Function({
  required String id,
  required String name,
  required double value,
  required int colorValue,
  Value<String?> notes,
  required String createdAt,
  Value<int> rowid,
});
typedef $$AssetItemsTableUpdateCompanionBuilder = AssetItemsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> value,
  Value<int> colorValue,
  Value<String?> notes,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$AssetItemsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetItemsTable> {
  $$AssetItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AssetItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetItemsTable> {
  $$AssetItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AssetItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetItemsTable> {
  $$AssetItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AssetItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetItemsTable,
    AssetItemEntry,
    $$AssetItemsTableFilterComposer,
    $$AssetItemsTableOrderingComposer,
    $$AssetItemsTableAnnotationComposer,
    $$AssetItemsTableCreateCompanionBuilder,
    $$AssetItemsTableUpdateCompanionBuilder,
    (
      AssetItemEntry,
      BaseReferences<_$AppDatabase, $AssetItemsTable, AssetItemEntry>
    ),
    AssetItemEntry,
    PrefetchHooks Function()> {
  $$AssetItemsTableTableManager(_$AppDatabase db, $AssetItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> value = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetItemsCompanion(
            id: id,
            name: name,
            value: value,
            colorValue: colorValue,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double value,
            required int colorValue,
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetItemsCompanion.insert(
            id: id,
            name: name,
            value: value,
            colorValue: colorValue,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AssetItemsTable, AssetItemEntry>(table),
                    BaseReferences<_$AppDatabase, $AssetItemsTable,
                        AssetItemEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssetItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetItemsTable,
    AssetItemEntry,
    $$AssetItemsTableFilterComposer,
    $$AssetItemsTableOrderingComposer,
    $$AssetItemsTableAnnotationComposer,
    $$AssetItemsTableCreateCompanionBuilder,
    $$AssetItemsTableUpdateCompanionBuilder,
    (
      AssetItemEntry,
      BaseReferences<_$AppDatabase, $AssetItemsTable, AssetItemEntry>
    ),
    AssetItemEntry,
    PrefetchHooks Function()>;
typedef $$NetWorthSnapshotsTableCreateCompanionBuilder
    = NetWorthSnapshotsCompanion Function({
  required String id,
  required String date,
  required double totalAccounts,
  required double totalAssets,
  required double netWorth,
  required String currency,
  Value<int> rowid,
});
typedef $$NetWorthSnapshotsTableUpdateCompanionBuilder
    = NetWorthSnapshotsCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<double> totalAccounts,
  Value<double> totalAssets,
  Value<double> netWorth,
  Value<String> currency,
  Value<int> rowid,
});

class $$NetWorthSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalAccounts => $composableBuilder(
      column: $table.totalAccounts, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get netWorth => $composableBuilder(
      column: $table.netWorth, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));
}

class $$NetWorthSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalAccounts => $composableBuilder(
      column: $table.totalAccounts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get netWorth => $composableBuilder(
      column: $table.netWorth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));
}

class $$NetWorthSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get totalAccounts => $composableBuilder(
      column: $table.totalAccounts, builder: (column) => column);

  GeneratedColumn<double> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => column);

  GeneratedColumn<double> get netWorth =>
      $composableBuilder(column: $table.netWorth, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);
}

class $$NetWorthSnapshotsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NetWorthSnapshotsTable,
    NetWorthSnapshotEntry,
    $$NetWorthSnapshotsTableFilterComposer,
    $$NetWorthSnapshotsTableOrderingComposer,
    $$NetWorthSnapshotsTableAnnotationComposer,
    $$NetWorthSnapshotsTableCreateCompanionBuilder,
    $$NetWorthSnapshotsTableUpdateCompanionBuilder,
    (
      NetWorthSnapshotEntry,
      BaseReferences<_$AppDatabase, $NetWorthSnapshotsTable,
          NetWorthSnapshotEntry>
    ),
    NetWorthSnapshotEntry,
    PrefetchHooks Function()> {
  $$NetWorthSnapshotsTableTableManager(
      _$AppDatabase db, $NetWorthSnapshotsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetWorthSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NetWorthSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NetWorthSnapshotsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> totalAccounts = const Value.absent(),
            Value<double> totalAssets = const Value.absent(),
            Value<double> netWorth = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NetWorthSnapshotsCompanion(
            id: id,
            date: date,
            totalAccounts: totalAccounts,
            totalAssets: totalAssets,
            netWorth: netWorth,
            currency: currency,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required double totalAccounts,
            required double totalAssets,
            required double netWorth,
            required String currency,
            Value<int> rowid = const Value.absent(),
          }) =>
              NetWorthSnapshotsCompanion.insert(
            id: id,
            date: date,
            totalAccounts: totalAccounts,
            totalAssets: totalAssets,
            netWorth: netWorth,
            currency: currency,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$NetWorthSnapshotsTable, NetWorthSnapshotEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $NetWorthSnapshotsTable,
                        NetWorthSnapshotEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NetWorthSnapshotsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NetWorthSnapshotsTable,
    NetWorthSnapshotEntry,
    $$NetWorthSnapshotsTableFilterComposer,
    $$NetWorthSnapshotsTableOrderingComposer,
    $$NetWorthSnapshotsTableAnnotationComposer,
    $$NetWorthSnapshotsTableCreateCompanionBuilder,
    $$NetWorthSnapshotsTableUpdateCompanionBuilder,
    (
      NetWorthSnapshotEntry,
      BaseReferences<_$AppDatabase, $NetWorthSnapshotsTable,
          NetWorthSnapshotEntry>
    ),
    NetWorthSnapshotEntry,
    PrefetchHooks Function()>;
typedef $$LendedPeopleTableCreateCompanionBuilder = LendedPeopleCompanion
    Function({
  required String id,
  required String name,
  required int colorValue,
  Value<String> notes,
  required String createdAt,
  Value<String?> folder,
  Value<int> rowid,
});
typedef $$LendedPeopleTableUpdateCompanionBuilder = LendedPeopleCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<int> colorValue,
  Value<String> notes,
  Value<String> createdAt,
  Value<String?> folder,
  Value<int> rowid,
});

class $$LendedPeopleTableFilterComposer
    extends Composer<_$AppDatabase, $LendedPeopleTable> {
  $$LendedPeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get folder => $composableBuilder(
      column: $table.folder, builder: (column) => ColumnFilters(column));
}

class $$LendedPeopleTableOrderingComposer
    extends Composer<_$AppDatabase, $LendedPeopleTable> {
  $$LendedPeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get folder => $composableBuilder(
      column: $table.folder, builder: (column) => ColumnOrderings(column));
}

class $$LendedPeopleTableAnnotationComposer
    extends Composer<_$AppDatabase, $LendedPeopleTable> {
  $$LendedPeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);
}

class $$LendedPeopleTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LendedPeopleTable,
    LendedPersonEntry,
    $$LendedPeopleTableFilterComposer,
    $$LendedPeopleTableOrderingComposer,
    $$LendedPeopleTableAnnotationComposer,
    $$LendedPeopleTableCreateCompanionBuilder,
    $$LendedPeopleTableUpdateCompanionBuilder,
    (
      LendedPersonEntry,
      BaseReferences<_$AppDatabase, $LendedPeopleTable, LendedPersonEntry>
    ),
    LendedPersonEntry,
    PrefetchHooks Function()> {
  $$LendedPeopleTableTableManager(_$AppDatabase db, $LendedPeopleTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LendedPeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LendedPeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LendedPeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> folder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedPeopleCompanion(
            id: id,
            name: name,
            colorValue: colorValue,
            notes: notes,
            createdAt: createdAt,
            folder: folder,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required int colorValue,
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<String?> folder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedPeopleCompanion.insert(
            id: id,
            name: name,
            colorValue: colorValue,
            notes: notes,
            createdAt: createdAt,
            folder: folder,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LendedPeopleTable, LendedPersonEntry>(table),
                    BaseReferences<_$AppDatabase, $LendedPeopleTable,
                        LendedPersonEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LendedPeopleTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LendedPeopleTable,
    LendedPersonEntry,
    $$LendedPeopleTableFilterComposer,
    $$LendedPeopleTableOrderingComposer,
    $$LendedPeopleTableAnnotationComposer,
    $$LendedPeopleTableCreateCompanionBuilder,
    $$LendedPeopleTableUpdateCompanionBuilder,
    (
      LendedPersonEntry,
      BaseReferences<_$AppDatabase, $LendedPeopleTable, LendedPersonEntry>
    ),
    LendedPersonEntry,
    PrefetchHooks Function()>;
typedef $$TrashItemsTableCreateCompanionBuilder = TrashItemsCompanion Function({
  required String id,
  required String kind,
  required String label,
  required String payload,
  required String deletedAt,
  Value<int> rowid,
});
typedef $$TrashItemsTableUpdateCompanionBuilder = TrashItemsCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> label,
  Value<String> payload,
  Value<String> deletedAt,
  Value<int> rowid,
});

class $$TrashItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TrashItemsTable> {
  $$TrashItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$TrashItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrashItemsTable> {
  $$TrashItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$TrashItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrashItemsTable> {
  $$TrashItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TrashItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TrashItemsTable,
    TrashItemEntry,
    $$TrashItemsTableFilterComposer,
    $$TrashItemsTableOrderingComposer,
    $$TrashItemsTableAnnotationComposer,
    $$TrashItemsTableCreateCompanionBuilder,
    $$TrashItemsTableUpdateCompanionBuilder,
    (
      TrashItemEntry,
      BaseReferences<_$AppDatabase, $TrashItemsTable, TrashItemEntry>
    ),
    TrashItemEntry,
    PrefetchHooks Function()> {
  $$TrashItemsTableTableManager(_$AppDatabase db, $TrashItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrashItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrashItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrashItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<String> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TrashItemsCompanion(
            id: id,
            kind: kind,
            label: label,
            payload: payload,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String kind,
            required String label,
            required String payload,
            required String deletedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TrashItemsCompanion.insert(
            id: id,
            kind: kind,
            label: label,
            payload: payload,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TrashItemsTable, TrashItemEntry>(table),
                    BaseReferences<_$AppDatabase, $TrashItemsTable,
                        TrashItemEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TrashItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TrashItemsTable,
    TrashItemEntry,
    $$TrashItemsTableFilterComposer,
    $$TrashItemsTableOrderingComposer,
    $$TrashItemsTableAnnotationComposer,
    $$TrashItemsTableCreateCompanionBuilder,
    $$TrashItemsTableUpdateCompanionBuilder,
    (
      TrashItemEntry,
      BaseReferences<_$AppDatabase, $TrashItemsTable, TrashItemEntry>
    ),
    TrashItemEntry,
    PrefetchHooks Function()>;
typedef $$LendedMoneyTableTableCreateCompanionBuilder
    = LendedMoneyTableCompanion Function({
  required String id,
  required String personId,
  required double amount,
  required String type,
  Value<String?> accountId,
  Value<int> isSettled,
  required String date,
  Value<String?> dueDate,
  Value<String> notes,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<String> currency,
  Value<double> paidAmount,
  Value<int> rowid,
});
typedef $$LendedMoneyTableTableUpdateCompanionBuilder
    = LendedMoneyTableCompanion Function({
  Value<String> id,
  Value<String> personId,
  Value<double> amount,
  Value<String> type,
  Value<String?> accountId,
  Value<int> isSettled,
  Value<String> date,
  Value<String?> dueDate,
  Value<String> notes,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<String> currency,
  Value<double> paidAmount,
  Value<int> rowid,
});

class $$LendedMoneyTableTableFilterComposer
    extends Composer<_$AppDatabase, $LendedMoneyTableTable> {
  $$LendedMoneyTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get personId => $composableBuilder(
      column: $table.personId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get paidAmount => $composableBuilder(
      column: $table.paidAmount, builder: (column) => ColumnFilters(column));
}

class $$LendedMoneyTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LendedMoneyTableTable> {
  $$LendedMoneyTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get personId => $composableBuilder(
      column: $table.personId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get paidAmount => $composableBuilder(
      column: $table.paidAmount, builder: (column) => ColumnOrderings(column));
}

class $$LendedMoneyTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LendedMoneyTableTable> {
  $$LendedMoneyTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get paidAmount => $composableBuilder(
      column: $table.paidAmount, builder: (column) => column);
}

class $$LendedMoneyTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LendedMoneyTableTable,
    LendedMoneyEntry,
    $$LendedMoneyTableTableFilterComposer,
    $$LendedMoneyTableTableOrderingComposer,
    $$LendedMoneyTableTableAnnotationComposer,
    $$LendedMoneyTableTableCreateCompanionBuilder,
    $$LendedMoneyTableTableUpdateCompanionBuilder,
    (
      LendedMoneyEntry,
      BaseReferences<_$AppDatabase, $LendedMoneyTableTable, LendedMoneyEntry>
    ),
    LendedMoneyEntry,
    PrefetchHooks Function()> {
  $$LendedMoneyTableTableTableManager(
      _$AppDatabase db, $LendedMoneyTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LendedMoneyTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LendedMoneyTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LendedMoneyTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> personId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> paidAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedMoneyTableCompanion(
            id: id,
            personId: personId,
            amount: amount,
            type: type,
            accountId: accountId,
            isSettled: isSettled,
            date: date,
            dueDate: dueDate,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            currency: currency,
            paidAmount: paidAmount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String personId,
            required double amount,
            required String type,
            Value<String?> accountId = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            required String date,
            Value<String?> dueDate = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> paidAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedMoneyTableCompanion.insert(
            id: id,
            personId: personId,
            amount: amount,
            type: type,
            accountId: accountId,
            isSettled: isSettled,
            date: date,
            dueDate: dueDate,
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            currency: currency,
            paidAmount: paidAmount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LendedMoneyTableTable, LendedMoneyEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $LendedMoneyTableTable,
                        LendedMoneyEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LendedMoneyTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LendedMoneyTableTable,
    LendedMoneyEntry,
    $$LendedMoneyTableTableFilterComposer,
    $$LendedMoneyTableTableOrderingComposer,
    $$LendedMoneyTableTableAnnotationComposer,
    $$LendedMoneyTableTableCreateCompanionBuilder,
    $$LendedMoneyTableTableUpdateCompanionBuilder,
    (
      LendedMoneyEntry,
      BaseReferences<_$AppDatabase, $LendedMoneyTableTable, LendedMoneyEntry>
    ),
    LendedMoneyEntry,
    PrefetchHooks Function()>;
typedef $$AssetsTableCreateCompanionBuilder = AssetsCompanion Function({
  required String id,
  required String name,
  required double value,
  Value<String> currency,
  Value<String> notes,
  required String createdAt,
  Value<int> rowid,
});
typedef $$AssetsTableUpdateCompanionBuilder = AssetsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> value,
  Value<String> currency,
  Value<String> notes,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AssetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetsTable,
    AssetEntry,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (AssetEntry, BaseReferences<_$AppDatabase, $AssetsTable, AssetEntry>),
    AssetEntry,
    PrefetchHooks Function()> {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> value = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetsCompanion(
            id: id,
            name: name,
            value: value,
            currency: currency,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double value,
            Value<String> currency = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetsCompanion.insert(
            id: id,
            name: name,
            value: value,
            currency: currency,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AssetsTable, AssetEntry>(table),
                    BaseReferences<_$AppDatabase, $AssetsTable, AssetEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetsTable,
    AssetEntry,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (AssetEntry, BaseReferences<_$AppDatabase, $AssetsTable, AssetEntry>),
    AssetEntry,
    PrefetchHooks Function()>;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  required String id,
  required String categoryId,
  required double amount,
  Value<String> period,
  required String createdAt,
  Value<int> allowRollover,
  Value<int> rowid,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<String> id,
  Value<String> categoryId,
  Value<double> amount,
  Value<String> period,
  Value<String> createdAt,
  Value<int> allowRollover,
  Value<int> rowid,
});

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get period => $composableBuilder(
      column: $table.period, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get allowRollover => $composableBuilder(
      column: $table.allowRollover, builder: (column) => ColumnFilters(column));
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get period => $composableBuilder(
      column: $table.period, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get allowRollover => $composableBuilder(
      column: $table.allowRollover,
      builder: (column) => ColumnOrderings(column));
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get allowRollover => $composableBuilder(
      column: $table.allowRollover, builder: (column) => column);
}

class $$BudgetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BudgetsTable,
    BudgetEntry,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (BudgetEntry, BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>),
    BudgetEntry,
    PrefetchHooks Function()> {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> period = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> allowRollover = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion(
            id: id,
            categoryId: categoryId,
            amount: amount,
            period: period,
            createdAt: createdAt,
            allowRollover: allowRollover,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String categoryId,
            required double amount,
            Value<String> period = const Value.absent(),
            required String createdAt,
            Value<int> allowRollover = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion.insert(
            id: id,
            categoryId: categoryId,
            amount: amount,
            period: period,
            createdAt: createdAt,
            allowRollover: allowRollover,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BudgetsTable, BudgetEntry>(table),
                    BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BudgetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BudgetsTable,
    BudgetEntry,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (BudgetEntry, BaseReferences<_$AppDatabase, $BudgetsTable, BudgetEntry>),
    BudgetEntry,
    PrefetchHooks Function()>;
typedef $$RecurringHistoryTableCreateCompanionBuilder
    = RecurringHistoryCompanion Function({
  required String id,
  required String recurringId,
  required String action,
  required String date,
  required double amount,
  required String currency,
  Value<int> rowid,
});
typedef $$RecurringHistoryTableUpdateCompanionBuilder
    = RecurringHistoryCompanion Function({
  Value<String> id,
  Value<String> recurringId,
  Value<String> action,
  Value<String> date,
  Value<double> amount,
  Value<String> currency,
  Value<int> rowid,
});

class $$RecurringHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringHistoryTable> {
  $$RecurringHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));
}

class $$RecurringHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringHistoryTable> {
  $$RecurringHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));
}

class $$RecurringHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringHistoryTable> {
  $$RecurringHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recurringId => $composableBuilder(
      column: $table.recurringId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);
}

class $$RecurringHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecurringHistoryTable,
    RecurringHistoryRow,
    $$RecurringHistoryTableFilterComposer,
    $$RecurringHistoryTableOrderingComposer,
    $$RecurringHistoryTableAnnotationComposer,
    $$RecurringHistoryTableCreateCompanionBuilder,
    $$RecurringHistoryTableUpdateCompanionBuilder,
    (
      RecurringHistoryRow,
      BaseReferences<_$AppDatabase, $RecurringHistoryTable, RecurringHistoryRow>
    ),
    RecurringHistoryRow,
    PrefetchHooks Function()> {
  $$RecurringHistoryTableTableManager(
      _$AppDatabase db, $RecurringHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> recurringId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringHistoryCompanion(
            id: id,
            recurringId: recurringId,
            action: action,
            date: date,
            amount: amount,
            currency: currency,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String recurringId,
            required String action,
            required String date,
            required double amount,
            required String currency,
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringHistoryCompanion.insert(
            id: id,
            recurringId: recurringId,
            action: action,
            date: date,
            amount: amount,
            currency: currency,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RecurringHistoryTable, RecurringHistoryRow>(
                        table),
                    BaseReferences<_$AppDatabase, $RecurringHistoryTable,
                        RecurringHistoryRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RecurringHistoryTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RecurringHistoryTable,
    RecurringHistoryRow,
    $$RecurringHistoryTableFilterComposer,
    $$RecurringHistoryTableOrderingComposer,
    $$RecurringHistoryTableAnnotationComposer,
    $$RecurringHistoryTableCreateCompanionBuilder,
    $$RecurringHistoryTableUpdateCompanionBuilder,
    (
      RecurringHistoryRow,
      BaseReferences<_$AppDatabase, $RecurringHistoryTable, RecurringHistoryRow>
    ),
    RecurringHistoryRow,
    PrefetchHooks Function()>;
typedef $$SavingsGoalsTableCreateCompanionBuilder = SavingsGoalsCompanion
    Function({
  required String id,
  required String name,
  required double targetAmount,
  Value<double> currentAmount,
  required String currency,
  Value<String?> targetDate,
  required int colorValue,
  Value<int> isCompleted,
  required String createdAt,
  Value<String?> completedAt,
  Value<String?> wishlistItemId,
  Value<double?> monthlyTarget,
  Value<int> rowid,
});
typedef $$SavingsGoalsTableUpdateCompanionBuilder = SavingsGoalsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<double> targetAmount,
  Value<double> currentAmount,
  Value<String> currency,
  Value<String?> targetDate,
  Value<int> colorValue,
  Value<int> isCompleted,
  Value<String> createdAt,
  Value<String?> completedAt,
  Value<String?> wishlistItemId,
  Value<double?> monthlyTarget,
  Value<int> rowid,
});

class $$SavingsGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentAmount => $composableBuilder(
      column: $table.currentAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wishlistItemId => $composableBuilder(
      column: $table.wishlistItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget, builder: (column) => ColumnFilters(column));
}

class $$SavingsGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetAmount => $composableBuilder(
      column: $table.targetAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentAmount => $composableBuilder(
      column: $table.currentAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wishlistItemId => $composableBuilder(
      column: $table.wishlistItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget,
      builder: (column) => ColumnOrderings(column));
}

class $$SavingsGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsGoalsTable> {
  $$SavingsGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get targetAmount => $composableBuilder(
      column: $table.targetAmount, builder: (column) => column);

  GeneratedColumn<double> get currentAmount => $composableBuilder(
      column: $table.currentAmount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<int> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<String> get wishlistItemId => $composableBuilder(
      column: $table.wishlistItemId, builder: (column) => column);

  GeneratedColumn<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget, builder: (column) => column);
}

class $$SavingsGoalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavingsGoalsTable,
    SavingsGoalEntry,
    $$SavingsGoalsTableFilterComposer,
    $$SavingsGoalsTableOrderingComposer,
    $$SavingsGoalsTableAnnotationComposer,
    $$SavingsGoalsTableCreateCompanionBuilder,
    $$SavingsGoalsTableUpdateCompanionBuilder,
    (
      SavingsGoalEntry,
      BaseReferences<_$AppDatabase, $SavingsGoalsTable, SavingsGoalEntry>
    ),
    SavingsGoalEntry,
    PrefetchHooks Function()> {
  $$SavingsGoalsTableTableManager(_$AppDatabase db, $SavingsGoalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> targetAmount = const Value.absent(),
            Value<double> currentAmount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> targetDate = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<int> isCompleted = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> completedAt = const Value.absent(),
            Value<String?> wishlistItemId = const Value.absent(),
            Value<double?> monthlyTarget = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavingsGoalsCompanion(
            id: id,
            name: name,
            targetAmount: targetAmount,
            currentAmount: currentAmount,
            currency: currency,
            targetDate: targetDate,
            colorValue: colorValue,
            isCompleted: isCompleted,
            createdAt: createdAt,
            completedAt: completedAt,
            wishlistItemId: wishlistItemId,
            monthlyTarget: monthlyTarget,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double targetAmount,
            Value<double> currentAmount = const Value.absent(),
            required String currency,
            Value<String?> targetDate = const Value.absent(),
            required int colorValue,
            Value<int> isCompleted = const Value.absent(),
            required String createdAt,
            Value<String?> completedAt = const Value.absent(),
            Value<String?> wishlistItemId = const Value.absent(),
            Value<double?> monthlyTarget = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavingsGoalsCompanion.insert(
            id: id,
            name: name,
            targetAmount: targetAmount,
            currentAmount: currentAmount,
            currency: currency,
            targetDate: targetDate,
            colorValue: colorValue,
            isCompleted: isCompleted,
            createdAt: createdAt,
            completedAt: completedAt,
            wishlistItemId: wishlistItemId,
            monthlyTarget: monthlyTarget,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SavingsGoalsTable, SavingsGoalEntry>(table),
                    BaseReferences<_$AppDatabase, $SavingsGoalsTable,
                        SavingsGoalEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SavingsGoalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SavingsGoalsTable,
    SavingsGoalEntry,
    $$SavingsGoalsTableFilterComposer,
    $$SavingsGoalsTableOrderingComposer,
    $$SavingsGoalsTableAnnotationComposer,
    $$SavingsGoalsTableCreateCompanionBuilder,
    $$SavingsGoalsTableUpdateCompanionBuilder,
    (
      SavingsGoalEntry,
      BaseReferences<_$AppDatabase, $SavingsGoalsTable, SavingsGoalEntry>
    ),
    SavingsGoalEntry,
    PrefetchHooks Function()>;
typedef $$SavingsContributionsTableCreateCompanionBuilder
    = SavingsContributionsCompanion Function({
  required String id,
  required String goalId,
  required double amount,
  required String accountId,
  required String type,
  required String date,
  Value<String> note,
  Value<int> rowid,
});
typedef $$SavingsContributionsTableUpdateCompanionBuilder
    = SavingsContributionsCompanion Function({
  Value<String> id,
  Value<String> goalId,
  Value<double> amount,
  Value<String> accountId,
  Value<String> type,
  Value<String> date,
  Value<String> note,
  Value<int> rowid,
});

class $$SavingsContributionsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingsContributionsTable> {
  $$SavingsContributionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));
}

class $$SavingsContributionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingsContributionsTable> {
  $$SavingsContributionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalId => $composableBuilder(
      column: $table.goalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));
}

class $$SavingsContributionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingsContributionsTable> {
  $$SavingsContributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get goalId =>
      $composableBuilder(column: $table.goalId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$SavingsContributionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SavingsContributionsTable,
    SavingsContributionEntry,
    $$SavingsContributionsTableFilterComposer,
    $$SavingsContributionsTableOrderingComposer,
    $$SavingsContributionsTableAnnotationComposer,
    $$SavingsContributionsTableCreateCompanionBuilder,
    $$SavingsContributionsTableUpdateCompanionBuilder,
    (
      SavingsContributionEntry,
      BaseReferences<_$AppDatabase, $SavingsContributionsTable,
          SavingsContributionEntry>
    ),
    SavingsContributionEntry,
    PrefetchHooks Function()> {
  $$SavingsContributionsTableTableManager(
      _$AppDatabase db, $SavingsContributionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsContributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsContributionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsContributionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> goalId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavingsContributionsCompanion(
            id: id,
            goalId: goalId,
            amount: amount,
            accountId: accountId,
            type: type,
            date: date,
            note: note,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String goalId,
            required double amount,
            required String accountId,
            required String type,
            required String date,
            Value<String> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SavingsContributionsCompanion.insert(
            id: id,
            goalId: goalId,
            amount: amount,
            accountId: accountId,
            type: type,
            date: date,
            note: note,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SavingsContributionsTable,
                        SavingsContributionEntry>(table),
                    BaseReferences<_$AppDatabase, $SavingsContributionsTable,
                        SavingsContributionEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SavingsContributionsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $SavingsContributionsTable,
        SavingsContributionEntry,
        $$SavingsContributionsTableFilterComposer,
        $$SavingsContributionsTableOrderingComposer,
        $$SavingsContributionsTableAnnotationComposer,
        $$SavingsContributionsTableCreateCompanionBuilder,
        $$SavingsContributionsTableUpdateCompanionBuilder,
        (
          SavingsContributionEntry,
          BaseReferences<_$AppDatabase, $SavingsContributionsTable,
              SavingsContributionEntry>
        ),
        SavingsContributionEntry,
        PrefetchHooks Function()>;
typedef $$LoansTableCreateCompanionBuilder = LoansCompanion Function({
  required String id,
  required String name,
  required double principal,
  Value<String> currency,
  required String startDate,
  required String endDate,
  Value<double?> interestRate,
  Value<String?> accountId,
  Value<String?> transferAccountId,
  Value<int> reminderEnabled,
  Value<int> reminderDay,
  Value<String> reminderTime,
  Value<int> isSettled,
  Value<String> notes,
  required String createdAt,
  Value<String> interestMode,
  Value<double?> interestFixed,
  Value<String> interestTiming,
  Value<int> rowid,
});
typedef $$LoansTableUpdateCompanionBuilder = LoansCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> principal,
  Value<String> currency,
  Value<String> startDate,
  Value<String> endDate,
  Value<double?> interestRate,
  Value<String?> accountId,
  Value<String?> transferAccountId,
  Value<int> reminderEnabled,
  Value<int> reminderDay,
  Value<String> reminderTime,
  Value<int> isSettled,
  Value<String> notes,
  Value<String> createdAt,
  Value<String> interestMode,
  Value<double?> interestFixed,
  Value<String> interestTiming,
  Value<int> rowid,
});

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get principal => $composableBuilder(
      column: $table.principal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get interestRate => $composableBuilder(
      column: $table.interestRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transferAccountId => $composableBuilder(
      column: $table.transferAccountId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get interestMode => $composableBuilder(
      column: $table.interestMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get interestFixed => $composableBuilder(
      column: $table.interestFixed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get interestTiming => $composableBuilder(
      column: $table.interestTiming,
      builder: (column) => ColumnFilters(column));
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get principal => $composableBuilder(
      column: $table.principal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get interestRate => $composableBuilder(
      column: $table.interestRate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transferAccountId => $composableBuilder(
      column: $table.transferAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get interestMode => $composableBuilder(
      column: $table.interestMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get interestFixed => $composableBuilder(
      column: $table.interestFixed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get interestTiming => $composableBuilder(
      column: $table.interestTiming,
      builder: (column) => ColumnOrderings(column));
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<double> get interestRate => $composableBuilder(
      column: $table.interestRate, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get transferAccountId => $composableBuilder(
      column: $table.transferAccountId, builder: (column) => column);

  GeneratedColumn<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<int> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get interestMode => $composableBuilder(
      column: $table.interestMode, builder: (column) => column);

  GeneratedColumn<double> get interestFixed => $composableBuilder(
      column: $table.interestFixed, builder: (column) => column);

  GeneratedColumn<String> get interestTiming => $composableBuilder(
      column: $table.interestTiming, builder: (column) => column);
}

class $$LoansTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LoansTable,
    LoanEntry,
    $$LoansTableFilterComposer,
    $$LoansTableOrderingComposer,
    $$LoansTableAnnotationComposer,
    $$LoansTableCreateCompanionBuilder,
    $$LoansTableUpdateCompanionBuilder,
    (LoanEntry, BaseReferences<_$AppDatabase, $LoansTable, LoanEntry>),
    LoanEntry,
    PrefetchHooks Function()> {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> principal = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String> endDate = const Value.absent(),
            Value<double?> interestRate = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> transferAccountId = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<int> reminderDay = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> interestMode = const Value.absent(),
            Value<double?> interestFixed = const Value.absent(),
            Value<String> interestTiming = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LoansCompanion(
            id: id,
            name: name,
            principal: principal,
            currency: currency,
            startDate: startDate,
            endDate: endDate,
            interestRate: interestRate,
            accountId: accountId,
            transferAccountId: transferAccountId,
            reminderEnabled: reminderEnabled,
            reminderDay: reminderDay,
            reminderTime: reminderTime,
            isSettled: isSettled,
            notes: notes,
            createdAt: createdAt,
            interestMode: interestMode,
            interestFixed: interestFixed,
            interestTiming: interestTiming,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double principal,
            Value<String> currency = const Value.absent(),
            required String startDate,
            required String endDate,
            Value<double?> interestRate = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> transferAccountId = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<int> reminderDay = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<String> interestMode = const Value.absent(),
            Value<double?> interestFixed = const Value.absent(),
            Value<String> interestTiming = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LoansCompanion.insert(
            id: id,
            name: name,
            principal: principal,
            currency: currency,
            startDate: startDate,
            endDate: endDate,
            interestRate: interestRate,
            accountId: accountId,
            transferAccountId: transferAccountId,
            reminderEnabled: reminderEnabled,
            reminderDay: reminderDay,
            reminderTime: reminderTime,
            isSettled: isSettled,
            notes: notes,
            createdAt: createdAt,
            interestMode: interestMode,
            interestFixed: interestFixed,
            interestTiming: interestTiming,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LoansTable, LoanEntry>(table),
                    BaseReferences<_$AppDatabase, $LoansTable, LoanEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LoansTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LoansTable,
    LoanEntry,
    $$LoansTableFilterComposer,
    $$LoansTableOrderingComposer,
    $$LoansTableAnnotationComposer,
    $$LoansTableCreateCompanionBuilder,
    $$LoansTableUpdateCompanionBuilder,
    (LoanEntry, BaseReferences<_$AppDatabase, $LoansTable, LoanEntry>),
    LoanEntry,
    PrefetchHooks Function()>;
typedef $$LoanPaymentsTableCreateCompanionBuilder = LoanPaymentsCompanion
    Function({
  required String id,
  required String loanId,
  required String date,
  required double amount,
  required String currency,
  Value<String?> accountId,
  Value<String> notes,
  Value<String?> settledMonth,
  Value<String> origin,
  Value<int> rowid,
});
typedef $$LoanPaymentsTableUpdateCompanionBuilder = LoanPaymentsCompanion
    Function({
  Value<String> id,
  Value<String> loanId,
  Value<String> date,
  Value<double> amount,
  Value<String> currency,
  Value<String?> accountId,
  Value<String> notes,
  Value<String?> settledMonth,
  Value<String> origin,
  Value<int> rowid,
});

class $$LoanPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get loanId => $composableBuilder(
      column: $table.loanId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settledMonth => $composableBuilder(
      column: $table.settledMonth, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get origin => $composableBuilder(
      column: $table.origin, builder: (column) => ColumnFilters(column));
}

class $$LoanPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get loanId => $composableBuilder(
      column: $table.loanId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settledMonth => $composableBuilder(
      column: $table.settledMonth,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origin => $composableBuilder(
      column: $table.origin, builder: (column) => ColumnOrderings(column));
}

class $$LoanPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get loanId =>
      $composableBuilder(column: $table.loanId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get settledMonth => $composableBuilder(
      column: $table.settledMonth, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);
}

class $$LoanPaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LoanPaymentsTable,
    LoanPaymentEntry,
    $$LoanPaymentsTableFilterComposer,
    $$LoanPaymentsTableOrderingComposer,
    $$LoanPaymentsTableAnnotationComposer,
    $$LoanPaymentsTableCreateCompanionBuilder,
    $$LoanPaymentsTableUpdateCompanionBuilder,
    (
      LoanPaymentEntry,
      BaseReferences<_$AppDatabase, $LoanPaymentsTable, LoanPaymentEntry>
    ),
    LoanPaymentEntry,
    PrefetchHooks Function()> {
  $$LoanPaymentsTableTableManager(_$AppDatabase db, $LoanPaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> loanId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String?> settledMonth = const Value.absent(),
            Value<String> origin = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LoanPaymentsCompanion(
            id: id,
            loanId: loanId,
            date: date,
            amount: amount,
            currency: currency,
            accountId: accountId,
            notes: notes,
            settledMonth: settledMonth,
            origin: origin,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String loanId,
            required String date,
            required double amount,
            required String currency,
            Value<String?> accountId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String?> settledMonth = const Value.absent(),
            Value<String> origin = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LoanPaymentsCompanion.insert(
            id: id,
            loanId: loanId,
            date: date,
            amount: amount,
            currency: currency,
            accountId: accountId,
            notes: notes,
            settledMonth: settledMonth,
            origin: origin,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LoanPaymentsTable, LoanPaymentEntry>(table),
                    BaseReferences<_$AppDatabase, $LoanPaymentsTable,
                        LoanPaymentEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LoanPaymentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LoanPaymentsTable,
    LoanPaymentEntry,
    $$LoanPaymentsTableFilterComposer,
    $$LoanPaymentsTableOrderingComposer,
    $$LoanPaymentsTableAnnotationComposer,
    $$LoanPaymentsTableCreateCompanionBuilder,
    $$LoanPaymentsTableUpdateCompanionBuilder,
    (
      LoanPaymentEntry,
      BaseReferences<_$AppDatabase, $LoanPaymentsTable, LoanPaymentEntry>
    ),
    LoanPaymentEntry,
    PrefetchHooks Function()>;
typedef $$TransactionPresetsTableCreateCompanionBuilder
    = TransactionPresetsCompanion Function({
  required String id,
  required String title,
  required String type,
  required double amount,
  required String accountId,
  required String categoryId,
  Value<String> currency,
  Value<String> note,
  required int colorValue,
  Value<int> iconCodePoint,
  Value<int> orderIndex,
  required String createdAt,
  Value<String?> toAccountId,
  Value<double?> toAmount,
  Value<String> amountMode,
  Value<String?> lastUsedAt,
  Value<int> rowid,
});
typedef $$TransactionPresetsTableUpdateCompanionBuilder
    = TransactionPresetsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> type,
  Value<double> amount,
  Value<String> accountId,
  Value<String> categoryId,
  Value<String> currency,
  Value<String> note,
  Value<int> colorValue,
  Value<int> iconCodePoint,
  Value<int> orderIndex,
  Value<String> createdAt,
  Value<String?> toAccountId,
  Value<double?> toAmount,
  Value<String> amountMode,
  Value<String?> lastUsedAt,
  Value<int> rowid,
});

class $$TransactionPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionPresetsTable> {
  $$TransactionPresetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get toAmount => $composableBuilder(
      column: $table.toAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amountMode => $composableBuilder(
      column: $table.amountMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));
}

class $$TransactionPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionPresetsTable> {
  $$TransactionPresetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get toAmount => $composableBuilder(
      column: $table.toAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amountMode => $composableBuilder(
      column: $table.amountMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));
}

class $$TransactionPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionPresetsTable> {
  $$TransactionPresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<int> get iconCodePoint => $composableBuilder(
      column: $table.iconCodePoint, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<double> get toAmount =>
      $composableBuilder(column: $table.toAmount, builder: (column) => column);

  GeneratedColumn<String> get amountMode => $composableBuilder(
      column: $table.amountMode, builder: (column) => column);

  GeneratedColumn<String> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => column);
}

class $$TransactionPresetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionPresetsTable,
    TransactionPresetEntry,
    $$TransactionPresetsTableFilterComposer,
    $$TransactionPresetsTableOrderingComposer,
    $$TransactionPresetsTableAnnotationComposer,
    $$TransactionPresetsTableCreateCompanionBuilder,
    $$TransactionPresetsTableUpdateCompanionBuilder,
    (
      TransactionPresetEntry,
      BaseReferences<_$AppDatabase, $TransactionPresetsTable,
          TransactionPresetEntry>
    ),
    TransactionPresetEntry,
    PrefetchHooks Function()> {
  $$TransactionPresetsTableTableManager(
      _$AppDatabase db, $TransactionPresetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionPresetsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<int> iconCodePoint = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> toAccountId = const Value.absent(),
            Value<double?> toAmount = const Value.absent(),
            Value<String> amountMode = const Value.absent(),
            Value<String?> lastUsedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionPresetsCompanion(
            id: id,
            title: title,
            type: type,
            amount: amount,
            accountId: accountId,
            categoryId: categoryId,
            currency: currency,
            note: note,
            colorValue: colorValue,
            iconCodePoint: iconCodePoint,
            orderIndex: orderIndex,
            createdAt: createdAt,
            toAccountId: toAccountId,
            toAmount: toAmount,
            amountMode: amountMode,
            lastUsedAt: lastUsedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String type,
            required double amount,
            required String accountId,
            required String categoryId,
            Value<String> currency = const Value.absent(),
            Value<String> note = const Value.absent(),
            required int colorValue,
            Value<int> iconCodePoint = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
            required String createdAt,
            Value<String?> toAccountId = const Value.absent(),
            Value<double?> toAmount = const Value.absent(),
            Value<String> amountMode = const Value.absent(),
            Value<String?> lastUsedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionPresetsCompanion.insert(
            id: id,
            title: title,
            type: type,
            amount: amount,
            accountId: accountId,
            categoryId: categoryId,
            currency: currency,
            note: note,
            colorValue: colorValue,
            iconCodePoint: iconCodePoint,
            orderIndex: orderIndex,
            createdAt: createdAt,
            toAccountId: toAccountId,
            toAmount: toAmount,
            amountMode: amountMode,
            lastUsedAt: lastUsedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionPresetsTable,
                        TransactionPresetEntry>(table),
                    BaseReferences<_$AppDatabase, $TransactionPresetsTable,
                        TransactionPresetEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionPresetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionPresetsTable,
    TransactionPresetEntry,
    $$TransactionPresetsTableFilterComposer,
    $$TransactionPresetsTableOrderingComposer,
    $$TransactionPresetsTableAnnotationComposer,
    $$TransactionPresetsTableCreateCompanionBuilder,
    $$TransactionPresetsTableUpdateCompanionBuilder,
    (
      TransactionPresetEntry,
      BaseReferences<_$AppDatabase, $TransactionPresetsTable,
          TransactionPresetEntry>
    ),
    TransactionPresetEntry,
    PrefetchHooks Function()>;
typedef $$TransactionSplitsTableCreateCompanionBuilder
    = TransactionSplitsCompanion Function({
  required String id,
  required String transactionId,
  required String categoryId,
  required double amount,
  Value<String> note,
  Value<int> rowid,
});
typedef $$TransactionSplitsTableUpdateCompanionBuilder
    = TransactionSplitsCompanion Function({
  Value<String> id,
  Value<String> transactionId,
  Value<String> categoryId,
  Value<double> amount,
  Value<String> note,
  Value<int> rowid,
});

class $$TransactionSplitsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));
}

class $$TransactionSplitsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));
}

class $$TransactionSplitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionSplitsTable> {
  $$TransactionSplitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$TransactionSplitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionSplitsTable,
    TransactionSplitEntry,
    $$TransactionSplitsTableFilterComposer,
    $$TransactionSplitsTableOrderingComposer,
    $$TransactionSplitsTableAnnotationComposer,
    $$TransactionSplitsTableCreateCompanionBuilder,
    $$TransactionSplitsTableUpdateCompanionBuilder,
    (
      TransactionSplitEntry,
      BaseReferences<_$AppDatabase, $TransactionSplitsTable,
          TransactionSplitEntry>
    ),
    TransactionSplitEntry,
    PrefetchHooks Function()> {
  $$TransactionSplitsTableTableManager(
      _$AppDatabase db, $TransactionSplitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionSplitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionSplitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionSplitsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> transactionId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionSplitsCompanion(
            id: id,
            transactionId: transactionId,
            categoryId: categoryId,
            amount: amount,
            note: note,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String transactionId,
            required String categoryId,
            required double amount,
            Value<String> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionSplitsCompanion.insert(
            id: id,
            transactionId: transactionId,
            categoryId: categoryId,
            amount: amount,
            note: note,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionSplitsTable, TransactionSplitEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $TransactionSplitsTable,
                        TransactionSplitEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionSplitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionSplitsTable,
    TransactionSplitEntry,
    $$TransactionSplitsTableFilterComposer,
    $$TransactionSplitsTableOrderingComposer,
    $$TransactionSplitsTableAnnotationComposer,
    $$TransactionSplitsTableCreateCompanionBuilder,
    $$TransactionSplitsTableUpdateCompanionBuilder,
    (
      TransactionSplitEntry,
      BaseReferences<_$AppDatabase, $TransactionSplitsTable,
          TransactionSplitEntry>
    ),
    TransactionSplitEntry,
    PrefetchHooks Function()>;
typedef $$TransactionAccountSplitsTableCreateCompanionBuilder
    = TransactionAccountSplitsCompanion Function({
  required String id,
  required String transactionId,
  required String accountId,
  required double amount,
  Value<int> rowid,
});
typedef $$TransactionAccountSplitsTableUpdateCompanionBuilder
    = TransactionAccountSplitsCompanion Function({
  Value<String> id,
  Value<String> transactionId,
  Value<String> accountId,
  Value<double> amount,
  Value<int> rowid,
});

class $$TransactionAccountSplitsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionAccountSplitsTable> {
  $$TransactionAccountSplitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));
}

class $$TransactionAccountSplitsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionAccountSplitsTable> {
  $$TransactionAccountSplitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));
}

class $$TransactionAccountSplitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionAccountSplitsTable> {
  $$TransactionAccountSplitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$TransactionAccountSplitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionAccountSplitsTable,
    TransactionAccountSplitEntry,
    $$TransactionAccountSplitsTableFilterComposer,
    $$TransactionAccountSplitsTableOrderingComposer,
    $$TransactionAccountSplitsTableAnnotationComposer,
    $$TransactionAccountSplitsTableCreateCompanionBuilder,
    $$TransactionAccountSplitsTableUpdateCompanionBuilder,
    (
      TransactionAccountSplitEntry,
      BaseReferences<_$AppDatabase, $TransactionAccountSplitsTable,
          TransactionAccountSplitEntry>
    ),
    TransactionAccountSplitEntry,
    PrefetchHooks Function()> {
  $$TransactionAccountSplitsTableTableManager(
      _$AppDatabase db, $TransactionAccountSplitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionAccountSplitsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionAccountSplitsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionAccountSplitsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> transactionId = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionAccountSplitsCompanion(
            id: id,
            transactionId: transactionId,
            accountId: accountId,
            amount: amount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String transactionId,
            required String accountId,
            required double amount,
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionAccountSplitsCompanion.insert(
            id: id,
            transactionId: transactionId,
            accountId: accountId,
            amount: amount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionAccountSplitsTable,
                        TransactionAccountSplitEntry>(table),
                    BaseReferences<
                        _$AppDatabase,
                        $TransactionAccountSplitsTable,
                        TransactionAccountSplitEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionAccountSplitsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $TransactionAccountSplitsTable,
        TransactionAccountSplitEntry,
        $$TransactionAccountSplitsTableFilterComposer,
        $$TransactionAccountSplitsTableOrderingComposer,
        $$TransactionAccountSplitsTableAnnotationComposer,
        $$TransactionAccountSplitsTableCreateCompanionBuilder,
        $$TransactionAccountSplitsTableUpdateCompanionBuilder,
        (
          TransactionAccountSplitEntry,
          BaseReferences<_$AppDatabase, $TransactionAccountSplitsTable,
              TransactionAccountSplitEntry>
        ),
        TransactionAccountSplitEntry,
        PrefetchHooks Function()>;
typedef $$CertificatesTableCreateCompanionBuilder = CertificatesCompanion
    Function({
  required String id,
  required String name,
  required double amount,
  Value<String> currency,
  required String startDate,
  required String endDate,
  required double interestRate,
  Value<String> collectionType,
  Value<int> collectionDay,
  Value<double?> customPayoutAmount,
  required String accountId,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<int> reminderEarlyEnabled,
  Value<String> notes,
  Value<int> isSettled,
  required String createdAt,
  Value<String?> lastCollectedDate,
  Value<double> totalCollectedAmount,
  Value<int> rowid,
});
typedef $$CertificatesTableUpdateCompanionBuilder = CertificatesCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<double> amount,
  Value<String> currency,
  Value<String> startDate,
  Value<String> endDate,
  Value<double> interestRate,
  Value<String> collectionType,
  Value<int> collectionDay,
  Value<double?> customPayoutAmount,
  Value<String> accountId,
  Value<int> reminderEnabled,
  Value<String> reminderTime,
  Value<int> reminderEarlyEnabled,
  Value<String> notes,
  Value<int> isSettled,
  Value<String> createdAt,
  Value<String?> lastCollectedDate,
  Value<double> totalCollectedAmount,
  Value<int> rowid,
});

class $$CertificatesTableFilterComposer
    extends Composer<_$AppDatabase, $CertificatesTable> {
  $$CertificatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get interestRate => $composableBuilder(
      column: $table.interestRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get collectionType => $composableBuilder(
      column: $table.collectionType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get collectionDay => $composableBuilder(
      column: $table.collectionDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get customPayoutAmount => $composableBuilder(
      column: $table.customPayoutAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEarlyEnabled => $composableBuilder(
      column: $table.reminderEarlyEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastCollectedDate => $composableBuilder(
      column: $table.lastCollectedDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalCollectedAmount => $composableBuilder(
      column: $table.totalCollectedAmount,
      builder: (column) => ColumnFilters(column));
}

class $$CertificatesTableOrderingComposer
    extends Composer<_$AppDatabase, $CertificatesTable> {
  $$CertificatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get interestRate => $composableBuilder(
      column: $table.interestRate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get collectionType => $composableBuilder(
      column: $table.collectionType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get collectionDay => $composableBuilder(
      column: $table.collectionDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get customPayoutAmount => $composableBuilder(
      column: $table.customPayoutAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEarlyEnabled => $composableBuilder(
      column: $table.reminderEarlyEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastCollectedDate => $composableBuilder(
      column: $table.lastCollectedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalCollectedAmount => $composableBuilder(
      column: $table.totalCollectedAmount,
      builder: (column) => ColumnOrderings(column));
}

class $$CertificatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CertificatesTable> {
  $$CertificatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<double> get interestRate => $composableBuilder(
      column: $table.interestRate, builder: (column) => column);

  GeneratedColumn<String> get collectionType => $composableBuilder(
      column: $table.collectionType, builder: (column) => column);

  GeneratedColumn<int> get collectionDay => $composableBuilder(
      column: $table.collectionDay, builder: (column) => column);

  GeneratedColumn<double> get customPayoutAmount => $composableBuilder(
      column: $table.customPayoutAmount, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<int> get reminderEarlyEnabled => $composableBuilder(
      column: $table.reminderEarlyEnabled, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get lastCollectedDate => $composableBuilder(
      column: $table.lastCollectedDate, builder: (column) => column);

  GeneratedColumn<double> get totalCollectedAmount => $composableBuilder(
      column: $table.totalCollectedAmount, builder: (column) => column);
}

class $$CertificatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CertificatesTable,
    CertificateEntry,
    $$CertificatesTableFilterComposer,
    $$CertificatesTableOrderingComposer,
    $$CertificatesTableAnnotationComposer,
    $$CertificatesTableCreateCompanionBuilder,
    $$CertificatesTableUpdateCompanionBuilder,
    (
      CertificateEntry,
      BaseReferences<_$AppDatabase, $CertificatesTable, CertificateEntry>
    ),
    CertificateEntry,
    PrefetchHooks Function()> {
  $$CertificatesTableTableManager(_$AppDatabase db, $CertificatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CertificatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CertificatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CertificatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String> endDate = const Value.absent(),
            Value<double> interestRate = const Value.absent(),
            Value<String> collectionType = const Value.absent(),
            Value<int> collectionDay = const Value.absent(),
            Value<double?> customPayoutAmount = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> reminderEarlyEnabled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> lastCollectedDate = const Value.absent(),
            Value<double> totalCollectedAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CertificatesCompanion(
            id: id,
            name: name,
            amount: amount,
            currency: currency,
            startDate: startDate,
            endDate: endDate,
            interestRate: interestRate,
            collectionType: collectionType,
            collectionDay: collectionDay,
            customPayoutAmount: customPayoutAmount,
            accountId: accountId,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            reminderEarlyEnabled: reminderEarlyEnabled,
            notes: notes,
            isSettled: isSettled,
            createdAt: createdAt,
            lastCollectedDate: lastCollectedDate,
            totalCollectedAmount: totalCollectedAmount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double amount,
            Value<String> currency = const Value.absent(),
            required String startDate,
            required String endDate,
            required double interestRate,
            Value<String> collectionType = const Value.absent(),
            Value<int> collectionDay = const Value.absent(),
            Value<double?> customPayoutAmount = const Value.absent(),
            required String accountId,
            Value<int> reminderEnabled = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> reminderEarlyEnabled = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<int> isSettled = const Value.absent(),
            required String createdAt,
            Value<String?> lastCollectedDate = const Value.absent(),
            Value<double> totalCollectedAmount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CertificatesCompanion.insert(
            id: id,
            name: name,
            amount: amount,
            currency: currency,
            startDate: startDate,
            endDate: endDate,
            interestRate: interestRate,
            collectionType: collectionType,
            collectionDay: collectionDay,
            customPayoutAmount: customPayoutAmount,
            accountId: accountId,
            reminderEnabled: reminderEnabled,
            reminderTime: reminderTime,
            reminderEarlyEnabled: reminderEarlyEnabled,
            notes: notes,
            isSettled: isSettled,
            createdAt: createdAt,
            lastCollectedDate: lastCollectedDate,
            totalCollectedAmount: totalCollectedAmount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CertificatesTable, CertificateEntry>(table),
                    BaseReferences<_$AppDatabase, $CertificatesTable,
                        CertificateEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CertificatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CertificatesTable,
    CertificateEntry,
    $$CertificatesTableFilterComposer,
    $$CertificatesTableOrderingComposer,
    $$CertificatesTableAnnotationComposer,
    $$CertificatesTableCreateCompanionBuilder,
    $$CertificatesTableUpdateCompanionBuilder,
    (
      CertificateEntry,
      BaseReferences<_$AppDatabase, $CertificatesTable, CertificateEntry>
    ),
    CertificateEntry,
    PrefetchHooks Function()>;
typedef $$Gam3yasTableCreateCompanionBuilder = Gam3yasCompanion Function({
  required String id,
  required String name,
  required double monthlyAmount,
  required int durationMonths,
  required String startDate,
  Value<int> monthsPaid,
  Value<int> turnMonth,
  Value<int> turnMonthSet,
  Value<String?> accountId,
  Value<String> currency,
  Value<int> payoutReceived,
  Value<String> notes,
  required String createdAt,
  Value<int> memberCount,
  Value<double?> adminFee,
  Value<String> frequency,
  Value<int> reminderEnabled,
  Value<int> reminderDay,
  Value<String> reminderTime,
  Value<int> autoPay,
  Value<int> rowid,
});
typedef $$Gam3yasTableUpdateCompanionBuilder = Gam3yasCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<double> monthlyAmount,
  Value<int> durationMonths,
  Value<String> startDate,
  Value<int> monthsPaid,
  Value<int> turnMonth,
  Value<int> turnMonthSet,
  Value<String?> accountId,
  Value<String> currency,
  Value<int> payoutReceived,
  Value<String> notes,
  Value<String> createdAt,
  Value<int> memberCount,
  Value<double?> adminFee,
  Value<String> frequency,
  Value<int> reminderEnabled,
  Value<int> reminderDay,
  Value<String> reminderTime,
  Value<int> autoPay,
  Value<int> rowid,
});

class $$Gam3yasTableFilterComposer
    extends Composer<_$AppDatabase, $Gam3yasTable> {
  $$Gam3yasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monthlyAmount => $composableBuilder(
      column: $table.monthlyAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationMonths => $composableBuilder(
      column: $table.durationMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthsPaid => $composableBuilder(
      column: $table.monthsPaid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get turnMonth => $composableBuilder(
      column: $table.turnMonth, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get turnMonthSet => $composableBuilder(
      column: $table.turnMonthSet, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get payoutReceived => $composableBuilder(
      column: $table.payoutReceived,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get adminFee => $composableBuilder(
      column: $table.adminFee, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoPay => $composableBuilder(
      column: $table.autoPay, builder: (column) => ColumnFilters(column));
}

class $$Gam3yasTableOrderingComposer
    extends Composer<_$AppDatabase, $Gam3yasTable> {
  $$Gam3yasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monthlyAmount => $composableBuilder(
      column: $table.monthlyAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationMonths => $composableBuilder(
      column: $table.durationMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthsPaid => $composableBuilder(
      column: $table.monthsPaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get turnMonth => $composableBuilder(
      column: $table.turnMonth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get turnMonthSet => $composableBuilder(
      column: $table.turnMonthSet,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get payoutReceived => $composableBuilder(
      column: $table.payoutReceived,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get adminFee => $composableBuilder(
      column: $table.adminFee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoPay => $composableBuilder(
      column: $table.autoPay, builder: (column) => ColumnOrderings(column));
}

class $$Gam3yasTableAnnotationComposer
    extends Composer<_$AppDatabase, $Gam3yasTable> {
  $$Gam3yasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get monthlyAmount => $composableBuilder(
      column: $table.monthlyAmount, builder: (column) => column);

  GeneratedColumn<int> get durationMonths => $composableBuilder(
      column: $table.durationMonths, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get monthsPaid => $composableBuilder(
      column: $table.monthsPaid, builder: (column) => column);

  GeneratedColumn<int> get turnMonth =>
      $composableBuilder(column: $table.turnMonth, builder: (column) => column);

  GeneratedColumn<int> get turnMonthSet => $composableBuilder(
      column: $table.turnMonthSet, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get payoutReceived => $composableBuilder(
      column: $table.payoutReceived, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get memberCount => $composableBuilder(
      column: $table.memberCount, builder: (column) => column);

  GeneratedColumn<double> get adminFee =>
      $composableBuilder(column: $table.adminFee, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<int> get reminderEnabled => $composableBuilder(
      column: $table.reminderEnabled, builder: (column) => column);

  GeneratedColumn<int> get reminderDay => $composableBuilder(
      column: $table.reminderDay, builder: (column) => column);

  GeneratedColumn<String> get reminderTime => $composableBuilder(
      column: $table.reminderTime, builder: (column) => column);

  GeneratedColumn<int> get autoPay =>
      $composableBuilder(column: $table.autoPay, builder: (column) => column);
}

class $$Gam3yasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $Gam3yasTable,
    Gam3yaEntry,
    $$Gam3yasTableFilterComposer,
    $$Gam3yasTableOrderingComposer,
    $$Gam3yasTableAnnotationComposer,
    $$Gam3yasTableCreateCompanionBuilder,
    $$Gam3yasTableUpdateCompanionBuilder,
    (Gam3yaEntry, BaseReferences<_$AppDatabase, $Gam3yasTable, Gam3yaEntry>),
    Gam3yaEntry,
    PrefetchHooks Function()> {
  $$Gam3yasTableTableManager(_$AppDatabase db, $Gam3yasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$Gam3yasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$Gam3yasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$Gam3yasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> monthlyAmount = const Value.absent(),
            Value<int> durationMonths = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<int> monthsPaid = const Value.absent(),
            Value<int> turnMonth = const Value.absent(),
            Value<int> turnMonthSet = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<int> payoutReceived = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> memberCount = const Value.absent(),
            Value<double?> adminFee = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<int> reminderDay = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> autoPay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              Gam3yasCompanion(
            id: id,
            name: name,
            monthlyAmount: monthlyAmount,
            durationMonths: durationMonths,
            startDate: startDate,
            monthsPaid: monthsPaid,
            turnMonth: turnMonth,
            turnMonthSet: turnMonthSet,
            accountId: accountId,
            currency: currency,
            payoutReceived: payoutReceived,
            notes: notes,
            createdAt: createdAt,
            memberCount: memberCount,
            adminFee: adminFee,
            frequency: frequency,
            reminderEnabled: reminderEnabled,
            reminderDay: reminderDay,
            reminderTime: reminderTime,
            autoPay: autoPay,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required double monthlyAmount,
            required int durationMonths,
            required String startDate,
            Value<int> monthsPaid = const Value.absent(),
            Value<int> turnMonth = const Value.absent(),
            Value<int> turnMonthSet = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<int> payoutReceived = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<int> memberCount = const Value.absent(),
            Value<double?> adminFee = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<int> reminderEnabled = const Value.absent(),
            Value<int> reminderDay = const Value.absent(),
            Value<String> reminderTime = const Value.absent(),
            Value<int> autoPay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              Gam3yasCompanion.insert(
            id: id,
            name: name,
            monthlyAmount: monthlyAmount,
            durationMonths: durationMonths,
            startDate: startDate,
            monthsPaid: monthsPaid,
            turnMonth: turnMonth,
            turnMonthSet: turnMonthSet,
            accountId: accountId,
            currency: currency,
            payoutReceived: payoutReceived,
            notes: notes,
            createdAt: createdAt,
            memberCount: memberCount,
            adminFee: adminFee,
            frequency: frequency,
            reminderEnabled: reminderEnabled,
            reminderDay: reminderDay,
            reminderTime: reminderTime,
            autoPay: autoPay,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$Gam3yasTable, Gam3yaEntry>(table),
                    BaseReferences<_$AppDatabase, $Gam3yasTable, Gam3yaEntry>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$Gam3yasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $Gam3yasTable,
    Gam3yaEntry,
    $$Gam3yasTableFilterComposer,
    $$Gam3yasTableOrderingComposer,
    $$Gam3yasTableAnnotationComposer,
    $$Gam3yasTableCreateCompanionBuilder,
    $$Gam3yasTableUpdateCompanionBuilder,
    (Gam3yaEntry, BaseReferences<_$AppDatabase, $Gam3yasTable, Gam3yaEntry>),
    Gam3yaEntry,
    PrefetchHooks Function()>;
typedef $$Gam3yaPaymentsTableCreateCompanionBuilder = Gam3yaPaymentsCompanion
    Function({
  required String id,
  required String gam3yaId,
  required int monthIndex,
  Value<String?> transactionId,
  required String date,
  required double amount,
  Value<String> currency,
  Value<String?> accountId,
  Value<String> notes,
  required String createdAt,
  Value<int> rowid,
});
typedef $$Gam3yaPaymentsTableUpdateCompanionBuilder = Gam3yaPaymentsCompanion
    Function({
  Value<String> id,
  Value<String> gam3yaId,
  Value<int> monthIndex,
  Value<String?> transactionId,
  Value<String> date,
  Value<double> amount,
  Value<String> currency,
  Value<String?> accountId,
  Value<String> notes,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$Gam3yaPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $Gam3yaPaymentsTable> {
  $$Gam3yaPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gam3yaId => $composableBuilder(
      column: $table.gam3yaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthIndex => $composableBuilder(
      column: $table.monthIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$Gam3yaPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $Gam3yaPaymentsTable> {
  $$Gam3yaPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gam3yaId => $composableBuilder(
      column: $table.gam3yaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthIndex => $composableBuilder(
      column: $table.monthIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$Gam3yaPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $Gam3yaPaymentsTable> {
  $$Gam3yaPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gam3yaId =>
      $composableBuilder(column: $table.gam3yaId, builder: (column) => column);

  GeneratedColumn<int> get monthIndex => $composableBuilder(
      column: $table.monthIndex, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$Gam3yaPaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $Gam3yaPaymentsTable,
    Gam3yaPayment,
    $$Gam3yaPaymentsTableFilterComposer,
    $$Gam3yaPaymentsTableOrderingComposer,
    $$Gam3yaPaymentsTableAnnotationComposer,
    $$Gam3yaPaymentsTableCreateCompanionBuilder,
    $$Gam3yaPaymentsTableUpdateCompanionBuilder,
    (
      Gam3yaPayment,
      BaseReferences<_$AppDatabase, $Gam3yaPaymentsTable, Gam3yaPayment>
    ),
    Gam3yaPayment,
    PrefetchHooks Function()> {
  $$Gam3yaPaymentsTableTableManager(
      _$AppDatabase db, $Gam3yaPaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$Gam3yaPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$Gam3yaPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$Gam3yaPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> gam3yaId = const Value.absent(),
            Value<int> monthIndex = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              Gam3yaPaymentsCompanion(
            id: id,
            gam3yaId: gam3yaId,
            monthIndex: monthIndex,
            transactionId: transactionId,
            date: date,
            amount: amount,
            currency: currency,
            accountId: accountId,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String gam3yaId,
            required int monthIndex,
            Value<String?> transactionId = const Value.absent(),
            required String date,
            required double amount,
            Value<String> currency = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              Gam3yaPaymentsCompanion.insert(
            id: id,
            gam3yaId: gam3yaId,
            monthIndex: monthIndex,
            transactionId: transactionId,
            date: date,
            amount: amount,
            currency: currency,
            accountId: accountId,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$Gam3yaPaymentsTable, Gam3yaPayment>(table),
                    BaseReferences<_$AppDatabase, $Gam3yaPaymentsTable,
                        Gam3yaPayment>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$Gam3yaPaymentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $Gam3yaPaymentsTable,
    Gam3yaPayment,
    $$Gam3yaPaymentsTableFilterComposer,
    $$Gam3yaPaymentsTableOrderingComposer,
    $$Gam3yaPaymentsTableAnnotationComposer,
    $$Gam3yaPaymentsTableCreateCompanionBuilder,
    $$Gam3yaPaymentsTableUpdateCompanionBuilder,
    (
      Gam3yaPayment,
      BaseReferences<_$AppDatabase, $Gam3yaPaymentsTable, Gam3yaPayment>
    ),
    Gam3yaPayment,
    PrefetchHooks Function()>;
typedef $$LendedPaymentsTableCreateCompanionBuilder = LendedPaymentsCompanion
    Function({
  required String id,
  required String lendedId,
  required double amount,
  required String date,
  Value<String> notes,
  required String createdAt,
  Value<String?> accountId,
  Value<bool> noTransaction,
  Value<int> rowid,
});
typedef $$LendedPaymentsTableUpdateCompanionBuilder = LendedPaymentsCompanion
    Function({
  Value<String> id,
  Value<String> lendedId,
  Value<double> amount,
  Value<String> date,
  Value<String> notes,
  Value<String> createdAt,
  Value<String?> accountId,
  Value<bool> noTransaction,
  Value<int> rowid,
});

class $$LendedPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LendedPaymentsTable> {
  $$LendedPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lendedId => $composableBuilder(
      column: $table.lendedId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noTransaction => $composableBuilder(
      column: $table.noTransaction, builder: (column) => ColumnFilters(column));
}

class $$LendedPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LendedPaymentsTable> {
  $$LendedPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lendedId => $composableBuilder(
      column: $table.lendedId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noTransaction => $composableBuilder(
      column: $table.noTransaction,
      builder: (column) => ColumnOrderings(column));
}

class $$LendedPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LendedPaymentsTable> {
  $$LendedPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lendedId =>
      $composableBuilder(column: $table.lendedId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<bool> get noTransaction => $composableBuilder(
      column: $table.noTransaction, builder: (column) => column);
}

class $$LendedPaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LendedPaymentsTable,
    LendedPaymentRow,
    $$LendedPaymentsTableFilterComposer,
    $$LendedPaymentsTableOrderingComposer,
    $$LendedPaymentsTableAnnotationComposer,
    $$LendedPaymentsTableCreateCompanionBuilder,
    $$LendedPaymentsTableUpdateCompanionBuilder,
    (
      LendedPaymentRow,
      BaseReferences<_$AppDatabase, $LendedPaymentsTable, LendedPaymentRow>
    ),
    LendedPaymentRow,
    PrefetchHooks Function()> {
  $$LendedPaymentsTableTableManager(
      _$AppDatabase db, $LendedPaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LendedPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LendedPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LendedPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> lendedId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<bool> noTransaction = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedPaymentsCompanion(
            id: id,
            lendedId: lendedId,
            amount: amount,
            date: date,
            notes: notes,
            createdAt: createdAt,
            accountId: accountId,
            noTransaction: noTransaction,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String lendedId,
            required double amount,
            required String date,
            Value<String> notes = const Value.absent(),
            required String createdAt,
            Value<String?> accountId = const Value.absent(),
            Value<bool> noTransaction = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LendedPaymentsCompanion.insert(
            id: id,
            lendedId: lendedId,
            amount: amount,
            date: date,
            notes: notes,
            createdAt: createdAt,
            accountId: accountId,
            noTransaction: noTransaction,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LendedPaymentsTable, LendedPaymentRow>(table),
                    BaseReferences<_$AppDatabase, $LendedPaymentsTable,
                        LendedPaymentRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LendedPaymentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LendedPaymentsTable,
    LendedPaymentRow,
    $$LendedPaymentsTableFilterComposer,
    $$LendedPaymentsTableOrderingComposer,
    $$LendedPaymentsTableAnnotationComposer,
    $$LendedPaymentsTableCreateCompanionBuilder,
    $$LendedPaymentsTableUpdateCompanionBuilder,
    (
      LendedPaymentRow,
      BaseReferences<_$AppDatabase, $LendedPaymentsTable, LendedPaymentRow>
    ),
    LendedPaymentRow,
    PrefetchHooks Function()>;
typedef $$BalanceEditsTableCreateCompanionBuilder = BalanceEditsCompanion
    Function({
  required String id,
  required String accountId,
  required double oldBalance,
  required double newBalance,
  required double delta,
  required String source,
  Value<String?> transactionId,
  Value<String?> note,
  required String createdAt,
  Value<int> rowid,
});
typedef $$BalanceEditsTableUpdateCompanionBuilder = BalanceEditsCompanion
    Function({
  Value<String> id,
  Value<String> accountId,
  Value<double> oldBalance,
  Value<double> newBalance,
  Value<double> delta,
  Value<String> source,
  Value<String?> transactionId,
  Value<String?> note,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$BalanceEditsTableFilterComposer
    extends Composer<_$AppDatabase, $BalanceEditsTable> {
  $$BalanceEditsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get oldBalance => $composableBuilder(
      column: $table.oldBalance, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get newBalance => $composableBuilder(
      column: $table.newBalance, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get delta => $composableBuilder(
      column: $table.delta, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$BalanceEditsTableOrderingComposer
    extends Composer<_$AppDatabase, $BalanceEditsTable> {
  $$BalanceEditsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get oldBalance => $composableBuilder(
      column: $table.oldBalance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get newBalance => $composableBuilder(
      column: $table.newBalance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get delta => $composableBuilder(
      column: $table.delta, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$BalanceEditsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BalanceEditsTable> {
  $$BalanceEditsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<double> get oldBalance => $composableBuilder(
      column: $table.oldBalance, builder: (column) => column);

  GeneratedColumn<double> get newBalance => $composableBuilder(
      column: $table.newBalance, builder: (column) => column);

  GeneratedColumn<double> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BalanceEditsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BalanceEditsTable,
    BalanceEditEntry,
    $$BalanceEditsTableFilterComposer,
    $$BalanceEditsTableOrderingComposer,
    $$BalanceEditsTableAnnotationComposer,
    $$BalanceEditsTableCreateCompanionBuilder,
    $$BalanceEditsTableUpdateCompanionBuilder,
    (
      BalanceEditEntry,
      BaseReferences<_$AppDatabase, $BalanceEditsTable, BalanceEditEntry>
    ),
    BalanceEditEntry,
    PrefetchHooks Function()> {
  $$BalanceEditsTableTableManager(_$AppDatabase db, $BalanceEditsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BalanceEditsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BalanceEditsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BalanceEditsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<double> oldBalance = const Value.absent(),
            Value<double> newBalance = const Value.absent(),
            Value<double> delta = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BalanceEditsCompanion(
            id: id,
            accountId: accountId,
            oldBalance: oldBalance,
            newBalance: newBalance,
            delta: delta,
            source: source,
            transactionId: transactionId,
            note: note,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String accountId,
            required double oldBalance,
            required double newBalance,
            required double delta,
            required String source,
            Value<String?> transactionId = const Value.absent(),
            Value<String?> note = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BalanceEditsCompanion.insert(
            id: id,
            accountId: accountId,
            oldBalance: oldBalance,
            newBalance: newBalance,
            delta: delta,
            source: source,
            transactionId: transactionId,
            note: note,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BalanceEditsTable, BalanceEditEntry>(table),
                    BaseReferences<_$AppDatabase, $BalanceEditsTable,
                        BalanceEditEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BalanceEditsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BalanceEditsTable,
    BalanceEditEntry,
    $$BalanceEditsTableFilterComposer,
    $$BalanceEditsTableOrderingComposer,
    $$BalanceEditsTableAnnotationComposer,
    $$BalanceEditsTableCreateCompanionBuilder,
    $$BalanceEditsTableUpdateCompanionBuilder,
    (
      BalanceEditEntry,
      BaseReferences<_$AppDatabase, $BalanceEditsTable, BalanceEditEntry>
    ),
    BalanceEditEntry,
    PrefetchHooks Function()>;
typedef $$BillSharesTableCreateCompanionBuilder = BillSharesCompanion Function({
  required String id,
  required String transactionId,
  Value<String?> personId,
  Value<String> name,
  required double amount,
  Value<String> kind,
  Value<String?> accountId,
  Value<String?> settledTransactionId,
  Value<String?> lendedId,
  Value<String?> dueDate,
  required String createdAt,
  Value<int> rowid,
});
typedef $$BillSharesTableUpdateCompanionBuilder = BillSharesCompanion Function({
  Value<String> id,
  Value<String> transactionId,
  Value<String?> personId,
  Value<String> name,
  Value<double> amount,
  Value<String> kind,
  Value<String?> accountId,
  Value<String?> settledTransactionId,
  Value<String?> lendedId,
  Value<String?> dueDate,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$BillSharesTableFilterComposer
    extends Composer<_$AppDatabase, $BillSharesTable> {
  $$BillSharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get personId => $composableBuilder(
      column: $table.personId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settledTransactionId => $composableBuilder(
      column: $table.settledTransactionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lendedId => $composableBuilder(
      column: $table.lendedId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$BillSharesTableOrderingComposer
    extends Composer<_$AppDatabase, $BillSharesTable> {
  $$BillSharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get personId => $composableBuilder(
      column: $table.personId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settledTransactionId => $composableBuilder(
      column: $table.settledTransactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lendedId => $composableBuilder(
      column: $table.lendedId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$BillSharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillSharesTable> {
  $$BillSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get personId =>
      $composableBuilder(column: $table.personId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get settledTransactionId => $composableBuilder(
      column: $table.settledTransactionId, builder: (column) => column);

  GeneratedColumn<String> get lendedId =>
      $composableBuilder(column: $table.lendedId, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BillSharesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BillSharesTable,
    BillShareEntry,
    $$BillSharesTableFilterComposer,
    $$BillSharesTableOrderingComposer,
    $$BillSharesTableAnnotationComposer,
    $$BillSharesTableCreateCompanionBuilder,
    $$BillSharesTableUpdateCompanionBuilder,
    (
      BillShareEntry,
      BaseReferences<_$AppDatabase, $BillSharesTable, BillShareEntry>
    ),
    BillShareEntry,
    PrefetchHooks Function()> {
  $$BillSharesTableTableManager(_$AppDatabase db, $BillSharesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillSharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> transactionId = const Value.absent(),
            Value<String?> personId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> settledTransactionId = const Value.absent(),
            Value<String?> lendedId = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BillSharesCompanion(
            id: id,
            transactionId: transactionId,
            personId: personId,
            name: name,
            amount: amount,
            kind: kind,
            accountId: accountId,
            settledTransactionId: settledTransactionId,
            lendedId: lendedId,
            dueDate: dueDate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String transactionId,
            Value<String?> personId = const Value.absent(),
            Value<String> name = const Value.absent(),
            required double amount,
            Value<String> kind = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> settledTransactionId = const Value.absent(),
            Value<String?> lendedId = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BillSharesCompanion.insert(
            id: id,
            transactionId: transactionId,
            personId: personId,
            name: name,
            amount: amount,
            kind: kind,
            accountId: accountId,
            settledTransactionId: settledTransactionId,
            lendedId: lendedId,
            dueDate: dueDate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BillSharesTable, BillShareEntry>(table),
                    BaseReferences<_$AppDatabase, $BillSharesTable,
                        BillShareEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BillSharesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BillSharesTable,
    BillShareEntry,
    $$BillSharesTableFilterComposer,
    $$BillSharesTableOrderingComposer,
    $$BillSharesTableAnnotationComposer,
    $$BillSharesTableCreateCompanionBuilder,
    $$BillSharesTableUpdateCompanionBuilder,
    (
      BillShareEntry,
      BaseReferences<_$AppDatabase, $BillSharesTable, BillShareEntry>
    ),
    BillShareEntry,
    PrefetchHooks Function()>;
typedef $$ActivityLogTableCreateCompanionBuilder = ActivityLogCompanion
    Function({
  required String id,
  required String at,
  required String action,
  required String kind,
  Value<String?> objectId,
  required String label,
  Value<String> detail,
  Value<int> rowid,
});
typedef $$ActivityLogTableUpdateCompanionBuilder = ActivityLogCompanion
    Function({
  Value<String> id,
  Value<String> at,
  Value<String> action,
  Value<String> kind,
  Value<String?> objectId,
  Value<String> label,
  Value<String> detail,
  Value<int> rowid,
});

class $$ActivityLogTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get objectId => $composableBuilder(
      column: $table.objectId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnFilters(column));
}

class $$ActivityLogTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get objectId => $composableBuilder(
      column: $table.objectId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail => $composableBuilder(
      column: $table.detail, builder: (column) => ColumnOrderings(column));
}

class $$ActivityLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogTable> {
  $$ActivityLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get objectId =>
      $composableBuilder(column: $table.objectId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$ActivityLogTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ActivityLogTable,
    ActivityLogEntry,
    $$ActivityLogTableFilterComposer,
    $$ActivityLogTableOrderingComposer,
    $$ActivityLogTableAnnotationComposer,
    $$ActivityLogTableCreateCompanionBuilder,
    $$ActivityLogTableUpdateCompanionBuilder,
    (
      ActivityLogEntry,
      BaseReferences<_$AppDatabase, $ActivityLogTable, ActivityLogEntry>
    ),
    ActivityLogEntry,
    PrefetchHooks Function()> {
  $$ActivityLogTableTableManager(_$AppDatabase db, $ActivityLogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> at = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> objectId = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<String> detail = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ActivityLogCompanion(
            id: id,
            at: at,
            action: action,
            kind: kind,
            objectId: objectId,
            label: label,
            detail: detail,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String at,
            required String action,
            required String kind,
            Value<String?> objectId = const Value.absent(),
            required String label,
            Value<String> detail = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ActivityLogCompanion.insert(
            id: id,
            at: at,
            action: action,
            kind: kind,
            objectId: objectId,
            label: label,
            detail: detail,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ActivityLogTable, ActivityLogEntry>(table),
                    BaseReferences<_$AppDatabase, $ActivityLogTable,
                        ActivityLogEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ActivityLogTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ActivityLogTable,
    ActivityLogEntry,
    $$ActivityLogTableFilterComposer,
    $$ActivityLogTableOrderingComposer,
    $$ActivityLogTableAnnotationComposer,
    $$ActivityLogTableCreateCompanionBuilder,
    $$ActivityLogTableUpdateCompanionBuilder,
    (
      ActivityLogEntry,
      BaseReferences<_$AppDatabase, $ActivityLogTable, ActivityLogEntry>
    ),
    ActivityLogEntry,
    PrefetchHooks Function()>;
typedef $$BankMessagesTableCreateCompanionBuilder = BankMessagesCompanion
    Function({
  required String id,
  required String sender,
  required String body,
  required String receivedAt,
  required String storedAt,
  Value<String> state,
  Value<String?> parseJson,
  Value<String?> transactionId,
  Value<String?> decidedAt,
  Value<int> rowid,
});
typedef $$BankMessagesTableUpdateCompanionBuilder = BankMessagesCompanion
    Function({
  Value<String> id,
  Value<String> sender,
  Value<String> body,
  Value<String> receivedAt,
  Value<String> storedAt,
  Value<String> state,
  Value<String?> parseJson,
  Value<String?> transactionId,
  Value<String?> decidedAt,
  Value<int> rowid,
});

class $$BankMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $BankMessagesTable> {
  $$BankMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storedAt => $composableBuilder(
      column: $table.storedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parseJson => $composableBuilder(
      column: $table.parseJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnFilters(column));
}

class $$BankMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $BankMessagesTable> {
  $$BankMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storedAt => $composableBuilder(
      column: $table.storedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parseJson => $composableBuilder(
      column: $table.parseJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId => $composableBuilder(
      column: $table.transactionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnOrderings(column));
}

class $$BankMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankMessagesTable> {
  $$BankMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get receivedAt => $composableBuilder(
      column: $table.receivedAt, builder: (column) => column);

  GeneratedColumn<String> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get parseJson =>
      $composableBuilder(column: $table.parseJson, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
      column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);
}

class $$BankMessagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BankMessagesTable,
    BankMessageEntry,
    $$BankMessagesTableFilterComposer,
    $$BankMessagesTableOrderingComposer,
    $$BankMessagesTableAnnotationComposer,
    $$BankMessagesTableCreateCompanionBuilder,
    $$BankMessagesTableUpdateCompanionBuilder,
    (
      BankMessageEntry,
      BaseReferences<_$AppDatabase, $BankMessagesTable, BankMessageEntry>
    ),
    BankMessageEntry,
    PrefetchHooks Function()> {
  $$BankMessagesTableTableManager(_$AppDatabase db, $BankMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> sender = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String> receivedAt = const Value.absent(),
            Value<String> storedAt = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<String?> parseJson = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String?> decidedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BankMessagesCompanion(
            id: id,
            sender: sender,
            body: body,
            receivedAt: receivedAt,
            storedAt: storedAt,
            state: state,
            parseJson: parseJson,
            transactionId: transactionId,
            decidedAt: decidedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String sender,
            required String body,
            required String receivedAt,
            required String storedAt,
            Value<String> state = const Value.absent(),
            Value<String?> parseJson = const Value.absent(),
            Value<String?> transactionId = const Value.absent(),
            Value<String?> decidedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BankMessagesCompanion.insert(
            id: id,
            sender: sender,
            body: body,
            receivedAt: receivedAt,
            storedAt: storedAt,
            state: state,
            parseJson: parseJson,
            transactionId: transactionId,
            decidedAt: decidedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BankMessagesTable, BankMessageEntry>(table),
                    BaseReferences<_$AppDatabase, $BankMessagesTable,
                        BankMessageEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BankMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BankMessagesTable,
    BankMessageEntry,
    $$BankMessagesTableFilterComposer,
    $$BankMessagesTableOrderingComposer,
    $$BankMessagesTableAnnotationComposer,
    $$BankMessagesTableCreateCompanionBuilder,
    $$BankMessagesTableUpdateCompanionBuilder,
    (
      BankMessageEntry,
      BaseReferences<_$AppDatabase, $BankMessagesTable, BankMessageEntry>
    ),
    BankMessageEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$RecurringPaymentsTableTableManager get recurringPayments =>
      $$RecurringPaymentsTableTableManager(_db, _db.recurringPayments);
  $$WishlistTableTableManager get wishlist =>
      $$WishlistTableTableManager(_db, _db.wishlist);
  $$AssetItemsTableTableManager get assetItems =>
      $$AssetItemsTableTableManager(_db, _db.assetItems);
  $$NetWorthSnapshotsTableTableManager get netWorthSnapshots =>
      $$NetWorthSnapshotsTableTableManager(_db, _db.netWorthSnapshots);
  $$LendedPeopleTableTableManager get lendedPeople =>
      $$LendedPeopleTableTableManager(_db, _db.lendedPeople);
  $$TrashItemsTableTableManager get trashItems =>
      $$TrashItemsTableTableManager(_db, _db.trashItems);
  $$LendedMoneyTableTableTableManager get lendedMoneyTable =>
      $$LendedMoneyTableTableTableManager(_db, _db.lendedMoneyTable);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$RecurringHistoryTableTableManager get recurringHistory =>
      $$RecurringHistoryTableTableManager(_db, _db.recurringHistory);
  $$SavingsGoalsTableTableManager get savingsGoals =>
      $$SavingsGoalsTableTableManager(_db, _db.savingsGoals);
  $$SavingsContributionsTableTableManager get savingsContributions =>
      $$SavingsContributionsTableTableManager(_db, _db.savingsContributions);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$LoanPaymentsTableTableManager get loanPayments =>
      $$LoanPaymentsTableTableManager(_db, _db.loanPayments);
  $$TransactionPresetsTableTableManager get transactionPresets =>
      $$TransactionPresetsTableTableManager(_db, _db.transactionPresets);
  $$TransactionSplitsTableTableManager get transactionSplits =>
      $$TransactionSplitsTableTableManager(_db, _db.transactionSplits);
  $$TransactionAccountSplitsTableTableManager get transactionAccountSplits =>
      $$TransactionAccountSplitsTableTableManager(
          _db, _db.transactionAccountSplits);
  $$CertificatesTableTableManager get certificates =>
      $$CertificatesTableTableManager(_db, _db.certificates);
  $$Gam3yasTableTableManager get gam3yas =>
      $$Gam3yasTableTableManager(_db, _db.gam3yas);
  $$Gam3yaPaymentsTableTableManager get gam3yaPayments =>
      $$Gam3yaPaymentsTableTableManager(_db, _db.gam3yaPayments);
  $$LendedPaymentsTableTableManager get lendedPayments =>
      $$LendedPaymentsTableTableManager(_db, _db.lendedPayments);
  $$BalanceEditsTableTableManager get balanceEdits =>
      $$BalanceEditsTableTableManager(_db, _db.balanceEdits);
  $$BillSharesTableTableManager get billShares =>
      $$BillSharesTableTableManager(_db, _db.billShares);
  $$ActivityLogTableTableManager get activityLog =>
      $$ActivityLogTableTableManager(_db, _db.activityLog);
  $$BankMessagesTableTableManager get bankMessages =>
      $$BankMessagesTableTableManager(_db, _db.bankMessages);
}
