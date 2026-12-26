// lib/providers/app_provider.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border;
import '../models/models.dart';
import '../import/cashew_csv.dart';
import '../import/cashew_db.dart';
import '../import/import_draft.dart';
import '../import/import_applier.dart';
import '../import/import_batches.dart';
import '../import/import_batch_service.dart';
import 'aggregations.dart';
import 'forecast.dart';
import '../database/app_database.dart';
import '../database/cashew_categories.dart';
import '../database/db_helper.dart';
import '../services/exchange_rate_service.dart';
import '../services/bank_sms.dart';
import '../services/bank_message_parser.dart';
import 'package:crypto/crypto.dart' as crypto;
import '../services/notification_service.dart';
import '../services/lended_notification_service.dart';
import '../services/budget_notification_service.dart';
import '../services/daily_reminder_service.dart';
import '../services/app_lock.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../services/home_widget_service.dart';
import '../services/credit_reminder_service.dart';
import '../utils/nav_tabs.dart';
import '../services/loan_reminder_service.dart';
import '../services/certificate_reminder_service.dart';
import '../services/backup_builder.dart';
import '../services/backup_encryption_service.dart';
import '../services/auto_backup_service.dart';
import '../services/recurring_payment_processor.dart';
import '../services/backup_validator.dart';
import 'package:sqflite/sqflite.dart' as sqflite show getDatabasesPath;
import 'package:path/path.dart' as p;
import 'package:expensy_saf/expensy_saf.dart';
import '../utils/hidden_text.dart';
import '../theme/app_theme.dart';
import '../utils/service_localizations.dart';
import '../theme/theme_tints.dart';
import '../utils/transfer_pairs.dart';
import '../utils/numerals.dart';
import '../services/reminder_switches.dart';

// Thrown when a cross-currency transaction or transfer is attempted before
// live or cached exchange rates have loaded.
/// Thrown when a loan payment is larger than what is still owed on the loan.
/// A fee was given to a payment that posts nothing.
///
/// A payment in cash, or one marked plan-side only, moves no account, so there
/// is no account to charge and no transaction for the fee row to belong to.
/// The refusal is a type the sheet can catch and say, not a bare StateError
/// thrown into a tap handler.
class FeeWithoutTransactionException implements Exception {
  const FeeWithoutTransactionException();
  String get message =>
      'This payment is recorded without moving any account, so there is '
      'nothing to charge the extra fee to. It was not saved. Pay it from an '
      'account to keep the fee, or clear the fee to record it as cash.';
  @override
  String toString() => 'FeeWithoutTransactionException: $message';
}

/// A fee was given to an account in a different currency from the entry it
/// sits under.
///
/// The fee row carries its account's currency, so a foreign fee account writes
/// a charge in one currency beneath a record in another - the screen reads as
/// one record and he would catch it in a screenshot. The picker no longer
/// offers those accounts; this is the truth behind the courtesy.
class FeeCurrencyMismatchException implements Exception {
  const FeeCurrencyMismatchException();
  String get message =>
      ServiceLocalizations.current.entry_fee_currencyMismatch;
  @override
  String toString() => 'FeeCurrencyMismatchException: $message';
}

class LoanOverpaymentException implements Exception {
  final double remaining;
  final String currency;
  const LoanOverpaymentException(this.remaining, this.currency);
  String get message =>
      'That is more than what is left on this loan (${formatAmount(remaining, currency)}).';
  @override
  String toString() => 'LoanOverpaymentException: $message';
}

class RatesUnavailableException implements Exception {
  final String? _message;
  const RatesUnavailableException([String? message]) : _message = message;
  String get message =>
      _message ?? ServiceLocalizations.current.transfer_exchangeRatesNotLoaded;
  @override
  String toString() => 'RatesUnavailableException: $message';
}

class AppSettings {
  String currency;
  String themeSeed;
  String themeMode;   // system|light|dark  ('amoled' is migrated on load)
  String weekStart;   // monday|sunday
  bool   hideBalance;
  String userName;
  bool   onboarded;
  String appFont;     // key into kFonts; 'default' = system/Roboto
  bool   amoledSurfaces;
  bool   dynamicColorEnabled; // pure-black surfaces when dark — decoupled from themeMode
  String languageCode; // 'system'|'en'|'ar'|'fr'|'de'|'hi'

  /// The digits the app writes: 'auto' follows the interface language (Arabic
  /// writes ٠١٢, every other language 012), 'latin' unifies every figure to
  /// Western 123 whatever the language is. D-002; [Numerals] is the one place
  /// it is applied.
  String numeralStyle; // 'auto'|'latin'

  /// The theming overrides, as JSON: a colour per surface and how strongly it
  /// lands. Empty means the app draws its own palette.
  String themeOverrides;
  bool   budgetAlertsEnabled;
  bool   dailyReminderEnabled;
  String dailyReminderTime;
  bool   hapticsEnabled;
  List<String> pinnedWidgetAccountIds;

  /// The senders whose messages are the bank's: SMS sender ids ("CIB") and
  /// phone numbers, as he typed them. Empty means the reader has not been told
  /// whose messages to read, and it reads nothing until he says.
  List<String> bankSenders;

  /// One switch per reminder family, each guarding its own scheduler, and the
  /// lead time the advance notice fires at. Five families schedule today; the
  /// daily reminder and budget alerts have their own switches above.
  bool   remindersCards;
  bool   remindersLoans;
  bool   remindersCertificates;
  bool   remindersRecurring;
  bool   remindersLended;
  int    reminderLeadDays;

  /// The app lock. These three never enter a backup payload: a four-digit PIN
  /// hash in a JSON file is a few thousand guesses for whoever finds it, and a
  /// restore that brought the lock back without its hash would lock him out of
  /// his own data. They are per install, and a restore returns the app open.
  bool   appLockEnabled;
  int    appLockDelayMinutes;
  String appLockPinHash;

  /// Display: the size of figures and text, and the period the app opens on.
  double textScale;
  String defaultPeriod;   // 'last' | 'all' | 'thisMonth' | 'last30'

  /// Money the user never wants to spend; kept out of safe-to-spend.
  double minCashReserve;

  /// Customised Home dashboard: 'id:size' tokens in order (size s|m|l).
  /// Empty means the default layout.
  List<String> homeLayout;

  /// Shared Home/Insights period. 'all' | 'cycle' | 'pastDays' | 'range'.
  String periodType;

  /// Cycle: every [periodCycleVal] [periodCycleUnit] ('weeks'|'months'|'years')
  /// beginning on [periodCycleStart] (yyyy-MM-dd).
  int periodCycleVal;
  String periodCycleUnit;
  String periodCycleStart;

  /// Past Days: the previous [periodPastDays] days including today.
  int periodPastDays;

  /// Date Range: yyyy-MM-dd bounds; empty = open-ended.
  String periodRangeFrom;
  String periodRangeTo;

  AppSettings({
    this.currency      = 'EGP',
    this.themeSeed     = 'teal',
    this.themeMode     = 'system',
    this.weekStart     = 'monday',
    this.hideBalance   = false,
    this.userName      = '',
    this.onboarded     = false,
    this.appFont       = 'default',
    this.amoledSurfaces = true,
    this.dynamicColorEnabled = false,
    this.languageCode  = 'en',
    this.numeralStyle  = 'auto',
    this.themeOverrides = '{}',
    this.budgetAlertsEnabled = true,
    this.dailyReminderEnabled = false,
    this.dailyReminderTime = '22:00',
    this.hapticsEnabled = true,
    this.pinnedWidgetAccountIds = const [],
    this.bankSenders = const [],
    this.remindersCards = true,
    this.remindersLoans = true,
    this.remindersCertificates = true,
    this.remindersRecurring = true,
    this.remindersLended = true,
    this.reminderLeadDays = 2,
    this.appLockEnabled = false,
    this.appLockDelayMinutes = 5,
    this.appLockPinHash = '',
    this.textScale = 1.0,
    this.defaultPeriod = 'last',
    this.minCashReserve = 0,
    this.homeLayout = const [],
    this.periodType = 'all',
    this.periodCycleVal = 1,
    this.periodCycleUnit = 'months',
    this.periodCycleStart = '',
    this.periodPastDays = 30,
    this.periodRangeFrom = '',
    this.periodRangeTo = '',
  });

  Map<String, dynamic> toJson() => {
    'currency': currency, 'themeSeed': themeSeed, 'themeMode': themeMode,
    'weekStart': weekStart, 'hideBalance': hideBalance,
    'userName': userName, 'onboarded': onboarded,
    'appFont': appFont, 'amoledSurfaces': amoledSurfaces, 'dynamicColorEnabled': dynamicColorEnabled,
    'languageCode': languageCode,
    'numeralStyle': numeralStyle,
    'themeOverrides': themeOverrides,
    'budgetAlertsEnabled': budgetAlertsEnabled,
    'dailyReminderEnabled': dailyReminderEnabled,
    'dailyReminderTime': dailyReminderTime,
    'hapticsEnabled': hapticsEnabled,
    'pinnedWidgetAccountIds': pinnedWidgetAccountIds,
    'bankSenders': bankSenders,
    'remindersCards': remindersCards,
    'remindersLoans': remindersLoans,
    'remindersCertificates': remindersCertificates,
    'remindersRecurring': remindersRecurring,
    'remindersLended': remindersLended,
    'reminderLeadDays': reminderLeadDays,
    'textScale': textScale,
    'defaultPeriod': defaultPeriod,
    'minCashReserve': minCashReserve,
    'homeLayout': homeLayout,
    'periodType': periodType,
    'periodCycleVal': periodCycleVal,
    'periodCycleUnit': periodCycleUnit,
    'periodCycleStart': periodCycleStart,
    'periodPastDays': periodPastDays,
    'periodRangeFrom': periodRangeFrom,
    'periodRangeTo': periodRangeTo,
  };

  static const _validThemeModes = {'system', 'light', 'dark'};
  // 'amoled' is legacy — migrated to themeMode:'dark' + amoledSurfaces:true
  static const _validSeeds = {
    'violet','blue','green','rose','amber','teal','orange','indigo','cyan',
    'pink','lime','deep_purple','crimson','midnight','forest','mint','olive',
    'sage','sky','navy','cobalt','ocean','coral','gold','slate','magenta',
    'turquoise','brown','lavender',
  };
  static const _validFonts = {
    'default','plus_jakarta_sans','dm_sans','inter','nunito_sans',
    'space_grotesk','outfit','sora','poppins','nunito',
  };
  static final _validLanguages = {
    'system',
    ...AppLocalizations.supportedLocales.map((l) => l.languageCode),
  };

  static AppSettings fromJson(Map<String, dynamic> j) {
    String seed = (j['themeSeed'] as String?) ?? 'violet';
    bool   wasAmoled = seed == 'pitch_black';
    if (wasAmoled) seed = 'midnight';
    if (!_validSeeds.contains(seed)) seed = 'violet';

    String mode;
    bool   legacyAmoled = false;
    if (j.containsKey('themeMode') && j['themeMode'] != null) {
      mode = j['themeMode'] as String;
      // Migrate legacy 'amoled' themeMode → 'dark' + amoledSurfaces:true
      if (mode == 'amoled') {
        mode = 'dark';
        legacyAmoled = true;
      } else if (!_validThemeModes.contains(mode)) {
        mode = 'dark';
      }
    } else {
      mode = (j['darkMode'] as bool? ?? false) ? 'dark' : 'system';
    }
    if (wasAmoled) mode = 'dark';

    // amoledSurfaces: prefer stored value; fall back to any legacy amoled flag.
    final amoled = (j['amoledSurfaces'] as bool?) ?? (wasAmoled || legacyAmoled);

    String font = (j['appFont'] as String?) ?? 'default';
    if (!_validFonts.contains(font)) font = 'default';

    String lang = (j['languageCode'] as String?) ?? 'system';
    if (!_validLanguages.contains(lang)) lang = 'system';

    return AppSettings(
      currency:       (j['currency']    as String?) ?? 'EGP',
      themeSeed:      seed,
      themeMode:      mode,
      weekStart:      (j['weekStart']   as String?) ?? 'monday',
      hideBalance:    (j['hideBalance'] as bool?)   ?? false,
      userName:       (j['userName']    as String?) ?? '',
      onboarded:      (j['onboarded']   as bool?)   ?? false,
      appFont:        font,
      amoledSurfaces: amoled,
      dynamicColorEnabled: (j['dynamicColorEnabled'] as bool?) ?? false,
      languageCode:   lang,
      numeralStyle:   const {'auto', 'latin'}.contains(j['numeralStyle'])
          ? j['numeralStyle'] as String
          : 'auto',
      themeOverrides: (j['themeOverrides'] as String?) ?? '{}',
      budgetAlertsEnabled: (j['budgetAlertsEnabled'] as bool?) ?? true,
      dailyReminderEnabled: (j['dailyReminderEnabled'] as bool?) ?? false,
      dailyReminderTime: (j['dailyReminderTime'] as String?) ?? '22:00',
      hapticsEnabled: (j['hapticsEnabled'] as bool?) ?? true,
      pinnedWidgetAccountIds: (j['pinnedWidgetAccountIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      bankSenders: (j['bankSenders'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      remindersCards: (j['remindersCards'] as bool?) ?? true,
      remindersLoans: (j['remindersLoans'] as bool?) ?? true,
      remindersCertificates: (j['remindersCertificates'] as bool?) ?? true,
      remindersRecurring: (j['remindersRecurring'] as bool?) ?? true,
      remindersLended: (j['remindersLended'] as bool?) ?? true,
      reminderLeadDays: (j['reminderLeadDays'] as num?)?.toInt() ?? 2,
      textScale: ((j['textScale'] as num?)?.toDouble() ?? 1.0).clamp(0.9, 1.3).toDouble(),
      defaultPeriod: (j['defaultPeriod'] as String?) ?? 'last',
      minCashReserve: (j['minCashReserve'] as num?)?.toDouble() ?? 0.0,
      homeLayout: (j['homeLayout'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      periodType: const {'all', 'cycle', 'pastDays', 'range'}
              .contains(j['periodType'])
          ? j['periodType'] as String
          : 'all',
      periodCycleVal: (j['periodCycleVal'] as num?)?.toInt() ?? 1,
      periodCycleUnit: const {'weeks', 'months', 'years'}
              .contains(j['periodCycleUnit'])
          ? j['periodCycleUnit'] as String
          : 'months',
      periodCycleStart: (j['periodCycleStart'] as String?) ?? '',
      periodPastDays: (j['periodPastDays'] as num?)?.toInt() ?? 30,
      periodRangeFrom: (j['periodRangeFrom'] as String?) ?? '',
      periodRangeTo: (j['periodRangeTo'] as String?) ?? '',
    );
  }
}

/// What a card has already committed to, beside what it has been billed.
class CardCommitment {
  /// The sum of what the running instalment plans will still take.
  final double stillToBeBilled;

  /// The next payment those plans will take, and the day they take it.
  final double nextAmount;
  final DateTime? nextDate;

  const CardCommitment({
    this.stillToBeBilled = 0,
    this.nextAmount = 0,
    this.nextDate,
  });

  bool get isScheduled => stillToBeBilled > 0;
}

/// A one-shot "light this up" request, carried from the activity log to the
/// screen that draws the item.
class HighlightRequest {
  const HighlightRequest({required this.kind, this.id, required this.nonce});
  final String kind;
  final String? id;
  final int nonce;
}

class AppProvider extends ChangeNotifier {
  late final Set<String> Function() _gam3yaLinkedIdsFn =
      () => gam3yaLinkedTransactionIds;

  AppProvider() {
    FinancialAggregations.loanInterestSource = loanInterestItems;
    FinancialAggregations.gam3yaLinkedTxIdsSource = _gam3yaLinkedIdsFn;
    FinancialAggregations.excludedAccountSource = accountExcludedFromTotals;
  }

  /// True when the transaction's account is one the user left out of totals.
  bool accountExcludedFromTotals(AppTransaction t) {
    final a = accountById(t.accountId);
    return a != null && a.excludeFromTotal;
  }

  /// One rule for what stays out of income and spending: the neutral flows
  /// (transfers, settlements, investments, circle-linked) and anything sitting
  /// in an account left out of totals.
  bool isExcludedFromReporting(AppTransaction t) =>
      FinancialAggregations.isExcludedFromTotals(t) ||
      accountExcludedFromTotals(t);

  /// Ids of transactions auto-logged by a Gam3ya circle (contribution or
  /// payout): those stay out of income/expense totals. Manual transactions
  /// filed under the Gam3ya category are not in this set and do count.
  Set<String> get gam3yaLinkedTransactionIds => {
        for (final p in gam3yaPayments)
          if ((p.transactionId ?? '').isNotEmpty) p.transactionId!,
      };

  AppSettings settings = AppSettings();

  /// Everything that happened to his records in the last 24 hours, newest
  /// first. Rolling from now, not from midnight: the log answers "what did I
  /// just do", and a calendar day would empty itself at an arbitrary hour.
  /// See D-005.
  static const Duration activityWindow = Duration(hours: 24);
  List<ActivityEntry> activity = [];
  DateTime get activityCutoff => DateTime.now().subtract(activityWindow);
  List<Account> _accounts = [];
  Map<String, Account> _accountsById = {};
  List<Account> get accounts => _accounts;
  set accounts(List<Account> value) {
    _accounts = value;
    _accountsById = {for (final a in value) a.id: a};
  }

  List<AppCategory> _categories = [];
  Map<String, AppCategory> _categoriesById = {};
  List<AppCategory> get categories => _categories;
  set categories(List<AppCategory> value) {
    _categories = value;
    _categoriesById = {for (final c in value) c.id: c};
  }

  List<AppTransaction>        transactions = [];
  List<RecurringPayment>      recurring    = [];
  List<WishlistItem>          wishlist     = [];
  List<LendedPerson>          lendedPeople = [];
  List<LendedMoney>           lended       = [];

  /// Every bill's other people, in one list; a bill's own lines are found by
  /// its transaction id. Kept loaded so a row can draw its lines without a
  /// query of its own.
  List<BillShare>             billShares   = [];

  /// Links in the money model that point at something that is gone, counted
  /// once at startup and kept for the Backup screen to show. Nothing here is
  /// repaired: the count exists so a dangling link is seen rather than
  /// guessed at, and it stays quiet while it is zero.
  int orphanLinkCount = 0;
  Map<String, int> orphanLinksByKind = const {};
  bool _censusRun = false;
  List<LendedPayment>         lendedPayments = [];
  List<AssetItem>             assets       = [];
  List<Budget>                budgets      = [];
  List<SavingsGoal>           savingsGoals = [];
  List<SavingsContribution>   savingsContributions = [];
  List<NetWorthSnapshot>      netWorthSnapshots = [];
  List<TransactionPreset>     presets      = [];
  List<TransactionSplit>      splits       = [];
  Map<String, List<TransactionSplit>> _splitsByTxId = {};
  List<AccountSplit>          accountSplits = [];
  Map<String, List<AccountSplit>> _accountSplitsByTxId = {};
  /// Every recorded hand-made balance change, newest first. Written by the
  /// database in the same transaction as the change itself.
  List<BalanceEdit>           balanceEdits = [];

  void rebuildSplitsCache() {
    final map = <String, List<TransactionSplit>>{};
    for (final s in splits) {
      map.putIfAbsent(s.transactionId, () => []).add(s);
    }
    _splitsByTxId = map;
  }

  /// Total row count in `recurring_history` — kept for display purposes
  /// (e.g. the Backup screen's "what's included" list) without needing to
  /// load every history row for every recurring payment into memory.
  int recurringHistoryCount = 0;
  Map<String, int> recurringSkippedCounts = {};

  int skippedCountFor(String id) => recurringSkippedCounts[id] ?? 0;

  /// Progress for a recurring/instalment plan. Skipped cycles count as done
  /// (the user's call), so progress equals cycles passed.
  int paidProgressFor(RecurringPayment r) => r.paidPayments;

  Future<void> _refreshSkippedCounts() async {
    final all = await DBHelper.getAllRecurringHistory();
    final m = <String, int>{};
    for (final h in all) {
      if (h.action == 'skipped') m[h.recurringId] = (m[h.recurringId] ?? 0) + 1;
    }
    recurringSkippedCounts = m;
  }
  int get schemaVersion => AppDatabase.currentSchemaVersion;

  // ── Exchange rates ────────────────────────────────────────────────────
  Map<String, double> exchangeRates = {};
  bool ratesLoaded    = false;
  bool ratesFetching  = false;
  DateTime? ratesLastFetched;

  // ── Recurring history (lazy cache) ────────────────────────────────────
  final Map<String, List<RecurringHistoryEntry>> _historyCache = {};

  List<Loan> loans = [];
  List<LoanPayment> loanPayments = [];
  List<Certificate> certificates = [];
  List<Gam3ya> gam3yas = [];
  List<Gam3yaPaymentRecord> gam3yaPayments = [];

  final _erService = ExchangeRateService();
  final _notif       = NotificationService();
  final _lendedNotif = LendedNotificationService();
  final _budgetNotif = BudgetNotificationService();
  final _dailyNotif  = DailyReminderService();
  final _loanNotif   = LoanReminderService();

  bool _loaded = false;
  bool get loaded => _loaded;

  Timer? _autoPayTimer;

  final _uuid = const Uuid();
  String newId() => _uuid.v4();

  Future<void> _mutationQueue = Future.value();
  static const _mutexZoneKey = #expMutex;

  Future<T> _serializeMutation<T>(Future<T> Function() action) async {
    if (Zone.current[_mutexZoneKey] == true) {
      return await action();
    }
    final completer = Completer<T>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        final result = await runZoned(
          () => action(),
          zoneValues: {_mutexZoneKey: true},
        );
        completer.complete(result);
      } catch (e, stack) {
        completer.completeError(e, stack);
      }
    });
    return completer.future;
  }

  // ── Boot ─────────────────────────────────────────────────────────────
  /// What a transaction is called in the log: its figure and the category it
  /// was filed under, as both read at the time.
  String activityLabelForTx(AppTransaction t) {
    final name = categoryDisplayName(t.categoryId, fallback: '');
    final figure = formatAmount(t.amount, txCurrency(t));
    return name.isEmpty ? figure : '$figure · $name';
  }

  /// Writes one row of the activity log. Never throws: a log that cannot be
  /// written is not a reason for the change it describes to fail, so the write
  /// is best-effort and the in-memory row still shows for this run.
  Future<void> logActivity(String action, String kind, String? objectId,
      String label, {String detail = ''}) async {
    final entry = ActivityEntry(
      id: newId(),
      at: DateTime.now(),
      action: action,
      kind: kind,
      objectId: objectId,
      label: label,
      detail: detail,
    );
    activity = [entry, ...activity];
    try {
      await DBHelper.insertActivity(entry, activityCutoff);
      // The table prunes on write; the list holds the same window.
      final cutoff = activityCutoff;
      activity = activity.where((e) => e.at.isAfter(cutoff)).toList();
    } catch (e) {
      debugPrint('Activity log write failed: $e');
    }
  }

  /// Reads the window and drops what has aged out while the app was closed.
  Future<void> loadActivityLog() async {
    try {
      activity = await DBHelper.getActivitySince(activityCutoff);
      final cutoff = activityCutoff;
      await DBHelper.pruneActivity(cutoff);
    } catch (e) {
      debugPrint('Activity log load failed: $e');
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('settings');
    if (raw != null) {
      settings = AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    ServiceLocalizations.setLanguageCode(settings.languageCode);
    Numerals.setStyle(settings.numeralStyle);
    ThemeTints.load(settings.themeOverrides);
    // The lock and the period the app opens on are both settled before the
    // first frame: a lock that arrives a frame late has already shown the
    // balances it exists to hide.
    AppLock.configure(
      enabled: settings.appLockEnabled,
      delayMinutes: settings.appLockDelayMinutes,
      pinHash: settings.appLockPinHash,
    );
    applyDefaultPeriod();
    await loadActivityLog();
    await loadBankMessages();
    try {
      await loadTrashSettings();
    } catch (_) {}
    try {
      await AppDatabase.instance.ensureSystemCategories();
    } catch (_) {}
    final results = await Future.wait<dynamic>([
      DBHelper.getAccounts(),
      DBHelper.getCategories(),
      DBHelper.getTransactions(),
      DBHelper.getRecurring(),
      DBHelper.getWishlist(),
      DBHelper.getLendedPeople(),
      DBHelper.getLended(),
      DBHelper.getAssets(),
      DBHelper.getBudgets(),
      DBHelper.getSavingsGoals(),
      DBHelper.getAllSavingsContributions(),
      DBHelper.getLoans(),
      DBHelper.getAllLoanPayments(),
      DBHelper.getNetWorthSnapshots(),
      DBHelper.getRecurringHistoryCount(),
      DBHelper.getPresets(),
      DBHelper.getAllSplits(),
      DBHelper.getCertificates(),
      DBHelper.getGam3yas(),
      DBHelper.getLendedPayments(),
      DBHelper.getAllAccountSplits(),
      DBHelper.getAllBillShares(),
    ]);
    accounts             = results[0] as List<Account>;
    categories           = results[1] as List<AppCategory>;
    transactions         = results[2] as List<AppTransaction>;
    recurring            = results[3] as List<RecurringPayment>;
    pausedRecurringIds =
        (prefs.getStringList('paused_recurring_ids') ?? const []).toSet();
    wishlist             = results[4] as List<WishlistItem>;
    lendedPeople         = results[5] as List<LendedPerson>;
    lended               = results[6] as List<LendedMoney>;
    assets               = results[7] as List<AssetItem>;
    budgets              = results[8] as List<Budget>;
    savingsGoals         = results[9] as List<SavingsGoal>;
    savingsContributions = results[10] as List<SavingsContribution>;
    loans                = results[11] as List<Loan>;
    loanPayments         = results[12] as List<LoanPayment>;
    netWorthSnapshots    = results[13] as List<NetWorthSnapshot>;
    recurringHistoryCount = results[14] as int;
    await _refreshSkippedCounts();
    presets              = results[15] as List<TransactionPreset>;
    splits               = results[16] as List<TransactionSplit>;
    certificates         = results[17] as List<Certificate>;
    gam3yas              = results[18] as List<Gam3ya>;
    gam3yaPayments       = await DBHelper.getGam3yaPayments();
    lendedPayments       = results[19] as List<LendedPayment>;
    accountSplits        = results[20] as List<AccountSplit>;
    billShares           = results[21] as List<BillShare>;
    balanceEdits         = await DBHelper.getBalanceEdits();
    _rebuildSplitsCache();
    _rebuildAccountSplitsCache();
    // The money model's links are declared nowhere in the schema, so a link
    // can point at something that is gone. One census read at startup, after
    // everything is loaded; the screen shows it only when it is not zero.
    if (!_censusRun) {
      _censusRun = true;
      try {
        final report = await AppDatabase.instance.orphanCensus();
        orphanLinksByKind = report;
        orphanLinkCount = report.values.fold<int>(0, (a, b) => a + b);
      } catch (_) {
        orphanLinksByKind = const {};
        orphanLinkCount = 0;
      }
    }
    // A fee belongs to the payment that carried it, including the ones older
    // builds left behind on the wrong day.
    try {
      await repairStrandedFees();
    } catch (_) {}
    _loaded = true;
    notifyListeners();

    try {
      if (settings.dailyReminderEnabled) {
        await _dailyNotif.scheduleDailyReminder(settings.dailyReminderTime);
      } else {
        await _dailyNotif.cancelDailyReminder();
      }
    } catch (_) {}

    _loadRates();
    await _recordNetWorthSnapshot();
    await checkAndProcessAutoPay();
    await checkAndProcessGam3yaAutoPay();
    await checkAndProcessCertificates();
    _applyReminderSwitches();
    try {
      await CertificateReminderService().rescheduleAllCertificates(certificates);
      // Monthly credit and loan reminders are one-shot schedules; re-arm
      // them on every boot so they keep firing month after month.
      await CreditReminderService().rescheduleAll(accounts);
      await _loanNotif.rescheduleAllLoans(loans);
    } catch (_) {}
    updateHomeWidgets();
    await refreshAutoBackupState();
    AutoBackupService.runCatchUpIfNeeded();

    startAutoPayTimer();
  }

  /// Schedules a one-shot evaluation timer for the next upcoming auto-pay payment
  /// rather than running a battery-draining continuous 1-minute periodic timer.
  void scheduleNextAutoPayTimer() {
    _autoPayTimer?.cancel();
    _autoPayTimer = null;

    final autoPayItems = recurring.where((r) => r.autoPayEnabled).toList();
    if (autoPayItems.isEmpty) return;

    final now = DateTime.now();
    DateTime? earliestDue;

    for (final item in autoPayItems) {
      final parts = item.autoPayTime.split(':');
      final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      final nextD = item.nextDate;
      var candidate = DateTime(nextD.year, nextD.month, nextD.day, hour, minute);
      if (candidate.isBefore(now)) {
        earliestDue = now;
        break;
      }
      if (earliestDue == null || candidate.isBefore(earliestDue)) {
        earliestDue = candidate;
      }
    }

    if (earliestDue != null) {
      final delay = earliestDue.isBefore(now)
          ? Duration.zero
          : earliestDue.difference(now);
      _autoPayTimer = Timer(delay, () async {
        await checkAndProcessAutoPay();
        scheduleNextAutoPayTimer();
      });
    }
  }

  /// Starts evaluation for auto-pay via next-due timer.
  void startAutoPayTimer() => scheduleNextAutoPayTimer();

  /// Pauses the auto-pay timer while the application is in the background or paused to save battery.
  void pauseAutoPayTimer() {
    _autoPayTimer?.cancel();
    _autoPayTimer = null;
  }

  @override
  void dispose() {
    if (FinancialAggregations.loanInterestSource == loanInterestItems) {
      FinancialAggregations.loanInterestSource = null;
    }
    if (FinancialAggregations.gam3yaLinkedTxIdsSource ==
        _gam3yaLinkedIdsFn) {
      FinancialAggregations.gam3yaLinkedTxIdsSource = null;
    }
    if (FinancialAggregations.excludedAccountSource ==
        accountExcludedFromTotals) {
      FinancialAggregations.excludedAccountSource = null;
    }
    pauseAutoPayTimer();
    _homeWidgetDebounceTimer?.cancel();
    _netWorthDebounceTimer?.cancel();
    super.dispose();
  }

  Timer? _homeWidgetDebounceTimer;

  void updateHomeWidgets() {
    _homeWidgetDebounceTimer?.cancel();
    _homeWidgetDebounceTimer = Timer(const Duration(milliseconds: 750), () {
      _executeWidgetUpdate();
    });
  }

  /// Writes both data widgets. Each one is written inside
  /// [writeHomeWidgetData], which reports a redraw it could not ask for instead
  /// of throwing: one widget's failure must not keep the other's data out, and
  /// it must not pass silently. This catch is left for the payloads themselves.
  Future<void> _executeWidgetUpdate() async {
    try {
      final pinnedIds = settings.pinnedWidgetAccountIds;
      final pinnedAccounts = accounts.where((a) => pinnedIds.contains(a.id)).take(3).toList();
      if (pinnedAccounts.isEmpty) {
        pinnedAccounts.addAll(accounts.take(3));
      }
      final accountsJson = jsonEncode(pinnedAccounts.map((a) => {
        'name': a.name,
        'balance': settings.hideBalance
            ? kHiddenAmount
            : formatAmount(getEffectiveBalance(a), a.currency.isNotEmpty ? a.currency : settings.currency),
      }).toList());
      await writeHomeWidgetData(
        provider: kAccountsWidgetProvider,
        key: kAccountsWidgetDataKey,
        data: accountsJson,
      );

      // hideBalance redacts amounts here just like on the accounts widget.
      final budgetData = nonOverlappingBudgets.map((b) {
        final spent = budgetSpent(b);
        final allowance = budgetEffectiveAllowance(b);
        return {
          'category': categoryDisplayName(b.categoryId, fallback: 'Budget'),
          'spent': spent,
          'amount': allowance,
          // The widget draws these as they are: the numeral set is the app's
          // choice (D-002), not the phone's locale.
          'spentText': Numerals.count(spent),
          'amountText': Numerals.count(allowance),
          'hidden': settings.hideBalance,
          'progress': budgetProgress(b),
          'exceeded': budgetExceeded(b),
          'currency': settings.currency,
        };
      }).toList();
      await writeHomeWidgetData(
        provider: kBudgetWidgetProvider,
        key: kBudgetWidgetDataKey,
        data: jsonEncode(budgetData),
      );
    } catch (e) {
      debugPrint('Error updating home widgets: $e');
    }
  }

  Timer? _netWorthDebounceTimer;

  Future<void> _executeRecordNetWorthSnapshot() async {
    await _serializeMutation(() async {
      try {
        final today = DateFormat('yyyy-MM-dd', 'en_US').format(DateTime.now());
        final existing = await DBHelper.getNetWorthSnapshotForDate(today);
        final snap = NetWorthSnapshot(
          id: existing?.id ?? const Uuid().v4(),
          date: today,
          totalAccounts: totalLiquidAccountsValue + totalGoldValue,
          totalAssets: totalAssetsValue +
              totalLentMoneyValue +
              totalCertificatesValue,
          netWorth: liveNetWorth,
          currency: settings.currency,
        );
        await DBHelper.insertNetWorthSnapshot(snap);
        final idx = netWorthSnapshots.indexWhere((s) => s.date == today);
        final nextSnaps = List<NetWorthSnapshot>.from(netWorthSnapshots);
        if (idx != -1) {
          nextSnaps[idx] = snap;
        } else {
          nextSnaps.add(snap);
          nextSnaps.sort((a, b) => a.date.compareTo(b.date));
        }
        netWorthSnapshots = nextSnaps;
        notifyListeners();
      } catch (e) {
        debugPrint('Error recording net worth snapshot: $e');
      }
    });
  }

  Future<void> recordNetWorthSnapshot() async {
    _netWorthDebounceTimer?.cancel();
    _netWorthDebounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await _executeRecordNetWorthSnapshot();
    });
  }

  Future<void> _recordNetWorthSnapshot() => _executeRecordNetWorthSnapshot();

  /// True when anything the user holds can need a rate: a foreign-currency
  /// account, asset or certificate, or any gold (priced via XAU).
  bool get _needsExchangeRates {
    final mainCur = settings.currency;
    for (final a in accounts) {
      if (a.isGold || a.currency != mainCur) return true;
    }
    for (final a in assets) {
      if (a.currency.isNotEmpty && a.currency != mainCur) return true;
    }
    for (final c in certificates) {
      if (c.currency.isNotEmpty && c.currency != mainCur) return true;
    }
    return false;
  }

  Future<void> _loadRates({bool forceNetwork = false}) async {
    // Single-currency, no gold: nothing to convert, so no network work on
    // boot. Manual refreshes (forceNetwork) always run.
    if (!forceNetwork && !_needsExchangeRates) return;
    ratesFetching = true;
    notifyListeners();

    if (forceNetwork) {
      // Full blocking refresh — fetch main rates + gold, then update UI once.
      final fresh = await _erService.forceRefresh();
      Map<String, double> rates = fresh ?? exchangeRates;
      final hasXau = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
      if (!hasXau) {
        final xauRate = await _erService.fetchGoldRate();
        if (xauRate != null) {
          rates = Map.from(rates)..['XAU'] = xauRate;
          await _erService.patchCachedXau(xauRate);
        }
      }
      exchangeRates    = rates;
      ratesLoaded      = true;
      ratesFetching    = false;
      ratesLastFetched = await _erService.lastFetchedAt();
      notifyListeners();
      await _refreshGoldBalances();
    } else {
      // 1. Serve cached rates immediately so the UI is not blocked.
      final cached = await _erService.getCached();
      if (cached != null && cached.isNotEmpty) {
        var rates = cached;
        final hasXauCached = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
        if (!hasXauCached) {
          final xauRate = await _erService.fetchGoldRate();
          if (xauRate != null) {
            rates = Map.from(rates)..['XAU'] = xauRate;
            await _erService.patchCachedXau(xauRate);
          }
        }
        exchangeRates    = rates;
        ratesLoaded      = true;
        ratesFetching    = false;
        ratesLastFetched = await _erService.lastFetchedAt();
        notifyListeners();
        await _refreshGoldBalances();
      }

      // 2. If cache is stale (or empty) and cooldown elapsed, fetch fresh in the background.
      final shouldFetch = await _erService.shouldAttemptFetch();
      if (shouldFetch) {
        // Re-set fetching flag so UI shows spinner during background fetch.
        ratesFetching = true;
        notifyListeners();
        final fresh = await _erService.forceRefresh();
        if (fresh != null && fresh.isNotEmpty) {
          var rates = fresh;
          final hasXau = rates.containsKey('XAU') && (rates['XAU'] ?? 0) > 0;
          if (!hasXau) {
            final xauRate = await _erService.fetchGoldRate();
            if (xauRate != null) {
              rates = Map.from(rates)..['XAU'] = xauRate;
              await _erService.patchCachedXau(xauRate);
            }
          }
          exchangeRates    = rates;
          ratesLoaded      = true;
          ratesLastFetched = await _erService.lastFetchedAt();
        }
        ratesFetching = false;
        notifyListeners();
        await _refreshGoldBalances();
      }
    }
  }

  Future<void> refreshRates() => _loadRates(forceNetwork: true);

  /// Runs the gold repricing against whatever [exchangeRates] holds. A test
  /// hook: the repricing itself is private so no screen can trigger it.
  @visibleForTesting
  Future<void> refreshGoldBalancesForTest() => _refreshGoldBalances();

  Future<void> _refreshGoldBalances() async {
    // Serialized like every other balance write, so a gold reprice cannot
    // overwrite a concurrent account edit.
    await _serializeMutation(_refreshGoldBalancesInner);
  }

  Future<void> _refreshGoldBalancesInner() async {
    if (exchangeRates.isEmpty) return;
    if (!exchangeRates.containsKey('XAU')) return;

    bool changed = false;
    final nextAccounts = List<Account>.from(accounts);
    for (int i = 0; i < nextAccounts.length; i++) {
      final acc = nextAccounts[i];
      if (!acc.isGold) continue;
      final grams = acc.goldGrams;
      final karat = acc.goldKarat;
      if (grams == null || grams <= 0 || karat == null) continue;

      final xauAmount = grams * (karat / 24) / 31.1035;
      final newBalance =
          _erService.convert(xauAmount, 'XAU', acc.currency, exchangeRates)
          ?? acc.balance;

      if ((newBalance - acc.balance).abs() < 0.001) continue;

      final updated = acc.copyWith(balance: newBalance);
      // A repricing is not something he did: recorded, but never read as his
      // edit. No transaction, no category.
      await DBHelper.updateAccount(updated, balanceSource: 'gold');
      nextAccounts[i] = updated;
      changed = true;
    }
    if (changed) {
      accounts = nextAccounts;
      balanceEdits = await DBHelper.getBalanceEdits();
      notifyListeners();
      await recordNetWorthSnapshot();
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('settings', jsonEncode(settings.toJson()));
    notifyListeners();
  }

  void updateSetting(String key, dynamic value) async {
    final oldDailyEnabled = settings.dailyReminderEnabled;
    final oldDailyTime = settings.dailyReminderTime;
    final oldLang = settings.languageCode;
    final oldReminders = (
      cards: settings.remindersCards,
      loans: settings.remindersLoans,
      certificates: settings.remindersCertificates,
      recurring: settings.remindersRecurring,
      lended: settings.remindersLended,
    );

    switch (key) {
      case 'currency':       settings.currency       = value as String; break;
      case 'themeSeed':      settings.themeSeed      = value as String; break;
      case 'themeMode':      settings.themeMode      = value as String; break;
      case 'weekStart':      settings.weekStart      = value as String; break;
      case 'hideBalance':    settings.hideBalance    = value as bool;   break;
      case 'userName':       settings.userName       = value as String; break;
      case 'appFont':        settings.appFont        = value as String; break;
      case 'amoledSurfaces': settings.amoledSurfaces = value as bool;  break;
      case 'dynamicColorEnabled': settings.dynamicColorEnabled = value as bool;  break;
      case 'languageCode':
        settings.languageCode = value as String;
        ServiceLocalizations.setLanguageCode(settings.languageCode);
        Numerals.setStyle(settings.numeralStyle);
        break;
      case 'numeralStyle':
        settings.numeralStyle = value as String;
        Numerals.setStyle(settings.numeralStyle);
        break;
      case 'themeOverrides':
        settings.themeOverrides = value as String;
        ThemeTints.load(settings.themeOverrides);
        break;
      case 'budgetAlertsEnabled':  settings.budgetAlertsEnabled  = value as bool;   break;
      case 'dailyReminderEnabled': settings.dailyReminderEnabled = value as bool;   break;
      case 'dailyReminderTime':    settings.dailyReminderTime    = value as String; break;
      case 'hapticsEnabled': settings.hapticsEnabled = value as bool;   break;
      case 'remindersCards': settings.remindersCards = value as bool; break;
      case 'remindersLoans': settings.remindersLoans = value as bool; break;
      case 'remindersCertificates': settings.remindersCertificates = value as bool; break;
      case 'remindersRecurring': settings.remindersRecurring = value as bool; break;
      case 'remindersLended': settings.remindersLended = value as bool; break;
      case 'reminderLeadDays': settings.reminderLeadDays = (value as num).toInt().clamp(0, 14).toInt(); break;
      case 'appLockEnabled': settings.appLockEnabled = value as bool; break;
      case 'appLockDelayMinutes': settings.appLockDelayMinutes = (value as num).toInt(); break;
      case 'appLockPinHash': settings.appLockPinHash = value as String; break;
      case 'textScale': settings.textScale = (value as num).toDouble().clamp(0.9, 1.3).toDouble(); break;
      case 'defaultPeriod': settings.defaultPeriod = value as String; break;
      case 'pinnedWidgetAccountIds': settings.pinnedWidgetAccountIds = value as List<String>; break;
      case 'bankSenders': settings.bankSenders = List<String>.from(value as List); break;
      case 'minCashReserve': settings.minCashReserve = (value as num).toDouble(); break;
      case 'homeLayout': settings.homeLayout = List<String>.from(value as List); break;
    }

    _saveSettings();
    notifyListeners();
    updateHomeWidgets();

    if (key == 'appLockEnabled' ||
        key == 'appLockDelayMinutes' ||
        key == 'appLockPinHash') {
      AppLock.configure(
        enabled: settings.appLockEnabled,
        delayMinutes: settings.appLockDelayMinutes,
        pinHash: settings.appLockPinHash,
      );
      // Turning the lock on raises it at once, so the next thing he sees is
      // the pad he just chose and he knows it works.
      if (key == 'appLockEnabled' && settings.appLockEnabled) {
        AppLock.lockNow();
      }
    }

    if (oldLang != settings.languageCode) {
      // Handled in main by restarting or notifying.
    }

    if (oldDailyEnabled != settings.dailyReminderEnabled || oldDailyTime != settings.dailyReminderTime) {
      if (settings.dailyReminderEnabled) {
        await _dailyNotif.scheduleDailyReminder(settings.dailyReminderTime);
      } else {
        await _dailyNotif.cancelDailyReminder();
      }
    }

    if (oldReminders.cards != settings.remindersCards ||
        oldReminders.loans != settings.remindersLoans ||
        oldReminders.certificates != settings.remindersCertificates ||
        oldReminders.recurring != settings.remindersRecurring ||
        oldReminders.lended != settings.remindersLended) {
      await _rescheduleReminders();
    }
  }

  /// Hands the family switches to the schedulers, then re-arms every family.
  /// Each service cancels before it re-adds, so a family that just went off is
  /// cleared and one that came back on is scheduled again.
  void _applyReminderSwitches() {
    final s = settings;
    ReminderSwitches.apply(
      cards: s.remindersCards,
      loans: s.remindersLoans,
      certificates: s.remindersCertificates,
      recurring: s.remindersRecurring,
      lended: s.remindersLended,
    );
  }

  Future<void> _rescheduleReminders() async {
    _applyReminderSwitches();
    try {
      await _notif.rescheduleAll(recurring, settings.currency);
      await _lendedNotif.rescheduleAllLended(
        lended,
        settings.currency,
        personNameOf: (id) => personById(id)?.name ?? '',
      );
      await _loanNotif.rescheduleAllLoans(loans);
      await CreditReminderService().rescheduleAll(accounts);
      await CertificateReminderService().rescheduleAllCertificates(certificates);
    } catch (_) {}
  }

  Future<void> completeOnboarding({
    required String name,
    required String currency,
  }) async {
    settings.userName  = name;
    settings.currency  = currency;
    settings.onboarded = true;
    await _saveSettings();
  }

  /// While true, main keeps the onboarding flow on screen even when a
  /// restored backup marks the app onboarded (set by OnboardingScreen
  /// around a mid-onboarding restore, cleared when the flow finishes).
  bool onboardingRestoreInProgress = false;

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Effective balance for display: debit cards mirror their parent bank account balance,
  /// other accounts return their stored balance.
  double getEffectiveBalance(Account acc) {
    if (acc.isDebit && acc.linkedAccountId != null) {
      final parent = accountById(acc.linkedAccountId!);
      if (parent != null) {
        return parent.balance;
      }
    }
    return acc.balance;
  }

  /// Display balance for account/card pickers in forms:
  /// - Credit cards with a positive [creditLimit] return what is left after
  ///   the instalments already committed to them, which is the figure the card
  ///   page calls "Available". The issuer's own room is that page's other
  ///   figure and is not what a picker is asking about.
  /// - Debit cards mirror their parent linked bank account balance.
  /// - All other accounts return their stored [Account.balance].
  double getPickerDisplayBalance(Account acc) {
    if (acc.isCredit && (acc.creditLimit ?? 0) > 0) {
      final left =
          (acc.availableCredit ?? 0) - cardCommitment(acc.id).stillToBeBilled;
      return left < 0 ? 0 : left;
    }
    return getEffectiveBalance(acc);
  }

  /// Signed net total balance across all active accounts (liquid assets minus credit debt).
  /// Debit cards are excluded to prevent double-counting their linked bank account funds.
  double get totalBalance {
    double sum = 0.0;
    for (final a in accounts) {
      // A debit card that mirrors a bank account is a view of it, so its own
      // row is skipped here or the page total would count the same money
      // twice. A debit card with no bank behind it is a debt of its own, and
      // leaving it out would make this figure disagree with the liability side
      // of net worth, which counts it. Same test as [_accountsBelowZero].
      if (a.isDebit && (a.linkedAccountId?.isNotEmpty ?? false)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      sum += convertToMain(a.balance, a.currency);
    }
    return sum;
  }

  /// What the credit and paylater cards owe, as a positive number, honouring
  /// the accounts the user left out of totals. Debit cards are skipped: their
  /// spending already sits in the bank account behind them.
  /// Signed balance of every account, ignoring the exclusion flags. Used by
  /// the balance-integrity test to prove the honouring totals still add up.
  double get totalBalanceAll {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      sum += convertToMain(a.balance, a.currency);
    }
    return sum;
  }

  /// What a card has already committed to: the instalment plans still running
  /// on it, what they will take in total, and the next payment with its date.
  /// The posted balance does not carry this - an instalment that has not been
  /// billed yet is not debt, but the money is spoken for - so the screens read
  /// both figures and never show "nothing due" while something is scheduled.
  /// What he can still spend on a card: the limit less the statement balance,
  /// the spending not yet billed, and what the running plans will still take.
  /// One figure with one meaning, so the card page cannot show a comfortable
  /// "available" at the top and the true one in a row underneath it.
  /// What a card still owes, as the faces print it: the posted balance when it
  /// is debt, plus what the running instalment plans will still bill. A paylater
  /// purchase does not post to the balance - it becomes a plan - so a paylater
  /// card's debt lives in the plans, and reading the balance alone answered
  /// "nothing owed" on a card with purchases on it. 1.22.11.6.160.
  double cardOwed(Account account) {
    // Only a negative balance is debt: a card in credit owes nothing, and
    // counting its credit as owed would take it off the other cards' total.
    final posted = getEffectiveBalance(account);
    final debt = posted < 0 ? -posted : 0.0;
    final committed = cardCommitment(account.id).stillToBeBilled;
    return debt + committed;
  }

  /// What is left on a card: the limit less what it owes, floored at zero. Null
  /// when there is no limit to report against - a card with no limit has no
  /// credit figure at all.
  double? cardAvailable(Account account) {
    final limit = account.creditLimit ?? 0;
    if (limit <= 0) return null;
    final left = limit - cardOwed(account);
    return left < 0 ? 0 : left;
  }

  double cardSpendableCredit(Account account, CreditCardStatement statement) {
    final limit = statement.creditLimit;
    if (limit <= 0) return 0;
    final committed = cardCommitment(account.id).stillToBeBilled;
    final free =
        limit - statement.statementBalance - statement.unbilledBalance - committed;
    return free < 0 ? 0 : free;
  }

  CardCommitment cardCommitment(String accountId) {
    double total = 0;
    double nextAmount = 0;
    DateTime? next;
    for (final r in recurring) {
      if (r.accountId != accountId) continue;
      if (r.recurringType != 'installment') continue;
      if (r.paymentType != 'expense') continue;
      if (r.isInstallmentEnded) continue;
      total += r.remainingAmount;
      if (next == null || r.nextDate.isBefore(next)) {
        next = r.nextDate;
        nextAmount = r.amount;
      }
    }
    return CardCommitment(
      stillToBeBilled: total,
      nextAmount: nextAmount,
      nextDate: next,
    );
  }

  /// The commitment across the cards that count, in the main currency.
  double get totalCardsCommitted {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      if (!(a.isCard || a.isPaylater)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      final committed = cardCommitment(a.id).stillToBeBilled;
      if (committed > 0) sum += convertToMain(committed, a.currency);
    }
    return sum;
  }

  double get totalCardsOwed {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      if (!(a.isCard || a.isPaylater)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      // What each card owes as its own face prints it: posted debt plus what
      // its running plans will still bill. Reading the balance alone left a
      // paylater card out of the total entirely.
      final owed = cardOwed(a);
      if (owed > 0) sum += convertToMain(owed, a.currency);
    }
    return sum;
  }

  /// What is still open to him on the cards that count: the room each one
  /// has left, added up in the main currency.
  double get totalCardsAvailable {
    double sum = 0.0;
    for (final a in accounts) {
      if (a.isDebit) continue;
      if (!(a.isCard || a.isPaylater)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      // The sum of the figures the faces print, so the header cannot say one
      // thing above three cards that say another. A card with no limit has no
      // figure and contributes nothing.
      final available = cardAvailable(a);
      if (available == null) continue;
      sum += convertToMain(available, a.currency);
    }
    return sum;
  }

  /// The cards the two figures leave out, by name, so the header can say which
  /// ones instead of only saying that some were left out.
  List<String> get excludedCardNames => [
        for (final a in accounts)
          if (!a.isDebit &&
              (a.isCard || a.isPaylater) &&
              (a.excludeFromTotal || a.excludeFromBankTotal))
            a.name
      ];

  /// The balance across the cards that carry no credit at all: a debit or a
  /// prepaid card answers with its balance, so the header answers with theirs
  /// when the deck holds nothing credit-like.
  double get totalCardsBalance {
    double sum = 0.0;
    for (final a in accounts) {
      if (!(a.isDebit || a.isPrepaid)) continue;
      if (a.excludeFromTotal || a.excludeFromBankTotal) continue;
      sum += convertToMain(a.balance, a.currency);
    }
    return sum;
  }

  /// How many debit and prepaid cards that balance counts.
  int get countedBalanceCardCount => accounts
      .where((a) =>
          (a.isDebit || a.isPrepaid) &&
          !(a.excludeFromTotal || a.excludeFromBankTotal))
      .length;

  /// The debit and prepaid cards the balance leaves out, by name.
  List<String> get excludedBalanceCardNames => [
        for (final a in accounts)
          if ((a.isDebit || a.isPrepaid) &&
              (a.excludeFromTotal || a.excludeFromBankTotal))
            a.name
      ];

  /// The cards the two figures count.
  /// Whether every card the deck counts is a credit card. The header's right
  /// figure is credit only when it is: a deck of paylater cards has room left
  /// on a facility, which is not credit.
  bool get countedCardsAreAllCredit {
    final cards = accounts.where((a) =>
        !a.isDebit &&
        (a.isCard || a.isPaylater) &&
        !(a.excludeFromTotal || a.excludeFromBankTotal));
    return cards.isNotEmpty && cards.every((a) => a.isCredit);
  }

  int get countedCardCount => accounts
      .where((a) =>
          !a.isDebit &&
          (a.isCard || a.isPaylater) &&
          !(a.excludeFromTotal || a.excludeFromBankTotal))
      .length;

  // ── Wealth Management & Net Worth Helpers ──────────────────────────────

  /// Liquid Cash and Bank accounts with positive balances converted to main currency,
  /// honoring excludeFromTotal and excluding credit/debit cards.
  /// Goals that will not move on their own: no monthly target and no date, so
  /// the forecast has nothing to project for them.
  List<SavingsGoal> get goalsWithoutPlan => savingsGoals.where((g) {
        if (g.targetAmount - g.currentAmount <= 0) return false;
        final monthly = g.monthlyTarget;
        final hasMonthly = monthly != null && monthly > 0;
        return !hasMonthly && g.targetDate == null;
      }).toList();

  double get totalLiquidAccountsValue => accounts
      .where((a) => a.balance > 0 && !a.isGold && !a.isDebit && !a.isCredit && !a.excludeFromTotal && !a.excludeFromBankTotal)
      .fold(0.0, (sum, a) => sum + convertToMain(a.balance, a.currency));

  /// Physical Gold holding value converted to main currency.
  double get totalGoldValue => accounts
      .where((a) => a.balance > 0 && a.isGold)
      .fold(0.0, (sum, a) => sum + convertToMain(a.balance, a.currency));

  /// Active Time Deposits & Certificates value converted to main currency.
  double get totalCertificatesValue => certificates
      .where((c) => !c.isSettled)
      .fold(0.0, (sum, c) => sum + convertToMain(c.amount, c.currency));

  /// Resolves the effective currency of a [LendedMoney] entry.
  String lendedCurrency(LendedMoney l) {
    if (l.currency.isNotEmpty) return l.currency;
    if (l.accountId != null) {
      return accountById(l.accountId!)?.currency ?? settings.currency;
    }
    return settings.currency;
  }

  /// Unsettled money lent to others (receivables) converted to main currency.
  double get totalLentMoneyValue => lended
      .where((l) => !l.isSettled && l.type == 'lent')
      .fold(0.0, (sum, l) => sum + convertToMain(l.outstanding, lendedCurrency(l)));

  /// Money already paid into a جمعية that has not paid out yet. Shown as a
  /// pending item only: it is NOT part of assets or net worth (the payout,
  /// once received, is already cash in the receiving account).
  double get totalGam3yaValue {
    final now = DateTime.now();
    return gam3yas
        .where((g) => !g.payoutReceived)
        .fold(0.0, (sum, g) =>
            sum +
            convertToMain(g.paidAmount(now, tracked: gam3yaTrackedPaid(g.id)),
                g.currency));
  }

  /// What the circles still expect from him: the months he has not paid into
  /// yet, at the circle's own monthly amount. Committed money, not debt - the
  /// cash is still in his account - so it is shown beside net worth rather
  /// than folded into it.
  double get totalGam3yaCommitments {
    final now = DateTime.now();
    return gam3yas.fold(0.0, (sum, g) {
      final remaining = g.remainingMonths(now, tracked: gam3yaTrackedPaid(g.id));
      if (remaining <= 0) return sum;
      return sum + convertToMain(remaining * g.monthlyAmount, g.currency);
    });
  }

  /// Total combined assets: liquid accounts + gold + fixed/investment assets + certificates + lent money.
  /// Pending جمعية contributions are deliberately excluded (see [totalGam3yaValue]).
  double get totalWealthAssets =>
      totalLiquidAccountsValue +
      totalGoldValue +
      totalAssetsValue +
      totalCertificatesValue +
      totalLentMoneyValue +
      // Savings goal balances are still the user's money: contributing moved
      // it out of an account, not out of their net worth.
      totalSaved;

  /// Every account below zero, the one set the debt figures are cut from.
  ///
  /// A debit card that mirrors a bank account is a view of it, so a balance
  /// stored on the card would count the same debt twice: the accounts page
  /// total already skips it for that reason, and the liability side has to
  /// agree with it or the Worth sheet reads 1,000 owed where the accounts page
  /// reads 500. The skip is for the mirror only. A debit card with no bank
  /// behind it - which the form cannot write, but a restore or an import can
  /// carry - is a debt of its own, and dropping it would lose the money owed
  /// rather than a duplicate. The test is the one [getEffectiveBalance] and
  /// [balanceAccountIdFor] beside it already use: linked, and not to an empty
  /// string, is what makes a debit card a mirror.
  Iterable<Account> get _accountsBelowZero => accounts.where((a) =>
      a.balance < 0 &&
      !(a.isDebit && (a.linkedAccountId?.isNotEmpty ?? false)) &&
      !a.excludeFromTotal &&
      !a.excludeFromBankTotal);

  /// Credit card debt and overdraft accounts (accounts with negative balances) converted to main currency.
  double get totalDebtAccounts => _accountsBelowZero
      .fold(0.0, (sum, a) => sum + convertToMain(-a.balance, a.currency));

  /// The part of [totalDebtAccounts] that sits on cards and paylater accounts.
  /// With [totalOverdrawnAccounts] it is a partition of that total, not a
  /// second reading of it, so the two rows on the Worth sheet add up to the
  /// group total above them.
  double get totalCardDebtAccounts => _accountsBelowZero
      .where((a) => a.isCard || a.isPaylater)
      .fold(0.0, (sum, a) => sum + convertToMain(-a.balance, a.currency));

  /// The rest of [totalDebtAccounts]: an account below zero that is not a
  /// card. An overdrawn bank account is a debt with a different name, and it
  /// used to be shown under Cards.
  double get totalOverdrawnAccounts => _accountsBelowZero
      .where((a) => !(a.isCard || a.isPaylater))
      .fold(0.0, (sum, a) => sum + convertToMain(-a.balance, a.currency));

  /// Unsettled money borrowed from others (payables) converted to main currency.
  double get totalBorrowedMoneyValue => lended
      .where((l) => !l.isSettled && l.type == 'borrowed')
      .fold(0.0, (sum, l) => sum + convertToMain(l.outstanding, lendedCurrency(l)));

  /// Instalment plans still to be billed on credit-like accounts.
  ///
  /// The card screen already reports these as money owed ("Still to be
  /// billed"), so net worth has to count them too; otherwise a card that only
  /// carries plans reads as having no debt at all.
  double get totalInstalmentCommitments => recurring
      .where((r) =>
          r.recurringType == 'installment' &&
          r.paymentType == 'expense' &&
          !r.isInstallmentEnded)
      .fold(0.0, (sum, r) {
    final cur = accountById(r.accountId)?.currency ?? settings.currency;
    return sum + convertToMain(r.remainingAmount, cur);
  });

  /// Total combined liabilities: credit/overdraft debt + outstanding loan debt
  /// + borrowed money + instalments still to be billed.
  double get totalWealthLiabilities =>
      totalDebtAccounts +
      totalOutstandingLoanDebt +
      totalBorrowedMoneyValue +
      totalInstalmentCommitments;

  /// Real net worth = Total Assets - Total Liabilities.
  double get liveNetWorth => totalWealthAssets - totalWealthLiabilities;

  double convertToMain(double amount, String fromCurrency) {
    if (fromCurrency == settings.currency || exchangeRates.isEmpty) {
      return amount;
    }
    return _erService.convert(
            amount, fromCurrency, settings.currency, exchangeRates) ??
        amount;
  }

  double? convertBetween(double amount, String from, String to) {
    if (from == to) return amount;
    if (exchangeRates.isEmpty) return null;
    return _erService.convert(amount, from, to, exchangeRates);
  }

  bool canShowConverted(Account account) =>
      ratesLoaded &&
      exchangeRates.isNotEmpty &&
      account.currency != settings.currency &&
      exchangeRates.containsKey(account.currency) &&
      exchangeRates.containsKey(settings.currency);

  bool get goldRatesAvailable =>
      ratesLoaded &&
      exchangeRates.containsKey('XAU') &&
      (exchangeRates['XAU'] ?? 0) > 0;

  double? goldPricePerGram(String currency) {
    if (exchangeRates.isEmpty || !exchangeRates.containsKey('XAU')) return null;
    return _erService.convert(1 / 31.1035, 'XAU', currency, exchangeRates);
  }

  double? computeGoldValue({
    required double grams,
    required int karat,
    required String currency,
  }) {
    if (exchangeRates.isEmpty || !exchangeRates.containsKey('XAU')) return null;
    final xauAmount = grams * (karat / 24) / 31.1035;
    return _erService.convert(xauAmount, 'XAU', currency, exchangeRates);
  }

  Account? accountById(String id) => _accountsById[id];

  AppCategory get transferCategory =>
      _categoriesById['sys_transfer'] ??
      AppCategory(
        id: 'sys_transfer',
        name: 'Transfer',
        type: 'transfer',
        colorValue: 0xFF4CAF50,
      );

  AppCategory get transferFeeCategory =>
      _categoriesById['sys_transfer_fee'] ??
      AppCategory(
        id: 'sys_transfer_fee',
        name: 'Transfer fee',
        type: 'expense',
        colorValue: 0xFF8E6E53,
      );

  AppCategory? categoryById(String id) {
    if (id == 'sys_transfer') return transferCategory;
    if (id == 'sys_transfer_fee') return transferFeeCategory;
    return _categoriesById[id];
  }

  /// User-editable categories (excludes hidden system categories like sys_transfer).
  List<AppCategory> get userCategories =>
      categories.where((c) => !c.isSystem).toList();

  /// Top-level categories for [type] ('expense' | 'income').
  List<AppCategory> rootCategoriesForType(String type) =>
      categories.where((c) => !c.isSystem && c.type == type && !c.isSubcategory).toList();

  /// Child subcategories belonging to [parentId].
  List<AppCategory> subcategoriesOf(String parentId) =>
      categories.where((c) => !c.isSystem && c.parentId == parentId).toList();

  /// Resolves [categoryId] to its root parent category ID (or itself if root).
  String rootCategoryIdOf(String categoryId) {
    final cat = categoryById(categoryId);
    if (cat == null) return categoryId;
    return (cat.parentId != null && cat.parentId!.isNotEmpty)
        ? cat.parentId!
        : cat.id;
  }

  /// Resolves [categoryId] to its root parent [AppCategory].
  AppCategory? rootCategoryOf(String categoryId) =>
      categoryById(rootCategoryIdOf(categoryId));

  /// Returns [categoryId] plus all of its child subcategory IDs.
  Set<String> categoryFamilyIds(String categoryId) {
    final ids = <String>{categoryId};
    for (final c in categories) {
      if (c.parentId == categoryId) ids.add(c.id);
    }
    return ids;
  }

  /// The seeded name of every category the app creates itself, by id: the
  /// English the seed writes and the Arabic an Arabic screen shows. Built from
  /// the same lists the seeding reads, so the two cannot drift.
  static final Map<String, (String, String)> _seededNames = {
    for (final c in kCashewCategories) c.id: (c.name, c.nameAr),
    for (final c in kSystemCategories) c.id: (c.name, c.nameAr),
  };

  /// Localizes a seeded default category or subcategory when its name still
  /// matches the original English default; preserves custom user-renamed names.
  ///
  /// Keyed on the id, not on a name string. The old version matched the
  /// pre-Cashew ids ('bills', 'food_exp') while the app stores 'cw_bills',
  /// 'cw_food', so every seeded name fell through to English on an Arabic
  /// screen. A row whose stored name no longer equals the seed's English was
  /// renamed by the user, and that name wins.
  static String localizeCategoryName(AppCategory cat, AppLocalizations loc) {
    final seeded = _seededNames[cat.id];
    if (seeded != null) {
      final arabic = loc.localeName.toLowerCase().startsWith('ar');
      if (cat.name.trim() == seeded.$1) {
        return arabic ? seeded.$2 : seeded.$1;
      }
      return categoryNameForLocale(cat, loc.localeName);
    }
    final lower = cat.name.trim();
    switch (cat.id) {
      case 'food_exp':
        if (lower == 'Food & Dining') return loc.cat_food_exp;
      case 'transport':
        if (lower == 'Transport') return loc.cat_transport;
      case 'shopping':
        if (lower == 'Shopping') return loc.cat_shopping;
      case 'bills':
        if (lower == 'Bills & Utilities') return loc.cat_bills;
      case 'health':
        if (lower == 'Health') return loc.cat_health;
      case 'entertainment':
        if (lower == 'Entertainment') return loc.cat_entertainment;
      case 'education':
        if (lower == 'Education') return loc.cat_education;
      case 'personal':
        if (lower == 'Personal Care') return loc.cat_personal;
      case 'salary':
        if (lower == 'Salary') return loc.cat_salary;
      case 'freelance':
        if (lower == 'Freelance') return loc.cat_freelance;
      case 'investments':
        if (lower == 'Investments') return loc.cat_investments;
      case 'gifts':
        if (lower == 'Gifts') return loc.cat_gifts;
      case 'other_inc':
        if (lower == 'Other Income') return loc.cat_other_inc;
      case 'other_exp':
        if (lower == 'Other Expense') return loc.cat_other_exp;
      case 'sys_transfer':
        if (lower == 'Transfer') return loc.cat_sys_transfer;
      case 'sys_investment':
        if (lower == 'Investment') return loc.cat_sys_investment;
      case 'sys_transfer_fee':
        if (lower == 'Transfer fee') return loc.cat_sys_transfer_fee;
      case 'sub_food_exp_groceries':
        if (lower == 'Groceries') return loc.sub_groceries;
      case 'sub_food_exp_restaurants':
        if (lower == 'Restaurants') return loc.sub_restaurants;
      case 'sub_food_exp_delivery':
        if (lower == 'Delivery') return loc.sub_delivery;
      case 'sub_food_exp_coffee_tea':
        if (lower == 'Coffee & Tea') return loc.sub_coffee_tea;
      case 'sub_transport_fuel':
        if (lower == 'Fuel') return loc.sub_fuel;
      case 'sub_transport_public_transit':
        if (lower == 'Public Transit') return loc.sub_public_transit;
      case 'sub_transport_taxi_ride':
        if (lower == 'Taxi & Ride') return loc.sub_taxi_ride;
      case 'sub_transport_maintenance':
        if (lower == 'Maintenance') return loc.sub_maintenance;
      case 'sub_transport_parking_tolls':
        if (lower == 'Parking & Tolls') return loc.sub_parking_tolls;
      case 'sub_shopping_clothing':
        if (lower == 'Clothing') return loc.sub_clothing;
      case 'sub_shopping_electronics':
        if (lower == 'Electronics') return loc.sub_electronics;
      case 'sub_shopping_home_furniture':
        if (lower == 'Home & Furniture') return loc.sub_home_furniture;
      case 'sub_shopping_gifts':
        if (lower == 'Gifts') return loc.sub_gifts;
      case 'sub_bills_electricity':
        if (lower == 'Electricity') return loc.sub_electricity;
      case 'sub_bills_internet':
        if (lower == 'Internet') return loc.sub_internet;
      case 'sub_bills_water':
        if (lower == 'Water') return loc.sub_water;
      case 'sub_bills_phone':
        if (lower == 'Phone') return loc.sub_phone;
      case 'sub_health_medicine':
        if (lower == 'Medicine') return loc.sub_medicine;
      case 'sub_health_doctor':
        if (lower == 'Doctor') return loc.sub_doctor;
      case 'sub_entertainment_movies':
        if (lower == 'Movies') return loc.sub_movies;
      case 'sub_entertainment_games':
        if (lower == 'Games') return loc.sub_games;
      case 'sub_entertainment_subscriptions':
        if (lower == 'Subscriptions') return loc.sub_subscriptions;
    }
    return categoryNameForLocale(cat, loc.localeName);
  }

  /// The name to show for [cat] in [localeName]: the field for that language,
  /// falling back to the other one when that field is empty, so a category
  /// never shows blank.
  static String categoryNameForLocale(AppCategory cat, String localeName) {
    final english = cat.name.trim();
    final arabic = cat.nameAr.trim();
    if (localeName.toLowerCase().startsWith('ar')) {
      return arabic.isNotEmpty ? arabic : english;
    }
    return english.isNotEmpty ? english : arabic;
  }

  /// Instance convenience wrapper using active [AppLocalizations].
  String localizedCategoryName(AppCategory cat, [AppLocalizations? l10n]) =>
      localizeCategoryName(cat, l10n ?? ServiceLocalizations.current);

  /// Returns "Parent › Subcategory" for subcategories, or "Category" for roots.
  String categoryDisplayName(String categoryId,
      {String fallback = '', AppLocalizations? l10n}) {
    final loc = l10n ?? ServiceLocalizations.current;
    final cat = categoryById(categoryId);
    if (cat == null) return fallback;
    final catLabel = localizeCategoryName(cat, loc);
    if (cat.isSubcategory) {
      final parent = categoryById(cat.parentId!);
      if (parent != null) {
        return '${localizeCategoryName(parent, loc)} › $catLabel';
      }
    }
    return catLabel;
  }

  /// Seeds curated default subcategories under matching default parent categories.
  /// Returns the number of newly created subcategories.
  Future<int> seedDefaultSubcategories() async {
    return await _serializeMutation(() async {
      const defaults = <String, List<String>>{
        'food_exp': ['Groceries', 'Restaurants', 'Delivery', 'Coffee & Tea'],
        'transport': ['Fuel', 'Public Transit', 'Taxi & Ride', 'Maintenance', 'Parking & Tolls'],
        'shopping': ['Clothing', 'Electronics', 'Home & Furniture', 'Gifts'],
        'bills': ['Electricity', 'Internet', 'Water', 'Phone'],
        'health': ['Medicine', 'Doctor'],
        'entertainment': ['Movies', 'Games', 'Subscriptions'],
      };

      int added = 0;
      int nextOrder = categories.length;
      for (final entry in defaults.entries) {
        final parent = categories.where((c) => c.id == entry.key).firstOrNull;
        if (parent == null) continue;
        final existingNames = categories
            .where((c) => c.parentId == parent.id)
            .map((c) => c.name.toLowerCase())
            .toSet();
        for (final subName in entry.value) {
          if (existingNames.contains(subName.toLowerCase())) continue;
          final slug = subName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
          final sub = AppCategory(
            id: 'sub_${parent.id}_$slug',
            name: subName,
            type: parent.type,
            colorValue: parent.colorValue,
            iconCodePoint: 0,
            orderIndex: nextOrder++,
            parentId: parent.id,
          );
          await DBHelper.insertCategory(sub);
          added++;
        }
      }
      if (added > 0) {
        categories = await DBHelper.getCategories();
        notifyListeners();
      }
      return added;
    });
  }

  LendedPerson? personById(String id) =>
      lendedPeople.where((p) => p.id == id).firstOrNull;

  // ── Accounts ─────────────────────────────────────────────────────────
  bool toggleWidgetPin(String id) {
    final pins = List<String>.from(settings.pinnedWidgetAccountIds);
    if (pins.contains(id)) {
      pins.remove(id);
    } else {
      if (pins.length >= 3) return false;
      pins.add(id);
    }
    updateSetting('pinnedWidgetAccountIds', pins);
    return true;
  }

  Future<void> addAccount(Account a) async {
    await _serializeMutation(() async {
      await DBHelper.insertAccount(a);
      await logActivity('added', 'account', a.id, a.name);
      accounts = await DBHelper.getAccounts();
      if (a.isCreditLike && a.creditReminderEnabled) {
        await CreditReminderService().scheduleReminder(a);
      }
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> updateAccount(Account a, {String balanceSource = 'edit'}) async {
    await _serializeMutation(() async {
      final old = accountById(a.id);
      final balanceDelta = old != null ? (a.balance - old.balance) : null;
      // A balance he changed by hand is a movement of his money, so it posts a
      // row of its own: a balance correction, written here rather than through
      // addTransaction, which would move the balance a second time. A gold
      // repricing is the one exception: the price moved, he did not, so it is
      // logged and gets no row.
      final postsRow = balanceSource != 'gold' &&
          old != null &&
          balanceDelta != null &&
          balanceDelta.abs() >= 0.005;
      final correctionId = postsRow ? const Uuid().v4() : null;
      await logActivity('edited', 'account', a.id, a.name);
      await DBHelper.updateAccount(a,
          balanceDelta: balanceDelta,
          balanceSource: balanceSource,
          balanceTransactionId: correctionId);
      if (correctionId != null) {
        await _postBalanceCorrection(a.id, balanceDelta!, id: correctionId);
      }
      accounts = await DBHelper.getAccounts();
      if (a.dontLinkToCard) {
        final linkedCards =
            accounts.where((acc) => acc.linkedAccountId == a.id).toList();
        for (final card in linkedCards) {
          await DBHelper.updateAccount(
            card.copyWith(clearLinkedAccount: true),
            balanceDelta: 0.0,
          );
        }
        if (linkedCards.isNotEmpty) {
          accounts = await DBHelper.getAccounts();
        }
      }
      if (a.isCreditLike) {
        await CreditReminderService().cancelReminder(a.id);
        if (a.creditReminderEnabled) {
          await CreditReminderService().scheduleReminder(a);
        }
      }
      balanceEdits = await DBHelper.getBalanceEdits();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// Resolves the balance-holding account id for mutations.
  /// Debit cards redirect balance mutations to their parent linked bank account.
  String balanceAccountIdFor(String accountId) {
    final acc = accountById(accountId);
    if (acc != null && acc.isDebit && acc.linkedAccountId != null && acc.linkedAccountId!.isNotEmpty) {
      return acc.linkedAccountId!;
    }
    return accountId;
  }

  String? getAccountDeletionBlockReason(String id, [AppLocalizations? l10n]) {
    final activeRecurring = recurring
        .where((r) => r.accountId == id || r.toAccountId == id)
        .length;
    if (activeRecurring > 0) {
      return l10n?.accounts_blockDeleteRecurring(Numerals.count(activeRecurring)) ??
          'Account has $activeRecurring active recurring payments. Please reassign or delete them first.';
    }
    final activeLoans = loans
        .where((l) => l.accountId == id || l.transferAccountId == id)
        .length;
    if (activeLoans > 0) {
      return l10n?.accounts_blockDeleteLoans(Numerals.count(activeLoans)) ??
          'Account has $activeLoans active loans. Please reassign or delete them first.';
    }
    final activeCerts =
        certificates.where((c) => c.accountId == id && !c.isSettled).length;
    if (activeCerts > 0) {
      return l10n?.accounts_blockDeleteCertificates(Numerals.count(activeCerts)) ??
          'Account has $activeCerts active certificates. Please redeem or delete them first.';
    }
    final activeLended =
        lended.where((l) => l.accountId == id && !l.isSettled).length;
    if (activeLended > 0) {
      return l10n?.accounts_blockDeleteLended(Numerals.count(activeLended)) ??
          'Account has $activeLended unsettled lend/borrow records. Please settle them first.';
    }
    final usedContribs =
        savingsContributions.where((s) => s.accountId == id).length;
    if (usedContribs > 0) {
      return l10n?.accounts_blockDeleteSavings(Numerals.count(usedContribs)) ??
          'Account is referenced by $usedContribs savings contributions. Please reassign or delete them first.';
    }
    final usedPresets = presets
        .where((p) => p.accountId == id || p.toAccountId == id)
        .length;
    if (usedPresets > 0) {
      return l10n?.accounts_blockDeletePresets(Numerals.count(usedPresets)) ??
          'Account is used by $usedPresets transaction presets. Please reassign or delete them first.';
    }
    final linkedCards = accounts.where((a) => a.linkedAccountId == id).length;
    if (linkedCards > 0) {
      return l10n?.accounts_blockDeleteCards(Numerals.count(linkedCards)) ??
          'Account is linked to $linkedCards cards. Please unlink or delete them first.';
    }
    return null;
  }

  Future<VoidCallback> deleteAccountWithUndo(String id) async {
    // A second tap before the first deletion settles finds nothing; the
    // undo is then a no-op instead of a StateError crash.
    final a = accounts.firstWhereOrNull((acc) => acc.id == id);
    if (a == null) return () async {};
    final txs = transactions.where((t) => t.accountId == id).toList();
    final txIds = txs.map((t) => t.id).toSet();
    final attachedSplits =
        splits.where((s) => txIds.contains(s.transactionId)).toList();

    await deleteAccount(id);
    final tid = await _trashPush('account', a.name, {
      'account': a.toMap(),
      'txs': [for (final t in txs) t.toMap()],
      'splits': [for (final x in attachedSplits) x.toMap()],
    });

    return () async {
      await _trashDrop(tid);
      await _serializeMutation(() async {
        await DBHelper.restoreAccountSnapshot(
          a,
          txs,
          attachedSplits,
        );
        accounts = [...accounts, a];
        final nextTxs = [...transactions, ...txs]
          ..sort((x, y) => y.date.compareTo(x.date));
        transactions = nextTxs;
        splits = [...splits, ...attachedSplits];
        _rebuildSplitsCache();
        notifyListeners();
        updateHomeWidgets();
        recordNetWorthSnapshot();
      });
    };
  }

  Future<void> deleteAccount(String id) async {
    await _serializeMutation(() async {
      await CreditReminderService().cancelReminder(id);
      await DBHelper.deleteAccountCascade(id);
      accounts = accounts.where((a) => a.id != id).toList();
      // The cascade also removes transfer legs, fee rows and split parts on
      // other accounts, so reload instead of filtering in memory.
      transactions = await DBHelper.getTransactions();
      splits = await DBHelper.getAllSplits();
      accountSplits = await DBHelper.getAllAccountSplits();
      _rebuildSplitsCache();
      _rebuildAccountSplitsCache();

      if (settings.pinnedWidgetAccountIds.contains(id)) {
        settings.pinnedWidgetAccountIds.remove(id);
        _saveSettings();
      }

      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// The row a manual balance edit leaves behind. It names itself from its
  /// kind and its direction, so it reads the same in either language.
  Future<void> _postBalanceCorrection(String accountId, double delta,
      {String? id}) async {
    final t = AppTransaction(
      id: id ?? const Uuid().v4(),
      type: 'correction',
      amount: delta.abs(),
      description: '',
      accountId: accountId,
      categoryId: delta < 0 ? 'sys_withdraw' : 'sys_deposit',
      date: DateTime.now(),
    );
    await DBHelper.insertTransaction(t);
    _insertTransactionInMemory(t);
  }

  /// Where one balance leg of an edit lands, and how much: null when the leg
  /// does not exist, because there is no account, the account is gone, or it is
  /// gold, which carries no spendable balance.
  ({String id, double delta})? _balanceLeg(String? accountId, double delta) {
    if (accountId == null || delta == 0) return null;
    final targetId = balanceAccountIdFor(accountId);
    final acc = accountById(targetId);
    if (acc == null || acc.isGold) return null;
    return (id: targetId, delta: delta);
  }

  Future<void> _updateAccountBalance(String id, double delta) async {
    final targetId = balanceAccountIdFor(id);
    final acc = accountById(targetId);
    if (acc == null || acc.isGold || delta == 0) return;
    await DBHelper.applyBalanceDelta(targetId, delta);
    _patchAccountBalance(targetId, delta);
  }

  /// Rate conversion that never throws: with no rate it falls back to the
  /// raw amount, matching how the rest of the app degrades offline.
  double _softConvert(double amount, String from, String to) =>
      from == to ? amount : (convertBetween(amount, from, to) ?? amount);

  /// What [acc]'s balance should be if it were built from its transactions
  /// (including account-split parts) plus every loan, savings-goal and
  /// lending movement that touched it. The card's stored balance can drift
  /// from this after a plan or payment was removed without a reversal.
  ({double current, double computed, int txCount}) accountReconcilePreview(
      Account acc) {
    var sum = 0.0;
    var n = 0;
    for (final t in transactions) {
      final accSplits = getAccountSplits(t.id);
      if (accSplits.isNotEmpty) {
        for (final sp in accSplits) {
          if (balanceAccountIdFor(sp.accountId) == acc.id) {
            sum += _splitDelta(t, sp);
            n++;
          }
        }
        continue;
      }
      if (balanceAccountIdFor(t.accountId) != acc.id) continue;
      sum += _txDelta(t);
      n++;
    }

    // Loan principal credits and installment debits.
    for (final l in loans) {
      if (l.transferAccountId != null &&
          balanceAccountIdFor(l.transferAccountId!) == acc.id) {
        sum += _softConvert(l.principal, l.currency, acc.currency);
        n++;
      }
    }
    for (final p in loanPayments) {
      if (p.accountId != null &&
          balanceAccountIdFor(p.accountId!) == acc.id) {
        sum -= _softConvert(p.amount, p.currency, acc.currency);
        n++;
      }
    }

    // Savings goal contributions and withdrawals. Contribution amounts are
    // stored in the goal's currency; convert back to the account's.
    for (final c in savingsContributions) {
      if (balanceAccountIdFor(c.accountId) != acc.id) continue;
      final goal = savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
      final amt = _softConvert(c.amount, goal?.currency ?? acc.currency,
          acc.currency);
      sum += c.type == 'contribution' ? -amt : amt;
      n++;
    }

    // Lending entries and their payments: the deletion deltas are exactly
    // the negative of the entry's lifetime effect on each account.
    for (final l in lended) {
      final d = _lendedDeletionDeltas(l)[acc.id];
      if (d != null) {
        sum -= d;
        n++;
      }
    }

    return (current: acc.balance, computed: sum, txCount: n);
  }

  /// Every non-transaction movement that changed [accountId]'s balance,
  /// newest first.
  ///
  /// A balance is kept by transactions *and* by loans, loan payments, savings
  /// contributions and lending entries. Screens that read only `transactions`
  /// therefore report a balance they cannot explain; this is the missing half,
  /// itemised so a screen can show where the balance came from.
  List<AccountMovement> accountMovements(String accountId) {
    final acc = accountById(accountId);
    if (acc == null) return const [];
    final out = <AccountMovement>[];

    for (final l in loans) {
      if (l.transferAccountId == null) continue;
      if (balanceAccountIdFor(l.transferAccountId!) != acc.id) continue;
      out.add(AccountMovement(
        kind: AccountMovementKind.loan,
        label: l.name,
        amount: _softConvert(l.principal, l.currency, acc.currency),
        date: l.startDate,
        refId: l.id,
      ));
    }
    for (final p in loanPayments) {
      if (p.accountId == null) continue;
      if (balanceAccountIdFor(p.accountId!) != acc.id) continue;
      final loan = loans.where((l) => l.id == p.loanId).firstOrNull;
      out.add(AccountMovement(
        kind: AccountMovementKind.loanPayment,
        label: loan?.name ?? '',
        amount: -_softConvert(p.amount, p.currency, acc.currency),
        date: p.date,
        refId: p.loanId,
      ));
    }
    for (final c in savingsContributions) {
      if (balanceAccountIdFor(c.accountId) != acc.id) continue;
      final goal = savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
      final amt =
          _softConvert(c.amount, goal?.currency ?? acc.currency, acc.currency);
      final isIn = c.type == 'contribution';
      out.add(AccountMovement(
        kind: isIn
            ? AccountMovementKind.savingsContribution
            : AccountMovementKind.savingsWithdrawal,
        label: goal?.name ?? '',
        amount: isIn ? -amt : amt,
        date: c.date,
        refId: c.goalId,
      ));
    }
    for (final l in lended) {
      final d = _lendedDeletionDeltas(l)[acc.id];
      if (d == null || d == 0) continue;
      out.add(AccountMovement(
        kind: AccountMovementKind.lending,
        label: personById(l.personId)?.name ?? '',
        amount: -d,
        date: l.date,
        refId: l.personId,
      ));
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  /// Sets the stored balance to the transaction-derived value. No
  /// transaction is added or removed.
  Future<void> reconcileAccountBalance(String accountId) async {
    final acc = accountById(accountId);
    if (acc == null) return;
    final p = accountReconcilePreview(acc);
    final delta = p.computed - p.current;
    if (delta.abs() < 0.005) return;
    await _serializeMutation(() async {
      // Recorded in the same transaction as the change, so the correction is
      // never a balance that moved with nothing to explain it. It posts a row
      // too: a reconcile is his decision, and every decision that moves a
      // balance by hand shows up as a correction he can open and delete.
      final correctionId = const Uuid().v4();
      await DBHelper.applyManualBalanceDelta(accountId, delta,
          source: 'reconcile', transactionId: correctionId);
      await _postBalanceCorrection(accountId, delta, id: correctionId);
      _patchAccountBalance(accountId, delta);
      balanceEdits = await DBHelper.getBalanceEdits();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// The recorded hand-made changes for one account, newest first.
  List<BalanceEdit> balanceEditsFor(String accountId) => balanceEdits
      .where((e) => e.accountId == accountId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// How much of an account's balance was moved by hand: the recorded edits
  /// and reconciles added up. Gold repricing is left out, because that is the
  /// price moving rather than him.
  double recordedManualEditsTotal(String accountId) => balanceEdits
      .where((e) =>
          e.accountId == accountId && e.source != BalanceEditSource.gold)
      .fold(0.0, (sum, e) => sum + e.delta);

  int recordedManualEditsCount(String accountId) => balanceEdits
      .where((e) =>
          e.accountId == accountId && e.source != BalanceEditSource.gold)
      .length;

  /// Calculates the billing cycle, statement balance, unbilled charges, and utilization for a credit card.
  CreditCardStatement getCreditCardStatement(Account acc) {
    assert(acc.isCreditLike,
        'Account must be a credit card or paylater account');

    final debt = acc.balance < 0 ? -acc.balance : 0.0;
    final isFullyPaid = debt <= 0.0;
    final limit = acc.creditLimit ?? 0.0;
    final availableCredit =
        limit > 0 ? (limit - debt).clamp(0.0, double.infinity) : 0.0;
    final utilization = limit > 0 ? (debt / limit) * 100.0 : 0.0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime? statementDate;
    DateTime? prevStatementDate;
    DateTime? dueDate;
    int? daysUntilDue;
    bool isDueSoon = false;
    bool isOverdue = false;

    if (acc.statementDay != null) {
      final sDay = acc.statementDay!;
      final daysInThisMonth = DateTime(now.year, now.month + 1, 0).day;
      final thisMonthStatement =
          DateTime(now.year, now.month, sDay.clamp(1, daysInThisMonth));

      if (today.isBefore(thisMonthStatement)) {
        // Latest closed statement was previous month
        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevDays = DateTime(prevYear, prevMonth + 1, 0).day;
        statementDate = DateTime(prevYear, prevMonth, sDay.clamp(1, prevDays));

        final p2Year = prevMonth == 1 ? prevYear - 1 : prevYear;
        final p2Month = prevMonth == 1 ? 12 : prevMonth - 1;
        final p2Days = DateTime(p2Year, p2Month + 1, 0).day;
        prevStatementDate = DateTime(p2Year, p2Month, sDay.clamp(1, p2Days));
      } else {
        // Latest closed statement is this month
        statementDate = thisMonthStatement;

        final prevYear = now.month == 1 ? now.year - 1 : now.year;
        final prevMonth = now.month == 1 ? 12 : now.month - 1;
        final prevDays = DateTime(prevYear, prevMonth + 1, 0).day;
        prevStatementDate = DateTime(prevYear, prevMonth, sDay.clamp(1, prevDays));
      }
    } else {
      // Default statement period to start of calendar month
      statementDate = DateTime(now.year, now.month, 1);
      final prevYear = now.month == 1 ? now.year - 1 : now.year;
      final prevMonth = now.month == 1 ? 12 : now.month - 1;
      prevStatementDate = DateTime(prevYear, prevMonth, 1);
    }

    // Nothing owed: show the NEXT cycle's dates instead of the closed one.
    if (isFullyPaid && acc.statementDay != null) {
      final cur = statementDate;
      final ny = cur.month == 12 ? cur.year + 1 : cur.year;
      final nm = cur.month == 12 ? 1 : cur.month + 1;
      final nd = DateTime(ny, nm + 1, 0).day;
      prevStatementDate = cur;
      statementDate = DateTime(ny, nm, acc.statementDay!.clamp(1, nd));
    }

    if (acc.dueDay != null) {
      final dDay = acc.dueDay!;
      final sDate = statementDate;
      final sYear = sDate.year;
      final sMonth = sDate.month;
      final sDays = DateTime(sYear, sMonth + 1, 0).day;
      final sameMonthDue = DateTime(sYear, sMonth, dDay.clamp(1, sDays));

      if (sameMonthDue.isAfter(sDate)) {
        dueDate = sameMonthDue;
      } else {
        final nYear = sMonth == 12 ? sYear + 1 : sYear;
        final nMonth = sMonth == 12 ? 1 : sMonth + 1;
        final nDays = DateTime(nYear, nMonth + 1, 0).day;
        dueDate = DateTime(nYear, nMonth, dDay.clamp(1, nDays));
      }

      daysUntilDue = dueDate.difference(today).inDays;
      isOverdue = daysUntilDue < 0 && debt > 0.0;
      isDueSoon = daysUntilDue >= 0 && daysUntilDue <= 5 && debt > 0.0;
    }

    // Isolate statement window vs unbilled post-statement charges (B11)
    double unbilledNetExpenses = 0.0;

    final cardTxs = transactions.where((t) => txTouchesAccount(t, acc.id));
    final stmtEnd = DateTime(statementDate.year, statementDate.month,
        statementDate.day, 23, 59, 59, 999);

    for (final t in cardTxs) {
      if (t.isTransfer || t.isInvestment) continue;
      final sign = t.type == 'expense' ? 1.0 : -1.0;
      final share = txShareForAccount(t, acc.id);
      final amt = convertBetween(share,
              t.currency.isEmpty ? acc.currency : t.currency, acc.currency) ??
          share;
      final delta = amt * sign;

      if (t.date.isAfter(stmtEnd)) {
        unbilledNetExpenses += delta;
      }
    }

    double statementBalance = 0.0;
    double unbilledBalance = 0.0;

    if (isFullyPaid) {
      statementBalance = 0.0;
      unbilledBalance = 0.0;
    } else {
      unbilledBalance = unbilledNetExpenses.clamp(0.0, debt);
      // Statement balance includes both current-cycle net flow and any unpaid
      // remainder carried over from previous statements.
      statementBalance = (debt - unbilledBalance).clamp(0.0, debt);
    }

    // A stated figure wins while it belongs to this statement. The bank's
    // own number is right even when the app missed an entry, which is the
    // whole reason for reading the message; once the cycle has moved on the
    // statement it described is closed and the calculation takes over.
    var statementSource = StatementSource.calculated;
    final stated = acc.statementAmount;
    final statedOn = (acc.statementAmountDate == null ||
            acc.statementAmountDate!.isEmpty)
        ? null
        : DateTime.tryParse(acc.statementAmountDate!);
    if (!isFullyPaid &&
        stated != null &&
        stated >= 0 &&
        statedOn != null &&
        statedOn.year == statementDate.year &&
        statedOn.month == statementDate.month &&
        statedOn.day == statementDate.day) {
      statementBalance = stated;
      statementSource = StatementSource.parse(acc.statementAmountSource);
    }

    double minPayment = 0.0;
    if (!isFullyPaid) {
      if (acc.minPaymentAmount != null && acc.minPaymentAmount! > 0) {
        minPayment = math.min(acc.minPaymentAmount!, debt);
      } else if (acc.minPaymentPercent != null &&
          acc.minPaymentPercent! > 0) {
        minPayment = math.min(
          math.max(debt * (acc.minPaymentPercent! / 100.0), 25.0),
          debt,
        );
      } else {
        minPayment = math.min(math.max(debt * 0.05, 25.0), debt);
      }
    }

    return CreditCardStatement(
      account: acc,
      statementDate: statementDate,
      previousStatementDate: prevStatementDate,
      dueDate: dueDate,
      statementBalance: statementBalance,
      statementSource: statementSource,
      unbilledBalance: unbilledBalance,
      totalOutstandingDebt: debt,
      creditLimit: limit,
      availableCredit: availableCredit,
      utilizationPercent: utilization,
      minPaymentAmount: minPayment,
      daysUntilDue: daysUntilDue,
      isDueSoon: isDueSoon,
      isOverdue: isOverdue,
      isFullyPaid: isFullyPaid,
    );
  }

  /// Settles a credit card bill from a funding account.
  Future<void> settleCreditCard({
    required Account cardAccount,
    required Account fromAccount,
    required double amount,
    String? note,
    double feeAmount = 0,
    String? feeAccountId,
  }) async {
    assert(amount > 0, 'Payment amount must be greater than zero');
    // Paying a card from a bank account is a transfer, and a transfer owns its
    // fee: one line inside the payment, charged to the account that paid it.
    await addTransfer(
      fromId: fromAccount.id,
      toId: cardAccount.id,
      fromAmount: amount,
      note: note ?? 'Credit card bill payment — ${cardAccount.name}',
      feeAmount: feeAmount,
      feeAccountId: feeAccountId ?? fromAccount.id,
    );

    final refreshedCard = accountById(cardAccount.id);
    if (refreshedCard != null && refreshedCard.creditReminderEnabled) {
      await CreditReminderService().cancelReminder(refreshedCard.id);
      if (refreshedCard.balance < 0) {
        await CreditReminderService().scheduleReminder(refreshedCard);
      }
    }
  }

  // ── Categories ────────────────────────────────────────────────────────
  Future<void> addCategory(AppCategory c) async {
    await _serializeMutation(() async {
      await DBHelper.insertCategory(c);
      await logActivity('added', 'category', c.id, c.name);
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  Future<void> updateCategory(AppCategory c) async {
    await _serializeMutation(() async {
      await DBHelper.updateCategory(c);
      await logActivity('edited', 'category', c.id, c.name);
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  Future<void> deleteCategory(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteCategory(id);
      await logActivity('deleted', 'category', id, categoryById(id)?.name ?? '');
      categories = await DBHelper.getCategories();
      notifyListeners();
    });
  }

  // ── Transactions ──────────────────────────────────────────────────────

  // Resolves the effective currency of transaction [t]: explicit [t.currency],
  // else the source/balance account's currency, else the global app currency.
  String txCurrency(AppTransaction t) {
    if (t.currency.isNotEmpty) return t.currency;
    final srcAcc = accountById(t.paidViaAccountId ?? t.accountId) ??
        accountById(balanceAccountIdFor(t.accountId));
    final code = srcAcc?.currency ?? '';
    return code.isNotEmpty ? code : settings.currency;
  }

  // Computes the signed balance delta in the balance-holding account's currency.
  // When [requireRates] is true, throws [RatesUnavailableException] if a
  // cross-currency conversion is required while [exchangeRates] is unavailable.
  double _txDelta(
    AppTransaction t, {
    bool reverse = false,
    bool requireRates = false,
  }) {
    final balAccId = balanceAccountIdFor(t.accountId);
    final balAcc = accountById(balAccId);
    final accCurrency = balAcc?.currency ?? settings.currency;
    final effTxCurrency = txCurrency(t);

    double amount = t.amount;
    if (effTxCurrency != accCurrency) {
      if (exchangeRates.isEmpty) {
        if (requireRates) throw const RatesUnavailableException();
      } else {
        final converted =
            _erService.convert(amount, effTxCurrency, accCurrency, exchangeRates);
        if (converted == null) {
          if (requireRates) throw const RatesUnavailableException();
        } else {
          amount = converted;
        }
      }
    }
    // A correction's direction is its category: a deposit added to the
    // balance, a withdrawal took from it.
    final sign = t.isCorrection
        ? (t.isCorrectionDeposit ? 1.0 : -1.0)
        : (t.type == 'income' ? 1.0 : -1.0);
    return (reverse ? -sign : sign) * amount;
  }

  void _patchAccountBalance(String accountId, double delta) {
    final idx = accounts.indexWhere((a) => a.id == accountId);
    if (idx != -1) {
      final a = accounts[idx];
      if (a.isGold) return;
      final next = List<Account>.from(accounts);
      next[idx] = a.copyWith(balance: a.balance + delta);
      accounts = next;
    }
  }

  void _insertTransactionInMemory(AppTransaction t) {
    final next = List<AppTransaction>.from(transactions);
    next.add(t);
    next.sort((a, b) => b.date.compareTo(a.date));
    transactions = next;
  }

  void _updateTransactionInMemory(AppTransaction t) {
    final next = List<AppTransaction>.from(transactions);
    final idx = next.indexWhere((existing) => existing.id == t.id);
    if (idx != -1) {
      next[idx] = t;
      next.sort((a, b) => b.date.compareTo(a.date));
      transactions = next;
    } else {
      _insertTransactionInMemory(t);
    }
  }

  Future<void> addTransaction(
    AppTransaction t, {
    List<TransactionSplit>? splits,
    List<AccountSplit>? accountSplits,
    double feeAmount = 0,
    String? feeAccountId,
    double advanceFeeAmount = 0,
    String? advanceFeeAccountId,
    List<BillShare>? shares,
  }) async {
    // A fee is charged from an account, in that account's currency. A foreign
    // fee account would print a charge under a row it does not match, so it is
    // refused here - before the mutation opens - and the sheet says why.
    if (feeAmount > 0 && !t.isTransfer) {
      _assertFeeCurrency(t, feeAccountId ?? t.accountId);
    }
    if (advanceFeeAmount > 0 && !t.isTransfer) {
      _assertFeeCurrency(t, advanceFeeAccountId ?? t.accountId);
    }
    await _serializeMutation(() async {
      final useAccountSplits =
          accountSplits != null && accountSplits.length >= 2;
      final delta =
          useAccountSplits ? 0.0 : _txDelta(t, requireRates: true);
      final balanceAccountId = balanceAccountIdFor(t.accountId);
      final normalizedCurrency = txCurrency(t);
      final txToSave = balanceAccountId != t.accountId
          ? t.copyWith(
              accountId: balanceAccountId,
              paidViaAccountId: t.paidViaAccountId ?? t.accountId,
              currency: normalizedCurrency,
            )
          : (t.currency.isEmpty ? t.copyWith(currency: normalizedCurrency) : t);

      // Work out every split's balance movement before the first write, so a
      // missing exchange rate on split #2 cannot leave split #1 committed.
      final splitDeltas =
          useAccountSplits ? _splitDeltasOrThrow(txToSave, accountSplits) : null;

      // Build the fee transaction up front too, so every DB write below
      // happens inside one atomic transaction: parent, splits, account-split
      // parts and fee commit together or not at all (F-25).
      AppTransaction? feeTx;
      String? feeBalId;
      if (feeAmount > 0 && !txToSave.isTransfer) {
        feeTx = _buildFeeTx(
          parent: txToSave,
          feeAmount: feeAmount,
          feeAccountId: feeAccountId ?? txToSave.accountId,
        );
        feeBalId = balanceAccountIdFor(feeTx.accountId);
      }
      AppTransaction? advanceTx;
      String? advanceBalId;
      if (advanceFeeAmount > 0 && !txToSave.isTransfer) {
        advanceTx = _buildFeeTx(
          parent: txToSave,
          feeAmount: advanceFeeAmount,
          feeAccountId: advanceFeeAccountId ?? txToSave.accountId,
          groupId: xadvanceGroupIdFor(txToSave.id),
        );
        advanceBalId = balanceAccountIdFor(advanceTx.accountId);
      }

      // Every line on the bill is written in the same commit as the bill
      // itself: a part already paid becomes an inflow in the account it came
      // into, and a part still owed becomes a receivable against that person.
      final shareInflows = <AppTransaction>[];
      final shareLines = <BillShare>[];
      final newPeople = <LendedPerson>[];
      final newLended = <LendedMoney>[];
      final now = DateTime.now().toIso8601String();

      Future<void> writeShares() async {
        for (final line in shares ?? const <BillShare>[]) {
          if (line.amount <= 0) continue;
          var out = line.copyWith(
              id: line.id.isEmpty ? newId() : line.id,
              transactionId: txToSave.id,
              createdAt: now);
          if (out.isPaid) {
            final accId = balanceAccountIdFor(out.accountId ?? txToSave.accountId);
            final inflow = AppTransaction(
              id: newId(),
              type: 'income',
              amount: out.amount,
              description: txToSave.description.isEmpty
                  ? 'Bill share'
                  : txToSave.description,
              accountId: accId,
              paidViaAccountId: null,
              categoryId: 'sys_bill_share',
              date: txToSave.date,
              note: 'bill:${txToSave.id}',
              currency: txToSave.currency,
            );
            await DBHelper.applyTransactionWithBalance(inflow, out.amount);
            out = out.copyWith(accountId: accId, settledTransactionId: inflow.id);
            shareInflows.add(inflow);
          } else {
            // A receivable needs a person to sit against. A name typed on the
            // bill finds that person if they exist and creates them if not.
            var personId = out.personId;
            if (personId == null || personId.isEmpty) {
              final name = out.name.trim();
              final existing = lendedPeople.firstWhere(
                (p) => p.name.trim().toLowerCase() == name.toLowerCase(),
                orElse: () => LendedPerson(
                    id: newId(), name: name, colorValue: 0xFF6750A4),
              );
              if (lendedPeople.every((p) => p.id != existing.id)) {
                newPeople.add(existing);
                await DBHelper.insertLendedPerson(existing);
              }
              personId = existing.id;
            }
            final lended = LendedMoney(
              id: newId(),
              personId: personId,
              amount: out.amount,
              type: out.isOwed ? 'lent' : 'borrowed',
              accountId: null,
              date: txToSave.date,
              dueDate: (out.dueDate ?? '').isEmpty
                  ? null
                  : DateTime.tryParse(out.dueDate!),
              // The row reads as the bill it came from. The link back to the
              // bill is bill_shares.lended_id, not a string in the note.
              notes: txToSave.description.isEmpty
                  ? 'Bill share'
                  : txToSave.description,
              currency: txToSave.currency,
            );
            await DBHelper.insertLended(lended);
            newLended.add(lended);
            out = out.copyWith(personId: personId, lendedId: lended.id);
          }
          await DBHelper.insertBillShare(out);
          shareLines.add(out);
        }
      }

      await DBHelper.transaction(() async {
        await DBHelper.applyTransactionWithBalance(txToSave, delta);
        await logActivity(
            'added',
            txToSave.isTransfer ? 'transfer' : 'transaction',
            txToSave.id,
            activityLabelForTx(txToSave));
        if (splits != null) {
          await DBHelper.saveTransactionSplits(txToSave.id, splits);
        }
        await writeShares();
        if (splitDeltas != null && accountSplits != null) {
          for (var i = 0; i < accountSplits.length; i++) {
            await DBHelper.applyBalanceDelta(
                balanceAccountIdFor(accountSplits[i].accountId),
                splitDeltas[i]);
          }
          await DBHelper.saveTransactionAccountSplits(
              txToSave.id, accountSplits);
        }
        if (feeTx != null) {
          await DBHelper.applyTransactionWithBalance(feeTx, -feeAmount);
        }
        if (advanceTx != null) {
          await DBHelper.applyTransactionWithBalance(
              advanceTx, -advanceFeeAmount);
        }
      });

      // In-memory updates only after the commit succeeded.
      if (splits != null) {
        this.splits = await DBHelper.getAllSplits();
        _rebuildSplitsCache();
      }
      if (splitDeltas != null && accountSplits != null) {
        for (var i = 0; i < accountSplits.length; i++) {
          _patchAccountBalance(
              balanceAccountIdFor(accountSplits[i].accountId),
              splitDeltas[i]);
        }
        this.accountSplits = await DBHelper.getAllAccountSplits();
        _rebuildAccountSplitsCache();
      } else {
        _patchAccountBalance(balanceAccountId, delta);
      }
      _insertTransactionInMemory(txToSave);
      for (final inflow in shareInflows) {
        _patchAccountBalance(inflow.accountId, inflow.amount);
        _insertTransactionInMemory(inflow);
      }
      if (shareLines.isNotEmpty) {
        billShares = [...billShares, ...shareLines];
      }
      if (newLended.isNotEmpty) {
        lended = [...newLended, ...lended];
      }
      if (newPeople.isNotEmpty) {
        lendedPeople = [...lendedPeople, ...newPeople];
      }
      if (feeTx != null) {
        _patchAccountBalance(feeBalId!, -feeAmount);
        _insertTransactionInMemory(feeTx);
      }
      if (advanceTx != null) {
        _patchAccountBalance(advanceBalId!, -advanceFeeAmount);
        _insertTransactionInMemory(advanceTx);
      }

      notifyListeners();
      await _checkBudgetAlert(txToSave);
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
    // A new charge on a paid-off card must re-arm its bill reminder (and a
    // payment through a charge-like path must stand it down).
    await _refreshCreditReminder(t.accountId);
    if (accountSplits != null) {
      for (final s in accountSplits) {
        await _refreshCreditReminder(s.accountId);
      }
    }
  }

  /// Re-schedules the monthly bill reminder for a credit-like account when
  /// it has one enabled; the service itself cancels when nothing is owed.
  Future<void> _refreshCreditReminder(String accountId) async {
    try {
      final acc = accountById(balanceAccountIdFor(accountId));
      if (acc != null && acc.isCreditLike && acc.creditReminderEnabled) {
        await CreditReminderService().scheduleReminder(acc);
      }
    } catch (_) {}
  }

  /// Replaces every line on [bill] with [lines]: what was there is reversed
  /// (its inflow taken back out of the account, its receivable dropped) and the
  /// new lines are written the same way the entry form writes them. One call
  /// so a correction cannot leave half a bill behind.
  Future<void> setBillSharesFor(
      AppTransaction bill, List<BillShare> lines) async {
    await _serializeMutation(() async {
      final existing = billSharesFor(bill.id);
      final now = DateTime.now().toIso8601String();
      final written = <BillShare>[];
      final inflows = <AppTransaction>[];
      final newLended = <LendedMoney>[];
      final newPeople = <LendedPerson>[];
      final removedLended = <String>{};

      await DBHelper.transaction(() async {
        for (final old in existing) {
          final inflowId = old.settledTransactionId;
          if (inflowId != null && inflowId.isNotEmpty) {
            final inflow = transactions.where((x) => x.id == inflowId).firstOrNull;
            if (inflow != null) {
              final balId = balanceAccountIdFor(inflow.accountId);
              final rev = _txDelta(inflow, reverse: true);
              await DBHelper.applyDeleteTransactionWithBalance(
                  inflowId, balId, rev);
              _patchAccountBalance(balId, rev);
            }
          }
          final lendedId = old.lendedId;
          if (lendedId != null && lendedId.isNotEmpty) {
            await DBHelper.deleteLended(lendedId);
            removedLended.add(lendedId);
          }
        }
        if (existing.isNotEmpty) {
          await DBHelper.deleteBillSharesFor(bill.id);
        }

        for (final line in lines) {
          if (line.amount <= 0) continue;
          var out = line.copyWith(
              id: line.id.isEmpty ? newId() : line.id,
              transactionId: bill.id,
              createdAt: now);
          if (out.isPaid) {
            final accId = balanceAccountIdFor(out.accountId ?? bill.accountId);
            final inflow = AppTransaction(
              id: newId(),
              type: 'income',
              amount: out.amount,
              description:
                  bill.description.isEmpty ? 'Bill share' : bill.description,
              accountId: accId,
              paidViaAccountId: null,
              categoryId: 'sys_bill_share',
              date: bill.date,
              note: 'bill:${bill.id}',
              currency: bill.currency,
            );
            await DBHelper.applyTransactionWithBalance(inflow, out.amount);
            out = out.copyWith(accountId: accId, settledTransactionId: inflow.id);
            inflows.add(inflow);
          } else {
            var personId = out.personId;
            if (personId == null || personId.isEmpty) {
              final name = out.name.trim();
              final existingPerson = lendedPeople.firstWhere(
                (p) => p.name.trim().toLowerCase() == name.toLowerCase(),
                orElse: () =>
                    LendedPerson(id: newId(), name: name, colorValue: 0xFF6750A4),
              );
              if (lendedPeople.every((p) => p.id != existingPerson.id) &&
                  newPeople.every((p) => p.id != existingPerson.id)) {
                newPeople.add(existingPerson);
                await DBHelper.insertLendedPerson(existingPerson);
              }
              personId = existingPerson.id;
            }
            final row = LendedMoney(
              id: newId(),
              personId: personId,
              amount: out.amount,
              type: out.isOwed ? 'lent' : 'borrowed',
              accountId: null,
              date: bill.date,
              dueDate: (out.dueDate ?? '').isEmpty
                  ? null
                  : DateTime.tryParse(out.dueDate!),
              notes:
                  bill.description.isEmpty ? 'Bill share' : bill.description,
              currency: bill.currency,
            );
            await DBHelper.insertLended(row);
            newLended.add(row);
            out = out.copyWith(personId: personId, lendedId: row.id);
          }
          await DBHelper.insertBillShare(out);
          written.add(out);
        }
      });

      // In memory, after the commit.
      for (final old in existing) {
        final inflowId = old.settledTransactionId;
        if (inflowId != null && inflowId.isNotEmpty) {
          transactions = transactions.where((x) => x.id != inflowId).toList();
        }
      }
      for (final inflow in inflows) {
        _patchAccountBalance(inflow.accountId, inflow.amount);
        _insertTransactionInMemory(inflow);
      }
      billShares = [
        ...billShares.where((s) => s.transactionId != bill.id),
        ...written
      ];
      if (removedLended.isNotEmpty) {
        lended = lended.where((l) => !removedLended.contains(l.id)).toList();
      }
      if (newLended.isNotEmpty) lended = [...newLended, ...lended];
      if (newPeople.isNotEmpty) lendedPeople = [...lendedPeople, ...newPeople];
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// [keepCharges] hands the charges under the payment back untouched: no
  /// delete, no rebuild. Paying a future-dated entry moves its date and marks
  /// it settled and changes nothing about the fees, so a caller doing that must
  /// not go through the replace path - it would delete both rows, credit the
  /// money back and rebuild only what it was handed, which is nothing.
  Future<void> updateTransaction(
    AppTransaction updated,
    AppTransaction original, {
    List<TransactionSplit>? splits,
    List<AccountSplit>? accountSplits,
    double feeAmount = 0,
    String? feeAccountId,
    double advanceFeeAmount = 0,
    String? advanceFeeAccountId,
    bool keepCharges = false,
  }) async {
    assert(!keepCharges || (feeAmount == 0 && advanceFeeAmount == 0),
        'keepCharges leaves the charge rows alone; it cannot also rebuild them');
    if (feeAmount > 0 && !updated.isTransfer) {
      _assertFeeCurrency(updated, feeAccountId ?? updated.accountId);
    }
    if (advanceFeeAmount > 0 && !updated.isTransfer) {
      _assertFeeCurrency(updated, advanceFeeAccountId ?? updated.accountId);
    }
    await _serializeMutation(() async {
      final oldAccSplits = getAccountSplits(original.id);
      final oldDelta = _txDelta(original, reverse: true);
      final newUseAccSplits =
          accountSplits != null && accountSplits.length >= 2;
      final newDelta =
          newUseAccSplits ? 0.0 : _txDelta(updated, requireRates: true);

      final oldBalanceAccId = balanceAccountIdFor(original.accountId);
      final newBalanceAccId = balanceAccountIdFor(updated.accountId);
      final normalizedCurrency = txCurrency(updated);

      // Enforce 'sys_transfer' and preserve transferGroupId on transfer legs.
      final isTransferTx = original.isTransfer || updated.isTransfer;
      final enforcedUpdated = isTransferTx
          ? updated.copyWith(
              categoryId: 'sys_transfer',
              transferGroupId: original.transferGroupId ?? updated.transferGroupId,
            )
          : updated;

      final txToSave = newBalanceAccId != enforcedUpdated.accountId
          ? enforcedUpdated.copyWith(
              accountId: newBalanceAccId,
              paidViaAccountId:
                  enforcedUpdated.paidViaAccountId ?? enforcedUpdated.accountId,
              currency: normalizedCurrency,
            )
          : (enforcedUpdated.currency.isEmpty
              ? enforcedUpdated.copyWith(currency: normalizedCurrency)
              : enforcedUpdated);

      // Same up-front check as addTransaction: nothing is written if any
      // split (old or new) cannot be converted.
      if (oldAccSplits.isNotEmpty) {
        _splitDeltasOrThrow(original, oldAccSplits, reverse: true);
      }
      if (newUseAccSplits) _splitDeltasOrThrow(txToSave, accountSplits);

      // When the original was account-split, its balance movement lives in
      // the split rows, not on its main account: reverse those instead.
      if (oldAccSplits.isNotEmpty) {
        await _applyAccountSplits(original, oldAccSplits, reverse: true);
      }      await logActivity(
          'edited',
          txToSave.isTransfer ? 'transfer' : 'transaction',
          txToSave.id,
          activityLabelForTx(txToSave));

      await DBHelper.applyTransactionEdit(
        updated: txToSave,
        oldAccountId: oldBalanceAccId,
        oldDelta: oldAccSplits.isNotEmpty ? 0.0 : oldDelta,
        newAccountId: newBalanceAccId,
        newDelta: newDelta,
      );
      if (splits != null) {
        await DBHelper.saveTransactionSplits(txToSave.id, splits);
        this.splits = await DBHelper.getAllSplits();
        _rebuildSplitsCache();
      }

      if (newUseAccSplits) {
        await _applyAccountSplits(txToSave, accountSplits);
      } else if (oldAccSplits.isEmpty) {
        if (oldBalanceAccId == newBalanceAccId) {
          _patchAccountBalance(oldBalanceAccId, oldDelta + newDelta);
        } else {
          _patchAccountBalance(oldBalanceAccId, oldDelta);
          _patchAccountBalance(newBalanceAccId, newDelta);
        }
      } else {
        // Edited from split back to a single account: the old movement was
        // already reversed through the split rows, only the new one is left.
        _patchAccountBalance(newBalanceAccId, newDelta);
      }
      this.accountSplits = await DBHelper.getAllAccountSplits();
      _rebuildAccountSplitsCache();

      // A fee belongs to the payment that carried it, so it moves with it.
      // For a transfer that is the row whose feeGroupId is the transfer's
      // group id: its date is set to the transfer's, always, in the same
      // write. Before this, a transfer's fee was skipped entirely and stayed
      // behind on the old day.
      if (original.isTransfer || updated.isTransfer) {
        final group = txToSave.transferGroupId;
        if (group != null && group.isNotEmpty) {
          final feeRows = transactions
              .where((tx) => tx.feeGroupId == group && tx.id != txToSave.id)
              .toList();
          for (final fee in feeRows) {
            if (fee.date == txToSave.date) continue;
            final moved = fee.copyWith(date: txToSave.date);
            await DBHelper.updateTransaction(moved);
            transactions = transactions
                .map((x) => x.id == moved.id ? moved : x)
                .toList();
          }
        }
      }

      // The charges under an ordinary payment: the extra fee and the advance
      // fees. Both are replaced together, because a rewrite that carries one
      // and drops the other is how a charge disappears without a word.
      if (!keepCharges && !original.isTransfer && !updated.isTransfer) {
        final oldFeeTxs = transactions
            .where((tx) =>
                tx.feeGroupId == xfeeGroupIdFor(original.id) ||
                tx.feeGroupId == xadvanceGroupIdFor(original.id))
            .toList();
        for (final feeTx in oldFeeTxs) {
          final feeBalId = balanceAccountIdFor(feeTx.accountId);
          final feeReverse = _txDelta(feeTx, reverse: true);
          await DBHelper.applyDeleteTransactionWithBalance(
              feeTx.id, feeBalId, feeReverse);
          _patchAccountBalance(feeBalId, feeReverse);
          transactions = transactions.where((x) => x.id != feeTx.id).toList();
        }
        if (feeAmount > 0) {
          final newFeeTx = _buildFeeTx(
            parent: txToSave,
            feeAmount: feeAmount,
            feeAccountId: feeAccountId ?? txToSave.accountId,
          );
          final feeBalId = balanceAccountIdFor(newFeeTx.accountId);
          await DBHelper.applyTransactionWithBalance(newFeeTx, -feeAmount);
          _patchAccountBalance(feeBalId, -feeAmount);
          _insertTransactionInMemory(newFeeTx);
        }
        if (advanceFeeAmount > 0) {
          final newAdvanceTx = _buildFeeTx(
            parent: txToSave,
            feeAmount: advanceFeeAmount,
            feeAccountId: advanceFeeAccountId ?? txToSave.accountId,
            groupId: xadvanceGroupIdFor(txToSave.id),
          );
          final advanceBalId = balanceAccountIdFor(newAdvanceTx.accountId);
          await DBHelper.applyTransactionWithBalance(
              newAdvanceTx, -advanceFeeAmount);
          _patchAccountBalance(advanceBalId, -advanceFeeAmount);
          _insertTransactionInMemory(newAdvanceTx);
        }
      }

      _updateTransactionInMemory(txToSave);
      notifyListeners();
      await _checkBudgetAlert(txToSave);
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// Bulk date change: moves the selected transactions to [date]. Transfer
  /// pairs move together (both legs of the group). Dates do not affect
  /// balances, so no balance recomputation is needed.
  /// Moves the selected transactions to [date], clock time included. A
  /// transfer is one payment stored in two rows, so both legs move together.
  Future<void> bulkChangeTransactionDate(List<String> ids, DateTime date) async {
    await bulkEditTransactions(ids,
        date: date, hour: date.hour, minute: date.minute);
  }

  /// Bulk edit: applies every given field to every selected transaction in one
  /// pass. Each row takes the fields it can take and skips the rest, so asking
  /// for a date and a category together still moves the date on a split
  /// transaction whose category has to stay put.
  ///
  /// What a row refuses, and why:
  ///  * a transfer leg takes the date, the title, the note and the amount it
  ///    moves - the same figure goes on both legs, so the pair cannot drift
  ///    apart - while its account and category stay with the pair;
  ///  * a fee row (never a row of its own) takes the date, its own amount and
  ///    the account it was charged to, and nothing else: a fee has no title of
  ///    its own to keep;
  ///  * a split transaction keeps its category, and an account-split payment
  ///    keeps its amount and account.
  ///
  /// [date] carries the day and every row keeps its own clock time, unless
  /// [hour] and [minute] are given, which set the time for every row.
  Future<int> bulkEditTransactions(
    List<String> ids, {
    String? categoryId,
    double? amount,
    String? accountId,
    double? feeAmount,
    String? feeAccountId,
    String? title,
    String? note,
    DateTime? date,
    int? hour,
    int? minute,
  }) async {
    return await _serializeMutation<int>(() async {
      var changed = 0;
      var balanceChanged = false;
      final done = <String>{};
      for (final id in ids) {
        final selected = transactions.where((x) => x.id == id).firstOrNull;
        if (selected == null) continue;
        var selectionChanged = false;
        for (final t in _bulkRowsFor(selected)) {
          if (!done.add(t.id)) continue;
          final updated = _bulkUpdated(
            t,
            categoryId: categoryId,
            amount: amount,
            accountId: accountId,
            feeAmount: feeAmount,
            feeAccountId: feeAccountId,
            title: title,
            note: note,
            date: date,
            hour: hour,
            minute: minute,
          );
          if (updated == null) continue;
          final touchesBalance =
              updated.amount != t.amount || updated.accountId != t.accountId;
          if (touchesBalance) {
            final oldBalId = balanceAccountIdFor(t.accountId);
            final newBalId = balanceAccountIdFor(updated.accountId);
            final oldDelta = _txDelta(t, reverse: true);
            final newDelta = _txDelta(updated, requireRates: true);
            await DBHelper.applyTransactionEdit(
              updated: updated,
              oldAccountId: oldBalId,
              oldDelta: oldDelta,
              newAccountId: newBalId,
              newDelta: newDelta,
            );
            if (oldBalId == newBalId) {
              _patchAccountBalance(oldBalId, oldDelta + newDelta);
            } else {
              _patchAccountBalance(oldBalId, oldDelta);
              _patchAccountBalance(newBalId, newDelta);
            }
            balanceChanged = true;
          } else {
            await DBHelper.updateTransaction(updated);
          }
          _updateTransactionInMemory(updated);
          selectionChanged = true;
        }
        if (selectionChanged) changed++;
      }
      if (changed > 0) {
        notifyListeners();
        updateHomeWidgets();
        if (balanceChanged) recordNetWorthSnapshot();
      }
      return changed;
    });
  }

  /// Every stored row one selected transaction stands for: a transfer brings
  /// its other leg and any fee charged on it, an ordinary payment brings the
  /// fee rows booked against it.
  Iterable<AppTransaction> _bulkRowsFor(AppTransaction selected) {
    final group = selected.transferGroupId;
    if (group != null && group.isNotEmpty) {
      return transactions.where(
          (x) => x.transferGroupId == group || x.feeGroupId == group);
    }
    return transactions.where(
        (x) => x.id == selected.id || feeParentTxId(x) == selected.id);
  }

  /// The row as it would be after the edit, or null when nothing on it changes.
  AppTransaction? _bulkUpdated(
    AppTransaction t, {
    String? categoryId,
    double? amount,
    String? accountId,
    double? feeAmount,
    String? feeAccountId,
    String? title,
    String? note,
    DateTime? date,
    int? hour,
    int? minute,
  }) {
    var updated = t;
    if (date != null || hour != null || minute != null) {
      final day = date ?? t.date;
      final next = DateTime(day.year, day.month, day.day,
          hour ?? t.date.hour, minute ?? t.date.minute);
      if (next != t.date) updated = updated.copyWith(date: next);
    }
    // A fee row carries the day it landed on, what it came to, and the account
    // it was charged to. It has no title or category of its own.
    if (t.feeGroupId != null) {
      if (feeAmount != null && feeAmount != t.amount) {
        updated = updated.copyWith(amount: feeAmount);
      }
      if (feeAccountId != null && feeAccountId != t.accountId) {
        updated = _withAccount(updated, feeAccountId);
      }
    } else {
      if (title != null) {
        final nextTitle =
            t.isTransfer ? _transferTitleWith(t.description, title) : title;
        if (nextTitle != t.description) {
          updated = updated.copyWith(description: nextTitle);
        }
      }
      if (note != null && note != t.note) {
        updated = updated.copyWith(note: note);
      }
      if (t.isTransfer) {
        // What the transfer moves: both legs carry the same figure, so the
        // pair stays one movement of one amount.
        if (amount != null && amount != t.amount) {
          updated = updated.copyWith(amount: amount);
        }
      } else {
        if (categoryId != null &&
            categoryId != t.categoryId &&
            !isTransactionSplit(t.id)) {
          updated = updated.copyWith(categoryId: categoryId);
        }
        if ((amount != null || accountId != null) && !isAccountSplit(t.id)) {
          if (amount != null && amount != t.amount) {
            updated = updated.copyWith(amount: amount);
          }
          if (accountId != null && accountId != t.accountId) {
            final newBalId = balanceAccountIdFor(accountId);
            updated = updated.copyWith(
              accountId: newBalId,
              clearPaidViaAccountId: newBalId == accountId,
              paidViaAccountId: newBalId != accountId ? accountId : null,
            );
          }
        }
      }
    }
    final unchanged = updated.amount == t.amount &&
        updated.accountId == t.accountId &&
        updated.categoryId == t.categoryId &&
        updated.date == t.date &&
        updated.description == t.description &&
        updated.note == t.note;
    return unchanged ? null : updated;
  }

  /// The row with its money moved to [accountId], keeping the account the
  /// payment was made through when that is a different one.
  AppTransaction _withAccount(AppTransaction t, String accountId) {
    final newBalId = balanceAccountIdFor(accountId);
    return t.copyWith(
      accountId: newBalId,
      clearPaidViaAccountId: newBalId == accountId,
      paidViaAccountId: newBalId != accountId ? accountId : null,
    );
  }

  /// A transfer's description carries the leg it is ("... (Transfer out)") and
  /// the row on screen shows it without that suffix. A new title keeps the leg
  /// readable to the rest of the app.
  static String _transferTitleWith(String oldDescription, String title) {
    for (final suffix in const [' (Transfer out)', ' (Transfer in)']) {
      if (oldDescription.endsWith(suffix)) return title + suffix;
    }
    return title;
  }

  // ── Home / Insights period ────────────────────────────────────────────

  static DateTime? _parsePeriodDate(String raw) {
    if (raw.isEmpty) return null;
    final d = DateTime.tryParse(raw);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  /// The period immediately before the current one, the same length, so a
  /// screen can put the period before it beside the figure it is comparing
  /// with. Null for All Time: there is nothing before all of it, and a screen
  /// that has no comparison to draw should not draw an empty one.
  static ({DateTime? from, DateTime? to})? previousPeriodRangeFor(
      AppSettings st) {
    final cur = periodRangeFor(st);
    final from = cur.from;
    if (from == null) return null;
    final to = cur.to ?? DateTime.now();
    final prevTo = from.subtract(const Duration(days: 1));
    if (st.periodType == 'cycle') {
      return (
        from: _retreatPeriod(from, st.periodCycleVal, st.periodCycleUnit),
        to: prevTo,
      );
    }
    // A plain window steps back by its own length, so a month is compared
    // with the month before it and 30 days with the 30 before those.
    final days = to.difference(from).inDays;
    return (from: prevTo.subtract(Duration(days: days)), to: prevTo);
  }

  /// One cycle back: the mirror of [_advancePeriod], which clamps a step to
  /// at least one and so cannot be asked for a negative one.
  static DateTime _retreatPeriod(DateTime from, int val, String unit) {
    final v = val < 1 ? 1 : val;
    switch (unit) {
      case 'weeks':
        return from.subtract(Duration(days: 7 * v));
      case 'years':
        return _clampDay(from.year - v, from.month, from.day);
      case 'months':
      default:
        final total = from.month - 1 - v;
        return _clampDay(
            from.year + (total / 12).floor(), total % 12 + 1, from.day);
    }
  }

  /// A date with the day pulled back to the last day that exists in the
  /// month, so 31 March minus one month is 28 or 29 February.
  static DateTime _clampDay(int year, int month, int day) {
    var d = day;
    while (d > 28) {
      final probe = DateTime(year, month, d);
      if (probe.month == month) break;
      d--;
    }
    return DateTime(year, month, d);
  }

  static DateTime _advancePeriod(DateTime from, int val, String unit) {
    final v = val < 1 ? 1 : val;
    switch (unit) {
      case 'weeks':
        return from.add(Duration(days: 7 * v));
      case 'years':
        var y = from.year + v, m = from.month, d = from.day;
        while (d > 28) {
          final probe = DateTime(y, m, d);
          if (probe.month == m) break;
          d--;
        }
        return DateTime(y, m, d);
      case 'months':
      default:
        final total = from.month - 1 + v;
        var y = from.year + total ~/ 12, m = total % 12 + 1, d = from.day;
        while (d > 28) {
          final probe = DateTime(y, m, d);
          if (probe.month == m) break;
          d--;
        }
        return DateTime(y, m, d);
    }
  }

  /// The period the app opens on. 'last' keeps what was stored, which is the
  /// period he was last reading; the other three set the period before the
  /// first frame. Nothing here is saved: the setting stays the source, so it
  /// takes effect on the next launch and 'last' keeps its meaning.
  void applyDefaultPeriod() {
    final now = DateTime.now();
    final choice = settings.defaultPeriod;
    if (choice == 'thisMonth') {
      settings.periodType = 'cycle';
      settings.periodCycleVal = 1;
      settings.periodCycleUnit = 'months';
      settings.periodCycleStart =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-01';
    } else if (choice == 'last30') {
      settings.periodType = 'pastDays';
      settings.periodPastDays = 30;
    } else if (choice == 'all') {
      settings.periodType = 'all';
    }
  }

  /// The period shown on Home and Insights, from the shared settings.
  /// Both bounds are date-only; a null bound means open-ended (all time).
  ({DateTime? from, DateTime? to}) get periodRange =>
      periodRangeFor(settings);

  /// Period computation for any settings snapshot (also used for previews).
  static ({DateTime? from, DateTime? to}) periodRangeFor(AppSettings st) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (st.periodType) {
      case 'pastDays':
        final n = st.periodPastDays < 1 ? 1 : st.periodPastDays;
        return (from: today.subtract(Duration(days: n - 1)), to: today);
      case 'range':
        return (
          from: _parsePeriodDate(st.periodRangeFrom),
          to: _parsePeriodDate(st.periodRangeTo),
        );
      case 'cycle':
        final anchor = _parsePeriodDate(st.periodCycleStart) ?? today;
        var start = anchor.isAfter(today) ? today : anchor;
        while (true) {
          final next =
              _advancePeriod(start, st.periodCycleVal, st.periodCycleUnit);
          if (next.isAfter(today)) break;
          start = next;
        }
        return (from: start, to: today);
      case 'all':
      default:
        return (from: null, to: null);
    }
  }

  /// Transactions inside the shared period (both bounds inclusive).
  List<AppTransaction> get periodTransactions {
    final range = periodRange;
    if (range.from == null && range.to == null) return transactions;
    return transactions.where((t) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      if (range.from != null && d.isBefore(range.from!)) return false;
      if (range.to != null && d.isAfter(range.to!)) return false;
      return true;
    }).toList();
  }

  Future<void> setPeriod({
    String? type,
    int? cycleVal,
    String? cycleUnit,
    String? cycleStart,
    int? pastDays,
    String? rangeFrom,
    String? rangeTo,
  }) async {
    if (type != null &&
        const {'all', 'cycle', 'pastDays', 'range'}.contains(type)) {
      settings.periodType = type;
    }
    if (cycleVal != null && cycleVal >= 1) settings.periodCycleVal = cycleVal;
    if (cycleUnit != null &&
        const {'weeks', 'months', 'years'}.contains(cycleUnit)) {
      settings.periodCycleUnit = cycleUnit;
    }
    if (cycleStart != null) settings.periodCycleStart = cycleStart;
    if (pastDays != null && pastDays >= 1) settings.periodPastDays = pastDays;
    if (rangeFrom != null) settings.periodRangeFrom = rangeFrom;
    if (rangeTo != null) settings.periodRangeTo = rangeTo;
    notifyListeners();
    await _saveSettings();
  }

  final Set<String> _alertedBudgetPeriods = {};

  // Keys budget alert deduplication off the exact period start date (C7).
  String _budgetPeriodKey(Budget b, [DateTime? referenceDate]) {
    final start = getCurrentPeriodStart(b, referenceDate);
    return '${b.id}_${start.year}_${start.month}_${start.day}';
  }

  Future<void> _checkBudgetAlert(AppTransaction t) async {
    if (!settings.budgetAlertsEnabled) return;
    if (t.type != 'expense' || t.isTransfer || t.isInvestment) return;

    final candidateCatIds = <String>{};
    if (isTransactionSplit(t.id)) {
      for (final s in getSplits(t.id)) {
        candidateCatIds.add(s.categoryId);
        final parentId = categoryById(s.categoryId)?.parentId;
        if (parentId != null && parentId.isNotEmpty) {
          candidateCatIds.add(parentId);
        }
      }
    } else {
      candidateCatIds.add(t.categoryId);
      final parentId = categoryById(t.categoryId)?.parentId;
      if (parentId != null && parentId.isNotEmpty) {
        candidateCatIds.add(parentId);
      }
    }

    for (final catId in candidateCatIds) {
      final b = budgetForCategory(catId);
      if (b == null || !budgetExceeded(b)) continue;
      final pKey = _budgetPeriodKey(b);
      if (_alertedBudgetPeriods.contains(pKey)) continue;
      final cat = categoryById(catId);
      if (cat == null) continue;
      _alertedBudgetPeriods.add(pKey);
      await _budgetNotif.showBudgetExceeded(
        b,
        cat.copyWith(name: categoryDisplayName(cat.id)),
        budgetSpent(b),
        budgetEffectiveAllowance(b),
      );
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _serializeMutation(() async {
      final t = transactions.where((x) => x.id == id).firstOrNull;
      if (t != null) {
        await logActivity(
            'deleted',
            t.isTransfer ? 'transfer' : 'transaction',
            t.id,
            activityLabelForTx(t));
      }
      if (t != null) {
        if (t.transferGroupId != null && t.transferGroupId!.isNotEmpty) {
          final pair = transactions
              .where((tx) => tx.transferGroupId == t.transferGroupId)
              .toList();
          final feeMembers = transactions
              .where((tx) =>
                  tx.feeGroupId != null && tx.feeGroupId == t.transferGroupId)
              .toList();
          final allMembers = [...pair, ...feeMembers];
          for (final member in allMembers) {
            final memberAcc = getAccountSplits(member.id);
            if (memberAcc.isNotEmpty) {
              // Balance movement lives in the account-split rows.
              await _applyAccountSplits(member, memberAcc, reverse: true);
              await DBHelper.applyDeleteTransactionWithBalance(
                  member.id, balanceAccountIdFor(member.accountId), 0);
            } else {
              final delta = _txDelta(member, reverse: true);
              final balAccId = balanceAccountIdFor(member.accountId);
              await DBHelper.applyDeleteTransactionWithBalance(
                  member.id, balAccId, delta);
              _patchAccountBalance(balAccId, delta);
            }
            _splitsByTxId.remove(member.id);
          }
          accountSplits = await DBHelper.getAllAccountSplits();
          _rebuildAccountSplitsCache();
          final pairIds = allMembers.map((m) => m.id).toSet();
          splits = splits.where((s) => !pairIds.contains(s.transactionId)).toList();
          transactions = transactions
              .where((tx) => !pairIds.contains(tx.id))
              .toList();
          notifyListeners();
          updateHomeWidgets();
          recordNetWorthSnapshot();
          return;
        }

        final accSplits = getAccountSplits(t.id);
        if (accSplits.isNotEmpty) {
          // Balance movement lives in the split rows: reverse those and
          // delete the transaction with no delta on its main account.
          await _applyAccountSplits(t, accSplits, reverse: true);
          this.accountSplits = await DBHelper.getAllAccountSplits();
          _rebuildAccountSplitsCache();
          await DBHelper.applyDeleteTransactionWithBalance(
              t.id, balanceAccountIdFor(t.accountId), 0);
        } else {
          final delta = _txDelta(t, reverse: true);
          final balAccId = balanceAccountIdFor(t.accountId);
          await DBHelper.applyDeleteTransactionWithBalance(
              t.id, balAccId, delta);
          _patchAccountBalance(balAccId, delta);
        }

        // Cascade: the charges linked to this transaction go too - its extra
        // fee and the advance fees paid with it.
        final feeTxs = transactions
            .where((tx) =>
                tx.feeGroupId == xfeeGroupIdFor(t.id) ||
                tx.feeGroupId == xadvanceGroupIdFor(t.id))
            .toList();
        for (final feeTx in feeTxs) {
          final feeBalId = balanceAccountIdFor(feeTx.accountId);
          final feeReverse = _txDelta(feeTx, reverse: true);
          await DBHelper.applyDeleteTransactionWithBalance(
              feeTx.id, feeBalId, feeReverse);
          _patchAccountBalance(feeBalId, feeReverse);
          _splitsByTxId.remove(feeTx.id);
          transactions =
              transactions.where((x) => x.id != feeTx.id).toList();
        }

        // A bill's other people go with the bill: the inflow it wrote is
        // reversed and dropped, and a receivable it wrote is removed, because
        // the bill that justified it is gone.
        final lines = billSharesFor(id);
        for (final line in lines) {
          final inflowId = line.settledTransactionId;
          if (inflowId != null && inflowId.isNotEmpty) {
            final inflow =
                transactions.where((x) => x.id == inflowId).firstOrNull;
            if (inflow != null) {
              final balId = balanceAccountIdFor(inflow.accountId);
              final rev = _txDelta(inflow, reverse: true);
              await DBHelper.applyDeleteTransactionWithBalance(
                  inflowId, balId, rev);
              _patchAccountBalance(balId, rev);
              transactions =
                  transactions.where((x) => x.id != inflowId).toList();
            }
          }
          final lendedId = line.lendedId;
          if (lendedId != null && lendedId.isNotEmpty) {
            await DBHelper.deleteLended(lendedId);
          }
        }
        if (lines.isNotEmpty) {
          await DBHelper.deleteBillSharesFor(id);
          billShares =
              billShares.where((s) => s.transactionId != id).toList();
          lended = await DBHelper.getLended();
        }
      } else {
        await DBHelper.deleteTransaction(id);
      }

      // Two-way sync: dropping a transaction that paid a Gam3ya
      // contribution also drops the payment record.
      final droppedGam3ya =
          await DBHelper.deleteGam3yaPaymentsByTransaction(id);
      if (droppedGam3ya.isNotEmpty) {
        gam3yaPayments = await DBHelper.getGam3yaPayments();
        // Deleting a payout log puts the circle back to "payout pending".
        for (final r in droppedGam3ya.where((r) => r.monthIndex < 0)) {
          final g = gam3yas.where((x) => x.id == r.gam3yaId).firstOrNull;
          if (g != null && g.payoutReceived) {
            await DBHelper.updateGam3ya(g.copyWith(payoutReceived: false));
            gam3yas = await DBHelper.getGam3yas();
          }
        }
      }
      splits = splits.where((s) => s.transactionId != id).toList();
      _splitsByTxId.remove(id);
      transactions = transactions.where((tx) => tx.id != id).toList();
      // A hand edit's record row named this entry, so the row went with it in
      // the same transaction: drop it here too rather than leave the page
      // listing an edit whose entry is gone.
      if (balanceEdits.any((e) => e.transactionId == id)) {
        balanceEdits = await DBHelper.getBalanceEdits();
      }
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<AppTransaction?> addTransfer({
    required String fromId,
    required String toId,
    required double fromAmount,
    double? toAmount,
    String note = '',
    String? title,
    DateTime? date,
    double feeAmount = 0,
    String? feeAccountId,
  }) async {
    if (fromId == toId || fromAmount <= 0) return null;
    return await _serializeMutation<AppTransaction?>(() async {
      final effFromId = balanceAccountIdFor(fromId);
      final effToId = balanceAccountIdFor(toId);
      if (effFromId == effToId) return null;

      final fromAcc = accountById(effFromId);
      final toAcc   = accountById(effToId);
      final fromCurrency = fromAcc?.currency ?? settings.currency;
      final toCurrency   = toAcc?.currency   ?? settings.currency;

      final double creditAmount;
      if (toAmount != null && toAmount > 0) {
        creditAmount = toAmount;
      } else if (fromCurrency == toCurrency) {
        creditAmount = fromAmount;
      } else {
        if (exchangeRates.isEmpty) {
          throw const RatesUnavailableException();
        }
        final converted = convertBetween(fromAmount, fromCurrency, toCurrency);
        if (converted == null) {
          throw const RatesUnavailableException();
        }
        creditAmount = converted;
      }

      final txDate = date ?? DateTime.now();
      const catId = 'sys_transfer';
      final transferGroupId = newId();
      final cleanTitle = title?.trim() ?? '';
      final outDesc = cleanTitle.isNotEmpty
          ? '$cleanTitle (Transfer out)'
          : 'Transfer out';
      final inDesc = cleanTitle.isNotEmpty
          ? '$cleanTitle (Transfer in)'
          : 'Transfer in';

      final debit = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: fromAmount,
        description: outDesc,
        accountId: effFromId,
        paidViaAccountId: effFromId != fromId ? fromId : null,
        categoryId: catId,
        date: txDate,
        note: note,
        currency: fromCurrency,
        transferGroupId: transferGroupId,
      );
      final credit = AppTransaction(
        id: newId(),
        type: 'income',
        amount: creditAmount,
        description: inDesc,
        accountId: effToId,
        paidViaAccountId: effToId != toId ? toId : null,
        categoryId: catId,
        date: txDate,
        note: note,
        currency: toCurrency,
        transferGroupId: transferGroupId,
      );

      // Build the fee row up front so legs + fee land in one atomic write.
      AppTransaction? feeTx;
      String? feeBalId;
      if (feeAmount > 0) {
        feeBalId = balanceAccountIdFor(feeAccountId ?? fromId);
        final feeAcc = accountById(feeBalId);
        feeTx = AppTransaction(
          id: newId(),
          type: 'expense',
          amount: feeAmount,
          description: '',
          accountId: feeBalId,
          categoryId: 'sys_transfer_fee',
          date: txDate,
          note: note,
          currency: feeAcc?.currency ?? settings.currency,
          feeGroupId: transferGroupId,
        );
      }

      await DBHelper.transaction(() async {
        await DBHelper.applyTransferWithBalances(
          debit,
          credit,
          -fromAmount,
          creditAmount,
        );
        if (feeTx != null) {
          await DBHelper.applyTransactionWithBalance(feeTx, -feeAmount);
        }
      });

      _patchAccountBalance(effFromId, -fromAmount);
      _patchAccountBalance(effToId, creditAmount);
      _insertTransactionInMemory(debit);
      _insertTransactionInMemory(credit);
      if (feeTx != null) {
        _patchAccountBalance(feeBalId!, -feeAmount);
        _insertTransactionInMemory(feeTx);
      }

      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
      return debit;
    });
  }

  // ── Presets ───────────────────────────────────────────────────────────
  Future<void> addPreset(TransactionPreset p) async {
    await _serializeMutation(() async {
      await DBHelper.insertPreset(p);
      await logActivity('added', 'preset', p.id, p.title);
      presets = await DBHelper.getPresets();
      notifyListeners();
    });
  }

  Future<void> updatePreset(TransactionPreset p) async {
    await _serializeMutation(() async {
      await DBHelper.updatePreset(p);
      await logActivity('edited', 'preset', p.id, p.title);
      presets = await DBHelper.getPresets();
      notifyListeners();
    });
  }

  Future<void> deletePreset(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deletePreset(id);
      await logActivity('deleted', 'preset', id,
          presets.firstWhereOrNull((x) => x.id == id)?.title ?? '');
      presets = presets.where((p) => p.id != id).toList();
      notifyListeners();
    });
  }

  /// 1-Tap Log a Transaction or Transfer from a Preset for the current time.
  Future<AppTransaction> logPreset(TransactionPreset preset) async {
    if (preset.isTransfer) {
      if (preset.toAccountId == null || preset.toAccountId!.isEmpty) {
        throw const FormatException('Transfer preset has no destination account.');
      }
      final debit = await addTransfer(
        fromId: preset.accountId,
        toId: preset.toAccountId!,
        fromAmount: preset.amount,
        toAmount: preset.toAmount,
        note: preset.note,
        title: preset.title,
      );
      if (debit == null) {
        throw const FormatException('Invalid transfer preset accounts or amount.');
      }
      await touchPresetUsage(preset);
      return debit;
    }

    final acc = accountById(preset.accountId);
    final accCurrency = acc?.currency ?? settings.currency;
    final storeCurrency = preset.currency == accCurrency ? '' : preset.currency;

    final tx = AppTransaction(
      id: newId(),
      type: preset.type,
      amount: preset.amount,
      description: preset.title,
      accountId: preset.accountId,
      categoryId: preset.categoryId,
      date: DateTime.now(),
      note: preset.note,
      currency: storeCurrency,
    );

    await addTransaction(tx);
    await touchPresetUsage(preset);
    return tx;
  }

  /// A template built from an entry he is already looking at: everything the
  /// entry holds, at the amount he paid, so the next one is one tap.
  Future<TransactionPreset> addPresetFromTransaction(AppTransaction t) async {
    final acc = accountById(t.accountId);
    final cat = categoryById(t.categoryId);
    final preset = TransactionPreset(
      id: newId(),
      title: t.description,
      type: t.type,
      amount: t.amount,
      accountId: t.accountId,
      categoryId: t.categoryId,
      currency: t.currency.isNotEmpty
          ? t.currency
          : (acc?.currency ?? settings.currency),
      note: t.note,
      colorValue: cat?.colorValue ?? 0xFF2196F3,
      orderIndex: presets.length,
    );
    await addPreset(preset);
    return preset;
  }

  /// Writes the order the person dragged into and keeps it across restarts.
  Future<void> reorderPresets(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= presets.length) return;
    final list = List<TransactionPreset>.from(presets);
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex.clamp(0, list.length), moved);
    for (var i = 0; i < list.length; i++) {
      list[i].orderIndex = i;
      await DBHelper.updatePreset(list[i]);
    }
    presets = list;
    notifyListeners();
  }

  /// A copy of a template, placed last, so a near-identical one does not have
  /// to be typed again.
  Future<TransactionPreset> duplicatePreset(TransactionPreset p) async {
    final copy = TransactionPreset(
      id: newId(),
      title: p.title,
      type: p.type,
      amount: p.amount,
      accountId: p.accountId,
      categoryId: p.categoryId,
      currency: p.currency,
      note: p.note,
      colorValue: p.colorValue,
      iconCodePoint: p.iconCodePoint,
      orderIndex: presets.length,
      toAccountId: p.toAccountId,
      toAmount: p.toAmount,
      amountMode: p.amountMode,
    );
    await addPreset(copy);
    return copy;
  }

  /// Creates one starter template. Nothing is seeded on its own: this runs
  /// only when a starter is tapped on the empty state, and it asks for the
  /// amount each time because a starter cannot know what he pays.
  Future<TransactionPreset?> addStarterPreset({
    required String title,
    required List<String> nameHints,
    required int colorValue,
  }) async {
    final account = spendableAccounts.isNotEmpty
        ? spendableAccounts.first
        : (accounts.isNotEmpty ? accounts.first : null);
    if (account == null) return null;
    final expenses =
        userCategories.where((c) => c.type == 'expense' && !c.isSubcategory).toList();
    AppCategory? picked;
    for (final hint in nameHints) {
      final needle = hint.toLowerCase();
      picked = expenses
          .where((c) =>
              c.name.toLowerCase().contains(needle) ||
              c.nameAr.contains(hint))
          .firstOrNull;
      if (picked != null) break;
    }
    picked ??= expenses.isNotEmpty ? expenses.first : null;
    final preset = TransactionPreset(
      id: newId(),
      title: title,
      type: 'expense',
      amount: 0,
      accountId: account.id,
      categoryId: picked?.id ?? '',
      currency: account.currency,
      colorValue: picked?.colorValue ?? colorValue,
      orderIndex: presets.length,
      amountMode: 'ask',
    );
    await addPreset(preset);
    return preset;
  }

  /// Records that a template was used. Only the manager row reads it; the
  /// ordering on Home is his, so this never moves a chip.
  Future<void> touchPresetUsage(TransactionPreset preset) async {
    final touched = preset.copyWith(lastUsedAt: DateTime.now());
    await DBHelper.updatePreset(touched);
    final i = presets.indexWhere((p) => p.id == preset.id);
    if (i >= 0) {
      presets[i] = touched;
      notifyListeners();
    }
  }

  // ── Splits ────────────────────────────────────────────────────────────
  void _rebuildSplitsCache() {
    _splitsByTxId = {};
    for (final s in splits) {
      _splitsByTxId.putIfAbsent(s.transactionId, () => []).add(s);
    }
  }

  bool isTransactionSplit(String txId) =>
      _splitsByTxId.containsKey(txId) && _splitsByTxId[txId]!.isNotEmpty;

  List<TransactionSplit> getSplits(String txId) =>
      _splitsByTxId[txId] ?? const [];

  Future<List<TransactionSplit>> getSplitsForTransaction(String transactionId) =>
      DBHelper.getSplitsForTransaction(transactionId);

  // ── Account splits (pay one transaction from several accounts) ──────
  void _rebuildAccountSplitsCache() {
    _accountSplitsByTxId = {};
    for (final s in accountSplits) {
      _accountSplitsByTxId.putIfAbsent(s.transactionId, () => []).add(s);
    }
  }

  bool isAccountSplit(String txId) =>
      _accountSplitsByTxId.containsKey(txId) &&
      _accountSplitsByTxId[txId]!.isNotEmpty;

  List<AccountSplit> getAccountSplits(String txId) =>
      _accountSplitsByTxId[txId] ?? const [];

  Future<List<AccountSplit>> getAccountSplitsForTransaction(
          String transactionId) =>
      DBHelper.getAccountSplitsForTransaction(transactionId);

  /// Balance delta of one account-split part, converted into that part's
  /// account currency.
  double _splitDelta(AppTransaction t, AccountSplit split,
      {bool reverse = false}) {
    final balAccId = balanceAccountIdFor(split.accountId);
    final balAcc = accountById(balAccId);
    final accCurrency = balAcc?.currency ?? settings.currency;
    final effTxCurrency = txCurrency(t);

    double amount = split.amount;
    if (effTxCurrency != accCurrency) {
      if (exchangeRates.isEmpty) throw const RatesUnavailableException();
      final converted = _erService.convert(
          amount, effTxCurrency, accCurrency, exchangeRates);
      if (converted == null) throw const RatesUnavailableException();
      amount = converted;
    }
    final sign = t.type == 'income' ? 1.0 : -1.0;
    return (reverse ? -sign : sign) * amount;
  }

  /// Balance movement of every part, computed before anything is written.
  /// Throws (for example [RatesUnavailableException]) without side effects.
  List<double> _splitDeltasOrThrow(AppTransaction t, List<AccountSplit> parts,
          {bool reverse = false}) =>
      [for (final part in parts) _splitDelta(t, part, reverse: reverse)];

  /// Applies the balance movement of [t] across [parts] (each part to its
  /// own account) and persists the split rows. Used when a transaction is
  /// paid from several accounts instead of its main account in full.
  Future<void> _applyAccountSplits(
      AppTransaction t, List<AccountSplit> parts,
      {bool reverse = false}) async {
    final deltas = _splitDeltasOrThrow(t, parts, reverse: reverse);
    for (var i = 0; i < parts.length; i++) {
      final balAccId = balanceAccountIdFor(parts[i].accountId);
      await DBHelper.applyBalanceDelta(balAccId, deltas[i]);
      _patchAccountBalance(balAccId, deltas[i]);
    }
    if (!reverse) {
      await DBHelper.saveTransactionAccountSplits(t.id, parts);
    } else {
      await DBHelper.deleteAccountSplitsForTransaction(t.id);
    }
  }

  /// Builds the expense transaction recording an extra fee paid on top of
  /// [parent]'s total. Linked via [parent]'s xfee group so it is deleted
  /// and restored together with the parent.
  /// Refuses a fee charged from an account whose currency differs from the
  /// entry's. Called before the mutation opens, so nothing is written.
  void _assertFeeCurrency(AppTransaction parent, String feeAccountId) {
    // The same chain txCurrency uses, on both sides: an account row with a
    // blank currency falls back to the app's, so the comparison is never
    // between a currency and an empty string.
    final parentCurrency = txCurrency(parent);
    final feeCurrency = _accountCurrency(feeAccountId);
    if (parentCurrency != feeCurrency) {
      throw const FeeCurrencyMismatchException();
    }
  }

  /// An account's currency, never blank.
  String _accountCurrency(String accountId) {
    final code = accountById(balanceAccountIdFor(accountId))?.currency ?? '';
    return code.isNotEmpty ? code : settings.currency;
  }

  AppTransaction _buildFeeTx({
    required AppTransaction parent,
    required double feeAmount,
    required String feeAccountId,
    String? groupId,
  }) {
    // The backstop: every fee row is built here, so no caller can slip a
    // foreign-currency charge past the check at the head of the public
    // methods.
    _assertFeeCurrency(parent, feeAccountId);
    final feeBalId = balanceAccountIdFor(feeAccountId);
    return AppTransaction(
      id: newId(),
      type: 'expense',
      amount: feeAmount,
      description: '',
      accountId: feeBalId,
      categoryId: 'sys_transfer_fee',
      date: parent.date,
      note: parent.note,
      // The same chain the guard used, so the stored row and the comparison
      // agree by construction: a blank account currency stores the app's.
      currency: _accountCurrency(feeAccountId),
      feeGroupId: groupId ?? xfeeGroupIdFor(parent.id),
    );
  }

  /// Group id linking a transaction to its extra-fee expense transaction.
  static String xfeeGroupIdFor(String transactionId) => 'xfee:$transactionId';

  /// Group id linking a transaction to the advance fees paid with it. Its own
  /// kind, not a second entry in the extra-fee list: the two charges are
  /// different things and each is found by its own link.
  static String xadvanceGroupIdFor(String transactionId) =>
      'xadvance:$transactionId';


  Future<void> saveTransactionSplits(
      String transactionId, List<TransactionSplit> newSplits) async {
    await _serializeMutation(() async {
      await DBHelper.saveTransactionSplits(transactionId, newSplits);
      splits = await DBHelper.getAllSplits();
      _rebuildSplitsCache();
      notifyListeners();
    });
  }

  // ── Recurring ─────────────────────────────────────────────────────────
  Future<void> addRecurring(RecurringPayment r) async {
    await _serializeMutation(() async {
      await DBHelper.insertRecurring(r);
      await logActivity('added', 'recurring', r.id, r.name);
      recurring = await DBHelper.getRecurring();
      notifyListeners();
      if (r.reminderEnabled) {
        await _notif.scheduleReminder(r, settings.currency);
      }
      if (r.autoPayEnabled) {
        await checkAndProcessAutoPay();
      }
    });
  }

  Future<void> updateRecurring(RecurringPayment r) async {
    await _serializeMutation(() async {
      await _notif.cancelReminder(r.id);
      await DBHelper.updateRecurring(r);
      await logActivity('edited', 'recurring', r.id, r.name);
      recurring = await DBHelper.getRecurring();
      notifyListeners();
      if (r.reminderEnabled) {
        await _notif.scheduleReminder(r, settings.currency);
      }
      if (r.autoPayEnabled) {
        await checkAndProcessAutoPay();
      }
    });
  }

  /// Transactions this plan already posted: its paid occurrences plus an
  /// instalment down payment tagged with the plan id.
  Future<List<AppTransaction>> postedTransactionsFor(RecurringPayment r) async {
    final out = <String, AppTransaction>{};
    final history = await DBHelper.getRecurringHistory(r.id);
    for (final h in history) {
      if (h.action != 'paid') continue;
      final t = _findRecurringTx(r, h);
      if (t != null) out[t.id] = t;
    }
    for (final t in transactions) {
      if (t.note.contains('[instalment:${r.id}]')) out[t.id] = t;
    }
    return out.values.toList();
  }

  /// Deletes the plan AND the payments it already posted, so the card balance
  /// goes back to what it was before the plan existed. Returns how many
  /// transactions were removed.
  Future<int> deleteRecurringWithPayments(String id) async {
    final r = recurring.where((x) => x.id == id).firstOrNull;
    if (r == null) return 0;
    final posted = await postedTransactionsFor(r);
    for (final t in posted) {
      await deleteTransaction(t.id);
    }
    await deleteRecurring(id);
    return posted.length;
  }

  Future<void> deleteRecurring(String id) async {
    await _serializeMutation(() async {
      await _notif.cancelReminder(id);
      await DBHelper.deleteRecurring(id);
      await logActivity('deleted', 'recurring', id,
          recurring.firstWhereOrNull((x) => x.id == id)?.name ?? '');
      await DBHelper.deleteRecurringHistoryFor(id);
      _historyCache.remove(id);
      recurring = await DBHelper.getRecurring();
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      notifyListeners();
    });
  }

  Future<void> markRecurringPaid(RecurringPayment r0,
      {DateTime? occurrenceDate,
      DateTime? paidAt,
      double? amount,
      String? accountId,
      bool noTransaction = false,
      double feeAmount = 0,
      String? feeAccountId}) async {
    // A payment that posts nothing has no account to charge a fee to, and a
    // fee accepted there would be a fee that silently vanished.
    if (noTransaction && feeAmount > 0) {
      throw const FeeWithoutTransactionException();
    }
    // A variable-amount item (amount 0) is paid with the amount confirmed now.
    final r = (amount != null && amount > 0 && amount != r0.amount)
        ? r0.copyWith(amount: amount)
        : r0;
    if (r.amount <= 0) return;
    await _serializeMutation(() async {
      final effectiveDate = occurrenceDate ?? r.nextDate;
      // Idempotency guard (B10): skip if this cycle date was already paid (e.g. by auto-pay)
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      if (await processor.hasHistoryForDate(r.id, effectiveDate, action: 'paid')) {
        return;
      }

      final txDate = paidAt ?? occurrenceDate ?? DateTime.now();
      if (noTransaction) {
        // Plan-side only: nothing posted, no account balance changes.
      } else if (r.isTransfer) {
        if (r.toAccountId == null || r.toAccountId!.isEmpty) return;
        await addTransfer(
          fromId: r.accountId,
          toId: r.toAccountId!,
          fromAmount: r.amount,
          toAmount: r.toAmount,
          note: r.notes,
          title: r.name,
          date: txDate,
          // A transfer owns its fee, the same as one typed on the add screen.
          feeAmount: feeAmount,
          feeAccountId: feeAccountId,
        );
      } else {
        final t = AppTransaction(
          id: newId(),
          type: r.paymentType,
          amount: r.amount,
          description: r.name,
          recurringId: r.id,
          accountId: accountId ?? r.accountId,
          categoryId: categories.any((c) => c.id == r.categoryId)
              ? r.categoryId
              : autoCategoryFor(
                  source: r.recurringType == 'installment' ? 'instalment' : null,
                  title: r.name,
                  type: r.paymentType),
          date: txDate,
        );
        // The fee is a line inside this payment, not a transaction of its own.
        await addTransaction(t,
            feeAmount: feeAmount, feeAccountId: feeAccountId);
      }
      await _recordHistory(r, 'paid', date: paidAt ?? effectiveDate);

      // Keep the stored amount (0 stays "variable"); only this payment used
      // the confirmed amount.
      final updated = r0.copyWith(
        nextDate: r0.calcNextDate(),
        paidPayments: r0.paidPayments + 1,
      );
      await DBHelper.updateRecurring(updated);
      final idx = recurring.indexWhere((item) => item.id == r0.id);
      if (idx != -1) {
        final nextRec = List<RecurringPayment>.from(recurring);
        nextRec[idx] = updated;
        recurring = nextRec;
      }
      notifyListeners();
      await _notif.cancelReminder(r0.id);
      await _notif.scheduleReminder(updated, settings.currency);
    });
  }

  Future<void> skipNextRecurring(RecurringPayment r, {DateTime? at}) async {
    await _serializeMutation(() async {
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      if (await processor.hasHistoryForDate(r.id, r.nextDate)) {
        return;
      }
      await _recordHistory(r, 'skipped', date: at ?? r.nextDate);

      final updated = r.copyWith(
        nextDate: r.calcNextDate(),
        paidPayments: r.paidPayments + 1,
      );
      await DBHelper.updateRecurring(updated);
      final idx = recurring.indexWhere((item) => item.id == r.id);
      if (idx != -1) {
        final nextRec = List<RecurringPayment>.from(recurring);
        nextRec[idx] = updated;
        recurring = nextRec;
      }
      notifyListeners();
      await _notif.cancelReminder(r.id);
      await _notif.scheduleReminder(updated, settings.currency);
    });
  }

  /// Automatically marks any recurring items paid if they are due today or overdue
  /// and have auto-pay enabled using the shared RecurringPaymentProcessor.
  /// [refreshFromDb] is used when the app returns to the foreground: the
  /// background worker may have posted payments while this isolate was asleep,
  /// so the in-memory lists are re-read and only published if they differ.
  Future<void> checkAndProcessAutoPay({bool refreshFromDb = false}) async {
    await _serializeMutation(() async {
      final processor = RecurringPaymentProcessor(AppDatabase.instance);
      final processed = await processor.processDuePayments(
        defaultCurrency: settings.currency,
      );
      if (processed.isEmpty && refreshFromDb) {
        String sig() =>
            '${transactions.length}|${recurring.length}|${accounts.map((a) => a.balance).join(',')}';
        final before = sig();
        transactions = await DBHelper.getTransactions();
        accounts = await DBHelper.getAccounts();
        recurring = await DBHelper.getRecurring();
        if (sig() != before) {
          _historyCache.clear();
          recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
          notifyListeners();
          recordNetWorthSnapshot();
        }
      }
      if (processed.isNotEmpty) {
        transactions = await DBHelper.getTransactions();
        accounts = await DBHelper.getAccounts();
        recurring = await DBHelper.getRecurring();
        _historyCache.clear();
        recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
        for (final id in processed) {
          final updatedRec = recurring.where((r) => r.id == id).firstOrNull;
          if (updatedRec != null && updatedRec.reminderEnabled) {
            try {
              await _notif.cancelReminder(updatedRec.id);
              await _notif.scheduleReminder(
                updatedRec,
                accountById(updatedRec.accountId)?.currency ?? settings.currency,
              );
            } catch (_) {}
          }
        }
        notifyListeners();
        recordNetWorthSnapshot();
      }
    });
  }

  // ── Recurring History ─────────────────────────────────────────────────

  Future<void> _recordHistory(RecurringPayment r, String action,
      {DateTime? date}) async {
    final acct = accountById(r.accountId);
    final entry = RecurringHistoryEntry(
      id: newId(),
      recurringId: r.id,
      action: action,
      date: date ?? DateTime.now(),
      amount: r.amount,
      currency: acct?.currency ?? settings.currency,
    );
    await DBHelper.insertRecurringHistory(entry);
    _historyCache.remove(r.id); // invalidate cache for this payment
    recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
    await _refreshSkippedCounts();
  }

  /// Records cycle #1 of a recurring payment created from an already
  /// logged transaction, so the first payment appears in its history.
  Future<void> recordInitialRecurringHistory(
          RecurringPayment r, DateTime date) =>
      _recordHistory(r, 'paid', date: date);

  /// Loads history for [recurringId] from DB, caching in memory.
  /// Returns immediately if already cached.
  Future<List<RecurringHistoryEntry>> getHistoryFor(String recurringId) async {
    if (_historyCache.containsKey(recurringId)) {
      return _historyCache[recurringId]!;
    }
    final entries = await DBHelper.getRecurringHistory(recurringId);
    _historyCache[recurringId] = entries;
    return entries;
  }

  /// The expense/income a 'paid' history entry recorded, if it can be found.
  AppTransaction? _findRecurringTx(
      RecurringPayment r, RecurringHistoryEntry e) {
    if (r.isTransfer) return null;
    AppTransaction? best;
    Duration? bestGap;
    for (final t in transactions) {
      if (t.recurringId != r.id) continue;
      if (t.accountId != r.accountId || t.type != r.paymentType) continue;
      if ((t.amount - e.amount).abs() > 0.005) continue;
      final gap = t.date.difference(e.date).abs();
      if (gap > const Duration(days: 45)) continue;
      if (bestGap == null || gap < bestGap) {
        best = t;
        bestGap = gap;
      }
    }
    return best;
  }

  /// Switches a history entry between paid and skipped and/or moves its
  /// date. Paid to skipped removes the recorded expense; skipped to paid
  /// records it on the entry's date.
  Future<void> editRecurringHistory(RecurringHistoryEntry e,
      {required bool paid,
      required DateTime date,
      double feeAmount = 0,
      String? feeAccountId}) async {
    await _serializeMutation(() async {
      final r = recurring.where((x) => x.id == e.recurringId).firstOrNull;
      if (r == null) return;
      final wasPaid = e.action == 'paid';
      if (wasPaid && !paid) {
        final t = _findRecurringTx(r, e);
        if (t != null) await deleteTransaction(t.id);
      } else if (!wasPaid && paid && !r.isTransfer) {
        await addTransaction(AppTransaction(
          id: newId(),
          type: r.paymentType,
          amount: e.amount,
          description: r.name,
          recurringId: r.id,
          accountId: r.accountId,
          categoryId: categories.any((c) => c.id == r.categoryId)
              ? r.categoryId
              : autoCategoryFor(
                  source: r.recurringType == 'installment' ? 'instalment' : null,
                  title: r.name,
                  type: r.paymentType),
          date: date,
        ), feeAmount: feeAmount, feeAccountId: feeAccountId);
      }
      await DBHelper.updateRecurringHistoryEntry(
          e.id, paid ? 'paid' : 'skipped', date);
      _historyCache.remove(e.recurringId);
      await _refreshSkippedCounts();
      notifyListeners();
    });
  }

  /// Deletes a history entry and puts that cycle back under Upcoming.
  Future<void> deleteRecurringHistoryEntry(RecurringHistoryEntry e,
      {bool removeTransaction = true}) async {
    await _serializeMutation(() async {
      final r = recurring.where((x) => x.id == e.recurringId).firstOrNull;
      if (r == null) return;
      if (e.action == 'paid' && removeTransaction) {
        final t = _findRecurringTx(r, e);
        if (t != null) await deleteTransaction(t.id);
      }
      await DBHelper.deleteRecurringHistoryEntry(e.id);
      final newPaid = (r.paidPayments - 1).clamp(0, r.paidPayments);
      var next = r.startDate;
      for (var i = 0; i < newPaid; i++) {
        next = r.advanceDateFrom(next);
      }
      final updated = r.copyWith(nextDate: next, paidPayments: newPaid);
      await DBHelper.updateRecurring(updated);
      recurring = await DBHelper.getRecurring();
      _historyCache.remove(e.recurringId);
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      await _refreshSkippedCounts();
      notifyListeners();
      try {
        await _notif.cancelReminder(r.id);
        await _notif.scheduleReminder(updated, settings.currency);
      } catch (_) {}
    });
  }

  // ── Wishlist ──────────────────────────────────────────────────────────
  Future<void> addWishlist(WishlistItem w) async {
    await _serializeMutation(() async {
      await DBHelper.insertWishlist(w);
      await logActivity('added', 'wishlist', w.id, w.name);
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> updateWishlist(WishlistItem w) async {
    await _serializeMutation(() async {
      await DBHelper.updateWishlist(w);
      await logActivity('edited', 'wishlist', w.id, w.name);
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> deleteWishlist(String id) async {
    await _serializeMutation(() async {
      for (final g in savingsGoals.where((g) => g.wishlistItemId == id)) {
        await DBHelper.updateSavingsGoal(g.copyWith(clearWishlistItemId: true));
      }
      savingsGoals = await DBHelper.getSavingsGoals();
      await DBHelper.deleteWishlist(id);
      await logActivity('deleted', 'wishlist', id,
          wishlist.firstWhereOrNull((x) => x.id == id)?.name ?? '');
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  SavingsGoal? goalForWishlist(WishlistItem item) {
    if (item.goalId == null) return null;
    return savingsGoals.where((g) => g.id == item.goalId).firstOrNull;
  }

  WishlistItem? wishlistForGoal(SavingsGoal goal) {
    if (goal.wishlistItemId == null) return null;
    return wishlist.where((w) => w.id == goal.wishlistItemId).firstOrNull;
  }

  Future<void> createGoalForWishlist(WishlistItem item, SavingsGoal goal) async {
    await _serializeMutation(() async {
      final updatedGoal = goal.copyWith(wishlistItemId: item.id);
      final updatedItem = item.copyWith(goalId: goal.id);
      await DBHelper.insertSavingsGoal(updatedGoal);
      await DBHelper.updateWishlist(updatedItem);
      savingsGoals = await DBHelper.getSavingsGoals();
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> unlinkWishlistAndGoal({
    required String wishlistItemId,
    required String goalId,
  }) async {
    await _serializeMutation(() async {
      final item = wishlist.where((w) => w.id == wishlistItemId).firstOrNull;
      if (item != null) {
        await DBHelper.updateWishlist(item.copyWith(clearGoalId: true));
      }
      final goal = savingsGoals.where((g) => g.id == goalId).firstOrNull;
      if (goal != null) {
        await DBHelper.updateSavingsGoal(
            goal.copyWith(clearWishlistItemId: true));
      }
      savingsGoals = await DBHelper.getSavingsGoals();
      wishlist = await DBHelper.getWishlist();
      notifyListeners();
    });
  }

  Future<void> purchaseWishlistItem({
    required WishlistItem item,
    String? accountId,
    String? categoryId,
    double? amount,
    String? note,
  }) async {
    await _serializeMutation(() async {
      if (accountId != null) {
        final txAmount = amount ?? item.targetPrice;
        final defaultCat =
            categories.where((c) => c.type == 'expense').firstOrNull?.id ?? '';
        final tx = AppTransaction(
          id: newId(),
          type: 'expense',
          amount: txAmount,
          description: item.name,
          accountId: accountId,
          categoryId: (categoryId != null && categoryId.isNotEmpty)
              ? categoryId
              : defaultCat,
          date: DateTime.now(),
          note: note ?? (item.notes.isNotEmpty ? item.notes : ''),
        );
        await addTransaction(tx);
      }

      final updatedItem = item.copyWith(isPurchased: true);
      await updateWishlist(updatedItem);

      if (item.goalId != null) {
        final goal = savingsGoals.where((g) => g.id == item.goalId).firstOrNull;
        if (goal != null && !goal.isCompleted) {
          final completedGoal = goal.copyWith(
            isCompleted: true,
            completedAt: DateTime.now(),
          );
          await updateSavingsGoal(completedGoal);
        }
      }
    });
  }

  // ── Lended People (per-person ledger "accounts") ────────────────────────
  Future<void> addLendedPerson(LendedPerson p) async {
    await _serializeMutation(() async {
      await DBHelper.insertLendedPerson(p);
      await logActivity('added', 'person', p.id, p.name);
      lendedPeople = await DBHelper.getLendedPeople();
      notifyListeners();
    });
  }

  Future<void> updateLendedPerson(LendedPerson p) async {
    await _serializeMutation(() async {
      await DBHelper.updateLendedPerson(p);
      await logActivity('edited', 'person', p.id, p.name);
      lendedPeople = await DBHelper.getLendedPeople();
      notifyListeners();
    });
  }

  /// Deletes a person along with every lended-money entry that belongs to
  /// them, cancelling any pending reminders first, and reversing unsettled balances.
  Future<void> deleteLendedPerson(String id) async {
    await _serializeMutation(() async {
      for (final l in lended.where((l) => l.personId == id)) {
        await _lendedNotif.cancelLendedReminder(l.id);
        // The entry is reversed exactly the way deleting it on its own is:
        // every account its history touched, not only the one it was opened
        // from, so payments redirected elsewhere are pulled back too.
        for (final e in _lendedDeletionDeltas(l).entries) {
          await DBHelper.applyBalanceDelta(e.key, e.value);
        }
        await DBHelper.deleteLendedPaymentsFor(l.id);
      }
      await DBHelper.deleteLendedForPerson(id);
      await logActivity('deleted', 'person', id,
          personById(id)?.name ?? '');
      await DBHelper.deleteLendedPerson(id);
      lended         = await DBHelper.getLended();
      lendedPayments = await DBHelper.getLendedPayments();
      lendedPeople   = await DBHelper.getLendedPeople();
      accounts       = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  /// The lines on one bill: who else was in it and what became of their part.
  List<BillShare> billSharesFor(String transactionId) =>
      billShares.where((s) => s.transactionId == transactionId).toList();

  /// What the bill actually cost him once everyone else's part is counted:
  /// the bill less the parts already in his hand and the parts still owed.
  double ownShareOf(AppTransaction t) {
    final lines = billSharesFor(t.id);
    if (lines.isEmpty) return t.amount;
    final others = lines.fold<double>(0, (sum, s) => sum + s.amount);
    final own = t.amount - others;
    return own < 0 ? 0 : own;
  }

  /// All ledger entries belonging to [personId], most recent first.
  List<LendedMoney> lendedFor(String personId) =>
      lended.where((l) => l.personId == personId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  /// Net balance for a person in [settings.currency]: positive = they owe the user money,
  /// negative = the user owes them. Only unsettled entries count, mirroring
  /// how an [Account.balance] only reflects committed state.
  double personBalance(String personId) => lended
      .where((l) => l.personId == personId && !l.isSettled)
      .fold(0.0, (sum, l) {
        final converted = convertToMain(l.outstanding, lendedCurrency(l));
        return sum + (l.type == 'lent' ? converted : -converted);
      });

  /// What people owe him, in the main currency. One figure for the module
  /// header, so the header and Home cannot disagree about it: the header used
  /// to add the raw amounts and call the sum the settings currency.
  double get owedToMe => lended
      .where((l) => !l.isCleared && l.type == 'lent')
      .fold(0.0, (sum, l) => sum + convertToMain(l.outstanding, lendedCurrency(l)));

  /// What he owes people, in the main currency.
  double get iOwe => lended
      .where((l) => !l.isCleared && l.type == 'borrowed')
      .fold(0.0, (sum, l) => sum + convertToMain(l.outstanding, lendedCurrency(l)));

  /// The part of [owedToMe] that is actually late: the overdue entries
  /// themselves, not the whole balance of anyone who happens to have one. A
  /// person who is behind on 1,000 and owes 2,000 more next month is 1,000
  /// late, not 3,000.
  double get overdueOwedToMe => _overdueFor('lent');

  /// The part of [iOwe] that is late, on its own side of the ledger.
  double get overdueIOwe => _overdueFor('borrowed');

  double _overdueFor(String type) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return lended
        .where((l) => !l.isCleared && l.type == type)
        .where((l) => l.dueDate != null)
        .where((l) => DateTime(l.dueDate!.year, l.dueDate!.month, l.dueDate!.day)
            .isBefore(today))
        .fold(0.0,
            (sum, l) => sum + convertToMain(l.outstanding, lendedCurrency(l)));
  }

  bool personHasOverdue(String personId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return lended.any((l) =>
        l.personId == personId &&
        !l.isSettled &&
        l.dueDate != null &&
        l.dueDate!.isBefore(today));
  }

  double _lendedBalanceEffect(LendedMoney entry) {
    if (entry.isSettled || entry.accountId == null) return 0.0;
    final targetId = balanceAccountIdFor(entry.accountId!);
    final targetAcc = accountById(targetId);
    final entryCur = lendedCurrency(entry);
    final accCur = targetAcc?.currency ?? settings.currency;
    final open = entry.outstanding;
    final amt = (entryCur == accCur)
        ? open
        : (convertBetween(open, entryCur, accCur) ?? open);
    return entry.type == 'lent' ? -amt : amt;
  }

  // ── Lended Money (ledger entries) ───────────────────────────────────────
  Future<void> addLended(LendedMoney l) async {
    await _serializeMutation(() async {
      await DBHelper.insertLended(l);
      if (l.accountId != null) {
        final delta = _lendedBalanceEffect(l);
        if (delta != 0) {
          final target = balanceAccountIdFor(l.accountId!);
          await DBHelper.applyBalanceDelta(target, delta);
        }
      }
      lended   = await DBHelper.getLended();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
      if (l.reminderEnabled && l.dueDate != null) {
        await _lendedNotif.scheduleLendedReminder(l, settings.currency,
            personName: personById(l.personId)?.name ?? '');
      }
    });
  }

  Future<void> updateLended(LendedMoney updated, LendedMoney original) async {
    await _serializeMutation(() async {
      final oldEffect = _lendedBalanceEffect(original);
      final newEffect = _lendedBalanceEffect(updated);
      final oldAcc = original.accountId != null ? balanceAccountIdFor(original.accountId!) : null;
      final newAcc = updated.accountId != null ? balanceAccountIdFor(updated.accountId!) : null;

      if (oldAcc != null && oldAcc == newAcc) {
        final netDelta = newEffect - oldEffect;
        if (netDelta != 0) {
          await DBHelper.applyBalanceDelta(oldAcc, netDelta);
        }
      } else {
        if (oldAcc != null && oldEffect != 0) {
          await DBHelper.applyBalanceDelta(oldAcc, -oldEffect);
        }
        if (newAcc != null && newEffect != 0) {
          await DBHelper.applyBalanceDelta(newAcc, newEffect);
        }
      }

      await DBHelper.updateLended(updated);
      lended   = await DBHelper.getLended();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
      // Always cancel old reminder, then reschedule if still enabled
      await _lendedNotif.cancelLendedReminder(original.id);
      if (updated.reminderEnabled && updated.dueDate != null && !updated.isSettled) {
        await _lendedNotif.scheduleLendedReminder(updated, settings.currency,
            personName: personById(updated.personId)?.name ?? '');
      }
    });
  }

  /// Closes [l] in full, recording *how* the money came back rather than
  /// moving a balance and leaving nothing behind it.
  ///
  /// A settlement is a payment like any other: from a registered account it is
  /// a real movement into that account, in cash or through a third party it is
  /// a repayment recorded without inventing a movement. Writing it as a
  /// [LendedPayment] is what makes the rest of the ledger agree - deleting the
  /// entry reverses the payment history and therefore cannot credit the
  /// account a second time, and the reconcile preview, which rebuilds the
  /// balance from that history, no longer reports drift that is not there.
  Future<void> settleLended(
    LendedMoney l, {
    String? accountId,
    bool noTransaction = false,
    DateTime? date,
    String notes = '',
  }) async {
    if (l.isSettled) return;
    final outstanding = l.outstanding;
    if (outstanding <= 0.005) {
      // Everything was already paid back; there is no money left to move.
      await _serializeMutation(() async {
        await DBHelper.updateLended(l.copyWith(isSettled: true));
        lended = await DBHelper.getLended();
        accounts = await DBHelper.getAccounts();
        notifyListeners();
        recordNetWorthSnapshot();
        await _lendedNotif.cancelLendedReminder(l.id);
      });
      return;
    }
    // No account on the entry and none chosen means nothing to move: the
    // repayment is recorded, the account is left alone.
    final cash = noTransaction || (accountId ?? l.accountId) == null;
    await recordLendedPayment(
      l,
      outstanding,
      accountId: cash ? null : (accountId ?? l.accountId),
      noTransaction: cash,
      date: date ?? DateTime.now(),
      notes: notes,
    );
  }

  /// Preview of what [settleLended] would do to the linked account: the
  /// balance delta and the resulting balance. Null when no account is linked
  /// or the entry is already settled.
  (Account account, double delta, double after)? lendedSettlePreview(
      LendedMoney l) {
    if (l.accountId == null || l.isSettled) return null;
    final target = balanceAccountIdFor(l.accountId!);
    final acc = accountById(target);
    if (acc == null) return null;
    final delta = -_lendedBalanceEffect(l);
    return (acc, delta, acc.balance + delta);
  }

  /// Payments recorded against one lend/borrow entry, newest first.
  List<LendedPayment> paymentsFor(String lendedId) => lendedPayments
      .where((p) => p.lendedId == lendedId)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  /// Records a (possibly partial) payment against [l]. The entry's paid amount
  /// grows, its linked account moves by the same amount, and a payment that
  /// covers the rest settles the entry.
  Future<void> recordLendedPayment(
    LendedMoney l,
    double amount, {
    DateTime? date,
    String notes = '',
    String? accountId,
    bool noTransaction = false,
  }) async {
    if (amount <= 0) return;
    await _serializeMutation(() async {
      final applied = amount > l.outstanding ? l.outstanding : amount;
      if (applied <= 0) return;
      // Open balance: paying more than is owed flips the remainder to the
      // opposite direction (borrowed -> lent, lent -> borrowed).
      final excess = amount - applied;
      final paid = l.paidAmount + applied;
      final cleared = l.amount - paid <= 0.005;
      final payment = LendedPayment(
        id: 'lp_${DateTime.now().microsecondsSinceEpoch}',
        lendedId: l.id,
        amount: applied,
        date: date ?? DateTime.now(),
        notes: notes,
        accountId: accountId,
        noTransaction: noTransaction,
      );
      await DBHelper.insertLendedPayment(payment);
      lendedPayments = await DBHelper.getLendedPayments();
      final updated = l.copyWith(
        paidAmount: cleared ? l.amount : paid,
        isSettled: cleared ? true : l.isSettled,
      );
      // updateLended moves the entry's own account by the change in what is
      // still open. Redirect or cancel that move when the user picked another
      // account or "no transaction".
      final entryAcc =
          l.accountId != null ? balanceAccountIdFor(l.accountId!) : null;
      final chosenAcc = accountId != null ? balanceAccountIdFor(accountId) : null;
      final moveDelta = _lendedBalanceEffect(updated) - _lendedBalanceEffect(l);
      await updateLended(updated, l);
      if (entryAcc != null && moveDelta != 0) {
        if (noTransaction) {
          await DBHelper.applyBalanceDelta(entryAcc, -moveDelta);
        } else if (chosenAcc != null && chosenAcc != entryAcc) {
          await DBHelper.applyBalanceDelta(entryAcc, -moveDelta);
          final from = accountById(entryAcc)?.currency ?? settings.currency;
          final to = accountById(chosenAcc)?.currency ?? settings.currency;
          final conv = from == to
              ? moveDelta
              : (convertBetween(moveDelta, from, to) ?? moveDelta);
          await DBHelper.applyBalanceDelta(chosenAcc, conv);
        }
        accounts = await DBHelper.getAccounts();
        notifyListeners();
      } else if (entryAcc == null && !noTransaction && chosenAcc != null) {
        // Entry had no account: the payment itself moves the chosen one.
        final eff = l.type == 'lent' ? applied : -applied;
        await DBHelper.applyBalanceDelta(chosenAcc, eff);
        accounts = await DBHelper.getAccounts();
        notifyListeners();
      }
      if (cleared) {
        try {
          await _lendedNotif.cancelLendedReminder(l.id);
        } catch (_) {}
      }
      if (excess > 0.005) {
        await addLended(LendedMoney(
          id: 'ld_flip_${DateTime.now().microsecondsSinceEpoch}',
          personId: l.personId,
          amount: excess,
          type: l.type == 'lent' ? 'borrowed' : 'lent',
          accountId: noTransaction ? null : (accountId ?? l.accountId),
          date: date ?? DateTime.now(),
          currency: l.currency,
          notes: notes,
        ));
      }
    });
  }

  /// Exact balance effects of deleting [record], one delta per account the
  /// entry and its payment history actually touched: the share of the
  /// principal still held on the entry account (open amount plus payments
  /// that were redirected elsewhere or logged without a transaction) comes
  /// back, and each redirected payment is pulled out of the account it went
  /// to. Applying the negated deltas restores the entry exactly.
  Map<String, double> _lendedDeletionDeltas(LendedMoney record) {
    final deltas = <String, double>{};
    void add(String? accId, double d) {
      if (accId == null || d == 0) return;
      final target = balanceAccountIdFor(accId);
      deltas[target] = (deltas[target] ?? 0) + d;
    }

    final sign = record.type == 'lent' ? -1.0 : 1.0; // lent money left us
    final entryAcc = record.accountId;
    final payments = paymentsFor(record.id);

    if (entryAcc != null) {
      final target = balanceAccountIdFor(entryAcc);
      final accCur = accountById(target)?.currency ?? settings.currency;
      final entryCur = lendedCurrency(record);
      double toAcc(double amt, String fromCur) => fromCur == accCur
          ? amt
          : (convertBetween(amt, fromCur, accCur) ?? amt);

      // Share of the principal still sitting on the entry account: what was
      // lent from it minus the payments that actually landed back on it.
      double held = record.amount;
      for (final p in payments) {
        final chosen =
            p.accountId != null ? balanceAccountIdFor(p.accountId!) : null;
        final landedHere = !p.noTransaction && (chosen == null || chosen == target);
        if (landedHere) {
          held -= p.amount;
        } else if (!p.noTransaction && chosen != null) {
          // Redirected payment: it landed on another account (converted there
          // via the entry account's currency at record time); pull it back.
          final via = toAcc(p.amount, entryCur);
          final chosenCur = accountById(chosen)?.currency ?? settings.currency;
          final atChosen = chosenCur == accCur
              ? via
              : (convertBetween(via, accCur, chosenCur) ?? via);
          add(chosen, sign * atChosen);
        }
      }
      if (held < 0) held = 0;
      add(entryAcc, -sign * toAcc(held, entryCur));
    } else {
      // No entry account: each payment moved its chosen account directly,
      // raw and unconverted, exactly as recordLendedPayment applied it.
      for (final p in payments) {
        if (p.noTransaction || p.accountId == null) continue;
        add(p.accountId, sign * p.amount);
      }
    }
    deltas.removeWhere((_, v) => v.abs() < 0.0000001);
    return deltas;
  }

  Future<void> deleteLended(String id) async {
    await _serializeMutation(() async {
      final idx = lended.indexWhere((l) => l.id == id);
      if (idx != -1) {
        for (final e in _lendedDeletionDeltas(lended[idx]).entries) {
          await DBHelper.applyBalanceDelta(e.key, e.value);
        }
      }
      await _lendedNotif.cancelLendedReminder(id);
      await DBHelper.deleteLended(id);
      await DBHelper.deleteLendedPaymentsFor(id);
      lended   = await DBHelper.getLended();
      lendedPayments = await DBHelper.getLendedPayments();
      accounts = await DBHelper.getAccounts();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLendedWithUndo(String id) async {
    final record = lended.firstWhereOrNull((l) => l.id == id);
    if (record == null) return () async {};
    final payments = paymentsFor(id);
    await deleteLended(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertLended(record);
        for (final pay in payments) {
          await DBHelper.insertLendedPayment(pay);
        }
        lendedPayments = await DBHelper.getLendedPayments();
        // Re-apply exactly what the delete reversed.
        for (final e in _lendedDeletionDeltas(record).entries) {
          await DBHelper.applyBalanceDelta(e.key, -e.value);
        }
        lended   = await DBHelper.getLended();
        accounts = await DBHelper.getAccounts();
        if (!record.isSettled) {
          final p = lendedPeople.firstWhereOrNull((p) => p.id == record.personId);
          if (p != null) {
            _lendedNotif.scheduleLendedReminder(record, settings.currency, personName: p.name);
          }
        }
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  // ── Assets ────────────────────────────────────────────────────────────
  Future<void> addAsset(AssetItem a) async {
    await _serializeMutation(() async {
      await DBHelper.insertAsset(a);
      await logActivity('added', 'asset', a.id, a.name);
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> updateAsset(AssetItem a) async {
    await _serializeMutation(() async {
      await DBHelper.updateAsset(a);
      await logActivity('edited', 'asset', a.id, a.name);
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> deleteAsset(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteAsset(id);
      await logActivity('deleted', 'asset', id,
          assets.firstWhereOrNull((x) => x.id == id)?.name ?? '');
      assets = await DBHelper.getAssets();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteAssetWithUndo(String id) async {
    final asset = assets.firstWhereOrNull((a) => a.id == id);
    if (asset == null) return () async {};
    await deleteAsset(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertAsset(asset);
        assets = await DBHelper.getAssets();
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  double get totalAssetsValue => assets.fold(0.0, (sum, a) {
    if (exchangeRates.isEmpty || a.currency == settings.currency) {
      return sum + a.value;
    }
    return sum +
        (_erService.convert(a.value, a.currency, settings.currency, exchangeRates)
            ?? a.value);
  });

  // ── Budgets ───────────────────────────────────────────────────────────
  Future<void> addBudget(Budget b) async {
    await _serializeMutation(() async {
      await DBHelper.insertBudget(b);
      await logActivity('added', 'budget', b.id,
          categoryDisplayName(b.categoryId, fallback: 'Budget'));
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<void> updateBudget(Budget b) async {
    await _serializeMutation(() async {
      await DBHelper.updateBudget(b);
      await logActivity('edited', 'budget', b.id,
          categoryDisplayName(b.categoryId, fallback: 'Budget'));
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<void> deleteBudget(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteBudget(id);
      await logActivity('deleted', 'budget', id,
          categoryDisplayName(
              budgets.firstWhereOrNull((x) => x.id == id)?.categoryId ?? '',
              fallback: 'Budget'));
      budgets = await DBHelper.getBudgets();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<VoidCallback> deleteBudgetWithUndo(String id) async {
    final b = budgets.firstWhereOrNull((b) => b.id == id);
    if (b == null) return () async {};
    await deleteBudget(id);
    return () async {
      await addBudget(b);
    };
  }

  Budget? budgetForCategory(String categoryId) =>
      budgets.where((b) => b.categoryId == categoryId).firstOrNull;

  /// Returns budgets excluding child subcategory budgets whose parent category
  /// also has an active budget of the same period, preventing double-counting
  /// in aggregate budget totals and pacing.
  List<Budget> get nonOverlappingBudgets {
    final activeKeys = {
      for (final b in budgets) '${b.categoryId}:${b.period}',
    };
    return budgets.where((b) {
      final cat = categoryById(b.categoryId);
      if (cat == null || !cat.isSubcategory) return true;
      return !activeKeys.contains('${cat.parentId}:${b.period}');
    }).toList();
  }

  DateTime getCurrentPeriodStart(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      final dow = now.weekday; // 1=Mon, 7=Sun
      final offset = settings.weekStart == 'monday' ? (dow - 1) : (dow % 7);
      return DateTime(now.year, now.month, now.day - offset);
    } else {
      return DateTime(now.year, now.month, 1);
    }
  }

  DateTime getPreviousPeriodStart(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      final currentStart = getCurrentPeriodStart(budget, now);
      return currentStart.subtract(const Duration(days: 7));
    } else {
      return DateTime(now.year, now.month - 1, 1);
    }
  }

  /// Calculates spending for a budget's category (including any child
  /// subcategories) within the half-open date interval [start, end).
  double budgetSpentInPeriod(Budget budget, DateTime start, DateTime end) {
    final familyIds = categoryFamilyIds(budget.categoryId);
    return transactions
        .where((t) =>
            t.type == 'expense' &&
            !isExcludedFromReporting(t) &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end))
        .fold(0.0, (sum, t) {
      // The month's own resolver, not each row's balance account: a row paid
      // through a card in another currency has to read at the rate the month
      // reads it at, or the budget's spent disagrees with the month it sits in.
      final txCur = txCurrency(t);
      if (isTransactionSplit(t.id)) {
        final txSplits =
            getSplits(t.id).where((s) => familyIds.contains(s.categoryId));
        if (txSplits.isEmpty) return sum;
        final splitSum = txSplits.fold(0.0, (s, item) => s + item.amount);
        return sum + convertToMain(splitSum, txCur);
      } else {
        if (!familyIds.contains(t.categoryId)) return sum;
        return sum + convertToMain(t.amount, txCur);
      }
    });
  }

  /// Sum of all expenses for [budget]'s category in the current period,
  /// converted to the main currency.
  double budgetSpent(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final periodStart = getCurrentPeriodStart(budget, now);
    final periodEnd = budget.period == 'weekly'
        ? periodStart.add(const Duration(days: 7))
        : DateTime(now.year, now.month + 1, 1);
    return budgetSpentInPeriod(budget, periodStart, periodEnd);
  }

  /// Computes the rollover surplus (positive) or overspending deficit (negative)
  /// carried into the current period if [budget.allowRollover] is true.
  ///
  /// Each period carries its own effective allowance minus what it spent, so a
  /// good month adds to the next one instead of being measured against the base
  /// amount again, and a run of months accumulates rather than looking back
  /// exactly one period. If rollover is disabled, returns 0.0.
  double budgetRollover(Budget budget, [DateTime? referenceDate]) {
    if (!budget.allowRollover) return 0.0;
    final now = referenceDate ?? DateTime.now();
    final currentStart = getCurrentPeriodStart(budget, now);

    // Brand-new budgets created in the current period must not inherit a
    // synthetic surplus or deficit from pre-budget transactions (C6).
    if (!budget.createdAt.isBefore(currentStart)) {
      return 0.0;
    }

    var carried = 0.0;
    var start = getCurrentPeriodStart(budget, budget.createdAt);
    var guard = 0;
    while (start.isBefore(currentStart) && guard++ < 240) {
      final end = budget.period == 'weekly'
          ? start.add(const Duration(days: 7))
          : DateTime(start.year, start.month + 1, 1);
      carried = (budget.amount + carried) - budgetSpentInPeriod(budget, start, end);
      start = end;
    }
    return carried;
  }

  /// Effective budget allowance for the current period:
  /// Base Budget + Rollover (if enabled). Clamped to at least 0.
  double budgetEffectiveAllowance(Budget budget, [DateTime? referenceDate]) {
    if (!budget.allowRollover) return budget.amount;
    final rollover = budgetRollover(budget, referenceDate);
    final effective = budget.amount + rollover;
    return effective < 0 ? 0.0 : effective;
  }

  /// Progress against the effective budget allowance (0.0 to 1.0).
  double budgetProgress(Budget b) {
    final allowance = budgetEffectiveAllowance(b);
    if (allowance <= 0) {
      return budgetSpent(b) > 0 ? 1.0 : 0.0;
    }
    return (budgetSpent(b) / allowance).clamp(0.0, 1.0);
  }

  /// True if current spending exceeds the effective budget allowance.
  bool budgetExceeded(Budget b) =>
      budgetSpent(b) > budgetEffectiveAllowance(b);

  /// Label of the previous period (e.g. "Aug", "Last Week") for rollover subheaders.
  String previousPeriodName(Budget budget,
      [String? lastWeekLabel, DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    if (budget.period == 'weekly') {
      return lastWeekLabel ?? 'Last Week';
    } else {
      final prevMonthDate = DateTime(now.year, now.month - 1, 1);
      return AppDate('MMM').format(prevMonthDate);
    }
  }

  /// What the recurring bills will still take before [until], in the main
  /// currency. A budget that does not count these is telling him the money is
  /// his when it is already spoken for.
  double recurringCommittedUntil(DateTime until,
      {DateTime? from, String? categoryId}) {
    final start = from ?? DateTime.now();
    final fromDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(until.year, until.month, until.day);
    final to = endDay.add(const Duration(days: 1));
    // A budget for one category counts the bills filed anywhere in its family,
    // the same way its spending side counts the whole family. Matching the
    // category exactly missed every bill filed on a subcategory.
    final family = categoryId == null ? null : categoryFamilyIds(categoryId);
    double sum = 0.0;
    for (final r in recurring) {
      if (r.paymentType != 'expense') continue;
      if (r.isInstallmentEnded) continue;
      // A paused series is not going to be charged, so it is not committed.
      if (isRecurringPaused(r.id)) continue;
      if (family != null && !family.contains(r.categoryId)) continue;
      final cur = accountById(r.accountId)?.currency ?? settings.currency;
      // Every occurrence inside the window: a weekly bill is three or four
      // bills before the period ends, not one.
      final occurrences = recurringOccurrences(r, fromDay, to);
      sum += convertToMain(r.amount, cur) * occurrences.length;
    }
    return sum;
  }

  /// Computes the daily Safe-to-Spend pacing analysis for [budget].
  BudgetPacingInfo budgetPacing(Budget budget, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final periodStart = getCurrentPeriodStart(budget, now);
    final int totalDays;
    final int elapsedDays;

    if (budget.period == 'weekly') {
      totalDays = 7;
      final diff = now.difference(periodStart).inDays + 1;
      elapsedDays = diff.clamp(1, 7);
    } else {
      totalDays = DateTime(now.year, now.month + 1, 0).day;
      elapsedDays = now.day.clamp(1, totalDays);
    }

    final daysRemaining = (totalDays - elapsedDays + 1).clamp(1, totalDays);
    final allowance = budgetEffectiveAllowance(budget, now);
    final spent = budgetSpent(budget, now);
    final remaining = allowance - spent;
    final periodEnd = budget.period == 'weekly'
        ? periodStart.add(const Duration(days: 6))
        : DateTime(now.year, now.month + 1, 0);
    final committed = recurringCommittedUntil(periodEnd,
        from: now, categoryId: budget.categoryId);
    final afterCommitted = remaining - committed;
    final safeDaily = (allowance > 0 && afterCommitted > 0)
        ? afterCommitted / daysRemaining
        : 0.0;

    final double pacingRatio;
    if (allowance <= 0) {
      pacingRatio = spent > 0 ? 999.0 : 1.0;
    } else {
      final spentFrac = spent / allowance;
      final timeFrac = elapsedDays / totalDays;
      pacingRatio = timeFrac > 0 ? (spentFrac / timeFrac) : 1.0;
    }

    final BudgetPacingStatus status;
    if (spent > allowance) {
      status = BudgetPacingStatus.exceeded;
    } else if (spent + committed > allowance) {
      // The month's bills alone would take the rest: the pace is not free.
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.25) {
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.0) {
      status = BudgetPacingStatus.caution;
    } else {
      status = BudgetPacingStatus.onTrack;
    }

    return BudgetPacingInfo(
      safeDailyAllowance: safeDaily,
      pacingRatio: pacingRatio,
      daysRemaining: daysRemaining,
      totalDaysInPeriod: totalDays,
      elapsedDays: elapsedDays,
      spent: spent,
      allowance: allowance,
      remainingAmount: remaining < 0 ? 0.0 : remaining,
      committed: committed,
      status: status,
    );
  }

  /// Aggregated Safe-to-Spend daily pacing analysis across all monthly category budgets.
  /// Returns null if no monthly budgets are configured.
  BudgetPacingInfo? overallMonthlyBudgetPacing([DateTime? referenceDate]) {
    final monthlyBudgets =
        nonOverlappingBudgets.where((b) => b.period == 'monthly').toList();
    if (monthlyBudgets.isEmpty) return null;

    final now = referenceDate ?? DateTime.now();
    final totalDays = DateTime(now.year, now.month + 1, 0).day;
    final elapsedDays = now.day.clamp(1, totalDays);
    final daysRemaining = (totalDays - elapsedDays + 1).clamp(1, totalDays);

    double totalAllowance = 0.0;
    double totalSpent = 0.0;

    for (final b in monthlyBudgets) {
      totalAllowance += budgetEffectiveAllowance(b, now);
      totalSpent += budgetSpent(b, now);
    }

    final remaining = totalAllowance - totalSpent;
    final committed = recurringCommittedUntil(
        DateTime(now.year, now.month + 1, 0),
        from: now);
    final afterCommitted = remaining - committed;
    final safeDaily = (totalAllowance > 0 && afterCommitted > 0)
        ? afterCommitted / daysRemaining
        : 0.0;

    final double pacingRatio;
    if (totalAllowance <= 0) {
      pacingRatio = totalSpent > 0 ? 999.0 : 1.0;
    } else {
      final spentFrac = totalSpent / totalAllowance;
      final timeFrac = elapsedDays / totalDays;
      pacingRatio = timeFrac > 0 ? (spentFrac / timeFrac) : 1.0;
    }

    final BudgetPacingStatus status;
    if (totalSpent > totalAllowance) {
      status = BudgetPacingStatus.exceeded;
    } else if (totalSpent + committed > totalAllowance) {
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.25) {
      status = BudgetPacingStatus.overPaced;
    } else if (pacingRatio > 1.0) {
      status = BudgetPacingStatus.caution;
    } else {
      status = BudgetPacingStatus.onTrack;
    }

    return BudgetPacingInfo(
      safeDailyAllowance: safeDaily,
      pacingRatio: pacingRatio,
      daysRemaining: daysRemaining,
      totalDaysInPeriod: totalDays,
      elapsedDays: elapsedDays,
      spent: totalSpent,
      allowance: totalAllowance,
      remainingAmount: remaining < 0 ? 0.0 : remaining,
      committed: committed,
      status: status,
    );
  }

  // ── Financial Calendar & Spending Heatmap ──────────────────────────────────

  /// Returns all transactions recorded on [day] (matching year, month, and day).
  /// Fees written by older builds could stay on the old day, or lose their
  /// link to the payment that carried them. This puts every fee back on its
  /// parent's date, and counts the ones whose parent is gone rather than
  /// guessing a day for them.
  int strandedFeesRepaired = 0;
  int strandedFeesUnmatched = 0;

  Future<void> repairStrandedFees() async {
    if (transactions.isEmpty) return;
    final byId = {for (final t in transactions) t.id: t};
    final byGroup = <String, AppTransaction>{};
    for (final t in transactions) {
      final g = t.transferGroupId;
      if (g != null && g.isNotEmpty) byGroup.putIfAbsent(g, () => t);
    }
    var repaired = 0;
    var unmatched = 0;
    for (final fee in List<AppTransaction>.from(transactions)) {
      if (!isFeeRow(fee)) continue;
      final parentId = feeParentTxId(fee);
      final parent = parentId != null ? byId[parentId] : byGroup[fee.feeGroupId];
      if (parent == null) {
        unmatched++;
        continue;
      }
      if (fee.date == parent.date) continue;
      final moved = fee.copyWith(date: parent.date);
      try {
        await DBHelper.updateTransaction(moved);
      } catch (_) {
        continue;
      }
      final i = transactions.indexWhere((x) => x.id == moved.id);
      if (i >= 0) transactions[i] = moved;
      repaired++;
    }
    strandedFeesRepaired = repaired;
    strandedFeesUnmatched = unmatched;
    if (repaired > 0) notifyListeners();
  }

  List<AppTransaction> transactionsForDay(DateTime day) {
    return transactions.where((t) =>
        t.date.year == day.year &&
        t.date.month == day.month &&
        t.date.day == day.day).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Total expense for [day], read through the same resolver and the same rules
  /// the month uses ([txCurrency] through [FinancialAggregations.periodTotals]),
  /// so the day cells always add up to the month pill above them. A row paid
  /// through a card in another currency used to convert at its balance
  /// account's rate here and at the card's rate there.
  double dayExpense(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    return FinancialAggregations.periodTotals(
      transactions,
      start: start,
      end: start.add(const Duration(days: 1)),
      resolveCurrency: txCurrency,
      convert: convertToMain,
    ).expense;
  }

  /// Total income for [day], read through the month's own resolver.
  double dayIncome(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    return FinancialAggregations.periodTotals(
      transactions,
      start: start,
      end: start.add(const Duration(days: 1)),
      resolveCurrency: txCurrency,
      convert: convertToMain,
    ).income;
  }

  /// Ids of the recurring series the user paused. Kept in the preferences
  /// rather than the row: pausing changes nothing about the payment itself,
  /// and a schema change would have to be migrated on every install.
  Set<String> pausedRecurringIds = {};

  bool isRecurringPaused(String id) => pausedRecurringIds.contains(id);

  /// Pauses or resumes a series. A paused series stays out of what is due and
  /// out of the monthly commitment, and keeps its next date for the day it
  /// resumes.
  Future<void> setRecurringPaused(String id, bool paused) async {
    if (paused) {
      pausedRecurringIds.add(id);
    } else {
      pausedRecurringIds.remove(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'paused_recurring_ids', pausedRecurringIds.toList());
    notifyListeners();
  }

  /// Recurring payments due on [day]. Paused series are not due, and the
  /// schedule is walked the way [forwardDue] walks it rather than compared with
  /// the stored next date: a monthly bill falls on the same day of every month,
  /// not only on the one date it was last saved with, so matching nextDate left
  /// it invisible in every month after next.
  List<RecurringPayment> recurringDueOnDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return recurring
        .where((r) => !isRecurringPaused(r.id))
        .where((r) => recurringOccurrences(r, start, end).isNotEmpty)
        .toList();
  }

  /// The day [loan]'s instalment falls on in [month]. The reminder day is a day
  /// of the month, so a loan due on the 31st is due on the 31st in a 31-day
  /// month and on the month's last day in a shorter one. [Loan.nextDueDate]
  /// clamps to the 28th, which put the thirty-day card a few days before the
  /// day cell for the same loan.
  DateTime loanInstalmentDay(Loan loan, DateTime month) {
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final day = loan.reminderDay.clamp(1, lastDay);
    return DateTime(month.year, month.month, day);
  }

  /// Which instalment of [loan]'s schedule falls in [month]: 0 for the month
  /// the loan starts, one more for every month after. This is the position a
  /// payment settles, and the index the amount is read at.
  int loanInstalmentIndexFor(Loan loan, DateTime month) {
    final first = loan.firstInstalmentMonth;
    final months = (month.year - first.year) * 12 + (month.month - first.month);
    return months.clamp(0, loan.durationMonths - 1);
  }

  /// The rows that answer for the instalment falling in [month].
  ///
  /// Matched by the instalment the row settles, not by the date the money
  /// moved: an instalment paid on the 25th of the month before still settles
  /// its own month, and it used to mark the month of the payment instead,
  /// leaving the real month asking and the wrong one quiet. Rows written
  /// before the position was recorded fall back to the old date test.
  /// A month of a loan's schedule as 'yyyy-MM', the way a payment row records
  /// which instalment it answered.
  static String scheduleMonthKey(DateTime month) =>
      '${month.year.toString().padLeft(4, '0')}-'
      '${month.month.toString().padLeft(2, '0')}';

  /// The month of the instalment at [index] in [loan]'s schedule.
  DateTime loanScheduleMonth(Loan loan, int index) =>
      DateTime(loan.firstInstalmentMonth.year, loan.firstInstalmentMonth.month + index);

  List<LoanPayment> _loanRowsForMonth(Loan loan, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final key = scheduleMonthKey(month);
    return loanPayments.where((p) {
      if (p.loanId != loan.id) return false;
      final at = p.settledMonth;
      if (at != null) return at == key;
      return !p.date.isBefore(start) && p.date.isBefore(end);
    }).toList();
  }

  /// What he has actually paid towards the instalment falling in [month].
  double loanPaidTowards(Loan loan, DateTime month) => _loanRowsForMonth(loan, month)
      .where((p) => p.amount > 0)
      .fold(0.0, (sum, p) => sum + p.amount);

  /// True when nothing more is owed for [month]: a skip answered it, or the
  /// payments cover the whole instalment.
  ///
  /// A part payment does not close the month. It used to - any row at the
  /// position counted as an answer - so paying 40 of a 100 instalment dropped
  /// the month out of the forecast and out of the overdue scan, and the other
  /// 60 was asked for by nothing.
  bool loanMonthSettled(Loan loan, DateTime month) {
    final rows = _loanRowsForMonth(loan, month);
    if (rows.any((p) => p.isSkipped)) return true;
    if (rows.isEmpty) return false;
    return loanPaidTowards(loan, month) >=
        loanInstalmentAmount(loan, month) - 0.005;
  }

  /// What is still owed for [month]'s instalment: the whole amount when
  /// nothing is paid, the shortfall when he is part way through, and nothing
  /// when the month is answered or skipped.
  double loanUnpaidFor(Loan loan, DateTime month) {
    if (loanMonthSettled(loan, month)) return 0;
    final left = loanInstalmentAmount(loan, month) - loanPaidTowards(loan, month);
    return left < 0 ? 0 : left;
  }

  /// When this loan next asks him for money: the first month from today whose
  /// instalment is not already answered, on the day the loan actually falls
  /// due - the 31st in a 31-day month, the month's last day in a shorter one.
  /// Null when the loan is settled or when its schedule is behind him, which
  /// is the case that used to print a date the loan did not have.
  DateTime? loanNextDue(Loan loan, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    if (loan.isSettled) return null;
    var month = DateTime(now.year, now.month);
    final start = DateTime(loan.firstInstalmentMonth.year, loan.firstInstalmentMonth.month);
    if (month.isBefore(start)) month = start;
    final end = loan.lastInstalmentMonth;
    var guard = 0;
    while (!month.isAfter(end) && guard++ < 240) {
      final due = loanInstalmentDay(loan, month);
      if (!due.isBefore(day) && !loanMonthSettled(loan, month)) return due;
      month = DateTime(month.year, month.month + 1);
    }
    final carry = loanCarryOverMonth(loan);
    if (carry != null) {
      final due = loanInstalmentDay(loan, carry);
      if (!due.isBefore(day)) return due;
    }
    return null;
  }

  /// What the instalment falling in [month] actually costs, read from the
  /// loan's own schedule: [Loan.paymentForMonth] honours interest paid up front
  /// or deferred, where the even monthly split would not.
  double loanInstalmentAmount(Loan loan, DateTime month) =>
      loan.paymentForMonth(loanInstalmentIndexFor(loan, month));

  /// The month a balance that outlived its schedule is asked for, or null.
  ///
  /// A loan whose every scheduled month is answered but which still owes money
  /// has nothing left in its own term. Rather than moving the loan's end date -
  /// which would re-divide the principal and change every instalment after it -
  /// the remaining balance falls due in the month after the term, at the
  /// loan's own day. That keeps (positive remaining, nothing asking) from
  /// existing without rewriting the loan.
  DateTime? loanCarryOverMonth(Loan loan) {
    if (loan.isSettled) return null;
    if (loanRemaining(loan) <= 0.005) return null;
    var month = loan.firstInstalmentMonth;
    final end = loan.lastInstalmentMonth;
    var guard = 0;
    while (!month.isAfter(end) && guard++ < 240) {
      if (!loanMonthSettled(loan, month)) return null;
      month = DateTime(month.year, month.month + 1);
    }
    return DateTime(end.year, end.month + 1, 1);
  }

  /// THE "NEXT" RULE
  ///
  /// "Next" means the first unsettled month that is not already counted as
  /// overdue. Two figures on a loans screen both reading "next" while one of
  /// them is late is the contradiction this rule exists to prevent: the card
  /// names one instalment and one date, and both come from here.
  ///
  ///   - [loanNextDue] is the next date from today: a month whose day has
  ///     passed is behind him, not next, so it is skipped.
  ///   - [loanEarliestUnsettledDay] is the same walk from the loan's first
  ///     month, so it can return a date in the past. The card uses it while
  ///     anything is overdue, which is what stops a forward date being printed
  ///     above a late amount.
  ///   - [loanNextInstalmentAmount] is the amount of the first unsettled
  ///     month, so it always describes the same instalment as the date beside
  ///     it. [totalMonthlyLoanObligation] uses the same figure for this month,
  ///     so the two tiles cannot count one instalment twice.
  ///
  /// The instalment he is asked for next, from the schedule rather than from
  /// an even split of the total. One figure for the loan card, the detail
  /// screen and the payment sheet.
  double loanNextInstalmentAmount(Loan loan) {
    // From the first billable month, like every other walk: starting from the
    // loan's start month began on a month that bills nothing for a loan added
    // mid-month, and returned paymentForMonth(0) for ever.
    final start = loan.firstInstalmentMonth;
    for (var i = 0; i < loan.durationMonths; i++) {
      final month = DateTime(start.year, start.month + i);
      if (!loanMonthSettled(loan, month)) {
        return loanInstalmentAmount(loan, month);
      }
    }
    // Every month answered and money still owed: the carry-over is the rest.
    if (loanCarryOverMonth(loan) != null) return loanRemaining(loan);
    return 0;
  }

  /// Instalments that have come and gone without being recorded: what he is
  /// behind on, per loan and per month.
  ///
  /// A month is behind him when its instalment day is before [today] and
  /// nothing answers for it - no payment and no skip, since skipping is his
  /// own answer that the month carries nothing. Settled loans are left out.
  List<({Loan loan, DateTime month, double amount})> overdueLoanInstalments(
      {DateTime? today}) {
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final out = <({Loan loan, DateTime month, double amount})>[];
    for (final l in loans) {
      if (l.isSettled) continue;
      var month = DateTime(l.firstInstalmentMonth.year, l.firstInstalmentMonth.month);
      final end = l.lastInstalmentMonth;
      var guard = 0;
      while (!month.isAfter(end) && guard++ < 240) {
        final due = loanInstalmentDay(l, month);
        if (due.isBefore(day)) {
          final unpaid = loanUnpaidFor(l, month);
          if (unpaid > 0.005) {
            out.add((loan: l, month: month, amount: unpaid));
          }
        }
        month = DateTime(month.year, month.month + 1);
      }
      final carry = loanCarryOverMonth(l);
      if (carry != null) {
        final due = loanInstalmentDay(l, carry);
        if (due.isBefore(day)) {
          out.add((loan: l, month: carry, amount: loanRemaining(l)));
        }
      }
    }
    return out;
  }

  /// The position in the schedule of the first unsettled month, so a payment
  /// made out of order still lands on the instalment the screen named.
  int? loanNextInstalmentIndex(Loan loan) {
    if (loan.isSettled) return null;
    var month = DateTime(loan.firstInstalmentMonth.year, loan.firstInstalmentMonth.month);
    final end = loan.lastInstalmentMonth;
    var guard = 0;
    while (!month.isAfter(end) && guard++ < 240) {
      if (!loanMonthSettled(loan, month)) return loanInstalmentIndexFor(loan, month);
      month = DateTime(month.year, month.month + 1);
    }
    return null;
  }

  /// The date of the earliest instalment still unsettled, even when it is in
  /// the past. The card pairs this with its amount so the two describe one
  /// instalment: a future date beside a late amount was two answers to two
  /// different questions.
  DateTime? loanEarliestUnsettledDay(Loan loan) {
    if (loan.isSettled) return null;
    var month = DateTime(loan.firstInstalmentMonth.year, loan.firstInstalmentMonth.month);
    final end = loan.lastInstalmentMonth;
    var guard = 0;
    while (!month.isAfter(end) && guard++ < 240) {
      if (!loanMonthSettled(loan, month)) return loanInstalmentDay(loan, month);
      month = DateTime(month.year, month.month + 1);
    }
    final carry = loanCarryOverMonth(loan);
    return carry == null ? null : loanInstalmentDay(loan, carry);
  }

  /// The day of the first instalment he missed, for a card that has to say
  /// how far behind the loan is rather than when it is next due.
  DateTime? loanEarliestOverdueDay(Loan loan, {DateTime? today}) {
    final missed = overdueLoanInstalments(today: today)
        .where((o) => o.loan.id == loan.id)
        .toList();
    if (missed.isEmpty) return null;
    missed.sort((a, b) => a.month.compareTo(b.month));
    return loanInstalmentDay(loan, missed.first.month);
  }

  /// What one loan is behind on, in its own currency.
  double loanOverdueAmount(Loan loan, {DateTime? today}) =>
      overdueLoanInstalments(today: today)
          .where((o) => o.loan.id == loan.id)
          .fold(0.0, (sum, o) => sum + o.amount);

  /// Every loan instalment behind him, in the main currency.
  double overdueLoansTotal({DateTime? today}) =>
      overdueLoanInstalments(today: today)
          .fold(0.0, (sum, o) => sum + convertToMain(o.amount, o.loan.currency));

  /// Active loans with a payment due on [day]. A month whose instalment is
  /// already recorded is not a bill, so a paid month stops asking.
  List<Loan> loansDueOnDay(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return loans.where((l) {
      if (l.isSettled) return false;
      final startDay =
          DateTime(l.startDate.year, l.startDate.month, l.startDate.day);
      final endDay = DateTime(l.endDate.year, l.endDate.month, l.endDate.day);
      if (d.isBefore(startDay) || d.isAfter(endDay)) return false;
      if (!loanInstalmentDay(l, d).isAtSameMomentAs(d)) return false;
      if (loanMonthSettled(l, d)) return false;
      return true;
    }).toList();
  }

  /// What the next [days] days already owe him or ask of him: plans and
  /// subscriptions, loan instalments, and money he owes people. Display only -
  /// it adds up schedules the rest of the app already keeps, and changes
  /// nothing about when anything counts.
  ({double recurring, double loans, double cards, double lended, double total})
      forwardDue(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = today.add(Duration(days: days));

    var recurringTotal = 0.0;
    for (final r in recurring) {
      if (isRecurringPaused(r.id)) continue;
      // Walked from the next date rather than read from upcomingPaymentDates:
      // an ongoing subscription has no end date, and that list is empty for
      // it, so a subscription that bills every month would count as nothing.
      final cur = accountById(r.accountId)?.currency ?? settings.currency;
      var d = r.nextDate;
      var guard = 0;
      while (guard++ < 60 && !d.isAfter(end)) {
        final dd = DateTime(d.year, d.month, d.day);
        final ended = r.endDate != null &&
            dd.isAfter(
                DateTime(r.endDate!.year, r.endDate!.month, r.endDate!.day));
        if (ended) break;
        if (!dd.isBefore(today)) recurringTotal += convertToMain(r.amount, cur);
        d = r.advanceDateFrom(d);
      }
    }

    var loansTotal = 0.0;
    for (final l in loans) {
      if (l.isSettled) continue;
      final startMonth = DateTime(l.startDate.year, l.startDate.month);
      final endMonth = DateTime(l.endDate.year, l.endDate.month);
      var month = DateTime(today.year, today.month);
      if (month.isBefore(startMonth)) month = startMonth;
      var guard = 0;
      // Every instalment that falls inside the window, not only the next one,
      // and nothing past the loan's own end date. The amount is the one the
      // loan page asks for, not the even monthly split.
      final loanEnd =
          DateTime(l.endDate.year, l.endDate.month, l.endDate.day);
      while (guard++ < 240) {
        if (month.isAfter(endMonth)) break;
        final due = loanInstalmentDay(l, month);
        if (due.isAfter(end) || due.isAfter(loanEnd)) break;
        if (!due.isBefore(today)) {
          final unpaid = loanUnpaidFor(l, month);
          if (unpaid > 0.005) {
            loansTotal += convertToMain(unpaid, l.currency);
          }
        }
        month = DateTime(month.year, month.month + 1);
      }
    }

    // The cards' own statements, which the Outlook screen counts in the same
    // thirty days and this total used to leave out.
    var cardsTotal = 0.0;
    for (final a in accounts) {
      if (!a.isCredit) continue;
      final statement = getCreditCardStatement(a);
      final due = statement.dueDate;
      if (due == null) continue;
      final d = DateTime(due.year, due.month, due.day);
      if (d.isBefore(today) || d.isAfter(end)) continue;
      final amount = statement.statementBalance > 0
          ? statement.statementBalance
          : statement.minPaymentAmount;
      if (amount <= 0) continue;
      cardsTotal += convertToMain(amount, a.currency);
    }

    var lendedTotal = 0.0;
    for (final m in lended) {
      if (m.isCleared) continue;
      // Only what he owes people leaves his pocket; what he lent is incoming.
      if (m.type != 'borrowed') continue;
      final due = m.dueDate;
      if (due == null) continue;
      final d = DateTime(due.year, due.month, due.day);
      if (d.isBefore(today) || d.isAfter(end)) continue;
      lendedTotal += m.outstanding;
    }

    return (
      recurring: recurringTotal,
      loans: loansTotal,
      cards: cardsTotal,
      lended: lendedTotal,
      total: recurringTotal + loansTotal + cardsTotal + lendedTotal,
    );
  }

  /// Unsettled lent money records expected to be repaid on [day].
  List<LendedMoney> lendedDueOnDay(DateTime day) {
    return lended.where((m) =>
        !m.isSettled &&
        m.dueDate != null &&
        m.dueDate!.year == day.year &&
        m.dueDate!.month == day.month &&
        m.dueDate!.day == day.day).toList();
  }

  /// Number of zero-spend days in [month] up to [referenceDate] (or end of month).
  int zeroSpendDaysCount(DateTime month, [DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final totalDaysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final int maxDay;
    if (month.year == now.year && month.month == now.month) {
      maxDay = now.day.clamp(1, totalDaysInMonth);
    } else if (month.isBefore(DateTime(now.year, now.month, 1))) {
      maxDay = totalDaysInMonth;
    } else {
      return 0;
    }

    int zeroDays = 0;
    for (int d = 1; d <= maxDay; d++) {
      final dayDate = DateTime(month.year, month.month, d);
      if (dayExpense(dayDate) <= 0.001) {
        zeroDays++;
      }
    }
    return zeroDays;
  }

  /// Total expense for the whole [month] converted to main currency.
  double monthTotalExpense(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return FinancialAggregations.periodTotals(
      transactions,
      start: start,
      end: end,
      resolveCurrency: txCurrency,
      convert: convertToMain,
    ).expense;
  }

  /// Total income for the whole [month] converted to main currency.
  double monthTotalIncome(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return FinancialAggregations.periodTotals(
      transactions,
      start: start,
      end: end,
      resolveCurrency: txCurrency,
      convert: convertToMain,
    ).income;
  }

  /// Cash on hand right now (liquid cash and bank accounts, main currency).
  /// Cash he can actually spend: the liquid accounts he has not flagged as
  /// set aside. A forecast that opens with reserved money predicts a month he
  /// does not have.
  ///
  /// An account below zero is money owed, not money held: it takes its debt
  /// off this figure instead of being left out of it. Only adding the positive
  /// balances meant an overdraft cost him nothing here, so every figure read
  /// off this one - Available, what is safe to spend, the forecast's opening
  /// balance and every month after it - behaved as though the debt was not
  /// there.
  ///
  /// A card is not that kind of account. Credit cards and paylater accounts are
  /// left out whether they are above or below zero: what they owe is a
  /// liability on the Worth side, not cash that has left his hand, and counting
  /// it here as well would take the same debt off twice. Leaving only credit
  /// cards out meant a paylater balance came off Available while a credit-card
  /// balance of the same size did not, so the two are read by one test now.
  double get availableCashNow => accounts
      .where((a) =>
          a.balance != 0 &&
          !a.isGold &&
          !a.isDebit &&
          !a.isCreditLike &&
          !a.excludeFromTotal &&
          !a.excludeFromBankTotal &&
          !a.setAside)
      .fold(0.0, (sum, a) => sum + convertToMain(a.balance, a.currency));

  /// Builds the rolling three-month cash-flow plan in main currency.
  ///
  /// Every figure comes from data the app already keeps: account balances,
  /// recurring payments, installment plans, loan schedules, credit-card
  /// statements, savings goals and real spending history.
  // ── Gam3ya ───────────────────────────────────────────────────────────
  Future<void> addGam3ya(Gam3ya g) async {
    await _serializeMutation(() async {
      await DBHelper.insertGam3ya(g);
      gam3yas = await DBHelper.getGam3yas();
      notifyListeners();
      await _scheduleGam3yaReminder(g);
    });
  }

  Future<void> updateGam3ya(Gam3ya g) async {
    await _serializeMutation(() async {
      await DBHelper.updateGam3ya(g);
      gam3yas = await DBHelper.getGam3yas();
      notifyListeners();
      await _scheduleGam3yaReminder(g);
    });
  }

  Future<void> _scheduleGam3yaReminder(Gam3ya g) async {
    try {
      await _notif.cancelReminder(g.id);
      if (!g.reminderEnabled) return;
      final next = gam3yaNextDueDate(g);
      if (next != null) {
        await _notif.scheduleGam3yaReminder(g, next, settings.currency);
      }
    } catch (_) {}
  }

  Future<void> deleteGam3ya(String id) async {
    await _serializeMutation(() async {
      await DBHelper.deleteGam3ya(id);
      gam3yas = await DBHelper.getGam3yas();
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      notifyListeners();
      try {
        await _notif.cancelReminder(id);
      } catch (_) {}
    });
  }

  /// Payments recorded against one circle, ordered by period.
  List<Gam3yaPaymentRecord> gam3yaPaymentsFor(String gam3yaId) {
    final rows =
        gam3yaPayments
            .where((p) => p.gam3yaId == gam3yaId && p.monthIndex >= 0)
            .toList();
    rows.sort((a, b) => a.monthIndex.compareTo(b.monthIndex));
    return rows;
  }

  /// Open contributions in due order. Pre-tracking payments and any recorded
  /// decision (including an explicit skip) are excluded by period index.
  Iterable<int> gam3yaUndecidedIndices(Gam3ya g) sync* {
    final decided = {for (final p in gam3yaPaymentsFor(g.id)) p.monthIndex};
    for (var i = g.monthsPaid; i < g.durationMonths; i++) {
      if (!decided.contains(i)) yield i;
    }
  }

  int? gam3yaNextDueIndex(Gam3ya g) => gam3yaUndecidedIndices(g).firstOrNull;

  DateTime? gam3yaNextDueDate(Gam3ya g) {
    final index = gam3yaNextDueIndex(g);
    return index == null ? null : g.dueDateForMonth(index);
  }

  /// Count of app-tracked paid contributions (excludes the manually
  /// entered pre-tracking baseline).
  int gam3yaTrackedPaid(String gam3yaId) => gam3yaPayments
      .where((p) => p.gam3yaId == gam3yaId && p.monthIndex >= 0 && !p.isSkipped)
      .length;

  /// Category for a gam3ya contribution: by source, never the last used one.
  // Title keywords -> his Cashew categories (checked after the source).
  static const _keywordRules = <String, String>{
    r'electric|water bill|gas bill|utilit': 'cw_bills_utilities',
    r'internet|wifi|landline|telecom|vodafone|orange|etisalat|\bwe\b': 'cw_bills_telecom',
    r'recharge|top.?up|mobile': 'cw_bills_mobile',
    r'netflix|spotify|youtube|shahid|subscription|icloud|google one|anghami': 'cw_bills_subs',
    r'grocer|supermarket|carrefour|spinneys|hyper': 'cw_food_grocery',
    r'cafe|coffee|starbucks|tea\b': 'cw_food_cafes',
    r'pizza|burger|kfc|mcdonald|fast food': 'cw_food_fastfood',
    r'restaurant|lunch|dinner|breakfast|food': 'cw_food_restaurants',
    r'pharmacy|medicine|drug': 'cw_health_pharmacy',
    r'hospital|clinic|doctor': 'cw_health_hospitals',
    r'gym|fitness': 'cw_health_fitness',
    r'uber|careem|taxi|metro|microbus|bus\b': 'cw_transport_public',
    r'fuel|petrol|benzine|gas station': 'cw_vehicle_fuel',
    r'zakat|charity|sadaqa': 'cw_general_zakat',
    r'fine|tax|fees': 'cw_general_taxes',
    r'gam3ya|gameya|جمعية': 'cw_fin_gam3ya',
    r'taqseet|installment|instalment|valu|قسط|تقسيط': 'cw_fin_taqseet',
    r'loan|debt|repay': 'cw_fin_loans',
    r'salary|مرتب': 'cw_inc_salary',
    r'bonus': 'cw_inc_bonus',
    r'commission': 'cw_inc_commission',
    r'refund': 'cw_inc_refunds',
  };

  /// Category for an auto-generated transaction: source first (his Financial
  /// Obligations folder), then title keywords, then [fallbackId], then the
  /// type's General/Misc bucket. Never the last-used category.
  String autoCategoryFor({
    String? source,
    String title = '',
    String type = 'expense',
    String? fallbackId,
  }) {
    switch (source) {
      case 'gam3ya_contribution':
        return 'cw_fin_gam3ya';
      case 'gam3ya_payout':
        return 'sys_gam3ya_payout';
      case 'loan_instalment':
      case 'loan_disbursement':
        return 'cw_fin_loans';
      case 'instalment':
        return 'cw_fin_taqseet';
    }
    final t = title.toLowerCase();
    for (final e in _keywordRules.entries) {
      if (!RegExp(e.key).hasMatch(t)) continue;
      final cat = categories.where((c) => c.id == e.value).firstOrNull;
      if (cat != null && cat.type == type) return cat.id;
    }
    if (fallbackId != null &&
        fallbackId.isNotEmpty &&
        categories.any((c) => c.id == fallbackId)) {
      return fallbackId;
    }
    return type == 'income' ? 'cw_inc_received' : 'cw_general_misc';
  }

  String _gam3yaCategoryId() => 'cw_fin_gam3ya';

  /// Skips contribution period [monthIndex] on its own due date, with no
  /// transaction. A skipped period never counts as paid.
  Future<void> skipGam3yaMonth(Gam3ya g, int monthIndex,
      {DateTime? date}) async {
    await _serializeMutation(() async {
      await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: newId(),
        gam3yaId: g.id,
        monthIndex: monthIndex,
        transactionId: null,
        date: date ?? g.dueDateForMonth(monthIndex),
        amount: 0,
        currency: g.currency.isEmpty ? settings.currency : g.currency,
        notes: 'skipped',
      ));
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  /// Records the payout the user receives on their turn: an income-side
  /// transaction in [accountId] that raises its balance, then marks the
  /// circle's payout received.
  /// The logged payout of [gam3yaId], if it was recorded through the app.
  Gam3yaPaymentRecord? gam3yaPayoutRecord(String gam3yaId) => gam3yaPayments
      .where((p) => p.gam3yaId == gam3yaId && p.monthIndex < 0)
      .firstOrNull;

  /// Marks the payout unreceived: removes its transaction (balance restored)
  /// or, for a payout flagged before logs existed, just clears the flag.
  Future<void> undoGam3yaPayout(Gam3ya g) async {
    final rec = gam3yaPayoutRecord(g.id);
    if (rec?.transactionId != null &&
        transactions.any((t) => t.id == rec!.transactionId)) {
      await deleteTransaction(rec!.transactionId!);
      return;
    }
    await _serializeMutation(() async {
      if (rec != null) {
        await DBHelper.deleteGam3yaPaymentsByTransaction(rec.transactionId ?? '');
      }
      await DBHelper.updateGam3ya(g.copyWith(payoutReceived: false));
      gam3yas = await DBHelper.getGam3yas();
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      notifyListeners();
    });
  }

  Future<void> editGam3yaPayout(Gam3ya g,
      {required String accountId,
      required DateTime date,
      required double amount,
      String notes = '',
      double feeAmount = 0,
      String? feeAccountId}) async {
    // The payout's transaction is replaced rather than edited, and its fee row
    // goes with the old one, so the fee has to be handed to the new payout or
    // an edit would quietly delete it.
    await undoGam3yaPayout(g);
    final fresh = gam3yas.firstWhere((x) => x.id == g.id);
    await receiveGam3yaPayout(fresh,
        accountId: accountId,
        date: date,
        amount: amount,
        notes: notes,
        feeAmount: feeAmount,
        feeAccountId: feeAccountId);
  }

  /// Flags the payout received without creating a transaction or touching any
  /// account (status only, no money deposited).
  Future<void> markGam3yaPayoutReceivedOnly(Gam3ya g) async {
    await _serializeMutation(() async {
      await DBHelper.updateGam3ya(g.copyWith(payoutReceived: true));
      gam3yas = await DBHelper.getGam3yas();
      notifyListeners();
      updateHomeWidgets();
    });
  }

  Future<void> receiveGam3yaPayout(Gam3ya g,
      {required String accountId,
      required DateTime date,
      double? amount,
      String notes = '',
      double feeAmount = 0,
      String? feeAccountId}) async {
    await _serializeMutation(() async {
      final currency = g.currency.isEmpty ? settings.currency : g.currency;
      final tx = AppTransaction(
        id: newId(),
        type: 'income',
        amount: amount ?? g.payoutAmount,
        description: '${g.name} payout',
        accountId: accountId,
        categoryId: 'sys_gam3ya_payout',
        date: date,
        currency: currency,
        note: notes,
      );
      final delta = _txDelta(tx, requireRates: true);
      await DBHelper.applyTransactionWithBalance(tx, delta);
      _patchAccountBalance(balanceAccountIdFor(tx.accountId), delta);
      _insertTransactionInMemory(tx);
      // The charge the bank took on the way in: a row inside the payout, in
      // the extra-fees category, debited from the account it was given. The
      // payout still reads as the money that arrived; the fee is what it cost.
      if (feeAmount > 0) {
        final feeTx = _buildFeeTx(
          parent: tx,
          feeAmount: feeAmount,
          feeAccountId: feeAccountId ?? tx.accountId,
        );
        final feeBalId = balanceAccountIdFor(feeTx.accountId);
        await DBHelper.applyTransactionWithBalance(feeTx, -feeAmount);
        _patchAccountBalance(feeBalId, -feeAmount);
        _insertTransactionInMemory(feeTx);
      }
      // Link the payout transaction to its circle (monthIndex -1 = payout).
      await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: newId(),
        gam3yaId: g.id,
        monthIndex: -1,
        transactionId: tx.id,
        date: date,
        amount: tx.amount,
        currency: currency,
        accountId: accountId,
        notes: notes,
      ));
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      final updated = g.copyWith(payoutReceived: true);
      await DBHelper.updateGam3ya(updated);
      gam3yas = await DBHelper.getGam3yas();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// Edits a recorded period: replaces its transaction with the new values
  /// (or turns it into a skip / back into a payment).
  Future<void> editGam3yaPeriod(Gam3yaPaymentRecord p,
      {required bool paid,
      required DateTime date,
      double? amount,
      String? accountId,
      bool noTransaction = false,
      String notes = ''}) async {
    final g = gam3yas.where((x) => x.id == p.gam3yaId).firstOrNull;
    if (g == null) return;
    await unmarkGam3yaMonthPaid(p);
    if (paid) {
      await markGam3yaMonthPaid(g, p.monthIndex,
          noTransaction: noTransaction,
          accountId: accountId ?? p.accountId ?? g.accountId,
          date: date,
          amount: amount,
          notes: notes);
    } else {
      await skipGam3yaMonth(g, p.monthIndex, date: date);
    }
  }

  /// Marks contribution period [monthIndex] of [g] paid: creates the
  /// expense transaction in the linked account and records the payment.
  Future<void> markGam3yaMonthPaid(Gam3ya g, int monthIndex,
      {String? accountId,
      DateTime? date,
      double? amount,
      bool noTransaction = false,
      String notes = ''}) async {
    if (!noTransaction && accountId == null && g.accountId == null) return;
    if (noTransaction) {
      // Debt-side only: the period is recorded as paid, no transaction and no
      // account balance change.
      await _serializeMutation(() async {
        await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord(
          id: newId(),
          gam3yaId: g.id,
          monthIndex: monthIndex,
          transactionId: null,
          date: date ?? DateTime.now(),
          amount: amount ?? g.monthlyAmount,
          currency: g.currency.isEmpty ? settings.currency : g.currency,
          accountId: null,
          notes: notes,
        ));
        gam3yaPayments = await DBHelper.getGam3yaPayments();
        notifyListeners();
        updateHomeWidgets();
        await _scheduleGam3yaReminder(g);
      });
      return;
    }
    await _serializeMutation(() async {
      final useAccount = accountId ?? g.accountId!;
      final currency =
          g.currency.isEmpty ? settings.currency : g.currency;
      final tx = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: amount ?? g.monthlyAmount,
        description: '${g.name} (${monthIndex + 1}/${g.durationMonths})',
        accountId: useAccount,
        categoryId: _gam3yaCategoryId(),
        date: date ?? DateTime.now(),
        currency: currency,
        note: notes,
      );
      final delta = _txDelta(tx, requireRates: true);
      await DBHelper.applyTransactionWithBalance(tx, delta);
      _patchAccountBalance(balanceAccountIdFor(tx.accountId), delta);
      _insertTransactionInMemory(tx);

      await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord(
        id: newId(),
        gam3yaId: g.id,
        monthIndex: monthIndex,
        transactionId: tx.id,
        date: tx.date,
        amount: tx.amount,
        currency: currency,
        accountId: useAccount,
        notes: notes,
      ));
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
      await _scheduleGam3yaReminder(g);
    });
  }

  /// Removes a recorded payment and its linked transaction (reversing the
  /// account balance).
  Future<void> unmarkGam3yaMonthPaid(Gam3yaPaymentRecord p) async {
    await _serializeMutation(() async {
      final tx = transactions
          .where((t) => t.id == p.transactionId)
          .firstOrNull;
      if (tx != null) {
        final delta = _txDelta(tx, reverse: true);
        final balAccId = balanceAccountIdFor(tx.accountId);
        await DBHelper.applyDeleteTransactionWithBalance(
            tx.id, balAccId, delta);
        _patchAccountBalance(balAccId, delta);
        transactions = transactions.where((t) => t.id != tx.id).toList();
      } else if (p.transactionId != null) {
        await DBHelper.deleteTransaction(p.transactionId!);
      }
      await DBHelper.deleteGam3yaPayment(p.id);
      gam3yaPayments = await DBHelper.getGam3yaPayments();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  /// Auto-pay: for circles with autoPay on and a linked account, records
  /// every contribution period whose due date has passed. Idempotent.
  Future<void> checkAndProcessGam3yaAutoPay() async {
    final now = DateTime.now();
    for (final g in List<Gam3ya>.from(gam3yas)) {
      if (!g.autoPay || g.accountId == null) continue;
      final paid = gam3yaPaymentsFor(g.id)
          .map((p) => p.monthIndex)
          .toSet();
      // The first [monthsPaid] contributions were paid before tracking began;
      // charging them again would debit the account twice.
      for (var i = g.monthsPaid < 0 ? 0 : g.monthsPaid;
          i < g.durationMonths;
          i++) {
        if (paid.contains(i)) continue;
        final due = g.dueDateForMonth(i);
        if (due.isAfter(now)) break;
        await markGam3yaMonthPaid(g, i, date: due);
      }
    }
  }

  /// How far the Outlook screen looks ahead. Twelve months covers a full
  /// annual cycle of bills (the ones that fall every two months, the yearly
  /// renewals) and a circle's turn, so a dip in month five is not invisible.
  static const int outlookHorizonMonths = 12;

  /// Dated lines the forecast engine cannot derive on its own: جمعية
  /// contributions for the whole circle, the pot it pays out on the user's
  /// turn, and money borrowed from a person with a due date.
  ///
  /// Past periods are included too, so the variable-spend estimate can tell a
  /// circle contribution apart from ordinary spending instead of counting it
  /// twice. The month expansion drops whatever is already behind.
  List<ForecastItem> plannedExtras({DateTime? today}) {
    final now = today ?? DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final out = <ForecastItem>[];
    // Money he is already behind on is money he still has to find. The plan
    // keeps only lines dated today or later, so an instalment from last month
    // was simply absent from safe to spend and he was planning without it.
    // Each overdue instalment gets one line dated today, at what is still
    // unpaid for it.
    for (final o in overdueLoanInstalments(today: todayDate)) {
      out.add(ForecastItem(
        label: o.loan.name,
        date: todayDate,
        amount: convertToMain(o.amount, o.loan.currency),
        kind: ForecastItemKind.loan,
        source: ForecastSource.loan,
      ));
    }
    for (final g in gam3yas) {
      final currency = g.currency.isNotEmpty ? g.currency : settings.currency;
      // No turn month means the pot has no date, so the instalments have no
      // counterpart. Counting them alone invents a deficit; counting the pot as
      // zero is the wrong number. The circle is left out and the card says so.
      if (!g.payoutReceived && g.payoutDate == null) continue;
      if (g.monthlyAmount > 0) {
        final amount = convertToMain(g.monthlyAmount, currency);
        for (var i = 0; i < g.durationMonths; i++) {
          out.add(ForecastItem(
            label: g.name,
            date: g.dueDateForMonth(i),
            amount: amount,
            kind: ForecastItemKind.recurring,
            source: ForecastSource.gam3ya,
          ));
        }
      }
      // A circle is savings, not spending: the contributions leave the account
      // and the pot comes back on the user's turn. Counting the instalments
      // without the payout shows a deficit the account never actually has.
      if (!g.payoutReceived) {
        final pot = convertToMain(g.payoutAmount, currency);
        final due = g.payoutDate;
        if (pot > 0 && due != null && !due.isBefore(todayDate)) {
          out.add(ForecastItem(
            label: '${g.name} payout',
            date: due,
            amount: pot,
            kind: ForecastItemKind.income,
            source: ForecastSource.gam3ya,
          ));
        }
      }
    }
    for (final l in lended) {
      if (l.type != 'borrowed' || l.isSettled || l.dueDate == null) continue;
      out.add(ForecastItem(
        label: personById(l.personId)?.name ?? '',
        date: l.dueDate!,
        amount: convertToMain(
          l.outstanding,
          l.currency.isNotEmpty ? l.currency : settings.currency,
        ),
        kind: ForecastItemKind.loan,
        source: ForecastSource.person,
      ));
    }
    return out;
  }

  /// The day a circle's pot was actually recorded as received, when the app
  /// has a transaction for it. A circle marked received without a transaction
  /// has no date, and its turn cannot be derived from anything.
  DateTime? gam3yaPayoutDate(String gam3yaId) {
    for (final p in gam3yaPayments) {
      if (p.gam3yaId == gam3yaId && p.monthIndex == -1) return p.date;
    }
    return null;
  }

  /// The turn a circle's own data points at: the period its recorded payout
  /// lands in. Null when there is no payout date to read it from, which leaves
  /// the field for him rather than inventing a position.
  int? derivedGam3yaTurn(Gam3ya g) =>
      g.hasTurn ? g.turnMonth : g.derivedTurnMonth(gam3yaPayoutDate(g.id));

  /// Circles the forecast has to assume never pay out: no turn set inside the
  /// circle, or a turn that has already passed with the pot still marked as not
  /// received. Naming them is what keeps a low point honest.
  List<String> payoutGaps({DateTime? today}) {
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final out = <String>[];
    for (final g in gam3yas) {
      if (g.payoutReceived || g.payoutAmount <= 0) continue;
      final due = g.payoutDate;
      if (due != null && due.isBefore(day)) out.add(g.name);
    }
    return out;
  }

  /// The circles kept out of the forecast because no turn month is set on
  /// them, so the card can name them without asking him to go and set one.
  List<String> leftOutNoTurn({DateTime? today}) => [
        for (final g in gam3yas)
          if (!g.payoutReceived && g.payoutDate == null && g.payoutAmount > 0)
            g.name,
      ];

  /// One set of inputs for every forecast on the Outlook screen, so the
  /// headline, the monthly cards and the what-if can never be built from
  /// different numbers.
  ForecastInputs forecastInputs({required DateTime now, int months = 3}) {
    String accountCurrency(String? id) {
      if (id == null) return settings.currency;
      final acc = accountById(id);
      final cur = acc?.currency ?? '';
      return cur.isEmpty ? settings.currency : cur;
    }

    final cardStatements = <CreditCardStatement>[
      for (final a in accounts)
        if (a.isCredit) getCreditCardStatement(a),
    ];

    final history = <String, double>{};
    for (var i = 3; i >= 1; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      history[monthKey(m)] = monthTotalExpense(m);
    }

    // A paused series is not going to be charged, and the calendar and the
    // forward total already skip it. Passing it here left safe to spend and
    // the monthly cards planning for a bill he had switched off.
    final activeRecurring = [
      for (final r in recurring)
        if (!isRecurringPaused(r.id)) r,
    ];

    return ForecastInputs(
      today: now,
      months: months,
      openingBalance: availableCashNow,
      recurring: activeRecurring,
      loans: loans,
      cards: cardStatements,
      savingsGoals: savingsGoals,
      monthlyExpenseHistory: history,
      minCashReserve: settings.minCashReserve,
      recurringAmount: (r) => convertToMain(r.amount, accountCurrency(r.accountId)),
      loanAmount: (l) => convertToMain(l.monthlyPayment, l.currency),
      loanAmountFor: (l, due) =>
          convertToMain(loanUnpaidFor(l, due), l.currency),
      loanSettledOn: (l, due) => loanMonthSettled(l, due),
      savingsAmount: (g) {
        final remaining = g.targetAmount - g.currentAmount;
        if (remaining <= 0) return 0.0;
        final planned = g.monthlyTarget;
        if (planned != null && planned > 0) {
          return convertToMain(
            planned > remaining ? remaining : planned,
            g.currency,
          );
        }
        final target = g.targetDate;
        if (target == null) return 0.0;
        final monthsLeft =
            ((target.year - now.year) * 12 + (target.month - now.month));
        if (monthsLeft <= 0) return 0.0;
        return convertToMain(remaining / monthsLeft, g.currency);
      },
      extraItems: plannedExtras(today: now),
      assumedNoPayout: payoutGaps(today: now),
      leftOutNoTurn: leftOutNoTurn(today: now),
      salaryLabels: [
        for (final r in activeRecurring)
          if (r.paymentType == 'income' && r.freqUnit == 'months') r.name,
      ],
    );
  }

  List<ForecastMonth> buildOutlook({int months = 3, DateTime? today}) {
    final now = today ?? DateTime.now();
    return buildForecast(forecastInputs(now: now, months: months));
  }

  /// The practical cash-flow view: the lowest point of the whole forecast
  /// against the reserve, what is committed until the next payday, and what is
  /// coming up. Safe to spend comes from the horizon, so a bill due next month
  /// cannot leave a comfortable green figure on the card today.
  CashFlowPlan buildCashFlowPlanView({DateTime? today}) {
    final now = today ?? DateTime.now();
    return buildCashFlowPlan(
      forecastInputs(now: now, months: outlookHorizonMonths),
    );
  }

  /// Computes monthly story digest metrics for Expensy Wrapped.
  ExpensyWrappedData getWrappedData(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final totalDays = DateTime(month.year, month.month + 1, 0).day;
    final inflow = monthTotalIncome(month);
    final outflow = monthTotalExpense(month);
    final net = inflow - outflow;
    final savingsRate =
        inflow > 0 ? ((net / inflow) * 100).clamp(0.0, 100.0) : 0.0;
    final zeroDays = zeroSpendDaysCount(month);

    final monthExpenses = transactions
        .where((t) =>
            t.type == 'expense' &&
            !isExcludedFromReporting(t) &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end))
        .toList();

    // Top spending category (rolled up to root parent category, including splits)
    final Map<String, double> catTotals = {};
    for (final t in monthExpenses) {
      final acct = accountById(t.accountId);
      final txCur = t.currency.isNotEmpty
          ? t.currency
          : (acct?.currency ?? settings.currency);
      if (isTransactionSplit(t.id)) {
        for (final s in getSplits(t.id)) {
          if (s.categoryId.isEmpty) continue;
          final rootId = rootCategoryIdOf(s.categoryId);
          final amt = convertToMain(s.amount, txCur);
          catTotals[rootId] = (catTotals[rootId] ?? 0.0) + amt;
        }
      } else if (t.categoryId.isNotEmpty) {
        final rootId = rootCategoryIdOf(t.categoryId);
        final amt = convertToMain(t.amount, txCur);
        catTotals[rootId] = (catTotals[rootId] ?? 0.0) + amt;
      }
    }

    // Loan interest is part of the month's outflow (monthTotalExpense
    // includes it); count it in its category too so the top-category share
    // is measured against the same total.
    for (final i in loanInterestItems()) {
      if (i.date.isBefore(start) || !i.date.isBefore(end)) continue;
      final amt = convertToMain(i.amount, i.currency);
      final rootId = rootCategoryIdOf('cw_fin_loans');
      catTotals[rootId] = (catTotals[rootId] ?? 0.0) + amt;
    }

    String? topCatId;
    double topCatAmt = 0.0;
    for (final entry in catTotals.entries) {
      if (entry.value > topCatAmt) {
        topCatAmt = entry.value;
        topCatId = entry.key;
      }
    }
    final topCatPct =
        outflow > 0 ? (topCatAmt / outflow * 100).clamp(0.0, 100.0) : 0.0;

    // Single biggest splurge
    AppTransaction? biggest;
    double biggestAmt = 0.0;
    for (final t in monthExpenses) {
      final acct = accountById(t.accountId);
      final txCur = t.currency.isNotEmpty
          ? t.currency
          : (acct?.currency ?? settings.currency);
      final amt = convertToMain(t.amount, txCur);
      if (amt > biggestAmt) {
        biggestAmt = amt;
        biggest = t;
      }
    }

    return ExpensyWrappedData(
      month: month,
      totalInflow: inflow,
      totalOutflow: outflow,
      netSaved: net,
      savingsRate: savingsRate,
      topCategoryId: topCatId,
      topCategoryAmount: topCatAmt,
      topCategoryPercent: topCatPct,
      biggestSplurge: biggest,
      biggestSplurgeAmount: biggestAmt,
      zeroSpendDays: zeroDays,
      totalDaysInMonth: totalDays,
    );
  }

  // ── Savings Goals ──────────────────────────────────────────────────────────

  double get totalSaved {
    double sum = 0.0;
    for (final g in savingsGoals) {
      sum += convertToMain(g.currentAmount, g.currency);
    }
    return sum;
  }

  double goalProgress(SavingsGoal g) {
    if (g.targetAmount <= 0) return 0.0;
    return (g.currentAmount / g.targetAmount).clamp(0.0, 1.0);
  }

  Future<void> addSavingsGoal(SavingsGoal g) async {
    await DBHelper.insertSavingsGoal(g);
    await logActivity('added', 'goal', g.id, g.name);
    savingsGoals = await DBHelper.getSavingsGoals();
    notifyListeners();
  }

  Future<void> updateSavingsGoal(SavingsGoal g) async {
    await DBHelper.updateSavingsGoal(g);
    await logActivity('edited', 'goal', g.id, g.name);
    savingsGoals = await DBHelper.getSavingsGoals();
    notifyListeners();
  }

  Future<void> deleteSavingsGoal(String id) async {
    for (final w in wishlist.where((w) => w.goalId == id)) {
      await DBHelper.updateWishlist(w.copyWith(clearGoalId: true));
    }
    wishlist = await DBHelper.getWishlist();
    await DBHelper.deleteSavingsGoal(id);
    savingsGoals = await DBHelper.getSavingsGoals();
    notifyListeners();
  }

  Future<VoidCallback> deleteSavingsGoalWithUndo(String id) async {
    final s = savingsGoals.firstWhereOrNull((s) => s.id == id);
    if (s == null) return () async {};
    await deleteSavingsGoal(id);
    return () async {
      await addSavingsGoal(s);
    };
  }

  List<SavingsContribution> contributionsFor(String goalId) {
    return savingsContributions.where((c) => c.goalId == goalId).toList();
  }

  /// Deletes a savings contribution or withdrawal, reversing its effect on
  /// the linked account balance and the goal's saved amount.
  Future<void> deleteSavingsContribution(String id) async {
    await _serializeMutation(() async {
      final c = savingsContributions.where((x) => x.id == id).firstOrNull;
      if (c == null) return;
      final goal = savingsGoals.where((g) => g.id == c.goalId).firstOrNull;
      final acc = accountById(c.accountId);
      if (acc != null) {
        final accAmount = convertBetween(c.amount,
                goal?.currency ?? settings.currency, acc.currency) ??
            c.amount;
        // A contribution moved money OUT of the account; a withdrawal moved it IN.
        await _updateAccountBalance(
            acc.id, c.type == 'contribution' ? accAmount : -accAmount);
      }
      if (goal != null) {
        var newAmount = goal.currentAmount +
            (c.type == 'contribution' ? -c.amount : c.amount);
        if (newAmount < 0) newAmount = 0;
        var updated = goal.copyWith(currentAmount: newAmount);
        if (updated.isCompleted && updated.currentAmount < updated.targetAmount) {
          updated =
              updated.copyWith(isCompleted: false, clearCompletedAt: true);
        }
        await DBHelper.updateSavingsGoal(updated);
        savingsGoals = await DBHelper.getSavingsGoals();
      }
      await DBHelper.deleteSavingsContribution(id);
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  /// [deleteSavingsContribution] with an undo callback that re-inserts the
  /// record and re-applies its balance and goal effects.
  Future<VoidCallback> deleteSavingsContributionWithUndo(String id) async {
    final record = savingsContributions.firstWhereOrNull((c) => c.id == id);
    if (record == null) return () async {};
    await deleteSavingsContribution(id);
    return () async {
      await _serializeMutation(() async {
        final goal =
            savingsGoals.where((g) => g.id == record.goalId).firstOrNull;
        final acc = accountById(record.accountId);
        if (acc != null) {
          final accAmount = convertBetween(record.amount,
                  goal?.currency ?? settings.currency, acc.currency) ??
              record.amount;
          await _updateAccountBalance(acc.id,
              record.type == 'contribution' ? -accAmount : accAmount);
        }
        if (goal != null) {
          var newAmount = goal.currentAmount +
              (record.type == 'contribution' ? record.amount : -record.amount);
          if (newAmount < 0) newAmount = 0;
          var updated = goal.copyWith(currentAmount: newAmount);
          if (!updated.isCompleted &&
              updated.currentAmount >= updated.targetAmount) {
            updated = updated.copyWith(
                isCompleted: true, completedAt: DateTime.now());
          }
          await DBHelper.updateSavingsGoal(updated);
          savingsGoals = await DBHelper.getSavingsGoals();
        }
        await DBHelper.insertSavingsContribution(record);
        savingsContributions = await DBHelper.getAllSavingsContributions();
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  Future<void> contributeToGoal({
    required String goalId,
    required String fromAccountId,
    required double amount,
    String note = '',
  }) async {
    await _serializeMutation(() async {
      final goal = savingsGoals.firstWhere((g) => g.id == goalId);
      final fromAcc = accountById(fromAccountId);
      if (fromAcc == null) return;
      
      // Amount is in the account's currency, we need to convert it to goal's currency.
      // Never guess 1:1 when rates are missing: that silently corrupts the goal.
      final double goalAmount = convertBetween(amount, fromAcc.currency, goal.currency) ??
          (throw const RatesUnavailableException());
      
      final contrib = SavingsContribution(
        id: newId(),
        goalId: goalId,
        amount: goalAmount,
        accountId: fromAccountId,
        type: 'contribution',
        date: DateTime.now(),
        note: note,
      );

      await DBHelper.insertSavingsContribution(contrib);
      await _updateAccountBalance(fromAccountId, -amount);
      
      final wasCompleted = goal.isCompleted;
      var updatedGoal = goal.copyWith(currentAmount: goal.currentAmount + goalAmount);
      
      if (!wasCompleted && updatedGoal.currentAmount >= updatedGoal.targetAmount) {
        updatedGoal = updatedGoal.copyWith(isCompleted: true, completedAt: DateTime.now());
        if (settings.budgetAlertsEnabled) {
          await _budgetNotif.showGoalCompleted(updatedGoal);
        }
      }
      
      await DBHelper.updateSavingsGoal(updatedGoal);
      savingsGoals = await DBHelper.getSavingsGoals();
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
    });
  }

  Future<void> withdrawFromGoal({
    required String goalId,
    required String toAccountId,
    required double amount, // amount in goal currency
    String note = '',
  }) async {
    await _serializeMutation(() async {
      final goal = savingsGoals.firstWhere((g) => g.id == goalId);
      final toAcc = accountById(toAccountId);
      if (toAcc == null) return;
      
      // Cannot withdraw more than we have
      if (amount > goal.currentAmount) return;

      final double accountAmount = convertBetween(amount, goal.currency, toAcc.currency) ??
          (throw const RatesUnavailableException());
      
      final withdrawal = SavingsContribution(
        id: newId(),
        goalId: goalId,
        amount: amount,
        accountId: toAccountId,
        type: 'withdrawal',
        date: DateTime.now(),
        note: note,
      );

      await DBHelper.insertSavingsContribution(withdrawal);
      await _updateAccountBalance(toAccountId, accountAmount);
      
      var updatedGoal = goal.copyWith(currentAmount: goal.currentAmount - amount);
      
      if (updatedGoal.isCompleted && updatedGoal.currentAmount < updatedGoal.targetAmount) {
        updatedGoal = updatedGoal.copyWith(isCompleted: false, clearCompletedAt: true);
      }
      
      await DBHelper.updateSavingsGoal(updatedGoal);
      savingsGoals = await DBHelper.getSavingsGoals();
      savingsContributions = await DBHelper.getAllSavingsContributions();
      notifyListeners();
    });
  }

  // ── Loans ────────────────────────────────────────────────────────────
  /// Converts [amount] from [fromCurrency] into the currency of account
  /// [accountId]. Throws [RatesUnavailableException] when the currencies
  /// differ and no rate is available: guessing 1:1 would corrupt balances.
  double _amountForAccount(double amount, String fromCurrency, String accountId) {
    final acc = accountById(accountId);
    if (acc == null || acc.currency == fromCurrency) return amount;
    return convertBetween(amount, fromCurrency, acc.currency) ??
        (throw const RatesUnavailableException());
  }

  /// Adds a loan. [alreadyPaid] is how many instalments he had already paid
  /// before the loan reached the app: they are written as real payment rows,
  /// at the schedule's own amounts and dates, so the schedule is true from the
  /// first day and the overdue scan cannot greet him as behind on a loan he
  /// just entered. They carry no account - he paid them outside the app, and a
  /// row with an account would move that balance retroactively - and they are
  /// marked 'seeded', so the log never claims he logged them.
  Future<void> addLoan(Loan l, {int alreadyPaid = 0}) async {
    await _serializeMutation(() async {
      await DBHelper.insertLoan(l);
      if (l.transferAccountId != null) {
      await logActivity('added', 'loan', l.id, l.name);
        await _updateAccountBalance(l.transferAccountId!,
            _amountForAccount(l.principal, l.currency, l.transferAccountId!));
      }
      final seed = alreadyPaid.clamp(0, l.durationMonths);
      for (var i = 0; i < seed; i++) {
        final month = loanScheduleMonth(l, i);
        await DBHelper.insertLoanPayment(LoanPayment(
          id: '${l.id}_seed_$i',
          loanId: l.id,
          date: loanInstalmentDay(l, month),
          amount: l.paymentForMonth(i),
          currency: l.currency,
          accountId: null,
          settledMonth: scheduleMonthKey(month),
          origin: 'seeded',
        ));
      }
      loanPayments = await DBHelper.getAllLoanPayments();
      var stored = l;
      if (seed > 0) {
        // Every instalment answered means there is nothing left to ask for.
        if (seed >= l.durationMonths) {
          stored = l.copyWith(isSettled: true);
          await DBHelper.updateLoan(stored);
        }
      }
      loans = await DBHelper.getLoans();
      notifyListeners();
      recordNetWorthSnapshot();
      if (stored.reminderEnabled && !stored.isSettled) {
        await _loanNotif.scheduleReminder(stored);
      }
    });
  }

  /// The settled months this term edit would strand, oldest first.
  ///
  /// A payment records the month it settled, not the index it sat at, so the
  /// row keeps its meaning when the schedule changes. That cuts both ways: a
  /// shorter term, a later start or a different reminder day can put a month
  /// he has already paid outside the schedule the loan would have after the
  /// edit, and nothing on the loan would answer for it any more. Those months
  /// are returned here, so the edit can be refused and the refusal can name
  /// them instead of applying it and leaving them orphaned.
  ///
  /// Only what this edit strands counts. A month that was already outside the
  /// old schedule was stranded by an earlier change - 1.22.7.2.151 could write
  /// one, since it stored the settled month without this guard - and refusing
  /// every later edit, a rename included, would leave the loan uneditable over
  /// a state the edit did not create. So a month is named only when it is
  /// settled, outside the new schedule, and inside the old one.
  ///
  /// A row with no settled month is read by its own date instead. That is the
  /// month it answers for already - [loanRowsForMonth] matches it that way -
  /// and the null has two sources: a row written before the column existed,
  /// and a restore of a backup taken before it, since a missing key reads as
  /// null and the migration does not run again on a current database. Reading
  /// the date closes both, so no path strands a month without naming it.
  List<DateTime> loanTermEditStrandedMonths(Loan updated) {
    final old = loans.where((l) => l.id == updated.id).firstOrNull;
    if (old == null) return const [];
    final kept = <String>{
      for (var i = 0; i < updated.durationMonths; i++)
        scheduleMonthKey(loanScheduleMonth(updated, i)),
    };
    final before = <String>{
      for (var i = 0; i < old.durationMonths; i++)
        scheduleMonthKey(loanScheduleMonth(old, i)),
    };
    final stranded = <String, DateTime>{};
    for (final p in loanPayments) {
      if (p.loanId != updated.id) continue;
      final at = p.settledMonth ??
          scheduleMonthKey(DateTime(p.date.year, p.date.month));
      if (kept.contains(at)) continue;
      if (!before.contains(at)) continue;
      final month = monthFromKey(at);
      if (month == null) continue;
      stranded[at] = month;
    }
    final out = stranded.values.toList()
      ..sort((a, b) => a.compareTo(b));
    return out;
  }

  /// The month a schedule key names, or null when the key is not one.
  static DateTime? monthFromKey(String key) {
    final parts = key.split('-');
    if (parts.length != 2) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return null;
    return DateTime(year, month);
  }

  Future<LoanTermEditResult> updateLoan(Loan l) async {
    final stranded = loanTermEditStrandedMonths(l);
    if (stranded.isNotEmpty) return LoanTermEditResult.refused(stranded);

    await _serializeMutation(() async {
      await _loanNotif.cancelReminder(l.id);
      final oldL = loans.firstWhere((x) => x.id == l.id);
      
      // Reverse old principal transfer if any
      if (oldL.transferAccountId != null) {
        await _updateAccountBalance(oldL.transferAccountId!,
            -_amountForAccount(oldL.principal, oldL.currency, oldL.transferAccountId!));
      }
      // Apply new principal transfer if any
      if (l.transferAccountId != null) {
        await _updateAccountBalance(l.transferAccountId!,
            _amountForAccount(l.principal, l.currency, l.transferAccountId!));
      }

      await DBHelper.updateLoan(l);
      loans = await DBHelper.getLoans();
      await logActivity('edited', 'loan', l.id, l.name);
      notifyListeners();
      recordNetWorthSnapshot();
      if (l.reminderEnabled) await _loanNotif.scheduleReminder(l);
    });
    return const LoanTermEditResult.applied();
  }

  Future<void> deleteLoan(String id) async {
    await _serializeMutation(() async {
      await _loanNotif.cancelReminder(id);
      final l = loans.firstWhere((x) => x.id == id);
      
      // Reverse principal transfer if any
      if (l.transferAccountId != null) {
        await _updateAccountBalance(l.transferAccountId!,
            -_amountForAccount(l.principal, l.currency, l.transferAccountId!));
      }

      for (final p in loanPaymentsFor(id)) {
        if (p.accountId != null) {
          await _updateAccountBalance(p.accountId!,
              _amountForAccount(p.amount, p.currency, p.accountId!)); // reverse debit
        }
      }
      await DBHelper.deleteLoan(id);
      loans = await DBHelper.getLoans();
      await logActivity('deleted', 'loan', id,
          loans.firstWhereOrNull((x) => x.id == id)?.name ?? '');
      loanPayments = await DBHelper.getAllLoanPayments();
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLoanWithUndo(String id) async {
    final l = loans.firstWhereOrNull((x) => x.id == id);
    if (l == null) return () async {};
    final payments = loanPaymentsFor(id);
    await deleteLoan(id);
    final tid = await _trashPush('loan', l.name, {
      'loan': l.toMap(),
      'payments': [for (final p in payments) p.toMap()],
    });
    return () async {
      await _trashDrop(tid);
      await _serializeMutation(() async {
        await DBHelper.insertLoan(l);
        if (l.transferAccountId != null) {
          await _updateAccountBalance(l.transferAccountId!,
              _amountForAccount(l.principal, l.currency, l.transferAccountId!));
        }
        for (final p in payments) {
          await DBHelper.insertLoanPayment(p);
          if (p.accountId != null) {
            await _updateAccountBalance(p.accountId!,
                -_amountForAccount(p.amount, p.currency, p.accountId!));
          }
        }
        loans = await DBHelper.getLoans();
        loanPayments = await DBHelper.getAllLoanPayments();
        notifyListeners();
        recordNetWorthSnapshot();
        if (l.reminderEnabled) await _loanNotif.scheduleReminder(l);
      });
    };
  }

  Future<void> payLoanInstallment(Loan l, {double? amount, String? accountId, bool noTransaction = false, String notes = '', DateTime? date, int? instalmentIndex}) async {
    await _serializeMutation(() async {
      // Default to the amount due for the next unpaid month so interest
      // timing (upfront/deferred) lands on the right payment. A caller that
      // names the instalment - the schedule row he tapped - wins, so paying
      // February's instalment early still settles February.
      final paidCount =
          loanPayments.where((p) => p.loanId == l.id).length;
      final nextIndex = (instalmentIndex ?? paidCount)
          .clamp(0, l.durationMonths - 1);
      final left = loanRemaining(l);
      final payAmount = amount ?? (l.paymentForMonth(nextIndex) > left
          ? left
          : l.paymentForMonth(nextIndex));
      if (payAmount > left + 0.005) {
        throw LoanOverpaymentException(left, l.currency);
      }
      if (payAmount <= 0) {
        throw LoanOverpaymentException(left, l.currency);
      }
      final useAccount = noTransaction ? null : (accountId ?? l.accountId);

      final payment = LoanPayment(
        id: newId(),
        loanId: l.id,
        date: date ?? DateTime.now(),
        amount: payAmount,
        currency: l.currency,
        accountId: useAccount,
        notes: notes,
        // The month this money settles, so a payment made early or late
        // still closes the month it belongs to, and editing the loan's dates
        // cannot move it to a different instalment.
        settledMonth: scheduleMonthKey(loanScheduleMonth(l, nextIndex)),
      );
      await DBHelper.insertLoanPayment(payment);
      if (useAccount != null) {
        // expense-like debit, converted from loan currency to account currency
        await _updateAccountBalance(
            useAccount, -_amountForAccount(payAmount, l.currency, useAccount));
      }
      loanPayments = await DBHelper.getAllLoanPayments();

      // Auto-settle when the loan is fully paid off (loanTotalPaid already includes the inserted payment)
      final totalPaid = loanTotalPaid(l);
      if (totalPaid >= l.totalPayable && !l.isSettled) {
        final settled = l.copyWith(isSettled: true);
        await DBHelper.updateLoan(settled);
        loans = await DBHelper.getLoans();
        await _loanNotif.cancelReminder(l.id);
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  /// Edits a logged loan payment: reverses the old account debit, applies
  /// the new one, then re-evaluates settlement in both directions.
  Future<void> updateLoanPayment(LoanPayment updated) async {
    await _serializeMutation(() async {
      final old = loanPayments.firstWhere((x) => x.id == updated.id);
      final editLoan = loans.where((l) => l.id == updated.loanId).firstOrNull;
      if (editLoan != null) {
        final otherPaid = loanTotalPaid(editLoan) - old.amount;
        final room = editLoan.totalPayable - otherPaid;
        if (updated.amount > room + 0.005) {
          throw LoanOverpaymentException(
              room < 0 ? 0.0 : room, editLoan.currency);
        }
      }
      // An edit is about the amount, the date or the account. Which
      // instalment the row settles and who wrote it are facts about the row,
      // not fields on the sheet, so they survive an edit that does not name
      // them - otherwise correcting an amount reverts the settled month and
      // turns a seeded row into a logged one.
      final written = updated.copyWith(
        settledMonth: updated.settledMonth ?? old.settledMonth,
        origin: updated.origin == 'logged' ? old.origin : updated.origin,
      );
      // The two legs and the row go in as one write. Patching the provider
      // first - which is what this did - meant the screen could hold the
      // reversal while the write that was supposed to follow it never landed.
      final oldLeg = _balanceLeg(old.accountId,
          old.accountId == null
              ? 0
              : _amountForAccount(old.amount, old.currency, old.accountId!));
      final newLeg = _balanceLeg(updated.accountId,
          updated.accountId == null
              ? 0
              : -_amountForAccount(
                  updated.amount, updated.currency, updated.accountId!));
      await DBHelper.applyLoanPaymentEdit(
        updated: written,
        oldAccountId: oldLeg?.id,
        oldDelta: oldLeg?.delta ?? 0,
        newAccountId: newLeg?.id,
        newDelta: newLeg?.delta ?? 0,
      );
      // The database is the truth and the provider follows it: both lists are
      // read back after the transaction commits, so a rollback cannot leave a
      // patched figure on screen.
      accounts = await DBHelper.getAccounts();
      loanPayments = await DBHelper.getAllLoanPayments();

      final loan = loans.where((l) => l.id == updated.loanId).firstOrNull;
      if (loan != null) {
        final paid = loanTotalPaid(loan);
        if (!loan.isSettled && paid >= loan.totalPayable) {
          final settled = loan.copyWith(isSettled: true);
          await DBHelper.updateLoan(settled);
          loans = await DBHelper.getLoans();
          await _loanNotif.cancelReminder(loan.id);
        } else if (loan.isSettled && paid < loan.totalPayable) {
          final unsettled = loan.copyWith(isSettled: false);
          await DBHelper.updateLoan(unsettled);
          loans = await DBHelper.getLoans();
          if (unsettled.reminderEnabled) {
            await _loanNotif.scheduleReminder(unsettled);
          }
        }
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> skipLoanInstallment(Loan l,
      {String notes = 'Skipped', DateTime? date}) async {
    await _serializeMutation(() async {
      final payment = LoanPayment(
        id: newId(),
        loanId: l.id,
        date: date ?? DateTime.now(),
        amount: 0.0,
        currency: l.currency,
        accountId: null,
        notes: notes,
        // A skip answers the instalment that is next in the schedule - the
        // first month nothing answers for, not the row count, which drifts as
        // soon as one month is part-paid or paid out of order.
        settledMonth: scheduleMonthKey(loanScheduleMonth(
            l,
            (loanNextInstalmentIndex(l) ?? l.durationMonths - 1)
                .clamp(0, l.durationMonths - 1))),
      );
      await DBHelper.insertLoanPayment(payment);
      loanPayments = await DBHelper.getAllLoanPayments();

      // A skip answers one instalment and moves the date on. What closes a
      // loan is money, not a row count: counting rows closed a twelve-month
      // loan after twelve skips with the principal still owed, and a settled
      // loan leaves every total, so that money simply vanished. When the last
      // month of the schedule is answered and money is still owed, the end
      // date moves out one month instead, so the balance still has a month
      // asking for it.
      final now = loans.firstWhere((x) => x.id == l.id, orElse: () => l);
      if (!now.isSettled && loanRemaining(now) <= 0.005) {
        await DBHelper.updateLoan(now.copyWith(isSettled: true));
        loans = await DBHelper.getLoans();
        await _loanNotif.cancelReminder(l.id);
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> deleteLoanPayment(String id) async {
    await _serializeMutation(() async {
      final p = loanPayments.firstWhere((x) => x.id == id);
      if (p.accountId != null) {
        // reverse the debit
        await _updateAccountBalance(p.accountId!,
            _amountForAccount(p.amount, p.currency, p.accountId!));
      }
      await DBHelper.deleteLoanPayment(id);
      loanPayments = await DBHelper.getAllLoanPayments();

      // Re-evaluate settlement if total paid fell below totalPayable (A2b)
      final loan = loans.where((l) => l.id == p.loanId).firstOrNull;
      if (loan != null &&
          loan.isSettled &&
          loanTotalPaid(loan) < loan.totalPayable) {
        final unsettled = loan.copyWith(isSettled: false);
        await DBHelper.updateLoan(unsettled);
        loans = await DBHelper.getLoans();
        if (unsettled.reminderEnabled) {
          await _loanNotif.scheduleReminder(unsettled);
        }
      }

      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<VoidCallback> deleteLoanPaymentWithUndo(String id) async {
    final p = loanPayments.firstWhereOrNull((x) => x.id == id);
    if (p == null) return () async {};
    await deleteLoanPayment(id);
    return () async {
      await _serializeMutation(() async {
        await DBHelper.insertLoanPayment(p);
        if (p.accountId != null) {
          await _updateAccountBalance(p.accountId!,
              -_amountForAccount(p.amount, p.currency, p.accountId!));
        }
        loanPayments = await DBHelper.getAllLoanPayments();

        final loan = loans.where((l) => l.id == p.loanId).firstOrNull;
        if (loan != null &&
            !loan.isSettled &&
            loanTotalPaid(loan) >= loan.totalPayable) {
          final settled = loan.copyWith(isSettled: true);
          await DBHelper.updateLoan(settled);
          loans = await DBHelper.getLoans();
          await _loanNotif.cancelReminder(loan.id);
        }

        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }

  List<LoanPayment> loanPaymentsFor(String loanId) =>
      loanPayments.where((p) => p.loanId == loanId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  /// Instalments done. Skipped ones count toward progress.
  /// How many instalments have actually been paid. A skipped instalment is
  /// recorded as a zero payment so the schedule moves on, but it paid nothing:
  /// counting it made the card say "3 of 24 paid" while the bar, which counts
  /// money, had moved for two.
  int loanPaidCount(Loan l) => loanPayments
      .where((p) => p.loanId == l.id && p.amount > 0.005)
      .length;

  /// How many instalments of the schedule are behind him, paid or skipped.
  /// The next payment is due at this index, so the two counts stay apart.
  int loanScheduleIndex(Loan l) =>
      loanPayments.where((p) => p.loanId == l.id).length;

  double loanTotalPaid(Loan l) =>
      loanPaymentsFor(l.id).fold(0.0, (s, p) => s + p.amount);

  double loanRemaining(Loan l) =>
      (l.totalPayable - loanTotalPaid(l)).clamp(0.0, double.infinity);

  double loanProgress(Loan l) =>
      l.totalPayable <= 0 ? 0.0 : (loanTotalPaid(l) / l.totalPayable).clamp(0.0, 1.0);

  /// The interest part of each logged loan payment (principal is not an
  /// expense). Payment N of the schedule carries paymentForMonth(N) minus the
  /// monthly principal share; a payment of a different amount scales it.
  List<InterestItem> loanInterestItems() {
    final out = <InterestItem>[];
    for (final l in loans) {
      if (l.totalInterest <= 0) continue;
      final pays = loanPayments.where((p) => p.loanId == l.id).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      // Attribute interest cumulatively over real payments, not by list
      // index: a skipped installment (amount 0) advances the schedule but
      // must not swallow the interest of an 'upfront' loan, where index 0
      // carried all of it.
      var cumPaid = 0.0;
      double cumInterest(double paid) {
        switch (l.interestTiming) {
          case 'upfront':
            return paid.clamp(0.0, l.totalInterest);
          case 'deferred':
            return (paid - l.principal).clamp(0.0, l.totalInterest);
          case 'amortized':
          default:
            final share = l.totalPayable > 0
                ? l.totalInterest / l.totalPayable
                : 0.0;
            return paid * share;
        }
      }

      for (final p in pays) {
        if (p.amount <= 0) continue;
        final prev = cumInterest(cumPaid);
        cumPaid += p.amount;
        final interest = cumInterest(cumPaid) - prev;
        if (interest > 0.005) {
          out.add(InterestItem(p.date, interest,
              p.currency.isNotEmpty ? p.currency : l.currency, p.accountId));
        }
      }
    }
    return out;
  }

  /// Total loan installment payments recorded within [start, end), converted to main currency (C11).
  double periodLoanPaymentsTotal(DateTime start, DateTime end) {
    return loanPayments
        .where((p) =>
            p.amount > 0 && !p.date.isBefore(start) && p.date.isBefore(end))
        .fold(0.0, (sum, p) {
      final cur = p.currency.isNotEmpty ? p.currency : settings.currency;
      return sum + convertToMain(p.amount, cur);
    });
  }

  /// What the loans ask of him this month, from each loan's own schedule and
  /// skipping the months already settled - the same figure the forecast line
  /// for this month carries, and the same one the loan card shows.
  double get totalMonthlyLoanObligation {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    var sum = 0.0;
    for (final l in loans) {
      if (l.isSettled) continue;
      final inSchedule = !month.isBefore(l.firstInstalmentMonth) &&
          !month.isAfter(l.lastInstalmentMonth);
      if (inSchedule) {
        final unpaid = loanUnpaidFor(l, month);
        if (unpaid > 0.005) sum += convertToMain(unpaid, l.currency);
        continue;
      }
      // A balance that outlived its schedule is still owed this month, and
      // the tile must not read zero while it is.
      final carry = loanCarryOverMonth(l);
      if (carry != null &&
          month.year == carry.year &&
          month.month == carry.month) {
        sum += convertToMain(loanRemaining(l), l.currency);
      }
    }
    return sum;
  }

  double get totalOutstandingLoanDebt => loans
      .where((l) => !l.isSettled)
      .fold(0.0, (s, l) => s + convertToMain(loanRemaining(l), l.currency));

  // ── Export ────────────────────────────────────────────────────────────
  Future<String?> exportTransactionsExcel({
    required DateTime from,
    required DateTime to,
    String? dialogTitle,
  }) async {
    final fromStart = DateTime(from.year, from.month, from.day);
    final toEnd     = DateTime(to.year, to.month, to.day, 23, 59, 59);
    final filtered  = transactions
        .where((t) => !t.date.isBefore(fromStart) && !t.date.isAfter(toEnd))
        .toList();
    if (filtered.isEmpty) throw Exception('No transactions in this date range');

    final l10n = ServiceLocalizations.current;
    final excel = Excel.createExcel();
    final sheet = excel[l10n.export_excelSheetName];
    try { excel.delete('Sheet1'); } catch (_) {}

    final headers = [
      l10n.export_headerDate,
      l10n.export_headerDescription,
      l10n.export_headerType,
      l10n.export_headerAmount,
      l10n.export_headerCurrency,
      l10n.export_headerAccount,
      l10n.export_headerCategory,
      l10n.export_headerSubcategory,
      l10n.export_headerNote,
    ];
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = CellStyle(bold: true);
    }
    for (int i = 0; i < filtered.length; i++) {
      final t = filtered[i];
      final accCurrency = accountById(t.accountId)?.currency ?? '';
      final displayCurrency = t.currency.isEmpty ? accCurrency : t.currency;
      final cat = categoryById(t.categoryId);
      final String parentCatName;
      final String subCatName;
      if (isTransactionSplit(t.id)) {
        final txSplits = getSplits(t.id);
        parentCatName = txSplits
            .map((s) => rootCategoryOf(s.categoryId)?.name ?? '')
            .where((n) => n.isNotEmpty)
            .toSet()
            .join(', ');
        subCatName = txSplits
            .map((s) => categoryDisplayName(s.categoryId))
            .where((n) => n.isNotEmpty)
            .join(', ');
      } else if (cat != null && cat.isSubcategory) {
        parentCatName = categoryById(cat.parentId!)?.name ?? cat.name;
        subCatName = cat.name;
      } else {
        parentCatName = cat?.name ?? '';
        subCatName = '';
      }
      final vals = [
        '${t.date.day}/${t.date.month}/${t.date.year}',
        t.description,
        t.type,
        t.amount.toStringAsFixed(2),
        displayCurrency,
        accountById(t.accountId)?.name ?? '',
        parentCatName,
        subCatName,
        t.note,
      ];
      for (int col = 0; col < vals.length; col++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: i + 1))
            .value = TextCellValue(vals[col]);
      }
    }

    final bytes = excel.encode();
    if (bytes == null) throw Exception('Excel encoding failed');
    final uint8 = Uint8List.fromList(bytes);

    final fileName =
        'qirsh_${from.year}-${from.month.toString().padLeft(2,'0')}'
        '_to_${to.year}-${to.month.toString().padLeft(2,'0')}.xlsx';

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: uint8,
      mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    return saveUri?.toString();
  }

  // ── Auto Backup ────────────────────────────────────────────────────────
  AutoBackupState _autoBackup = const AutoBackupState(
    enabled: false,
    folderUri: '',
    folderName: '',
    retention: 7,
    encrypted: false,
    lastSuccessMs: 0,
    lastAttemptMs: 0,
    lastError: '',
    lastFile: '',
    lastSize: 0,
    nextRunMs: 0,
  );
  AutoBackupState get autoBackup => _autoBackup;

  Future<void> refreshAutoBackupState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    _autoBackup = AutoBackupState.fromPrefs(prefs);
    notifyListeners();
  }

  Future<bool> chooseAutoBackupFolder() async {
    final picked = await ExpensySaf.pickDirectory();
    if (picked == null) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ab_tree_uri', picked.uri);
    await prefs.setString('ab_folder_name', picked.name);
    await prefs.remove('ab_last_error');
    await refreshAutoBackupState();
    await AutoBackupService.scheduleNext(force: true);
    return true;
  }

  Future<void> setAutoBackupEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (enabled && (prefs.getString('ab_tree_uri')?.isEmpty ?? true)) {
      final success = await chooseAutoBackupFolder();
      if (!success) return;
    }
    await prefs.setBool('ab_enabled', enabled);
    if (!enabled) {
      final oldUri = prefs.getString('ab_tree_uri');
      if (oldUri != null && oldUri.isNotEmpty) {
        await ExpensySaf.releaseDirectory(oldUri);
      }
      await ExpensySaf.clearSecret(AutoBackupService.secretKey);
      await prefs.remove('ab_tree_uri');
      await prefs.remove('ab_folder_name');
      await prefs.setBool('ab_encrypted', false);
    }
    await refreshAutoBackupState();
    await AutoBackupService.scheduleNext(force: true);
  }

  Future<void> setAutoBackupRetention(int retention) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ab_retention', retention);
    await refreshAutoBackupState();
  }

  Future<void> setAutoBackupEncryption({required bool on, String? password}) async {
    final prefs = await SharedPreferences.getInstance();
    if (on) {
      if (password == null || password.isEmpty) {
        throw const FormatException('Password cannot be empty');
      }
      const sample = '{"test":true}';
      final enc = await BackupEncryptionService.encrypt(jsonStr: sample, password: password);
      final dec = await BackupEncryptionService.decrypt(bytes: enc, password: password);
      if (dec != sample) {
        throw const FormatException('Encryption self-test verification failed');
      }
      final saved = await ExpensySaf.setSecret(AutoBackupService.secretKey, password);
      if (!saved) {
        throw const FormatException('Failed to securely store encryption key in Android KeyStore');
      }
      await prefs.setBool('ab_encrypted', true);
    } else {
      await ExpensySaf.clearSecret(AutoBackupService.secretKey);
      await prefs.setBool('ab_encrypted', false);
    }
    await refreshAutoBackupState();
  }

  Future<AutoBackupResult> runAutoBackupNow() async {
    final result = await AutoBackupService.runNow(BackupTrigger.manual);
    await refreshAutoBackupState();
    return result;
  }

  // ── Certificates ──────────────────────────────────────────────────────────
  Future<void> addCertificate(Certificate c,
      {double feeAmount = 0, String? feeAccountId}) async {
    await _serializeMutation(() async {
      final now = DateTime.now();
      final tx = AppTransaction(
        id: newId(),
        type: 'expense',
        amount: c.amount,
        description: 'Certificate Principal: ${c.name}',
        accountId: c.accountId,
        categoryId: 'sys_investment',
        date: now,
        note: 'Deposit for certificate: ${c.name} [cert:${c.id}]',
        currency: c.currency,
        certificateId: c.id,
      );
      // Buying the certificate is money out, so a bank charge rides inside the
      // deposit as its fee row.
      await addTransaction(tx,
          feeAmount: feeAmount, feeAccountId: feeAccountId ?? c.accountId);

      await DBHelper.insertCertificate(c);
      await logActivity('added', 'certificate', c.id, c.name);
      certificates = [c, ...certificates];
      notifyListeners();
      recordNetWorthSnapshot();
      await CertificateReminderService().scheduleReminder(c);
    });
  }

  Future<void> updateCertificate(Certificate c,
      {double? feeAmount, String? feeAccountId}) async {
    await _serializeMutation(() async {
      final oldCert = certificates.firstWhereOrNull((item) => item.id == c.id);
      final principalTx = transactions.firstWhereOrNull((t) =>
          (t.certificateId == c.id || t.note.contains('[cert:${c.id}]')) &&
          (t.description.startsWith('Certificate Principal:') ||
              t.note.contains('Deposit for certificate:')));
      // Rewriting the deposit deletes its fee row unless the fee is handed back
      // with the rewrite. The charge is read here rather than trusted to a
      // caller: this method is both the caller and the writer, and a fee it
      // dropped itself would be gone from every screen at once.
      final existingFee = principalTx == null
          ? null
          : transactions.firstWhereOrNull(
              (t) => t.feeGroupId == xfeeGroupIdFor(principalTx.id));
      final feeChanged = (feeAmount ?? existingFee?.amount ?? 0) !=
              (existingFee?.amount ?? 0) ||
          (feeAccountId != null &&
              existingFee != null &&
              feeAccountId != existingFee.accountId);
      if (oldCert != null &&
          (oldCert.amount != c.amount ||
              oldCert.accountId != c.accountId ||
              // A fee-only edit changes neither of those, and without this the
              // rewrite is skipped and the charge he just typed is dropped
              // with nothing on screen to say so.
              feeChanged)) {
        if (principalTx != null) {
          final updatedTx = principalTx.copyWith(
            amount: c.amount,
            accountId: c.accountId,
            currency: c.currency,
          );
          await updateTransaction(
            updatedTx,
            principalTx,
            feeAmount: feeAmount ?? existingFee?.amount ?? 0,
            feeAccountId: feeAccountId ??
                existingFee?.accountId ??
                c.accountId,
          );
        }
      }
      await DBHelper.updateCertificate(c);
      final idx = certificates.indexWhere((item) => item.id == c.id);
      if (idx != -1) {
        final next = List<Certificate>.from(certificates);
        next[idx] = c;
        certificates = next;
      }
      notifyListeners();
      recordNetWorthSnapshot();
      await CertificateReminderService().scheduleReminder(c);
    });
  }

  Future<void> deleteCertificate(String id) async {
    await _serializeMutation(() async {
      await CertificateReminderService().cancelReminder(id);
      final cert = certificates.firstWhereOrNull((c) => c.id == id);
      if (cert != null) {
        // Find all transactions associated with this certificate via ID, tag, or exact legacy prefix (B12)
        final relatedTxs = transactions.where((t) {
          final hasCertId = t.certificateId == id;
          final hasCertTag = t.note.contains('[cert:$id]');
          final matchesLegacyExact = t.certificateId == null &&
              t.accountId == cert.accountId &&
              (t.description == 'Certificate Principal: ${cert.name}' ||
                  t.description == 'Certificate Yield: ${cert.name}' ||
                  t.description == 'Certificate Redemption: ${cert.name}');
          return hasCertId || hasCertTag || matchesLegacyExact;
        }).toList();

        // Delete each transaction, automatically reverting its balance delta
        for (final tx in relatedTxs) {
          final delta = _txDelta(tx, reverse: true);
          final balAccId = balanceAccountIdFor(tx.accountId);
          await DBHelper.applyDeleteTransactionWithBalance(
              tx.id, balAccId, delta);
          _patchAccountBalance(balAccId, delta);
          _splitsByTxId.remove(tx.id);
        }
        if (relatedTxs.isNotEmpty) {
          final relIds = relatedTxs.map((t) => t.id).toSet();
          splits = splits.where((s) => !relIds.contains(s.transactionId)).toList();
          transactions = transactions.where((t) => !relIds.contains(t.id)).toList();
        }
      }

      await DBHelper.deleteCertificate(id);
      await logActivity('deleted', 'certificate', id,
          certificates.firstWhereOrNull((x) => x.id == id)?.name ?? '');
      certificates = certificates.where((item) => item.id != id).toList();
      notifyListeners();
      updateHomeWidgets();
      recordNetWorthSnapshot();
    });
  }

  Future<void> redeemCertificate(String id, {bool returnPrincipal = true}) async {
    await _serializeMutation(() async {
      await CertificateReminderService().cancelReminder(id);
      final cert = certificates.firstWhereOrNull((c) => c.id == id);
      if (cert == null || cert.isSettled) return;

      if (returnPrincipal) {
        final now = DateTime.now();
        final tx = AppTransaction(
          id: newId(),
          type: 'income',
          amount: cert.amount,
          description: 'Certificate Redemption: ${cert.name}',
          accountId: cert.accountId,
          categoryId: 'sys_investment',
          date: now,
          note: 'Principal return for ${cert.name} [cert:${cert.id}]',
          currency: cert.currency,
          certificateId: cert.id,
        );
        await addTransaction(tx);
      }

      final settled = cert.copyWith(isSettled: true);
      await DBHelper.updateCertificate(settled);
      final idx = certificates.indexWhere((item) => item.id == id);
      if (idx != -1) {
        certificates[idx] = settled;
      }
      notifyListeners();
      recordNetWorthSnapshot();
    });
  }

  Future<void> checkAndProcessCertificates() async {
    await _serializeMutation(() async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final endOfToday =
          DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
      for (var c in List<Certificate>.from(certificates)) {
        if (c.isSettled) continue;

        final endOfCert = DateTime(
          c.endDate.year,
          c.endDate.month,
          c.endDate.day,
          23,
          59,
          59,
          999,
        );

        // Catch-up due payouts up to maturity date (bounded to 24 cycles)
        int iterations = 0;
        while (iterations < 24) {
          final nextDate = c.nextUncollectedPeriodDate;
          if (nextDate != null &&
              !nextDate.isAfter(endOfToday) &&
              !nextDate.isAfter(endOfCert)) {
            final payout = c.periodicPayout;
            if (payout > 0) {
              final tx = AppTransaction(
                id: newId(),
                type: 'income',
                amount: payout,
                description: 'Certificate Yield: ${c.name}',
                accountId: c.accountId,
                categoryId: 'sys_investment',
                date: nextDate,
                note: 'Yield collection for ${c.name} [cert:${c.id}]',
                currency: c.currency,
                certificateId: c.id,
              );
              await addTransaction(tx);

              c = c.copyWith(
                lastCollectedDate: nextDate,
                totalCollectedAmount: c.totalCollectedAmount + payout,
              );
              await DBHelper.updateCertificate(c);
              final idx = certificates.indexWhere((item) => item.id == c.id);
              if (idx != -1) {
                final nextCerts = List<Certificate>.from(certificates);
                nextCerts[idx] = c;
                certificates = nextCerts;
              }
              iterations++;
            } else {
              break;
            }
          } else {
            break;
          }
        }

        // Only redeem after due yield has been collected up to endDate
        final endDay = DateTime(c.endDate.year, c.endDate.month, c.endDate.day);
        if (today.isAfter(endDay)) {
          await redeemCertificate(c.id, returnPrincipal: true);
        }
      }
    });
  }

  // ── Backup ────────────────────────────────────────────────────────────
  Future<String?> createBackup({String? dialogTitle, String? password}) async {
    final artifact = await BackupBuilder.build(
      settingsJson: settings.toJson(),
      password: password,
      namePrefix: 'qirsh_backup',
    );

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: artifact.fileName,
      bytes: artifact.bytes,
      mimeType: artifact.mimeType,
    );
    return saveUri?.toString();
  }

  /// Parses and optionally decrypts raw backup [bytes].
  /// Throws `FormatException('NEEDS_PASSWORD')` if the payload is encrypted and
  /// [password] is null or empty.
  Future<Map<String, dynamic>> parseBackupBytes(
    List<int> bytes, {
    String? password,
    String? extension,
  }) async {
    final ext = extension?.toLowerCase();
    String jsonStr;
    if (BackupEncryptionService.isEncrypted(bytes) || ext == 'enc') {
      if (password == null || password.isEmpty) {
        throw const FormatException('NEEDS_PASSWORD');
      }
      jsonStr = await BackupEncryptionService.decrypt(
        bytes: bytes,
        password: password,
      );
    } else {
      try {
        jsonStr = utf8.decode(bytes);
      } catch (_) {
        throw const FormatException(
          'Please select a valid .json or .enc Expensy backup file.',
        );
      }
    }

    final dynamic decoded = jsonDecode(jsonStr);
    if (decoded is! Map) {
      throw const FormatException(
        'Invalid backup file: top-level value is not a JSON object.',
      );
    }
    final data = Map<String, dynamic>.from(decoded);

    const knownKeys = {
      'accounts',
      'categories',
      'transactions',
      'recurring_payments',
      'wishlist',
      'lended_people',
      'lended_money',
      'assets',
      'budgets',
      'recurring_history',
      'certificates',
      'net_worth_snapshots',
      'version',
      'settings',
      'savings_goals',
      'savings_contributions',
      'loans',
      'loan_payments',
      'transaction_presets',
      'transaction_splits',
      'selective',
    };
    if (!data.keys.any(knownKeys.contains)) {
      throw const FormatException(
        'Invalid backup file: no recognisable Expensy data found.',
      );
    }
    return data;
  }

  /// Picks a backup file from the device and parses it.
  /// If [onPasswordRequired] is supplied and the file is encrypted, invokes it
  /// to prompt the user for the decryption password without re-opening the file picker.
  Future<Map<String, dynamic>?> pickAndParseBackupFile({
    String? password,
    Future<String?> Function()? onPasswordRequired,
  }) async {
    final pickedFiles = await FilePickerPlatform.instance.pickFiles();
    if (pickedFiles.isEmpty) return null;
    final picked = pickedFiles.first;
    final ext = picked.extension?.toLowerCase();

    List<int> bytes;
    try {
      bytes = await picked.readAsBytes();
    } catch (_) {
      final path = picked.path;
      if (path != null) {
        bytes = await File(path).readAsBytes();
      } else {
        rethrow;
      }
    }

    String? effectivePassword = password;
    if ((BackupEncryptionService.isEncrypted(bytes) || ext == 'enc') &&
        (effectivePassword == null || effectivePassword.isEmpty) &&
        onPasswordRequired != null) {
      effectivePassword = await onPasswordRequired();
      if (effectivePassword == null || effectivePassword.isEmpty) {
        return null; // User cancelled password dialog
      }
    }

    return parseBackupBytes(
      bytes,
      password: effectivePassword,
      extension: ext,
    );
  }

  String? lastPreRestoreSnapshotPath;

  Future<void> _createSafetySnapshot() async {
    final snapshot = await DBHelper.exportAll();
    snapshot['settings'] = settings.toJson();
    snapshot['exported_at'] = DateTime.now().toIso8601String();
    final jsonStr = jsonEncode(snapshot);
    final ts = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    // A pre-restore snapshot is the whole database: encrypt it when the
    // user has a backup password, and never fall back to a shared temp
    // directory for the plaintext form.
    final password = await ExpensySaf.getSecret(AutoBackupService.secretKey);
    final encrypt = password != null && password.isNotEmpty;
    final fileName =
        encrypt ? 'qirsh_prerestore_$ts.enc' : 'qirsh_prerestore_$ts.json';

    Directory? targetDir;
    try {
      final dbFolder = await sqflite.getDatabasesPath();
      final primaryDir = Directory(p.join(dbFolder, 'safety_snapshots'));
      if (!primaryDir.existsSync()) {
        primaryDir.createSync(recursive: true);
      }
      final file = File(p.join(primaryDir.path, fileName));
      if (encrypt) {
        final bytes = await BackupEncryptionService.encrypt(
            jsonStr: jsonStr, password: password);
        await file.writeAsBytes(bytes);
      } else {
        await file.writeAsString(jsonStr);
      }
      lastPreRestoreSnapshotPath = file.path;
      targetDir = primaryDir;
    } catch (primaryErr) {
      throw StateError(
        'Pre-restore safety snapshot failed ($primaryErr). Restore aborted to protect existing data.',
      );
    }

    // Retain only last 3 snapshots in targetDir
    try {
      final files = targetDir.listSync().whereType<File>().toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      if (files.length > 3) {
        for (int i = 3; i < files.length; i++) {
          try {
            files[i].deleteSync();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<bool> undoLastRestore() async {
    return _serializeMutation(() async {
      final path = lastPreRestoreSnapshotPath;
      if (path == null) return false;
      final file = File(path);
      if (!file.existsSync()) return false;
      final bytes = await file.readAsBytes();
      String jsonStr;
      if (BackupEncryptionService.isEncrypted(bytes)) {
        final password =
            await ExpensySaf.getSecret(AutoBackupService.secretKey);
        if (password == null || password.isEmpty) return false;
        jsonStr = await BackupEncryptionService.decrypt(
            bytes: bytes, password: password);
      } else {
        jsonStr = utf8.decode(bytes);
      }
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      AppSettings? restoredSettings;
      if (data['settings'] is Map) {
        restoredSettings = AppSettings.fromJson(
          Map<String, dynamic>.from(data['settings'] as Map),
        );
      }
      await DBHelper.importAll(data);
      if (restoredSettings != null) {
        settings = restoredSettings;
        await _saveSettings();
      }
      _historyCache.clear();
      await load();
      lastPreRestoreSnapshotPath = null;
      return true;
    });
  }

  Future<int> restoreBackupData(Map<String, dynamic> data) async {
    return _serializeMutation(() async {
      if (data['selective'] == true) {
        throw const FormatException(
          'Cannot perform Full Restore on a selective backup. Please use Selective Restore instead.',
        );
      }
      final preview = BackupValidator.validate(data);
      if (!preview.isValid) {
        throw FormatException(
          preview.errorMessage ?? 'Invalid backup file: schema incompatible.',
        );
      }

      // Parse & validate settings before wiping the database (B9)
      await DBHelper.clearActivity();
      activity = [];
      await logActivity('backup_restored', 'backup', null, 'Backup');
      AppSettings? parsedSettings;
      if (data['settings'] is Map) {
        parsedSettings = AppSettings.fromJson(
          Map<String, dynamic>.from(data['settings'] as Map),
        );
      }

      await _createSafetySnapshot();
      await DBHelper.importAll(data);

      if (parsedSettings != null) {
        settings = parsedSettings;
        await _saveSettings();
      }

      _historyCache.clear();
      await load();
      if (netWorthSnapshots.isEmpty) {
        await _executeRecordNetWorthSnapshot();
      }
      try {
        await _notif.rescheduleAll(recurring, settings.currency);
        await _lendedNotif.rescheduleAllLended(
          lended,
          settings.currency,
          personNameOf: (id) => personById(id)?.name ?? '',
        );
        await _loanNotif.rescheduleAllLoans(loans);
        await CreditReminderService().rescheduleAll(accounts);
        await CertificateReminderService()
            .rescheduleAllCertificates(certificates);
      } catch (_) {}

      return (data['_originalVersion'] as int?) ??
          (data['version'] as int?) ??
          1;
    });
  }

  Future<int> restoreBackup({
    String? password,
    Future<String?> Function()? onPasswordRequired,
  }) async {
    final data = await pickAndParseBackupFile(
      password: password,
      onPasswordRequired: onPasswordRequired,
    );
    if (data == null) return 0;
    return restoreBackupData(data);
  }

  static const Map<String, List<String>> entityGroupTables = {
    'accounts': ['accounts', 'balance_edits'],
    'transactions': [
      'transactions',
      'transaction_splits',
      'transaction_account_splits',
      'transaction_presets',
      // A batch is only meaningful with the rows it stamped, so it is backed
      // up and restored with them.
      'import_batches'
    ],
    'categories': ['categories'],
    'recurring': ['recurring_payments', 'recurring_history'],
    'loans': ['loans', 'loan_payments'],
    'lent_money': ['lended_people', 'lended_money', 'lended_payments'],
    'gam3ya': ['gam3yas', 'gam3ya_payments'],
    'certificates': ['certificates'],
    'budgets': ['budgets'],
    'assets': ['assets'],
    'wishlist_goals': ['wishlist', 'savings_goals', 'savings_contributions'],
    'net_worth': ['net_worth_snapshots'],
    'settings': [],
  };

  Future<String?> createSelectiveBackup(Set<String> selectedGroups,
      {String? dialogTitle}) async {
    final tables = <String>{};
    for (final group in selectedGroups) {
      final tList = entityGroupTables[group];
      if (tList != null) tables.addAll(tList);
    }
    final dt = DateTime.now();
    final timestamp = AppDate('yyyyMMdd_HHmmss', 'en_US').format(dt);
    final data = await DBHelper.exportSelective(tables);
    if (selectedGroups.contains('settings')) {
      data['settings'] = settings.toJson();
    }
    data['exported_at'] = dt.toIso8601String();

    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
    final bytes = Uint8List.fromList(utf8.encode(jsonStr));

    final saveUri = await FilePickerPlatform.instance.saveFile(
      dialogTitle: dialogTitle,
      fileName: 'qirsh_selective_backup_$timestamp.json',
      bytes: bytes,
      mimeType: 'application/json',
    );
    return saveUri?.toString();
  }

  Future<void> restoreSelective(
      Map<String, dynamic> data, Set<String> selectedGroups) async {
    await _serializeMutation(() async {
      final preview = BackupValidator.validate(data);
      if (!preview.isValid) {
        throw FormatException(
          preview.errorMessage ?? 'Invalid backup file: schema incompatible.',
        );
      }

      AppSettings? parsedSettings;
      if (selectedGroups.contains('settings') && data['settings'] is Map) {
        parsedSettings = AppSettings.fromJson(
          Map<String, dynamic>.from(data['settings'] as Map),
        );
      }

      await _createSafetySnapshot();
      final tables = <String>{};
      for (final group in selectedGroups) {
        final tList = entityGroupTables[group];
        if (tList != null) tables.addAll(tList);
      }

      if (tables.isNotEmpty) {
        await DBHelper.importSelective(data, tables);
      }
      if (parsedSettings != null) {
        settings = parsedSettings;
        await _saveSettings();
      }
      _historyCache.clear();
      await load();

      try {
        if (selectedGroups.contains('recurring')) {
          await _notif.rescheduleAll(recurring, settings.currency);
        }
        if (selectedGroups.contains('lent_money')) {
          await _lendedNotif.rescheduleAllLended(
            lended,
            settings.currency,
            personNameOf: (id) => personById(id)?.name ?? '',
          );
        }
        if (selectedGroups.contains('loans')) {
          await _loanNotif.rescheduleAllLoans(loans);
        }
        if (selectedGroups.contains('accounts')) {
          await CreditReminderService().rescheduleAll(accounts);
        }
        if (selectedGroups.contains('certificates')) {
          await CertificateReminderService()
              .rescheduleAllCertificates(certificates);
        }
      } catch (_) {}
    });
  }

  // ── External Backups ──────────────────────────────────────────────────
  int lastExternalImportCount = 0;

  // ── Import from another app (Cashew) ──────────────────────────────────
  /// Picks a Cashew file and reads it: the database Cashew exports
  /// ("Export data file", a .sql SQLite file) when that is what he picked,
  /// otherwise its CSV. Reading only - the draft comes next, and nothing is
  /// written until he approves it.
  Future<CashewExport?> pickCashewExport() async {
    final pickedFiles = await FilePickerPlatform.instance.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['sql', 'sqlite', 'db', 'csv'],
    );
    if (pickedFiles.isEmpty) return null;
    final picked = pickedFiles.first;
    final ext = picked.extension?.toLowerCase();
    final path = picked.path;
    if (ext == 'sql' || ext == 'sqlite' || ext == 'db') {
      if (path == null) {
        throw const CashewFormatException(
            CashewFileProblem.cannotOpen, 'no path for the picked file');
      }
      return parseCashewDb(path);
    }
    if (ext != null && ext != 'csv') {
      throw CashewFormatException(
          CashewFileProblem.wrongFileType, 'extension $ext');
    }
    final text = path != null
        ? await File(path).readAsString()
        : decodeCashewBytes(await picked.readAsBytes());
    return parseCashewCsv(text);
  }

  /// Builds the review draft for a Cashew export. Nothing is written.
  ImportDraft buildCashewDraft(CashewExport export) => CashewDraftBuilder.build(
        export: export,
        accounts: accounts,
        categories: categories,
        history: transactions,
        mainCurrency: settings.currency,
      );

  /// Writes an approved draft. Returns what was written.
  Future<CashewImportResult> applyCashewDraft(ImportDraft draft,
      {String fileName = ''}) async {
    return await _serializeMutation(() async {
      final batchId = newId();
      final fingerprint = draftFingerprint(draft);
      final result = await CashewImportApplier.apply(
        draft: draft,
        existingAccounts: accounts,
        batchId: batchId,
        existingCategories: categories,
      );
      // The batch is recorded even when it wrote nothing, so a file that was
      // all rows he left out is still recognised next time.
      await DBHelper.insertImportBatch(ImportBatch(
        id: batchId,
        source: 'cashew',
        fingerprint: fingerprint,
        importedAt: DateTime.now(),
        rowCount: result.transactions,
        fileName: fileName,
      ));
      // One row for the import, not one per record: the file is the thing he
      // did, and the count is what he would want to read back.
      await logActivity(
          'imported', 'import', batchId,
          fileName.isEmpty ? 'Cashew' : fileName,
          detail: Numerals.count(result.transactions));
      await load();
      lastExternalImportCount = result.transactions;
      return result;
    });
  }

  /// The batch this draft would repeat, if the same file has been imported
  /// before. Null when nothing matches.
  Future<ImportBatch?> findImportBatchFor(ImportDraft draft) =>
      DBHelper.findImportBatch(draftFingerprint(draft));

  /// Every import the app remembers, newest first.
  Future<List<ImportBatch>> importBatches() => DBHelper.getImportBatches();

  /// How many rows of [batchId] he has edited since it was imported.
  Future<int> editedRowsInBatch(String batchId) async {
    final rows = await DBHelper.transactionsForBatch(batchId);
    return rows
        .where((t) =>
            (t.importRowHash ?? '').isNotEmpty &&
            rowFingerprint(t) != t.importRowHash)
        .length;
  }

  /// Removes a batch, keeping and unstamping the rows he has edited.
  Future<BatchRemoval> removeImportBatch(String batchId) async {
    return await _serializeMutation(() async {
      final result = await ImportBatchService.removeBatch(batchId);
      await load();
      return result;
    });
  }

  /// Looks for the rows of [draft] among the ledger's unstamped transactions.
  /// His 131 import left no stamps, so this is the only way to find it.
  Future<AdoptionScan> scanForAdoption(ImportDraft draft) async {
    return ImportBatchService.scan(
      draft: draft,
      unstamped: await DBHelper.unstampedTransactions(),
      accounts: accounts,
    );
  }

  /// Marks the rows a scan found as one import. Writes no transaction.
  Future<int> adoptImportBatch(ImportDraft draft, AdoptionScan scan,
      {String fileName = ''}) async {
    return await _serializeMutation(() async {
      final adopted = await ImportBatchService.adopt(
        scan: scan,
        batchId: newId(),
        draft: draft,
        fileName: fileName,
      );
      await load();
      return adopted;
    });
  }

  /// Removes the rows a scan matched, reversing each one's balance, so the
  /// replacement can be written without leaving the old copy beside it.
  Future<int> removeScannedRows(AdoptionScan scan) async {
    return await _serializeMutation(() async {
      var removed = 0;
      for (final row in scan.matchable) {
        final delta = row.type == 'income'
            ? row.amount
            : (row.type == 'correction'
                ? (row.categoryId == 'sys_withdraw' ? -row.amount : row.amount)
                : -row.amount);
        await DBHelper.applyDeleteTransactionWithBalance(
            row.id, row.accountId, -delta);
        removed++;
      }
      await load();
      return removed;
    });
  }

  Future<bool> restoreExternalBackup(String source) async {
    final isJson = source == 'greenstash';
    final isCsv = source == 'trackwallet';
    final pickedFiles = await FilePickerPlatform.instance.pickFiles(
      type: (isJson || isCsv) ? FileType.custom : FileType.any,
      allowedExtensions: isJson ? ['json'] : (isCsv ? ['csv'] : null),
    );
    if (pickedFiles.isEmpty) return false;

    final ext = pickedFiles.first.extension?.toLowerCase();
    if (isJson && ext != 'json') {
      throw const FormatException('Please select a .json file.');
    }
    if (isCsv && ext != 'csv') {
      throw const FormatException('Please select a .csv file.');
    }

    final picked = pickedFiles.first;
    String contentStr;
    final path = picked.path;
    if (path != null) {
      contentStr = await File(path).readAsString();
    } else {
      final bytes = await picked.readAsBytes();
      contentStr = utf8.decode(bytes);
    }

    if (source == 'greenstash') {
      await _restoreGreenStash(contentStr);
    } else if (source == 'trackwallet') {
      lastExternalImportCount = await restoreTrackWallet(contentStr);
    }
    return true;
  }

  /// Imports transactions, accounts, parent categories, subcategories, and
  /// paired/single-leg transfers from a TrackWallet CSV export.
  /// Returns the number of imported transactions.
  Future<int> restoreTrackWallet(String csvContent) async {
    return await _serializeMutation(() async {
      // Strip optional UTF-8 BOM.
      final cleaned = csvContent.startsWith('\uFEFF')
          ? csvContent.substring(1)
          : csvContent;
      final lines = cleaned.split(RegExp(r'\r?\n'));

      int startIndex = -1;
      for (int i = 0; i < lines.length; i++) {
        final lower = lines[i].trim().toLowerCase();
        if (lower.startsWith('date,transaction,account,currency,amount')) {
          startIndex = i + 1;
          break;
        }
      }
      if (startIndex == -1) {
        throw const FormatException(
          'Invalid TrackWallet CSV format: Header row not found.',
        );
      }

      if (transactions.isNotEmpty || accounts.isNotEmpty) {
        await _createSafetySnapshot();
      }

      const palette = <int>[
        0xFF1565C0,
        0xFFE65100,
        0xFF2E7D32,
        0xFF880E4F,
        0xFF00838F,
        0xFF6A1B9A,
        0xFFF9A825,
        0xFFAD1457,
        0xFF00695C,
        0xFFD84315,
        0xFF283593,
        0xFF558B2F,
      ];

      // Smart parent category aliases (TrackWallet -> Expensy default names).
      const parentAliases = <String, List<String>>{
        'food': ['food & drinks', 'food & dining', 'food'],
        'bills': ['bills & utilities', 'bills'],
        'transport': ['transport', 'transportation'],
        'shopping': ['shopping'],
        'health': ['health', 'medical'],
        'leisure': ['entertainment', 'leisure'],
        'personal care': ['personal care'],
        'misc': ['other expense', 'misc', 'miscellaneous'],
        'miscellaneous': ['other expense', 'miscellaneous', 'misc'],
        'salary': ['salary'],
        'investments': ['investments'],
        'gifts': ['gifts'],
        'education': ['education'],
      };

      final parsedRows = <({
        DateTime date,
        String txType,
        String accountName,
        String currency,
        double signedAmount,
        String categoryName,
        String subcategoryName,
        String note,
      })>[];

      final currencyCounts = <String, int>{};

      for (int i = startIndex; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.isEmpty) continue;
        final row = _parseCsvRow(line);
        if (row.length < 7) continue;

        final date = DateTime.tryParse(row[0].trim());
        if (date == null) continue;
        final txType = row[1].trim();
        final accountName = row[2].trim();
        final currency = row[3].trim().isNotEmpty
            ? row[3].trim().toUpperCase()
            : settings.currency;
        final signedAmount = double.tryParse(row[4].trim());
        if (signedAmount == null || signedAmount == 0) continue;

        final categoryName = row[6].trim();
        final subcategoryName = row.length > 7 ? row[7].trim() : '';
        final note = row.length > 8 ? row[8].trim() : '';

        currencyCounts[currency] = (currencyCounts[currency] ?? 0) + 1;
        parsedRows.add((
          date: date,
          txType: txType,
          accountName: accountName.isEmpty ? 'Imported Account' : accountName,
          currency: currency,
          signedAmount: signedAmount,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          note: note,
        ));
      }

      if (parsedRows.isEmpty) {
        throw const FormatException(
          'No valid transactions found in TrackWallet CSV.',
        );
      }

      // Adopt CSV primary currency during initial onboarding.
      if (!settings.onboarded && currencyCounts.isNotEmpty) {
        final primaryCur = (currencyCounts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;
        if (primaryCur.isNotEmpty) {
          updateSetting('currency', primaryCur);
        }
      }

      final workingAccounts = List<Account>.from(accounts);
      final newAccounts = <Account>[];
      final accountDeltas = <String, double>{};

      Account resolveAccount(String name, String currency) {
        final existing = workingAccounts.firstWhereOrNull(
          (a) => a.name.toLowerCase() == name.toLowerCase(),
        );
        if (existing != null) return existing;
        final acc = Account(
          id: newId(),
          name: name,
          type: 'bank',
          currency: currency,
          balance: 0,
          colorValue: palette[workingAccounts.length % palette.length],
          orderIndex: workingAccounts.length,
        );
        workingAccounts.add(acc);
        newAccounts.add(acc);
        return acc;
      }

      final workingCategories = List<AppCategory>.from(categories);
      final newCategories = <AppCategory>[];

      AppCategory resolveParentCategory(String rawName, String catType) {
        final cleanName = rawName.isEmpty
            ? (catType == 'income' ? 'Other Income' : 'Other Expense')
            : rawName;
        final lower = cleanName.toLowerCase();
        final aliases = parentAliases[lower] ?? [lower];

        final existing = workingCategories.firstWhereOrNull(
          (c) =>
              !c.isSystem &&
              !c.isSubcategory &&
              c.type == catType &&
              aliases.contains(c.name.toLowerCase()),
        );
        if (existing != null) return existing;

        final cat = AppCategory(
          id: newId(),
          name: cleanName,
          type: catType,
          colorValue: palette[workingCategories.length % palette.length],
          iconCodePoint: 0,
          orderIndex: workingCategories.length,
        );
        workingCategories.add(cat);
        newCategories.add(cat);
        return cat;
      }

      AppCategory resolveSubcategory(AppCategory parent, String subName) {
        final lower = subName.toLowerCase();
        final existing = workingCategories.firstWhereOrNull(
          (c) =>
              !c.isSystem &&
              c.parentId == parent.id &&
              c.name.toLowerCase() == lower,
        );
        if (existing != null) return existing;

        final sub = AppCategory(
          id: newId(),
          name: subName,
          type: parent.type,
          colorValue: parent.colorValue,
          iconCodePoint: 0,
          orderIndex: workingCategories.length,
          parentId: parent.id,
        );
        workingCategories.add(sub);
        newCategories.add(sub);
        return sub;
      }

      // Pair matching opposite-sign Transfer rows (same timestamp to second & amount).
      final transferGroupByIndex = <int, String>{};
      for (int i = 0; i < parsedRows.length; i++) {
        final r = parsedRows[i];
        if (r.txType.toLowerCase() != 'transfer' ||
            transferGroupByIndex.containsKey(i)) {
          continue;
        }
        final absAmt = r.signedAmount.abs();
        int? matchIdx;
        for (int j = i + 1; j < parsedRows.length; j++) {
          if (transferGroupByIndex.containsKey(j)) continue;
          final cand = parsedRows[j];
          if (cand.txType.toLowerCase() != 'transfer') continue;
          if ((cand.signedAmount.abs() - absAmt).abs() < 0.001 &&
              cand.signedAmount * r.signedAmount < 0 &&
              cand.accountName.toLowerCase() != r.accountName.toLowerCase() &&
              cand.date.difference(r.date).inSeconds.abs() <= 5) {
            matchIdx = j;
            break;
          }
        }
        final groupId = matchIdx != null
            ? newId()
            : 'tr_tw_single_${newId()}';
        transferGroupByIndex[i] = groupId;
        if (matchIdx != null) {
          transferGroupByIndex[matchIdx] = groupId;
        }
      }

      final newTransactions = <AppTransaction>[];
      for (int i = 0; i < parsedRows.length; i++) {
        final r = parsedRows[i];
        final acc = resolveAccount(r.accountName, r.currency);
        final absAmt = r.signedAmount.abs();
        final lowerType = r.txType.toLowerCase();

        if (lowerType == 'transfer') {
          final isIncoming = r.signedAmount > 0;
          final tx = AppTransaction(
            id: newId(),
            type: isIncoming ? 'income' : 'expense',
            amount: absAmt,
            description: isIncoming ? 'Transfer in' : 'Transfer out',
            accountId: acc.id,
            categoryId: 'sys_transfer',
            date: r.date,
            note: r.note,
            currency: r.currency == acc.currency ? '' : r.currency,
            transferGroupId: transferGroupByIndex[i],
          );
          newTransactions.add(tx);
          accountDeltas[acc.id] =
              (accountDeltas[acc.id] ?? 0.0) + (isIncoming ? absAmt : -absAmt);
        } else {
          final isIncome = lowerType == 'income' ||
              (lowerType != 'expense' && r.signedAmount > 0);
          final catType = isIncome ? 'income' : 'expense';
          final parentCat = resolveParentCategory(r.categoryName, catType);
          final targetCat = r.subcategoryName.isNotEmpty
              ? resolveSubcategory(parentCat, r.subcategoryName)
              : parentCat;

          final desc = r.note.isNotEmpty
              ? r.note
              : (r.subcategoryName.isNotEmpty
                  ? r.subcategoryName
                  : parentCat.name);

          final tx = AppTransaction(
            id: newId(),
            type: catType,
            amount: absAmt,
            description: desc,
            accountId: acc.id,
            categoryId: targetCat.id,
            date: r.date,
            note: r.note,
            currency: r.currency == acc.currency ? '' : r.currency,
          );
          newTransactions.add(tx);
          accountDeltas[acc.id] =
              (accountDeltas[acc.id] ?? 0.0) + (isIncome ? absAmt : -absAmt);
        }
      }

      await DBHelper.batchImportExternal(
        newAccounts: newAccounts,
        newCategories: newCategories,
        newTransactions: newTransactions,
        accountBalanceDeltas: accountDeltas,
      );
      await load();
      return newTransactions.length;
    });
  }


  Future<void> _restoreGreenStash(String jsonStr) async {
    await _serializeMutation(() async {
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map || decoded['data'] is! List) {
        throw const FormatException('Invalid GreenStash format.');
      }

      for (var item in decoded['data']) {
        final goal = item['goal'];
        if (goal == null) continue;

        final sg = SavingsGoal(
          id: newId(),
          name: goal['title'] ?? 'GreenStash Goal',
          targetAmount: (goal['targetAmount'] ?? 0).toDouble(),
          currency: settings.currency,
          colorValue: 0xFF386A1F,
          targetDate: goal['deadline'] != null && goal['deadline'] > 0
              ? DateTime.fromMillisecondsSinceEpoch(goal['deadline'])
              : null,
        );
        await addSavingsGoal(sg);

        double currentAmount = 0.0;
        if (item['transactions'] is List) {
          for (var tx in item['transactions']) {
            bool isDeposit = true;
            if (tx['type'] == 1 ||
                tx['type'] == 'withdrawal' ||
                tx['type'] == 'Withdraw' ||
                tx['isDeposit'] == false) {
              isDeposit = false;
            }
            double amt = (tx['amount'] ?? 0).toDouble().abs();

            await DBHelper.insertSavingsContribution(SavingsContribution(
              id: newId(),
              goalId: sg.id,
              amount: amt,
              accountId: '',
              type: isDeposit ? 'contribution' : 'withdrawal',
              date: DateTime.fromMillisecondsSinceEpoch(
                  tx['timeStamp'] ?? DateTime.now().millisecondsSinceEpoch),
              note: tx['notes'] ?? '',
            ));
            if (isDeposit) {
              currentAmount += amt;
            } else {
              currentAmount -= amt;
            }
          }
        }
        sg.currentAmount = currentAmount;
        await DBHelper.updateSavingsGoal(sg);
      }
      await load();
    });
  }

  // Parses a single CSV line according to RFC-4180 rules (quoted fields and "" escapes).
  static List<String> _parseCsvRow(String line) {
    final fields = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < line.length && line[i + 1] == '"') {
            buf.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          buf.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          fields.add(buf.toString());
          buf.clear();
        } else {
          buf.write(ch);
        }
      }
    }
    fields.add(buf.toString());
    return fields;
  }

  bool isTransactionSelectionMode = false;
  void setTransactionSelectionMode(bool value) {
    if (isTransactionSelectionMode != value) {
      isTransactionSelectionMode = value;
      notifyListeners();
    }
  }
  final ValueNotifier<int> tabIndexNotifier = ValueNotifier<int>(0);

  /// One item, on whatever screen draws it, asked to say "I am here" once.
  /// The nonce makes a repeat request for the same item fire again, and lets
  /// the screen that played it clear only its own request.
  HighlightRequest? highlight;
  final ValueNotifier<HighlightRequest?> highlightNotifier =
      ValueNotifier<HighlightRequest?>(null);
  int _highlightNonce = 0;

  /// Asks the screen that shows this item to light it up. The screen reads it
  /// from [highlightNotifier]; nothing is pushed or shown from here.
  void requestHighlight(String kind, String? id) {
    _highlightNonce++;
    highlight = HighlightRequest(kind: kind, id: id, nonce: _highlightNonce);
    highlightNotifier.value = highlight;
  }

  /// Clears the request once it has been played, and only that one.
  void clearHighlight(int nonce) {
    if (highlight?.nonce != nonce) return;
    highlight = null;
    highlightNotifier.value = null;
  }

  /// A request for a list to bring one of its rows into view before anything
  /// lights up. Held as "kind:id" so a screen can ignore what is not its own.
  /// The screen that scrolls it into view then asks for the highlight itself,
  /// which is what stops a row being lit while it is still off screen.
  String? reveal;
  final ValueNotifier<String?> revealNotifier = ValueNotifier<String?>(null);

  void requestReveal(String kind, String id) {
    reveal = '$kind:$id';
    revealNotifier.value = reveal;
  }

  void clearReveal() {
    reveal = null;
    revealNotifier.value = null;
  }

  /// Index of tab [id] in the user's current layout, or null when hidden.
  int? navTabIndexOf(String id) => mainTabIndex(id);

  /// Navigates the bottom nav to tab [id] when it is visible. Returns
  /// false when the tab is hidden so the caller can push the screen as a
  /// route instead.
  bool goToTab(String id) {
    final i = navTabIndexOf(id);
    if (i == null) return false;
    tabIndexNotifier.value = i;
    return true;
  }
  final ValueNotifier<int> accountsTabNotifier = ValueNotifier<int>(0);

  Set<String> get _linkedBankAccountIds => accounts
      .where((a) =>
          a.isDebit &&
          a.linkedAccountId != null &&
          a.linkedAccountId!.isNotEmpty)
      .map((a) => a.linkedAccountId!)
      .toSet();

  List<Account> get nonBankAccounts {
    final linkedBankIds = _linkedBankAccountIds;
    return accounts
        .where((a) =>
            a.type != 'bank' ||
            a.dontLinkToCard ||
            !linkedBankIds.contains(a.id))
        .toList();
  }

  /// Accounts directly usable for expense/income/loan/lended transactions:
  /// Cards, Cash, Wallets, Savings, plus Bank accounts with no linked Debit Card
  /// (or [dontLinkToCard] enabled). Excludes Gold accounts.
  List<Account> get spendableAccounts {
    final linkedBankIds = _linkedBankAccountIds;
    final primary = accounts.where((a) {
      if (a.isGold) return false;
      if (a.type == 'bank') {
        return a.dontLinkToCard || !linkedBankIds.contains(a.id);
      }
      return true;
    }).toList();
    if (primary.isNotEmpty) return primary;
    return accounts.where((a) => !a.isGold).toList();
  }

  /// Accounts eligible for internal transfers (Bank, Cash, Savings — excludes Cards & Gold).
  List<Account> get transferableAccounts =>
      accounts.where((a) => !a.isCard && !a.isGold).toList();

  void reorderCategories(int oldIndex, int newIndex, String type,
      {String? parentId}) {
    if (oldIndex < newIndex) newIndex -= 1;

    final scoped = categories
        .where((c) =>
            !c.isSystem &&
            c.type == type &&
            (parentId == null ? !c.isSubcategory : c.parentId == parentId))
        .toList();
    if (oldIndex < 0 ||
        oldIndex >= scoped.length ||
        newIndex < 0 ||
        newIndex >= scoped.length) {
      return;
    }

    final item = scoped[oldIndex];
    final next = List<AppCategory>.from(categories)..remove(item);

    int insertionIndex = 0;
    int currentScopedIndex = 0;
    for (int i = 0; i < next.length; i++) {
      final c = next[i];
      final inScope = !c.isSystem &&
          c.type == type &&
          (parentId == null ? !c.isSubcategory : c.parentId == parentId);
      if (inScope) {
        if (currentScopedIndex == newIndex) {
          insertionIndex = i;
          break;
        }
        currentScopedIndex++;
      }
      insertionIndex = i + 1;
    }

    next.insert(insertionIndex, item);
    for (int i = 0; i < next.length; i++) {
      next[i] = next[i].copyWith(orderIndex: i);
    }
    categories = next;
    notifyListeners();
    final ids = next.map((c) => c.id).toList();
    _serializeMutation(() async {
      await DBHelper.updateCategoryOrder(ids);
    });
  }

  /// How many rows are filed under a category, so the screen can ask where
  /// they should go before it deletes anything.
  Future<int> categoryUsage(String id) => DBHelper.categoryUsageCount(id);

  /// Deletes a category and files everything that used it under
  /// [replacementId]. No row is left pointing at a category that is gone.
  Future<void> deleteCategoryInto(String id, String replacementId) async {
    await _serializeMutation(() async {
      await DBHelper.deleteCategoryReplacing(id, replacementId);
      categories = await DBHelper.getCategories();
      await load();
      notifyListeners();
    });
  }

  Future<VoidCallback> deleteCategoryWithUndo(String id) async {
    final cat = categories.firstWhereOrNull((c) => c.id == id);
    if (cat == null) return () {};
    // A category that still has rows filed on it is never deleted on its own:
    // they would be left naming a category that is gone, and their spending
    // would fall out of the category it belonged to. The screen asks where
    // the rows should go and moves them first; this is the same rule in the
    // one place that cannot be skipped.
    if (await categoryUsage(id) > 0) return () {};
    final idx = categories.indexOf(cat);
    final childSnapshots = categories
        .where((c) => c.parentId == id)
        .map((c) => c)
        .toList();
    categories = categories
        .where((c) => c.id != id)
        .map((c) => c.parentId == id ? c.copyWith(clearParentId: true) : c)
        .toList();
    await DBHelper.deleteCategory(id);
    notifyListeners();
    return () {
      final next = List<AppCategory>.from(categories);
      final restoreIdx = idx.clamp(0, next.length);
      next.insert(restoreIdx, cat);
      for (int i = 0; i < next.length; i++) {
        if (childSnapshots.any((cs) => cs.id == next[i].id)) {
          next[i] = next[i].copyWith(parentId: id);
        }
      }
      categories = next;
      notifyListeners();
      _serializeMutation(() async {
        await DBHelper.insertCategory(cat);
        for (final child in childSnapshots) {
          await DBHelper.updateCategory(child);
        }
      });
    };
  }

  void reorderAccounts(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) newIndex -= 1;
    final next = List<Account>.from(accounts);
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    accounts = next;
    notifyListeners();
    final ids = next.map((a) => a.id).toList();
    _serializeMutation(() async {
      await DBHelper.updateAccountOrder(ids);
    });
  }

  double getBankTotalBalance(String id) {
    final acc = accountById(id);
    if (acc == null) return 0;
    return acc.balance; // Simplified. You could sum transactions if needed.
  }

  Future<VoidCallback> deleteTransactionWithUndo(String id) async {
    final tx = transactions.firstWhereOrNull((t) => t.id == id);
    if (tx == null) return () async {};
    if (tx.transferGroupId != null && tx.transferGroupId!.isNotEmpty) {
      final groupMembers = transactions
          .where((t) =>
              t.transferGroupId == tx.transferGroupId ||
              (t.feeGroupId != null && t.feeGroupId == tx.transferGroupId))
          .toList();
      final groupSplits = <String, List<TransactionSplit>>{
        for (final m in groupMembers)
          m.id: List<TransactionSplit>.from(getSplits(m.id)),
      };
      final groupAccSplits = <String, List<AccountSplit>>{
        for (final m in groupMembers)
          m.id: List<AccountSplit>.from(getAccountSplits(m.id)),
      };
      await deleteTransaction(id);
      final gtid = await _trashPush(
          'transaction_group',
          tx.description.isNotEmpty ? tx.description : 'Transfer',
          {
            'members': [
              for (final mm in groupMembers)
                {
                  'tx': mm.toMap(),
                  'splits': [for (final x in groupSplits[mm.id] ?? const <TransactionSplit>[]) x.toMap()],
                  'accSplits': [for (final x in groupAccSplits[mm.id] ?? const <AccountSplit>[]) x.toMap()],
                }
            ]
          });
      return () async {
        await _trashDrop(gtid);
        await _serializeMutation(() async {
          for (final member in groupMembers) {
            final mAcc = groupAccSplits[member.id] ?? const <AccountSplit>[];
            if (mAcc.isNotEmpty) {
              await DBHelper.applyTransactionWithBalance(member, 0);
              _insertTransactionInMemory(member);
              await _applyAccountSplits(member, mAcc);
            } else {
              final delta = _txDelta(member);
              final balAccId = balanceAccountIdFor(member.accountId);
              await DBHelper.applyTransactionWithBalance(member, delta);
              _patchAccountBalance(balAccId, delta);
              _insertTransactionInMemory(member);
            }
            final mSplits = groupSplits[member.id] ?? const [];
            if (mSplits.isNotEmpty) {
              await DBHelper.saveTransactionSplits(member.id, mSplits);
            }
          }
          splits = await DBHelper.getAllSplits();
          _rebuildSplitsCache();
          accountSplits = await DBHelper.getAllAccountSplits();
          _rebuildAccountSplitsCache();
          notifyListeners();
          updateHomeWidgets();
          recordNetWorthSnapshot();
        });
      };
    }

    final txSplits = List<TransactionSplit>.from(getSplits(id));
    final txAccSplits = List<AccountSplit>.from(getAccountSplits(id));
    final feeTxs = transactions
        .where((t) =>
            t.feeGroupId == xfeeGroupIdFor(id) ||
            t.feeGroupId == xadvanceGroupIdFor(id))
        .toList();
    final gam3yaRows = gam3yaPayments
        .where((p) => p.transactionId == id)
        .toList();
    // A bill's other people go with the bill when it is deleted, so the undo
    // has to carry them. Handing these lines back to [addTransaction] rebuilds
    // the share rows, the inflow a paid part wrote and the receivable an owed
    // part wrote, exactly as the bill was first entered.
    final txShares = billSharesFor(id);
    final txEdits = balanceEdits.where((e) => e.transactionId == id).toList();
    await deleteTransaction(id);
    final ttid = await _trashPush(
        'transaction',
        tx.description.isNotEmpty ? tx.description : formatAmount(tx.amount, tx.currency.isEmpty ? settings.currency : tx.currency),
        {
          'tx': tx.toMap(),
          'splits': [for (final x in txSplits) x.toMap()],
          'accSplits': [for (final x in txAccSplits) x.toMap()],
          // Fee rows and gam3ya links survive a Trash restore too (F-25).
          'fees': [for (final f in feeTxs) f.toMap()],
          'gam3ya': [for (final p in gam3yaRows) p.toMap()],
          'shares': [for (final s in txShares) s.toMap()],
        });
    return () async {
      await _trashDrop(ttid);
      await addTransaction(
        tx,
        splits: txSplits.isNotEmpty ? txSplits : null,
        accountSplits: txAccSplits.isNotEmpty ? txAccSplits : null,
        shares: txShares.isNotEmpty ? txShares : null,
      );
      for (final feeTx in feeTxs) {
        await _serializeMutation(() async {
          final feeDelta = _txDelta(feeTx);
          final feeBalId = balanceAccountIdFor(feeTx.accountId);
          await DBHelper.applyTransactionWithBalance(feeTx, feeDelta);
          _patchAccountBalance(feeBalId, feeDelta);
          _insertTransactionInMemory(feeTx);
        });
      }
      for (final p in gam3yaRows) {
        await DBHelper.insertGam3yaPayment(p);
      }
      // The record of a hand edit is part of what the undo restores, so the
      // page goes back to listing the edit it lists before the delete.
      for (final e in txEdits) {
        await DBHelper.restoreBalanceEdit(e);
      }
      if (txEdits.isNotEmpty) {
        balanceEdits = await DBHelper.getBalanceEdits();
      }
      if (gam3yaRows.isNotEmpty || feeTxs.isNotEmpty) {
        gam3yaPayments = await DBHelper.getGam3yaPayments();
        notifyListeners();
      }
    };
  }

  Future<VoidCallback> deleteLendedPersonWithUndo(String id) async {
    final person = lendedPeople.firstWhereOrNull((p) => p.id == id);
    if (person == null) return () async {};
    final personLended = lended.where((l) => l.personId == id).toList();
    final personPayments = [
      for (final l in personLended) ...paymentsFor(l.id),
    ];

    await deleteLendedPerson(id);
    final tid = await _trashPush('lended_person', person.name, {
      'person': person.toMap(),
      'lended': [for (final l in personLended) l.toMap()],
      'payments': [for (final p in personPayments) p.toMap()],
    });
    return () async {
      await _trashDrop(tid);
      await addLendedPerson(person);
      await _serializeMutation(() async {
        for (final l in personLended) {
          await DBHelper.insertLended(l);
        }
        for (final p in personPayments) {
          await DBHelper.insertLendedPayment(p);
        }
        lendedPayments = await DBHelper.getLendedPayments();
        // Put back exactly what the delete took: the same per-account deltas,
        // negated, now that the payment history is present again.
        for (final l in personLended) {
          for (final e in _lendedDeletionDeltas(l).entries) {
            await DBHelper.applyBalanceDelta(e.key, -e.value);
          }
        }
        lended = await DBHelper.getLended();
        accounts = await DBHelper.getAccounts();
        for (final l in lended.where((x) => x.personId == id)) {
          if (l.reminderEnabled && l.dueDate != null && !l.isSettled) {
            await _lendedNotif.scheduleLendedReminder(l, settings.currency,
                personName: person.name);
          }
        }
        notifyListeners();
        recordNetWorthSnapshot();
      });
    };
  }


  // ── Trash ────────────────────────────────────────────────────────────────
  List<TrashEntry> trash = [];
  bool trashAutoDelete = true;
  int trashRetentionDays = 30;

  Future<void> loadTrashSettings() async {
    final prefs = await SharedPreferences.getInstance();
    trashAutoDelete = prefs.getBool('trash_auto_delete') ?? true;
    trashRetentionDays = prefs.getInt('trash_retention_days') ?? 30;
    trash = await DBHelper.getTrash();
    await purgeExpiredTrash();
  }

  Future<void> setTrashAutoDelete(bool on) async {
    trashAutoDelete = on;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('trash_auto_delete', on);
    await purgeExpiredTrash();
    notifyListeners();
  }

  Future<void> setTrashRetentionDays(int days) async {
    trashRetentionDays = days;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('trash_retention_days', days);
    await purgeExpiredTrash();
    notifyListeners();
  }

  /// Removes items older than the retention window when auto-delete is on.
  Future<void> purgeExpiredTrash() async {
    if (!trashAutoDelete) return;
    final cutoff = DateTime.now().subtract(Duration(days: trashRetentionDays));
    final old = trash.where((t) => t.deletedAt.isBefore(cutoff)).toList();
    for (final t in old) {
      await DBHelper.deleteTrash(t.id);
    }
    if (old.isNotEmpty) trash = await DBHelper.getTrash();
  }

  Future<String> _trashPush(
      String kind, String label, Map<String, dynamic> payload) async {
    final entry = TrashEntry(
        id: newId(), kind: kind, label: label, payload: jsonEncode(payload));
    await DBHelper.insertTrash(entry);
    trash = await DBHelper.getTrash();
    notifyListeners();
    return entry.id;
  }

  Future<void> _trashDrop(String id) async {
    await DBHelper.deleteTrash(id);
    trash = await DBHelper.getTrash();
    notifyListeners();
  }

  Future<void> deleteTrashForever(String id) => _trashDrop(id);

  Future<void> emptyTrash() async {
    await DBHelper.clearTrash();
    await logActivity('trash_emptied', 'trash', null, '');
    trash = [];
    notifyListeners();
  }

  /// Puts a trashed item back. Returns false (and keeps it in Trash) when
  /// something it depends on, like its account, no longer exists.
  Future<bool> restoreFromTrash(String id) async {
    final e = trash.where((t) => t.id == id).firstOrNull;
    if (e == null) return false;
    final m = jsonDecode(e.payload) as Map<String, dynamic>;
    List<Map<String, dynamic>> maps(String k) => [
          for (final x in (m[k] as List? ?? const []))
            Map<String, dynamic>.from(x as Map)
        ];
    try {
      switch (e.kind) {
        case 'transaction':
          final tx = AppTransaction.fromMap(Map<String, dynamic>.from(m['tx'] as Map));
          if (accountById(tx.accountId) == null) return false;
          final sp = [for (final x in maps('splits')) TransactionSplit.fromMap(x)];
          final asp = [for (final x in maps('accSplits')) AccountSplit.fromMap(x)];
          // The bill's other people were deleted with it; the shares in the
          // trash payload put them back, with their inflow and receivable.
          final sh = [for (final x in maps('shares')) BillShare.fromMap(x)];
          await addTransaction(tx,
              splits: sp.isNotEmpty ? sp : null,
              accountSplits: asp.isNotEmpty ? asp : null,
              shares: sh.isNotEmpty ? sh : null);
          // Restore linked fee rows and gam3ya payment links (F-25).
          final feeMaps = maps('fees');
          for (final fm in feeMaps) {
            final feeTx = AppTransaction.fromMap(fm);
            await _serializeMutation(() async {
              final feeDelta = _txDelta(feeTx);
              final feeBalId = balanceAccountIdFor(feeTx.accountId);
              await DBHelper.applyTransactionWithBalance(feeTx, feeDelta);
              _patchAccountBalance(feeBalId, feeDelta);
              _insertTransactionInMemory(feeTx);
            });
          }
          final gam3yaMaps = maps('gam3ya');
          for (final gm in gam3yaMaps) {
            await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord.fromMap(gm));
          }
          if (gam3yaMaps.isNotEmpty) {
            gam3yaPayments = await DBHelper.getGam3yaPayments();
            notifyListeners();
          }
          break;
        case 'transaction_group':
          final members = maps('members');
          for (final mm in members) {
            final t = AppTransaction.fromMap(Map<String, dynamic>.from(mm['tx'] as Map));
            if (accountById(t.accountId) == null) return false;
          }
          await _serializeMutation(() async {
            for (final mm in members) {
              final t = AppTransaction.fromMap(Map<String, dynamic>.from(mm['tx'] as Map));
              final asp = [
                for (final x in (mm['accSplits'] as List? ?? const []))
                  AccountSplit.fromMap(Map<String, dynamic>.from(x as Map))
              ];
              if (asp.isNotEmpty) {
                await DBHelper.applyTransactionWithBalance(t, 0);
                _insertTransactionInMemory(t);
                await _applyAccountSplits(t, asp);
              } else {
                final delta = _txDelta(t);
                final balAccId = balanceAccountIdFor(t.accountId);
                await DBHelper.applyTransactionWithBalance(t, delta);
                _patchAccountBalance(balAccId, delta);
                _insertTransactionInMemory(t);
              }
              final sp = [
                for (final x in (mm['splits'] as List? ?? const []))
                  TransactionSplit.fromMap(Map<String, dynamic>.from(x as Map))
              ];
              if (sp.isNotEmpty) await DBHelper.saveTransactionSplits(t.id, sp);
            }
            splits = await DBHelper.getAllSplits();
            _rebuildSplitsCache();
            accountSplits = await DBHelper.getAllAccountSplits();
            _rebuildAccountSplitsCache();
            notifyListeners();
            updateHomeWidgets();
            recordNetWorthSnapshot();
          });
          break;
        case 'recurring':
          final r = RecurringPayment.fromMap(Map<String, dynamic>.from(m['rec'] as Map));
          if (accountById(r.accountId) == null) return false;
          await addRecurring(r);
          for (final h in maps('history')) {
            await DBHelper.insertRecurringHistory(RecurringHistoryEntry.fromMap(h));
          }
          _historyCache.remove(r.id);
          recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
          break;
        case 'lended_person':
          await addLendedPerson(
              LendedPerson.fromMap(Map<String, dynamic>.from(m['person'] as Map)));
          for (final l in maps('lended')) {
            await addLended(LendedMoney.fromMap(l));
          }
          break;
        case 'loan':
          final l = Loan.fromMap(Map<String, dynamic>.from(m['loan'] as Map));
          final pays = [for (final x in maps('payments')) LoanPayment.fromMap(x)];
          await _serializeMutation(() async {
            await DBHelper.insertLoan(l);
            if (l.transferAccountId != null) {
              await _updateAccountBalance(l.transferAccountId!, l.principal);
            }
            for (final p in pays) {
              await DBHelper.insertLoanPayment(p);
              if (p.accountId != null) {
                await _updateAccountBalance(p.accountId!, -p.amount);
              }
            }
            loans = await DBHelper.getLoans();
            loanPayments = await DBHelper.getAllLoanPayments();
            notifyListeners();
            recordNetWorthSnapshot();
            if (l.reminderEnabled) await _loanNotif.scheduleReminder(l);
          });
          break;
        case 'gam3ya':
          final g = Gam3ya.fromMap(Map<String, dynamic>.from(m['g'] as Map));
          await addGam3ya(g);
          for (final x in maps('payments')) {
            await DBHelper.insertGam3yaPayment(Gam3yaPaymentRecord.fromMap(x));
          }
          gam3yaPayments = await DBHelper.getGam3yaPayments();
          notifyListeners();
          break;
        case 'account':
          final a = Account.fromMap(Map<String, dynamic>.from(m['account'] as Map));
          final txs = [for (final x in maps('txs')) AppTransaction.fromMap(x)];
          final sp = [for (final x in maps('splits')) TransactionSplit.fromMap(x)];
          await _serializeMutation(() async {
            await DBHelper.restoreAccountSnapshot(a, txs, sp);
            accounts = [...accounts, a];
            transactions = [...transactions, ...txs]
              ..sort((x, y) => y.date.compareTo(x.date));
            splits = [...splits, ...sp];
            _rebuildSplitsCache();
            notifyListeners();
            updateHomeWidgets();
            recordNetWorthSnapshot();
          });
          break;
        default:
          return false;
      }
    } catch (_) {
      return false;
    }
    // The object is back. Its id lives inside the payload and is not the trash
    // entry's id, so the row carries the label and the kind and opens the
    // list the thing belongs to rather than the thing itself.
    final logKind = switch (e.kind) {
      'transaction_group' => 'transfer',
      'lended_person' => 'person',
      _ => e.kind,
    };
    await logActivity('restored', logKind, null, e.label);
    await _trashDrop(id);
    return true;
  }

  /// Gam3ya delete that can be undone and lands in Trash.
  Future<VoidCallback> deleteGam3yaWithUndo(String id) async {
    final g = gam3yas.firstWhereOrNull((x) => x.id == id);
    if (g == null) return () async {};
    final pays = gam3yaPayments.where((p) => p.gam3yaId == id).toList();
    await deleteGam3ya(id);
    final tid = await _trashPush('gam3ya', g.name, {
      'g': g.toMap(),
      'payments': [for (final p in pays) p.toMap()],
    });
    return () async {
      await restoreFromTrash(tid);
    };
  }

  Future<VoidCallback> deleteRecurringWithUndo(String id) async {
    final rec = recurring.firstWhereOrNull((r) => r.id == id);
    if (rec == null) return () async {};
    final history = await DBHelper.getRecurringHistory(id);
    await deleteRecurring(id);
    final tid = await _trashPush('recurring', rec.name, {
      'rec': rec.toMap(),
      'history': [for (final h in history) h.toMap()],
    });
    return () async {
      await _trashDrop(tid);
      await addRecurring(rec);
      for (final h in history) {
        await DBHelper.insertRecurringHistory(h);
      }
      _historyCache.remove(id);
      recurringHistoryCount = await DBHelper.getRecurringHistoryCount();
      notifyListeners();
    };
  }

  Future<VoidCallback> deleteWishlistWithUndo(String id) async {
    final item = wishlist.firstWhereOrNull((w) => w.id == id);
    if (item == null) return () async {};
    await deleteWishlist(id);
    return () async {
      await addWishlist(item);
    };
  }

  /// True when [t] moved money on account [id]: directly, through its payment
  /// account, or as one part of an account-split payment.
  bool txTouchesAccount(AppTransaction t, String id) {
    final parts = getAccountSplits(t.id);
    if (parts.isNotEmpty) return parts.any((p) => p.accountId == id);
    return t.accountId == id || t.paidViaAccountId == id;
  }

  /// The amount of [t] that belongs to account [id]. For an account-split
  /// transaction that is this account's parts only, not the whole amount.
  double txShareForAccount(AppTransaction t, String id) {
    final parts = getAccountSplits(t.id);
    if (parts.isEmpty) return t.amount;
    var sum = 0.0;
    for (final p in parts) {
      if (p.accountId == id) sum += p.amount;
    }
    return sum;
  }

  List<AppTransaction> getAccountTransactions(String id) {
    return transactions.where((t) => txTouchesAccount(t, id)).toList();
  }

  double getAccountIncome(String id) {
    return getAccountTransactions(id)
        .where((t) => t.type == 'income' && !isExcludedFromReporting(t))
        .fold(0.0, (sum, t) => sum + txShareForAccount(t, id));
  }

  double getAccountExpense(String id) {
    return getAccountTransactions(id)
        .where((t) => t.type == 'expense' && !isExcludedFromReporting(t))
        .fold(0.0, (sum, t) => sum + txShareForAccount(t, id));
  }

  /// The words of a description, with the things two typings of the same words
  /// disagree on taken out: case, spacing, punctuation, Arabic diacritics and
  /// tatweel, and the letters that are written more than one way.
  static String _dupeWords(String text) {
    var s = text.toLowerCase().trim();
    s = s.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '');
    s = s.replaceAll(RegExp('[أإآٱ]'), 'ا');
    s = s.replaceAll('ى', 'ي').replaceAll('ة', 'ه');
    s = s.replaceAll(RegExp(r'[^\w\s\u0600-\u06FF]+'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Whether two descriptions name the same payment. One that says nothing
  /// either way - an empty one - does not rule a duplicate out, because the
  /// amount, the day and the account still line up.
  static bool _sameWords(String a, String b) {
    if (a.isEmpty || b.isEmpty) return true;
    if (a == b) return true;
    if (a.contains(b) || b.contains(a)) return true;
    final wa = a.split(' ').where((w) => w.length >= 2).toSet();
    final wb = b.split(' ').where((w) => w.length >= 2).toSet();
    if (wa.isEmpty || wb.isEmpty) return true;
    final shared = wa.intersection(wb).length;
    final longest = wa.length > wb.length ? wa.length : wb.length;
    return shared / longest >= 0.6;
  }

  /// The payments this entry would be a second copy of.
  ///
  /// A duplicate is the same payment, so it is the same account paying, the
  /// same instrument, the same amount in the same currency, the same direction
  /// of money, within two calendar days, for the same words. The account is
  /// read as the one the money leaves and the instrument as the card it left
  /// on: a card payment is stored under its bank with the card named beside
  /// it, while the entry form still holds the card, and both sides have to be
  /// read the same way or a card payment entered twice is never caught.
  ///
  /// Comparing the amount alone flagged every payment that happened to cost
  /// the same, which is what made the warning easy to ignore.
  List<AppTransaction> findPossibleDuplicates(AppTransaction tx, {String? excludeId}) {
    if (tx.isTransfer || tx.isInvestment) return const [];
    final currency = txCurrency(tx);
    final account = balanceAccountIdFor(tx.accountId);
    final instrument = tx.paidViaAccountId ?? tx.accountId;
    final day = DateTime(tx.date.year, tx.date.month, tx.date.day);
    final words = _dupeWords(tx.description);
    return transactions.where((t) {
      if (t.id == excludeId) return false;
      if (t.isTransfer || t.isInvestment) return false;
      if (t.type != tx.type) return false;
      if (balanceAccountIdFor(t.accountId) != account) return false;
      if ((t.paidViaAccountId ?? t.accountId) != instrument) return false;
      if (txCurrency(t) != currency) return false;
      if ((t.amount - tx.amount).abs() >= 0.005) return false;
      final tDay = DateTime(t.date.year, t.date.month, t.date.day);
      if (tDay.difference(day).inDays.abs() > 2) return false;
      return _sameWords(words, _dupeWords(t.description));
    }).toList();
  }
  // ── Bank reader ─────────────────────────────────────────────────────────
  //
  // Stage 1: the app reads what the bank sent, shows him what it understood,
  // and writes an entry only for a message he accepts. Nothing is written
  // before that, and a rejected message writes nothing at all - it stays a row
  // with the raw text, so the same message cannot come back on the next scan
  // and be judged again by accident.

  /// Every message the reader has stored, newest first.
  List<BankMessage> bankMessages = [];

  /// Set while a scan is running, so the screen can say so instead of
  /// offering the button twice.
  bool bankScanning = false;

  /// Why the last scan stored nothing, when it stored nothing for a reason
  /// worth saying (no permission, no senders, no messages in the window).
  String bankScanNote = '';

  List<BankMessage> get bankPending =>
      bankMessages.where((m) => m.isPending).toList();

  Future<void> loadBankMessages() async {
    try {
      final rows = await AppDatabase.instance
          .customSelect(
              'SELECT * FROM bank_messages ORDER BY received_at DESC LIMIT 500')
          .get();
      bankMessages = rows.map((r) => BankMessage.fromMap(r.data)).toList();
    } catch (_) {
      bankMessages = [];
    }
  }

  /// Reads the phone's inbox and stores every message from a configured
  /// sender that is not already stored. Returns how many were new.
  ///
  /// The window starts at the newest message already held (less two days, so
  /// a message that arrives while the phone is off is still caught) and never
  /// reaches further back than a year: a first scan of a year of bank
  /// messages is a review he can get through, and older ones can be asked for
  /// later by widening the window.
  Future<int> scanBankMessages() async {
    final senders =
        settings.bankSenders.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (senders.isEmpty) {
      bankScanNote = 'no_senders';
      notifyListeners();
      return 0;
    }
    if (!await BankSms.hasPermission()) {
      bankScanNote = 'no_permission';
      notifyListeners();
      return 0;
    }
    bankScanning = true;
    bankScanNote = '';
    notifyListeners();

    try {
      final now = DateTime.now();
      var since = now.subtract(const Duration(days: 365));
      final newest = bankMessages.isEmpty ? null : bankMessages.first.receivedAt;
      if (newest != null) {
        final fromNewest = newest.subtract(const Duration(days: 2));
        if (fromNewest.isAfter(since)) since = fromNewest;
      }

      final inbox = await BankSms.read(since: since);
      final known = bankMessages.map((m) => m.id).toSet();
      var added = 0;

      for (final row in inbox) {
        final mine = senders.any((s) => BankMessageParser.senderMatches(row.sender, s));
        if (!mine) continue;
        final id = row.platformId.isNotEmpty
            ? 'sms:${row.platformId}'
            : 'sms:${crypto.sha1.convert(utf8.encode('${row.sender}|${row.receivedAt.millisecondsSinceEpoch}|${row.body}'))}';
        if (known.contains(id)) continue;

        final parse = BankMessageParser.read(row.body, receivedAt: row.receivedAt);
        final msg = BankMessage(
          id: id,
          sender: row.sender,
          body: row.body,
          receivedAt: row.receivedAt,
          storedAt: now,
          parse: parse,
        );
        await AppDatabase.instance.customStatement(
          'INSERT OR IGNORE INTO bank_messages '
          '(id, sender, body, received_at, stored_at, state, parse_json, transaction_id, decided_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            msg.id,
            msg.sender,
            msg.body,
            msg.receivedAt.toIso8601String(),
            msg.storedAt.toIso8601String(),
            msg.state,
            msg.parse == null ? null : jsonEncode(msg.parse!.toJson()),
            null,
            null,
          ],
        );
        known.add(id);
        added++;
      }

      if (added == 0) bankScanNote = 'nothing_new';
      await loadBankMessages();
      return added;
    } finally {
      bankScanning = false;
      notifyListeners();
    }
  }

  /// Accepts or rejects one message.
  ///
  /// Accepting writes what the message says, and only what it says: a charge
  /// becomes an expense on the card it names, a statement fills the card's
  /// statement slot with the figure the bank stated, and a payment is marked
  /// accepted without an entry because the account it came from is stage 2's
  /// question. Rejecting writes nothing but the decision.
  Future<BankDecision> decideBankMessage(BankMessage m,
      {required bool accept}) async {
    if (!accept) {
      await _writeBankDecision(m.id, 'rejected', null);
      await loadBankMessages();
      notifyListeners();
      return BankDecision.rejected;
    }

    final parse = m.parse;
    final account = _accountForLast4(parse?.last4);

    if (parse == null || parse.amount == null) {
      await _writeBankDecision(m.id, 'accepted', null);
      await loadBankMessages();
      notifyListeners();
      return BankDecision.acceptedNothing;
    }

    if (parse.kind == BankMessageKind.statement) {
      if (account == null) return BankDecision.needsAccount;
      final day = parse.date ?? m.receivedAt;
      final closed = DateTime(day.year, day.month, day.day);
      await updateAccount(account.copyWith(
        statementAmount: parse.amount,
        statementAmountDate: closed.toIso8601String(),
        statementAmountSource: StatementSource.bank.key,
      ));
      await _writeBankDecision(m.id, 'accepted', null);
      await loadBankMessages();
      notifyListeners();
      return BankDecision.statementStored;
    }

    if (parse.kind != BankMessageKind.charge) {
      // A payment names no account on this side: marking it accepted records
      // that the bank said so, and leaves the money to stage 2.
      await _writeBankDecision(m.id, 'accepted', null);
      await loadBankMessages();
      notifyListeners();
      return BankDecision.acceptedNothing;
    }

    if (account == null) return BankDecision.needsAccount;

    final date = parse.date ?? m.receivedAt;
    final sameDay = DateTime(date.year, date.month, date.day);
    final existing = transactions
        .where((t) =>
            t.accountId == account.id &&
            t.type == 'expense' &&
            !t.isTransfer &&
            (t.amount - parse.amount!).abs() < 0.01 &&
            DateTime(t.date.year, t.date.month, t.date.day)
                    .difference(sameDay)
                    .inDays
                    .abs() <=
                1)
        .toList();
    if (existing.isNotEmpty) {
      // He already has this one, typed or imported. Writing it again would
      // double what he spent, so the message is linked to the row it matches
      // and the screen says so.
      await _writeBankDecision(m.id, 'accepted', existing.first.id);
      await loadBankMessages();
      notifyListeners();
      return BankDecision.alreadyRecorded;
    }

    final entryId = _uuid.v4();
    await addTransaction(AppTransaction(
      id: entryId,
      type: 'expense',
      amount: parse.amount!,
      description: (parse.merchant != null && parse.merchant!.isNotEmpty)
          ? parse.merchant!
          : m.sender,
      accountId: account.id,
      categoryId: 'cw_general_misc',
      date: date,
      note: m.body,
      currency: parse.currency.isEmpty ? account.currency : parse.currency,
    ));
    await _writeBankDecision(m.id, 'accepted', entryId);
    await loadBankMessages();
    notifyListeners();
    return BankDecision.entryWritten;
  }

  /// The card or account a message is about, by its last four digits.
  Account? _accountForLast4(String? last4) {
    if (last4 == null || last4.isEmpty) return null;
    for (final a in accounts) {
      if (a.cardNumberLast4 == last4) return a;
    }
    return null;
  }

  Future<void> _writeBankDecision(
      String id, String state, String? transactionId) async {
    await AppDatabase.instance.customStatement(
      'UPDATE bank_messages SET state = ?, transaction_id = ?, decided_at = ? WHERE id = ?',
      [state, transactionId, DateTime.now().toIso8601String(), id],
    );
  }

  /// Stores a statement figure he typed himself, on the same slot the bank's
  /// message fills, so the card page has one figure and one source for it.
  Future<void> setCardStatement({
    required Account account,
    required double? amount,
    required DateTime? closedOn,
    required StatementSource source,
  }) async {
    await updateAccount(account.copyWith(
      statementAmount: amount,
      statementAmountDate: closedOn?.toIso8601String(),
      statementAmountSource: source.key,
      clearStatement: amount == null,
    ));
    notifyListeners();
  }


}

/// What accepting one bank message did.
enum BankDecision {
  /// He rejected it: nothing was written.
  rejected,

  /// Accepted, but the message asked for nothing to be written (a payment, or
  /// a message the reader understood too little of).
  acceptedNothing,

  /// A charge was written as an expense on the card it named.
  entryWritten,

  /// The card already had this amount on that day; the message was linked to
  /// the entry rather than doubling it.
  alreadyRecorded,

  /// A statement figure was stored on the card it belongs to.
  statementStored,

  /// The message names a card this app does not hold. Nothing was written and
  /// the message stays pending, so adding the card and accepting again works.
  needsAccount,
}

/// What a loan edit did: it was saved, or it was refused because it would
/// strand months he has already settled. A refusal carries those months so the
/// screen can name them rather than saying only that something went wrong.
class LoanTermEditResult {
  final bool applied;
  final List<DateTime> strandedMonths;

  const LoanTermEditResult.applied()
      : applied = true,
        strandedMonths = const [];

  const LoanTermEditResult.refused(this.strandedMonths) : applied = false;
}
