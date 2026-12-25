// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home_cardBalancesCaption => 'card balances';

  @override
  String get home_liabilitiesCaption => 'liabilities';

  @override
  String get home_personalDebtsLoans => 'Personal debts & loans';

  @override
  String creditCard_dayCount(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days',
      one: '$days day',
    );
    return '$_temp0';
  }

  @override
  String creditCard_overdueDays(String days) {
    return 'Overdue ($days)';
  }

  @override
  String get accountDetail_addExpense => 'Add expense';

  @override
  String get accountDetail_addIncome => 'Add income';

  @override
  String home_netWithGoals(String assets, String saved) {
    return 'Assets $assets + goals $saved';
  }

  @override
  String home_netComposition(
      String assets, String saved, String debtLabel, String debts) {
    return 'Assets $assets + goals $saved − $debtLabel $debts';
  }

  @override
  String get appTitle => 'Qirsh';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_appearance => 'Appearance';

  @override
  String get settings_theme => 'Theme';

  @override
  String get settings_system => 'System';

  @override
  String get settings_light => 'Light';

  @override
  String get settings_dark => 'Dark';

  @override
  String get settings_amoledTitle => 'Pure Black (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'Forces black backgrounds in dark mode';

  @override
  String get settings_digits => 'Digits';

  @override
  String get settings_digitsSub =>
      'Arabic-Indic digits follow the app language. Turn this on to write 123 everywhere.';

  @override
  String get settings_digitsAuto => 'App language';

  @override
  String get settings_digitsLatin => '123 Latin';

  @override
  String get settings_systemDefault => 'System Default';

  @override
  String get settings_dynamicColor => 'Dynamic Color';

  @override
  String get settings_dynamicColorSubtitle => 'Use system wallpaper colors';

  @override
  String get settings_accentColor => 'Accent Color';

  @override
  String get settings_accentColorSubtitle => 'Choose a seed color for the app';

  @override
  String get settings_appFont => 'App Font';

  @override
  String get settings_currency => 'Currency';

  @override
  String get settings_defaultCurrency => 'Default Currency';

  @override
  String get settings_preferences => 'Preferences';

  @override
  String get settings_weekStartsOn => 'Week Starts On';

  @override
  String get settings_monday => 'Monday';

  @override
  String get settings_sunday => 'Sunday';

  @override
  String get settings_hideBalance => 'Hide Balance';

  @override
  String get settings_hideBalanceSubtitle => 'Show ••••• instead of amounts';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_profile => 'Profile';

  @override
  String get settings_displayName => 'Display Name';

  @override
  String get settings_notSet => 'Not set';

  @override
  String get settings_about => 'About';

  @override
  String get settings_version => 'Version';

  @override
  String get settings_privacy => 'Privacy';

  @override
  String settings_privacySubtitle(String percent) {
    return 'All data stored locally — $percent% offline';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'View source code';

  @override
  String get settings_developer => 'Developer';

  @override
  String get settings_developerSubtitle =>
      'Discover more projects by Mina Android';

  @override
  String get settings_githubProfile => 'GitHub Profile';

  @override
  String get settings_developerWebsite => 'Developer Website';

  @override
  String get settings_close => 'Close';

  @override
  String get settings_yourName => 'Your name';

  @override
  String get settings_cancel => 'Cancel';

  @override
  String get settings_save => 'Save';

  @override
  String recurring_expenses(Object count) {
    return 'Expenses ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Income ($count)';
  }

  @override
  String get recurring_monthly => 'Monthly';

  @override
  String get recurring_weekly => 'Weekly';

  @override
  String get recurring_noRecurringExpenses => 'No recurring expenses';

  @override
  String get recurring_noRecurringIncome => 'No recurring income';

  @override
  String get recurring_addExpense => 'Add Expense';

  @override
  String get recurring_addIncome => 'Add Income';

  @override
  String get recurring_tapPlusToAddOne => 'Tap + to add one';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'From $date · Ongoing';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total paid';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get recurring_overdue => 'Overdue!';

  @override
  String get recurring_dueToday => 'Due Today';

  @override
  String recurring_dueInDays(Object days) {
    return 'Due in ${days}d';
  }

  @override
  String get recurring_edit => 'Edit';

  @override
  String get recurring_skipBtn => 'Skip';

  @override
  String recurring_nextDate(Object date) {
    return 'Next: $date';
  }

  @override
  String get recurring_pay => 'Pay';

  @override
  String get recurring_del => 'Del';

  @override
  String recurring_historyCount(Object count) {
    return 'History ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Payment history';

  @override
  String get recurring_notificationPermissionDenied =>
      'Notification permission denied. Enable it in Settings → Apps → Qirsh → Notifications.';

  @override
  String get recurring_remindMeAt => 'Remind me at';

  @override
  String get recurring_editRecurring => 'Edit Recurring';

  @override
  String get recurring_addRecurring => 'Add a Recurring Payment';

  @override
  String get recurring_name => 'Name';

  @override
  String get recurring_amountPerPayment => 'Amount per payment';

  @override
  String recurring_firstDate(Object date) {
    return 'First: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Last: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'No last payment (ongoing)';

  @override
  String get accountsOverview_title => 'Accounts';

  @override
  String get accountsOverview_subtitle =>
      'What you can spend, and what you set aside';

  @override
  String get accountsOverview_owned => 'Owned';

  @override
  String accountsOverview_cardsNotCounted(String amount) {
    return 'Cards are not in this figure - they owe $amount';
  }

  @override
  String accountsOverview_counted(String counted, String total) {
    return '$counted of $total counted';
  }

  @override
  String get accountsOverview_spendableNow => 'Spendable now';

  @override
  String get accountsOverview_setAside => 'Set aside';

  @override
  String get accountsOverview_leftOut => 'Left out';

  @override
  String get accountsOverview_notCounted => 'Not counted';

  @override
  String accountsOverview_leftOutLine(String name, String amount) {
    return '$name left out · $amount';
  }

  @override
  String accountsOverview_leftOutMore(
      String name, String count, String amount) {
    return '$name +$count more left out · $amount';
  }

  @override
  String get accountsOverview_include => 'Count this account again';

  @override
  String get accountsOverview_exclude => 'Leave this account out of the total';

  @override
  String get accounts_setAside => 'Set aside';

  @override
  String get accounts_setAsideHint =>
      'Kept apart from what you can spend now, still yours';

  @override
  String get accounts_refreshExchangeRates => 'Refresh exchange rates';

  @override
  String get accounts_noAccounts => 'No accounts';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Tap + to add your first account';

  @override
  String get accounts_fetchingExchangeRates => 'Fetching exchange rates…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Exchange rates unavailable (offline). Balances shown in native currency.';

  @override
  String get accounts_unknown => 'Unknown';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Rates updated $timeStr · Tap ↺ to refresh';
  }

  @override
  String get accounts_goldCaps => 'GOLD';

  @override
  String get accounts_balance => 'Balance';

  @override
  String get accounts_income => 'Income';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Expense';

  @override
  String get accounts_txs => 'Txs';

  @override
  String get accounts_value => 'Value';

  @override
  String get accounts_karat => 'Karat';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage pure';
  }

  @override
  String get accounts_weightLabel => 'Weight';

  @override
  String get accounts_perGram => 'Per gram';

  @override
  String get accounts_bank => 'Bank';

  @override
  String get accounts_cash => 'Cash';

  @override
  String get accounts_savings => 'Savings';

  @override
  String get accounts_paylater => 'Paylater card';

  @override
  String get card_kindCredit => 'Credit';

  @override
  String get card_kindDebit => 'Debit';

  @override
  String get card_kindPrepaid => 'Prepaid';

  @override
  String get card_kindPaylater => 'Pay later';

  @override
  String get accounts_walletPhoneOptional => 'Wallet phone number (optional)';

  @override
  String get accounts_savingsTargetOptional => 'Savings target (optional)';

  @override
  String get accounts_savingsYieldOptional => 'Annual yield (optional)';

  @override
  String get accounts_savingsLockUntilOptional => 'Locked until (optional)';

  @override
  String accounts_savingsLockedUntil(String date) {
    return 'Locked until $date';
  }

  @override
  String get accounts_currentlyOwedOptional => 'Currently owed (optional)';

  @override
  String get accounts_creditCard => 'Credit Card';

  @override
  String get accounts_eWallet => 'E-Wallet';

  @override
  String get accounts_gold => 'Gold';

  @override
  String get accounts_editAccount => 'Edit Account';

  @override
  String get accounts_addAccount => 'Add New Account';

  @override
  String get accounts_accountName => 'Account Name';

  @override
  String get accounts_weightInGrams => 'Weight in grams';

  @override
  String get accounts_initialBalance => 'Initial Balance';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Won\'t count toward your home screen total';

  @override
  String get accounts_saveChanges => 'Save Changes';

  @override
  String get accounts_addAccountBtn => 'Add Account';

  @override
  String get accounts_fetchingGoldPrice => 'Fetching gold price…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Gold price unavailable — check your connection';

  @override
  String lended_person_owesYou(Object name) {
    return '$name owes you';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'You owe $name';
  }

  @override
  String get lended_person_allSettledUp => 'All settled up';

  @override
  String get lended_person_noRecordsYet => 'No records yet';

  @override
  String get lended_person_tapPlusToLog =>
      'Tap + to log money lent or borrowed';

  @override
  String get lended_person_name => 'Name';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Notes (optional)';

  @override
  String get lended_person_lent => 'Lent';

  @override
  String get lended_person_borrowed => 'Borrowed';

  @override
  String get lended_person_overdue => 'Overdue!';

  @override
  String lended_person_due(Object date) {
    return 'Due $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Reminder at $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Notification permission denied. Enable it in Settings → Apps → Qirsh → Notifications.';

  @override
  String get lended_person_remindMeAtPrompt => 'Remind me at';

  @override
  String get lended_person_editRecord => 'Edit Record';

  @override
  String get lended_person_addRecord => 'Add Record';

  @override
  String get lended_person_amount => 'Amount';

  @override
  String lended_person_dueColon(Object date) {
    return 'Due: $date';
  }

  @override
  String lended_person_dateColon(Object date) {
    return 'Date: $date';
  }

  @override
  String get lended_settle_title => 'Settle in full?';

  @override
  String lended_settle_remaining(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String lended_settle_impact(Object account, Object before, Object after) {
    return '$account: $before → $after';
  }

  @override
  String get lended_settle_impactNone =>
      'No account is linked, so no balance will change.';

  @override
  String get lended_settle_status => 'The record will be marked as settled.';

  @override
  String get lended_settle_full => 'Settle in full';

  @override
  String get lended_settle_partial => 'Partial payment';

  @override
  String get lended_person_noDueDate => 'No due date';

  @override
  String get lended_person_setDueFirst => 'Set a due date first';

  @override
  String get lended_person_notifiedOnDue =>
      'You\'ll be notified on the due date';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Get notified when this is due';

  @override
  String get lended_person_thatTimePassed =>
      'That time today has already passed — you\'ll be notified shortly instead.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'Notification fires on $date at $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Save Changes';

  @override
  String get lended_person_addRecordBtn => 'Add Record';

  @override
  String get transactions_searchTransactions => 'Search transactions...';

  @override
  String get transactions_all => 'All';

  @override
  String get transactions_income => 'Income';

  @override
  String get transactions_expenses => 'Expenses';

  @override
  String get transactions_lent => 'Lent';

  @override
  String get transactions_borrowed => 'Borrowed';

  @override
  String get transactions_noTransactions => 'No transactions';

  @override
  String get transactions_tapPlusToAddOne => 'Tap + to add one';

  @override
  String get transactions_today => 'Today';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Yesterday';

  @override
  String transactions_lentTo(Object name) {
    return 'Lent to $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Borrowed from $name';
  }

  @override
  String get transactions_unknown => 'Unknown';

  @override
  String transactions_due(Object date) {
    return 'Due $date';
  }

  @override
  String get transactions_unsettled => 'Unsettled';

  @override
  String get onboarding_restoreFailed =>
      'Restore failed: the file may be corrupted or not a Qirsh backup.';

  @override
  String get onboarding_continue => 'Continue';

  @override
  String get onboarding_getStarted => 'Get Started';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Your personal, $percent% offline finance tracker.\nAlready have a backup from another device or a previous install?';
  }

  @override
  String get onboarding_restoring => 'Restoring...';

  @override
  String get onboarding_chooseBackupFile => 'Choose Backup File';

  @override
  String get onboarding_letsGetYouSetUp => 'Let\'s get you set up';

  @override
  String get onboarding_yourName => 'Your name';

  @override
  String get onboarding_accountName => 'Account Name';

  @override
  String get onboarding_bank => 'Bank';

  @override
  String get onboarding_cash => 'Cash';

  @override
  String get onboarding_savings => 'Savings';

  @override
  String get onboarding_credit => 'Credit';

  @override
  String get onboarding_wallet => 'Wallet';

  @override
  String get onboarding_startingBalance => 'Starting Balance';

  @override
  String categories_moveRowsTo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries are filed here. Where should they go?',
      one: 'One entry is filed here. Where should it go?',
    );
    return '$_temp0';
  }

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_move => 'Move and delete';

  @override
  String get categories_systemCannotDelete =>
      'This is one of the app’s own categories and cannot be deleted';

  @override
  String get picker_next => 'Next';

  @override
  String get backup_integrityTitle => 'Data integrity';

  @override
  String get backup_integritySub =>
      'Check for records that point at something that no longer exists';

  @override
  String get backup_integrityClean =>
      'Nothing points at a record that is missing.';

  @override
  String backup_integrityFound(Object count) {
    return '$count links point at a record that is missing';
  }

  @override
  String get backup_replaceDataWarning =>
      'This will replace ALL your current data with the backup.\nThis cannot be undone.';

  @override
  String get backup_whatsIncluded => 'What\'s included';

  @override
  String get backup_backupDescription =>
      'Every backup includes all of your data — accounts, transactions, recurring payments and their pay/skip history, budgets, wishlist items, lent & borrowed people and records, assets, categories, and app settings.';

  @override
  String get backup_saving => 'Saving...';

  @override
  String get backup_saveBackup => 'Save Backup';

  @override
  String get backup_restoring => 'Restoring...';

  @override
  String get backup_restoreBackupBtn => 'Restore Backup';

  @override
  String get backup_restoreWarningText =>
      'Compatible with backups from any app version. Missing fields are filled with safe defaults.';

  @override
  String get backup_included => 'included';

  @override
  String get backup_accounts => 'Accounts';

  @override
  String get backup_transactions => 'Transactions';

  @override
  String get backup_recurringPayments => 'Recurring Payments';

  @override
  String get backup_recurringHistory => 'Recurring History';

  @override
  String get backup_budgets => 'Budgets';

  @override
  String get backup_wishlist => 'Wishlist';

  @override
  String get backup_lentPeople => 'Lent/Borrowed — People';

  @override
  String get backup_lentRecords => 'Lent/Borrowed — Records';

  @override
  String get backup_assets => 'Assets';

  @override
  String get backup_categories => 'Categories';

  @override
  String get backup_settings => 'Settings';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Backup saved successfully:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (upgraded from v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Data restored successfully!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Restore failed: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Restore failed: the file may be corrupted or not a Qirsh backup.';

  @override
  String get budget_noBudgetsYet => 'No budgets yet';

  @override
  String get budget_tapToAddBudget =>
      'Tap + to set a spending limit per category';

  @override
  String get budget_budgeted => 'Budgeted';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Left to Spend';

  @override
  String get budget_spent => 'Spent';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Over limit';

  @override
  String get budget_unknown => 'Unknown';

  @override
  String get budget_weeklyLabel => 'Weekly';

  @override
  String get budget_monthlyLabel => 'Monthly';

  @override
  String budget_overAmount(Object amount) {
    return '$amount over';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount left';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent used';
  }

  @override
  String get budget_editBudget => 'Edit Budget';

  @override
  String get budget_setBudget => 'Add New Budget';

  @override
  String get budget_budgetAmount => 'Budget amount';

  @override
  String budget_previewFor(Object catName) {
    return 'Preview for \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Spent: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'of $amount';
  }

  @override
  String get budget_saveChanges => 'Save Changes';

  @override
  String get budget_budget => 'Budget';

  @override
  String get budget_rollover => 'Rollover (Envelope)';

  @override
  String get budget_rolloverDesc =>
      'Carry forward unused surplus or deficits to the next period';

  @override
  String get budget_rolloverBadge => 'Rollover';

  @override
  String budget_base(Object amount) {
    return 'Base: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Rollover ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Total Available: $amount';
  }

  @override
  String get budget_lastWeek => 'Last Week';

  @override
  String get pacing_dailyBudget => 'Daily budget';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Safe to spend: $amount/day ($days left)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Pacing fast — limit to $amount/day';
  }

  @override
  String get pacing_overPaced => 'Pace Alert — slow down to stay in budget';

  @override
  String get pacing_budgetExhausted =>
      'Budget reached — no daily allowance left';

  @override
  String get netWorth_gam3yaCommitment => 'Committed to circles';

  @override
  String get goals_noPlan =>
      'No date and no monthly target, so the forecast cannot plan for it';

  @override
  String pacing_afterCommitted(Object amount, Object date) {
    return 'after $amount due by $date';
  }

  @override
  String get pacing_onTrack => 'On track';

  @override
  String get pacing_fast => 'Pacing fast';

  @override
  String get pacing_alert => 'Pace alert';

  @override
  String pacing_daysLeft(Object days) {
    return '$days days left';
  }

  @override
  String get pacing_setBudgetPrompt => 'Tap to set budget limits →';

  @override
  String get pacing_dailyAvgPace => 'Daily Pace';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / day';
  }

  @override
  String get calendar_title => 'Financial Calendar';

  @override
  String get calendar_subtitle => 'Daily spending heatmap & due dates';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count Zero-Spend Days';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Zero-Spend Day!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Great job maintaining financial discipline with no expenses today.';

  @override
  String get calendar_billsDue => 'Bills & Subscriptions Due';

  @override
  String get calendar_loansDue => 'Loan Payments Due';

  @override
  String get calendar_forwardBills => 'Bills & subscriptions';

  @override
  String get calendar_forwardLoans => 'Loan payments';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Expected Repayments';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transactions ($count)';
  }

  @override
  String get calendar_noActivity =>
      'No transactions or obligations on this date';

  @override
  String get calendar_today => 'Today';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Daily avg: $amount';
  }

  @override
  String get wrapped_title => 'Qirsh Wrapped';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Your $month Wrapped is ready!';
  }

  @override
  String get wrapped_bannerSub => 'Tap to explore your monthly financial story';

  @override
  String get wrapped_theBigPicture => 'The Big Picture';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Here is how your money moved in $month';
  }

  @override
  String get wrapped_totalInflow => 'Total Inflow';

  @override
  String get wrapped_totalOutflow => 'Total Outflow';

  @override
  String get wrapped_netSavings => 'Net Saved';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Savings Rate: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Where Did It Go?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Your top spending category was $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent of your total spending';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Biggest Splurge';

  @override
  String get wrapped_biggestSplurgeSub =>
      'Your single largest expense of the month';

  @override
  String get wrapped_noSplurge =>
      'No splurges! You had zero expenses this month.';

  @override
  String get wrapped_heroHabitTitle => 'Hero Habit';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count Zero-Spend Days';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'You achieved $count days with zero expenses. Outstanding financial discipline!';
  }

  @override
  String get wrapped_receiptTitle => 'Monthly Statement';

  @override
  String get wrapped_obscureToggle => 'Hide amounts for sharing';

  @override
  String get wrapped_showToggle => 'Show amounts';

  @override
  String get wrapped_replay => 'Replay Story';

  @override
  String get insights_other => 'Other';

  @override
  String get insights_noDataYet => 'No data yet';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Add some transactions to see insights';

  @override
  String get insights_thisMonthVsLastMonth => 'This Month vs Last Month';

  @override
  String get insights_dailyAverage => 'Daily Average';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'per day · based on $days days in this period';
  }

  @override
  String get insights_incomeVsExpenses => 'Income vs Expenses';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Income $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Expenses $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent saved this month';
  }

  @override
  String get insights_topSpendingCategories => 'Top Spending Categories';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent of total';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'Biggest Expense in Period';

  @override
  String get insights_categoryTrends => 'Category Trends (vs Last Month)';

  @override
  String get insights_12MonthTrend => '12-Month Trend';

  @override
  String get insights_incomeLabel => 'Income';

  @override
  String get insights_expensesLabel => 'Expenses';

  @override
  String get categories_expenseLabel => 'Expense';

  @override
  String get categories_incomeLabel => 'Income';

  @override
  String get categories_editCategory => 'Edit Category';

  @override
  String get categories_addCategory => 'Add Category';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Category Name';

  @override
  String get categories_saveChanges => 'Save Changes';

  @override
  String get statistics_other => 'Other';

  @override
  String get statistics_allAccounts => 'All accounts';

  @override
  String get statistics_income => 'Income';

  @override
  String get statistics_expenses => 'Expenses';

  @override
  String get statistics_expense => 'Expense';

  @override
  String get statistics_net => 'Net';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return '6-Month Overview · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-Month Overview';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent of budget';
  }

  @override
  String get add_transaction_editTransaction => 'Edit Transaction';

  @override
  String get add_transaction_addTransaction => 'Enter Transaction';

  @override
  String get add_transaction_amount => 'Amount';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount will be deducted from $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'account';

  @override
  String get add_transaction_descriptionOptional => 'Description (optional)';

  @override
  String get add_transaction_noteOptional => 'Note (optional)';

  @override
  String get add_transaction_saveChanges => 'Save Changes';

  @override
  String get more_statistics => 'Statistics';

  @override
  String get more_statisticsSub => 'Charts & monthly summary';

  @override
  String get more_insights => 'Insights';

  @override
  String get more_insightsSub => 'Trends, averages & category analysis';

  @override
  String get more_currencyConverter => 'Currency Converter';

  @override
  String get more_currencyConverterSub =>
      'Convert between currencies instantly';

  @override
  String get more_wishlist => 'Wishlist';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Lent Money';

  @override
  String more_lentMoneySub(Object count) {
    return '$count outstanding';
  }

  @override
  String get more_assets => 'Assets';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Categories';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Export Transactions';

  @override
  String get more_exportTransactionsSub => 'Save as Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Backup & Restore';

  @override
  String get more_backupRestoreSub => 'Save or load your data';

  @override
  String get more_settings => 'Settings';

  @override
  String get more_settingsSub => 'Theme, currency & preferences';

  @override
  String get more_sectionTools => 'Financial Tools';

  @override
  String get more_sectionAnalytics => 'Analytics & Insights';

  @override
  String get more_sectionPreferences => 'Preferences & Data';

  @override
  String home_greeting(Object name) {
    return 'Hi, $name 👋';
  }

  @override
  String get home_there => 'there';

  @override
  String get home_income => 'Income';

  @override
  String get home_expenses => 'Expenses';

  @override
  String get home_net => 'Net';

  @override
  String get wishlist_noItems => 'No wishlist items';

  @override
  String get wishlist_noItemsSub => 'Tap + to add items you\'re saving for';

  @override
  String get wishlist_editItem => 'Edit Item';

  @override
  String get wishlist_addWishlistItem => 'Add Wishlist Item';

  @override
  String get wishlist_itemName => 'Item Name';

  @override
  String get wishlist_targetPrice => 'Target Price';

  @override
  String get wishlist_priorityLow => 'Low';

  @override
  String get wishlist_priorityMedium => 'Medium';

  @override
  String get wishlist_priorityHigh => 'High';

  @override
  String get wishlist_notesOptional => 'Notes (optional)';

  @override
  String get wishlist_saveChanges => 'Save Changes';

  @override
  String get wishlist_addItem => 'Add Item';

  @override
  String get wishlist_fundThisItem => 'Fund Item';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent funded ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Goal Achieved — Ready to Buy!';

  @override
  String get wishlist_buyNow => 'Buy Now';

  @override
  String get wishlist_purchaseTitle => 'Purchase Wishlist Item';

  @override
  String get wishlist_purchasePrompt =>
      'Do you want to record an expense transaction to deduct this purchase from an account?';

  @override
  String get wishlist_recordAndDeduct => 'Record & Deduct';

  @override
  String get wishlist_markPurchasedOnly => 'Mark Purchased Only';

  @override
  String wishlist_itemPurchased(String name) {
    return '\"$name\" marked as purchased!';
  }

  @override
  String get wishlist_viewGoal => 'View Savings Goal';

  @override
  String savings_linkedWishlist(String item) {
    return 'Linked to Wishlist: $item';
  }

  @override
  String get lended_theyOweMe => 'They Owe Me';

  @override
  String get lended_iOweThem => 'I Owe Them';

  @override
  String get lended_net => 'Net';

  @override
  String get lended_noOneYet => 'No one yet';

  @override
  String get lended_noOneYetSub =>
      'Tap + to add a person you lend to or borrow from';

  @override
  String get lended_owesYou => 'Owes you';

  @override
  String get lended_youOwe => 'You owe';

  @override
  String get lended_settledUp => 'Settled up';

  @override
  String get lended_noActiveRecords => 'No active records';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText active records',
      one: '1 active record',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Edit Person';

  @override
  String get lended_addPerson => 'Add Person';

  @override
  String get lended_name => 'Name';

  @override
  String get lended_notesOptional => 'Notes (optional)';

  @override
  String get lended_saveChanges => 'Save Changes';

  @override
  String get assets_totalAssets => 'Total Assets';

  @override
  String get assets_items => 'Items';

  @override
  String get assets_noAssetsYet => 'No assets yet';

  @override
  String get assets_noAssetsYetSub => 'Tap + to add a product or asset';

  @override
  String get assets_editAsset => 'Edit Asset';

  @override
  String get assets_addAsset => 'Add Asset';

  @override
  String get assets_productAssetName => 'Product / Asset Name';

  @override
  String get assets_value => 'Value';

  @override
  String get assets_notesOptional => 'Notes (optional)';

  @override
  String get assets_saveChanges => 'Save Changes';

  @override
  String get currency_converter_loadingRates => 'Loading exchange rates…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Exchange rates unavailable. Connect to the internet and sync.';

  @override
  String get currency_converter_rateAgeJustNow => 'Just now';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return '${minutes}m ago';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '${hours}h ago';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return '${days}d ago';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Common Conversions from $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'From ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'To ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Exchange rates not loaded — amount will be transferred as-is';

  @override
  String get transfer_amount => 'Amount';

  @override
  String get transfer_noteOptional => 'Note (optional)';

  @override
  String get export_from => 'From';

  @override
  String get export_to => 'To';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText transactions in range',
      one: '1 transaction in range',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Saved: $path';
  }

  @override
  String get export_complete => 'Export complete';

  @override
  String get export_exporting => 'Exporting...';

  @override
  String get export_exportAsExcel => 'Export as Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Search by code or name...';

  @override
  String get accounts_accounts => 'Accounts';

  @override
  String get accounts_totalBalance => 'Total Balance';

  @override
  String get accounts_excluded => 'Excluded';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Gold price not yet loaded. Wait a moment and try again.';

  @override
  String get accounts_accountType => 'Account Type';

  @override
  String get accounts_currency => 'Currency';

  @override
  String get accounts_goldPurityKarat => 'Gold Purity (Karat)';

  @override
  String get accounts_weight => 'Weight';

  @override
  String get accounts_excludeFromTotalBala => 'Exclude from Total Balance';

  @override
  String get accounts_dontLinkToCard => 'Don\'t link to Card';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Manage this account\'s balance manually and prevent cards from linking to it';

  @override
  String get accounts_color => 'Color';

  @override
  String get accounts_liveGoldValue => 'Live Gold Value';

  @override
  String get accounts_enterWeightAboveToSe => 'Enter weight above to see value';

  @override
  String get add_transaction_expense => 'Expense';

  @override
  String get add_transaction_income => 'Income';

  @override
  String get add_transaction_account => 'Account';

  @override
  String get add_transaction_category => 'Category';

  @override
  String get assets_assets => 'Assets';

  @override
  String get backup_restoreBackup => 'Restore Backup?';

  @override
  String get backup_cancel => 'Cancel';

  @override
  String get backup_replaceData => 'Replace Data';

  @override
  String get backup_backupRestore => 'Backup & Restore';

  @override
  String get backup_everythingAlways => 'Everything, always';

  @override
  String get backup_createBackup => 'Create Backup';

  @override
  String get backup_saveAsJson => 'Save as JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exports ALL app data to a portable file';

  @override
  String get backup_restoreBackup_ => 'Restore Backup';

  @override
  String get backup_loadFromJson => 'Load from JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Picks a backup file and restores it';

  @override
  String get backup_thisOverwritesAllCur => 'This overwrites ALL current data.';

  @override
  String get budget_budgets => 'Budgets';

  @override
  String get budget_empty => ' · ';

  @override
  String get budget_overBudget => 'Over budget';

  @override
  String get budget_thisCategoryAlreadyH =>
      'This category already has a budget. Tap it to edit.';

  @override
  String get budget_period => 'Period';

  @override
  String get budget_monthly => 'Monthly';

  @override
  String get budget_weekly => 'Weekly';

  @override
  String get budget_category => 'Category';

  @override
  String get categories_categories => 'Categories';

  @override
  String get categories_expense => 'Expense';

  @override
  String get categories_income => 'Income';

  @override
  String get categories_color => 'Color';

  @override
  String get categories_icon => 'Icon';

  @override
  String get categories_autoBasedOnName => 'Auto (based on name)';

  @override
  String get categories_expenseCategories => 'Expense Categories';

  @override
  String get categories_incomeCategories => 'Income Categories';

  @override
  String get currency_converter_currencyConverter => 'Currency Converter';

  @override
  String get currency_converter_amount => 'Amount';

  @override
  String get currency_converter_convertedTo => 'Converted to';

  @override
  String get export_exportTransactions => 'Export Transactions';

  @override
  String get export_dateRange => 'Date Range';

  @override
  String get export_formatExcelXlsx => 'Format: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Export as PDF Report';

  @override
  String get export_formatPdf => 'Format: PDF Financial Report (.pdf)';

  @override
  String get export_pdfGenerating => 'Generating PDF...';

  @override
  String get export_pdfTitle => 'Financial Report';

  @override
  String get export_pdfSummary => 'Executive Summary';

  @override
  String get export_pdfInflow => 'Total Inflow';

  @override
  String get export_pdfOutflow => 'Total Outflow';

  @override
  String get export_pdfNet => 'Net Savings';

  @override
  String get export_pdfSavingsRate => 'Savings Rate';

  @override
  String get export_pdfCategoryBreakdown => 'Category Breakdown';

  @override
  String get export_pdfTransactions => 'Itemized Transactions';

  @override
  String get export_pdfNetWorthBreakdown => 'Assets & Liabilities';

  @override
  String get export_pdfShare => 'Share Report';

  @override
  String get export_pdfPrint => 'Print / Preview';

  @override
  String get export_pdfGeneratedBy => 'Generated by Qirsh • Private & Offline';

  @override
  String get home_totalBalance => 'Total Balance';

  @override
  String get home_accounts => 'Accounts';

  @override
  String get home_recentTransactions => 'Recent Transactions';

  @override
  String get home_noTransactionsYet => 'No transactions yet';

  @override
  String get home_add => 'Add';

  @override
  String get home_goodMorning => 'Good morning';

  @override
  String get home_goodAfternoon => 'Good afternoon';

  @override
  String get home_goodEvening => 'Good evening';

  @override
  String get home_transferAction => 'Transfer';

  @override
  String get home_converterAction => 'Converter';

  @override
  String get home_insightsAction => 'Insights';

  @override
  String get home_calendarAction => 'Calendar';

  @override
  String get home_forecastAction => 'Forecast';

  @override
  String get home_manage => 'Manage';

  @override
  String get home_seeAll => 'See All';

  @override
  String get home_addAccount => 'Add Account';

  @override
  String get home_cards => 'Cards';

  @override
  String get home_addCard => 'Add Card';

  @override
  String get home_monthlyOverview => 'Monthly Overview';

  @override
  String get home_savingsRate => 'Savings Rate';

  @override
  String get insights_insights => 'Insights';

  @override
  String get lended_person_deletePerson => 'Delete person';

  @override
  String get lended_person_editPerson => 'Edit Person';

  @override
  String get lended_person_color => 'Color';

  @override
  String get lended_person_saveChanges => 'Save Changes';

  @override
  String get lended_person_settled => 'SETTLED';

  @override
  String get lended_person_settle => 'Settle';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Set a due date first to enable reminders.';

  @override
  String get lended_person_iLent => 'I Lent';

  @override
  String get lended_person_iBorrowed => 'I Borrowed';

  @override
  String get lended_person_accountOptional => 'Account (optional)';

  @override
  String get lended_person_dueDateReminder => 'Due Date Reminder';

  @override
  String get lended_person_remindMeAt => 'Remind me at';

  @override
  String get lended_person_active => 'Active';

  @override
  String get lended_person_settled_ => 'Settled';

  @override
  String get lended_lentMoney => 'Lent Money';

  @override
  String get lended_overdue => 'OVERDUE';

  @override
  String get lended_color => 'Color';

  @override
  String get more_more => 'More';

  @override
  String get onboarding_back => 'Back';

  @override
  String get onboarding_welcomeToExpensy => 'Welcome to Qirsh!';

  @override
  String get onboarding_restoreABackup => 'Restore a Backup';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Load a previously saved Qirsh JSON file';

  @override
  String get onboarding_or => 'or';

  @override
  String get onboarding_startFresh => 'Start Fresh';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'First, what should we call you?';

  @override
  String get onboarding_defaultCurrency => 'Default Currency';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'This will be used across the app.\nYou can change it later in Settings.';

  @override
  String get onboarding_searchAllCurrencies => 'Search all currencies';

  @override
  String get onboarding_yourFirstAccount => 'Your First Account';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Set up your main account to start tracking.';

  @override
  String get onboarding_accountType => 'Account Type';

  @override
  String get onboarding_currency => 'Currency';

  @override
  String get onboarding_color => 'Color';

  @override
  String get recurring_recurring => 'Recurring';

  @override
  String get recurring_income => 'INCOME';

  @override
  String recurring_2D(String days) {
    return '−${days}d';
  }

  @override
  String get recurring_skipNextPayment => 'Skip Next Payment?';

  @override
  String get recurring_cancel => 'Cancel';

  @override
  String get recurring_skip => 'Skip';

  @override
  String get recurring_noHistoryYet => 'No history yet';

  @override
  String get recurring_expense => 'Expense';

  @override
  String get recurring_income_ => 'Income';

  @override
  String get recurring_every => 'Every ';

  @override
  String get recurring_days => 'Days';

  @override
  String get recurring_weeks => 'Weeks';

  @override
  String get recurring_months => 'Months';

  @override
  String get recurring_years => 'Years';

  @override
  String get recurring_payments => 'Payments';

  @override
  String get recurring_totalCost => 'Total Cost';

  @override
  String get recurring_account => 'Account';

  @override
  String get recurring_category => 'Category';

  @override
  String get recurring_paymentReminder => 'Payment Reminder';

  @override
  String get recurring_notificationWillFire =>
      'Notification will fire on the next due date at this time.';

  @override
  String get recurring_remind2DaysBefore => 'Remind 2 days before';

  @override
  String get statistics_statistics => 'Statistics';

  @override
  String get statistics_expensesByCategory => 'Expenses by Category';

  @override
  String get transactions_transactions => 'Transactions';

  @override
  String get transactions_settled => 'Settled';

  @override
  String get transfer_transfer => 'Transfer';

  @override
  String get transfer_from => 'FROM';

  @override
  String get transfer_to => 'TO';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Enter an amount to see the conversion';

  @override
  String get wishlist_wishlist => 'Wishlist';

  @override
  String get wishlist_priority => 'Priority';

  @override
  String get shared_widgets_delete => 'Delete?';

  @override
  String get shared_widgets_cancel => 'Cancel';

  @override
  String get shared_widgets_delete_ => 'Delete';

  @override
  String get shared_widgets_none => 'None';

  @override
  String get shared_widgets_selectCurrency => 'Select Currency';

  @override
  String get main_home => 'Home';

  @override
  String get main_transactions => 'Transactions';

  @override
  String get main_recurring => 'Recurring';

  @override
  String get main_accounts => 'Accounts';

  @override
  String get main_budgets => 'Budgets';

  @override
  String get main_more => 'More';

  @override
  String get nav_debts => 'Debts';

  @override
  String get nav_customizeTabs => 'Customize tabs';

  @override
  String get nav_customizeTabsSubtitle =>
      'Reorder tabs and pin the modules you use most.';

  @override
  String get nav_tabShown => 'Shown';

  @override
  String get nav_tabHidden => 'Hidden';

  @override
  String get nav_resetTabs => 'Reset to default';

  @override
  String get home_customizeSections => 'Customize home';

  @override
  String get home_customizeSectionsSubtitle =>
      'Reorder dashboard sections or hide the ones you do not use.';

  @override
  String get homeSection_quickActions => 'Quick actions';

  @override
  String get homeSection_cashFlow => 'Monthly cash flow';

  @override
  String get homeSection_safeToSpend => 'Safe to spend';

  @override
  String get homeSection_cards => 'Cards';

  @override
  String get homeSection_presets => 'Quick log presets';

  @override
  String get homeSection_recentTx => 'Recent transactions';

  @override
  String get onboarding_chooseLanguage => 'Choose Language';

  @override
  String get error_required => 'This field is required';

  @override
  String recurring_subscriptions(Object count) {
    return 'Subscriptions ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Installments ($count)';
  }

  @override
  String get recurring_recurringType => 'Recurring Type';

  @override
  String get recurring_subscription => 'Subscription';

  @override
  String get recurring_installment => 'Installment';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Installments must have a final payment date.';

  @override
  String get backup_importFromOtherApps => 'Import from Other Apps';

  @override
  String get backup_importDescription => 'Import data from supported apps';

  @override
  String get backup_importFromGreenStash => 'Import from GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Automatic Backup';

  @override
  String get backup_dailyAutoBackup => 'Daily Auto Backup';

  @override
  String backup_runsDailyAt(String time) {
    return 'Runs daily at $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Saving to: $path';
  }

  @override
  String get backup_changeTime => 'Change Time';

  @override
  String get backup_changeFolder => 'Change Folder';

  @override
  String get budget_budgetsAndGoals => 'Budgets & Goals';

  @override
  String get onboarding_restoreGreenStash => 'Restore from GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Goal not found';

  @override
  String get savings_savedSoFar => 'Saved so far';

  @override
  String get savings_target => 'Target';

  @override
  String savings_targetDate(String date) {
    return 'Target Date: $date';
  }

  @override
  String get savings_contribute => 'Contribute';

  @override
  String get savings_withdraw => 'Withdraw';

  @override
  String get savings_noAccounts =>
      'No accounts available. Please add an account first.';

  @override
  String get settings_budgetAlerts => 'Budget Alerts';

  @override
  String get settings_budgetAlertsSub =>
      'Notify when a budget or goal is reached';

  @override
  String get settings_dailyReminder => 'Daily Reminder';

  @override
  String get settings_dailyReminderSub => 'Remind to log transactions daily';

  @override
  String get settings_reminderTime => 'Reminder Time';

  @override
  String get settings_hapticFeedback => 'Haptic Feedback';

  @override
  String get settings_hapticFeedbackSub => 'Vibrate on interactions';

  @override
  String get savings_saveGoal => 'Save Goal';

  @override
  String get more_loans => 'Loans';

  @override
  String more_loansSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active loans',
      one: '1 active loan',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'Loans';

  @override
  String get loans_addLoan => 'Add Loan';

  @override
  String get loans_editLoan => 'Edit Loan';

  @override
  String get loans_loanName => 'Loan Name';

  @override
  String get loans_amount => 'Amount';

  @override
  String get loans_startDate => 'Start Date';

  @override
  String get loans_endDate => 'End Date';

  @override
  String get loans_interestRateOptional => 'Interest Rate (Optional)';

  @override
  String get loans_interestModePercent => 'Percentage';

  @override
  String get loans_interestModeFixed => 'Fixed amount';

  @override
  String get loans_interestFixedOptional => 'Total interest amount (optional)';

  @override
  String get loans_interestTiming => 'Interest timing';

  @override
  String get loans_interestTimingAmortized => 'Split across months';

  @override
  String get loans_interestTimingUpfront => 'Upfront (first payment)';

  @override
  String get loans_interestTimingDeferred => 'Deferred (last payment)';

  @override
  String get loans_firstPayment => 'First payment';

  @override
  String get loans_lastPayment => 'Last payment';

  @override
  String get loans_account => 'Linked Account';

  @override
  String get loans_monthlyPayment => 'Monthly Payment';

  @override
  String get loans_totalPayable => 'Total Payable';

  @override
  String get loans_remaining => 'Remaining';

  @override
  String get loans_paid => 'Paid';

  @override
  String get loans_logPayment => 'Log Payment';

  @override
  String get loans_paymentReminder => 'Payment Reminder';

  @override
  String get loans_reminderDay => 'Reminder Day';

  @override
  String get loans_notes => 'Notes';

  @override
  String get loans_saveLoan => 'Save Loan';

  @override
  String get loans_deleteLoan => 'Delete Loan';

  @override
  String get loans_settled => 'Settled';

  @override
  String loans_durationMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'Payment History';

  @override
  String get loans_noPayments => 'No payments logged yet';

  @override
  String get loans_outstandingDebt => 'Outstanding Debt';

  @override
  String get loans_monthlyObligation => 'Monthly Obligation';

  @override
  String get insights_loans => 'Loans';

  @override
  String get backup_loans => 'Loans';

  @override
  String get backup_loanPayments => 'Loan Payments';

  @override
  String get more_yearlyAnalysis => 'Yearly Analysis';

  @override
  String get more_yearlyAnalysisSub => 'Month-by-month cash flow forecast';

  @override
  String get yearly_title => 'Yearly Analysis';

  @override
  String get yearly_recurringExp => 'Recurring Expenses';

  @override
  String get yearly_recurringInc => 'Recurring Income';

  @override
  String get yearly_loans => 'Loan Payments';

  @override
  String get yearly_borrowed => 'Borrowed Due';

  @override
  String get yearly_lentDue => 'Lent Due Back';

  @override
  String get yearly_inflow => 'Inflows';

  @override
  String get yearly_outflow => 'Outflows';

  @override
  String get yearly_netFlow => 'Net Flow';

  @override
  String get yearly_totalInflow => 'Total Inflow';

  @override
  String get yearly_totalOutflow => 'Total Outflow';

  @override
  String get yearly_netCashFlow => 'Net Cash Flow';

  @override
  String get yearly_noData => 'No projected activity yet';

  @override
  String get yearly_noDataSub =>
      'Add recurring payments, loans, or lent money with due dates to see a forecast';

  @override
  String get budget_addBudget => 'Add Budget';

  @override
  String get budget_addGoal => 'Add Savings Goal';

  @override
  String get add_transaction_possibleDuplicate => 'Possible duplicate';

  @override
  String get add_transaction_goBack => 'Go back';

  @override
  String get add_transaction_saveAnyway => 'Save anyway';

  @override
  String get loans_confirmDeleteLoan =>
      'Are you sure you want to delete this loan and all its payments?';

  @override
  String get loans_deletePayment => 'Delete Payment';

  @override
  String get loans_confirmDeletePayment =>
      'Are you sure you want to delete this payment record?';

  @override
  String get split_transactions_title => 'Split Categories';

  @override
  String get split_transactions_badge => 'Split';

  @override
  String get split_transactions_addSplit => 'Add Split';

  @override
  String get split_transactions_removeSplit => 'Remove Split';

  @override
  String get split_transactions_allocated => 'Allocated';

  @override
  String get split_transactions_remaining => 'Remaining';

  @override
  String get split_transactions_fillRemaining => 'Fill Remaining';

  @override
  String get split_transactions_breakdown => 'Split Breakdown';

  @override
  String get split_transactions_mismatchError =>
      'Split amounts must equal the total amount.';

  @override
  String get netWorth_title => 'Net Worth';

  @override
  String get netWorth_subtitle =>
      'Track total assets, liabilities & wealth over time';

  @override
  String get netWorth_current => 'Current Net Worth';

  @override
  String get netWorth_trend => 'Net Worth Trend';

  @override
  String get netWorth_totalAssets => 'Total Assets';

  @override
  String get netWorth_totalLiabilities => 'Total Liabilities';

  @override
  String get netWorth_liquidCash => 'Cash & Bank Accounts';

  @override
  String get netWorth_goldValuation => 'Physical Gold';

  @override
  String get netWorth_fixedAssets => 'Property & Investments';

  @override
  String get netWorth_moneyLent => 'Money Lent (Receivables)';

  @override
  String get netWorth_creditDebt => 'Credit Cards & Overdraft';

  @override
  String get netWorth_loanDebt => 'Loans Payable';

  @override
  String get netWorth_moneyBorrowed => 'Money Borrowed (Payables)';

  @override
  String get netWorth_assetBreakdown => 'Assets Breakdown';

  @override
  String get netWorth_liabilityBreakdown => 'Liabilities Breakdown';

  @override
  String get netWorth_noHistory =>
      'Net worth history will build up automatically over time as daily snapshots are recorded.';

  @override
  String get netWorth_debtRatio => 'Debt Ratio';

  @override
  String get netWorth_quickActions => 'Quick Actions';

  @override
  String get netWorth_history => 'Snapshot History';

  @override
  String get creditCard_utilization => 'Credit Utilization';

  @override
  String get creditCard_availableCredit => 'Credit available';

  @override
  String get creditCard_limit => 'Limit';

  @override
  String get creditCard_statementBalance => 'Statement Balance';

  @override
  String get creditCard_stillToBeBilled => 'Still to be billed (instalments)';

  @override
  String get creditCard_stillToBeBilledShort => 'Still to be billed';

  @override
  String get creditCard_availableAfterInstalments => 'Available';

  @override
  String get creditCard_nothingDueNow => 'Nothing due now';

  @override
  String creditCard_nextDueOn(Object amount, Object date) {
    return 'Next $amount on $date';
  }

  @override
  String get creditCard_unbilledBalance => 'Unbilled';

  @override
  String get creditCard_payBill => 'Pay Card Bill';

  @override
  String get creditCard_allCaughtUp => 'All caught up! No balance due';

  @override
  String get creditCard_payBillTitle => 'Pay Credit Card Bill';

  @override
  String get creditCard_payFromAccount => 'Pay From Account';

  @override
  String get creditCard_paymentAmount => 'Payment Amount';

  @override
  String get creditCard_fullStatement => 'Statement Balance';

  @override
  String get creditCard_fullBalance => 'Total Balance';

  @override
  String get creditCard_minPayment => 'Minimum Payment';

  @override
  String get creditCard_customAmount => 'Custom Amount';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Paid $amount towards $cardName';
  }

  @override
  String get creditCard_insufficientFunds => 'Amount exceeds available balance';

  @override
  String get creditCard_invalidAmount => 'Please enter a valid payment amount';

  @override
  String get onboarding_skipForNow => 'Skip for now';

  @override
  String get onboarding_addCard => 'Add a Card';

  @override
  String get onboarding_skipCardDesc =>
      'You can skip this if you don\'t want to add a card right now.';

  @override
  String get onboarding_cardNameLabel => 'Card Name (e.g. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Debit Card';

  @override
  String get onboarding_creditLimit => 'Credit Limit';

  @override
  String get onboarding_amountUsed => 'Amount Used';

  @override
  String get accounts_cardHolderOptional => 'Card Holder Name (Optional)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Last $digits';
  }

  @override
  String get accounts_expiryDate => 'Expiry Date (MM/YY)';

  @override
  String get accounts_creditLimitOptional => 'Credit Limit';

  @override
  String get accounts_minPaymentOptional => 'Min. Payment';

  @override
  String get accounts_statementDayOptional => 'Statement Day';

  @override
  String accounts_statementDayExample(String day) {
    return 'e.g. $day';
  }

  @override
  String get accounts_dueDayOptional => 'Due Day';

  @override
  String accounts_dueDayExample(String day) {
    return 'e.g. $day';
  }

  @override
  String get accounts_linkedAccountOptional => 'Linked Bank Account';

  @override
  String get accounts_excludeCardBalance =>
      'Exclude card balance from account balance';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'This card\'s balance will not be added to its linked bank account.';

  @override
  String get accounts_cardHolderHeader => 'CARD HOLDER';

  @override
  String get accounts_expHeader => 'EXP';

  @override
  String get accounts_notifyOnDueDate => 'You\'ll be notified on the due date';

  @override
  String get accounts_notifyWhenDue => 'Get notified when payment is due';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Get an advance heads-up 2 days before due date';

  @override
  String get accounts_targetSaved => 'Target / Saved';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText selected',
      one: '$countText selected',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Change Category';

  @override
  String get transactions_deleteSelected => 'Delete Selected';

  @override
  String get transactions_advancedFilters => 'Advanced Filters';

  @override
  String get transactions_clearAll => 'Clear All';

  @override
  String get transactions_amountRange => 'Amount Range';

  @override
  String get transactions_minAmount => 'Min Amount';

  @override
  String get transactions_maxAmount => 'Max Amount';

  @override
  String get transactions_applyFilters => 'Apply Filters';

  @override
  String get presets_new => 'New';

  @override
  String get presets_presetName => 'Template name (e.g. Morning coffee)';

  @override
  String get presets_defaultAmount => 'Default Amount';

  @override
  String get savings_goalName => 'Goal Name';

  @override
  String get savings_goalNameHint => 'e.g. New Car, Vacation';

  @override
  String get savings_targetAmount => 'Target Amount';

  @override
  String get savings_targetDateOptional => 'Target Date (Optional)';

  @override
  String get savings_selectDate => 'Select date';

  @override
  String get savings_amountRequired => 'Amount is required';

  @override
  String get savings_noteOptional => 'Note (Optional)';

  @override
  String get loans_skipInstallment => 'Skip the next loan installment?';

  @override
  String get recurring_confirmDelete =>
      'Are you sure you want to delete this recurring payment?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF Report';

  @override
  String get export_pdfNoTransactions =>
      'No transactions recorded within this date range.';

  @override
  String get savings_saved => 'Saved';

  @override
  String get export_pdfDate => 'Date';

  @override
  String get export_pdfDescription => 'Description';

  @override
  String get accounts_noCardsYet => 'No Cards';

  @override
  String get accounts_tapToAddCard => 'Tap + to add your first card';

  @override
  String get savings_noGoalsYet => 'No Savings Goals';

  @override
  String get savings_tapToAddGoal => 'Tap + to set a new goal';

  @override
  String get netWorth_recordSnapshot => 'Record Snapshot';

  @override
  String get netWorth_snapshotRecorded => 'Snapshot recorded';

  @override
  String get savings_noContributionsYet => 'No contributions yet';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Closes current statement billing cycle';

  @override
  String get creditCard_clearsTotalDebt => 'Clears total card debt in full';

  @override
  String get creditCard_requiredMinPayment => 'Required minimum payment';

  @override
  String get creditCard_specifyCustomAmount => 'Specify custom payment amount';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get common_accountDeleted => 'Account deleted';

  @override
  String get common_cardDeleted => 'Card deleted';

  @override
  String get common_transactionDeleted => 'Transaction deleted';

  @override
  String get common_recordDeleted => 'Record deleted';

  @override
  String get common_paymentDeleted => 'Payment deleted';

  @override
  String get loans_skippedInstallment => 'Skipped loan installment';

  @override
  String loans_loggedPayment(String amount) {
    return 'Logged payment of $amount';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Notifications permission required';

  @override
  String get creditCard_selectFundingAccount =>
      'Please select a funding account';

  @override
  String get presets_presetUpdated => 'Preset updated';

  @override
  String get presets_presetAdded => 'Preset added';

  @override
  String get presets_presetDeleted => 'Preset deleted';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $countText items',
      one: 'Deleted 1 item',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'At least 2 categories required for split.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Each split item must have a category and amount > $zero.';
  }

  @override
  String get presets_addQuickPresets => 'Add 1-Tap Quick Presets';

  @override
  String get presets_quickPresetsDesc =>
      'Log frequent coffees, commute, or meals with one tap';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Logged $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Create template';

  @override
  String get presets_editQuickPreset => 'Edit template';

  @override
  String get presets_newQuickPreset => 'New template';

  @override
  String get savings_addContribution => 'Add Contribution';

  @override
  String get savings_withdrawFromGoal => 'Withdraw from Goal';

  @override
  String get savings_contribution => 'Contribution';

  @override
  String get savings_withdrawal => 'Withdrawal';

  @override
  String get savings_unknownAccount => 'Unknown Account';

  @override
  String get savings_fromAccount => 'From Account';

  @override
  String get savings_toAccount => 'To Account';

  @override
  String get presets_quickLog => 'Templates';

  @override
  String accounts_dueOnDay(String day) {
    return 'Due on $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Cannot Delete Account';

  @override
  String get common_ok => 'OK';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Time Deposits & Certificates';

  @override
  String get certificates_addCertificate => 'Add Certificate';

  @override
  String get certificates_editCertificate => 'Edit Certificate';

  @override
  String get certificates_noCertificates => 'No Certificates Yet';

  @override
  String get certificates_noCertificatesDesc =>
      'Track your high-yield certificates, deposits, and auto-collected interest returns.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Active';

  @override
  String get certificates_matured => 'Matured';

  @override
  String get certificates_amount => 'Principal Amount';

  @override
  String get certificates_collectionType => 'Interest Collection';

  @override
  String get certificates_collectedSoFar => 'Collected So Far';

  @override
  String get certificates_expectedTotal => 'Total Expected Return';

  @override
  String get certificates_startDate => 'Start Date';

  @override
  String get certificates_endDate => 'Maturity Date';

  @override
  String get certificates_redeem => 'Redeem Certificate';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Are you sure you want to redeem \"$name\"? The principal of $amount will be returned to your bank account.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Certificate redeemed and principal returned successfully.';

  @override
  String get certificates_name => 'Certificate Name';

  @override
  String get certificates_interestRate => 'Annual Interest Rate (%)';

  @override
  String get certificates_linkedBankAccount => 'Linked Bank Account';

  @override
  String get certificates_periodicYield => 'Periodic Interest Return';

  @override
  String get certificates_paymentReminder => 'Payout Reminder Notification';

  @override
  String get certificates_reminderTime => 'Reminder Time';

  @override
  String get certificates_reminder2DaysBefore => 'Reminder 2 days before';

  @override
  String get certificates_deleteCertificate => 'Delete Certificate';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Are you sure you want to delete this certificate? All associated deposit and interest transactions will be removed and money returned to your account.';

  @override
  String get certificates_deleted => 'Certificate deleted';

  @override
  String get onboarding_stayOnTopOfFinances => 'Stay on Top of Your Finances';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Enable timely reminders so you never miss a payment, overdue bill, or budget threshold.';

  @override
  String get onboarding_featureBillTitle => 'Bill & Due Date Reminders';

  @override
  String get onboarding_featureBillDesc =>
      'Get alerted before credit card statement dates and loan installments are due.';

  @override
  String get onboarding_featureBudgetTitle => 'Budget Tracking Alerts';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Receive alerts when you reach $low% or $high% of your category spending limit.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Recurring Subscriptions';

  @override
  String get onboarding_featureRecurringDesc =>
      'Stay informed before recurring bills and memberships auto-renew.';

  @override
  String get onboarding_allowNotifications => 'Allow Notifications';

  @override
  String get onboarding_maybeLater => 'Maybe Later';

  @override
  String get categories_subcategories => 'Subcategories';

  @override
  String get categories_addSubcategory => 'Add Subcategory';

  @override
  String get categories_parentCategory => 'Parent Category';

  @override
  String get categories_noneRoot => 'None (Top-Level Category)';

  @override
  String get categories_loadDefaults => 'Load Default Subcategories';

  @override
  String categories_defaultsLoaded(String count) {
    return 'Loaded $count default subcategories';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Default subcategories are already loaded';

  @override
  String get statistics_byCategory => 'By Category';

  @override
  String get statistics_bySubcategory => 'By Subcategory';

  @override
  String get backup_importFromTrackWallet => 'Import from TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return 'Imported $count transactions successfully!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'Import from TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Transfers between accounts - a locked category, applied to every transfer';

  @override
  String get loans_noLoans => 'No loans tracked yet';

  @override
  String get loans_noLoansSub =>
      'Tap + to track mortgages, personal loans, or installments';

  @override
  String get certificates_noCertificatesSub =>
      'Tap + to track bank certificates and fixed deposits';

  @override
  String get common_undo => 'Undo';

  @override
  String get common_close => 'Close';

  @override
  String get common_required => 'Required';

  @override
  String get common_invalid => 'Invalid';

  @override
  String get common_none => 'None';

  @override
  String get common_on => 'On';

  @override
  String get upcoming_sectionTitle => 'Upcoming';

  @override
  String get chip_split => 'Split';

  @override
  String coming_moreCount(String count) {
    return '$count more';
  }

  @override
  String get coming_soonTitle => 'Due soon';

  @override
  String coming_soonLine(String count) {
    return '$count due soon';
  }

  @override
  String get coming_title => 'Coming up';

  @override
  String coming_line(String count) {
    return '$count coming';
  }

  @override
  String get upcoming_pay => 'Pay';

  @override
  String get upcoming_edit => 'Edit';

  @override
  String get upcoming_deposit => 'Deposit';

  @override
  String get acct_groupCash => 'Cash';

  @override
  String get acct_groupBanks => 'Banks';

  @override
  String get acct_groupSavings => 'Savings';

  @override
  String get acct_groupWallets => 'Wallets';

  @override
  String get acct_groupCards => 'Cards';

  @override
  String get acct_groupPaylater => 'Pay later';

  @override
  String get acct_groupGold => 'Gold';

  @override
  String bill_peopleCount(Object count) {
    return '$count people';
  }

  @override
  String common_enabledAt(String time) {
    return 'Enabled ($time)';
  }

  @override
  String get common_disabled => 'Disabled';

  @override
  String get freq_daily => 'Daily';

  @override
  String get freq_yearly => 'Yearly';

  @override
  String recurring_transfers(Object count) {
    return 'Transfers ($count)';
  }

  @override
  String get recurring_transfer => 'Transfer';

  @override
  String get recurring_transferCaps => 'TRANSFER';

  @override
  String get recurring_noRecurringTransfers => 'No recurring transfers';

  @override
  String recurring_subtitleCount(String count) {
    return '$count subscriptions & recurring';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / week';
  }

  @override
  String get recurring_perMonth => '/ month';

  @override
  String get recurring_fromAccount => 'From Account';

  @override
  String get recurring_toAccount => 'To Account';

  @override
  String recurring_targetAmount(String currency) {
    return 'Target Amount ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Auto Pay at';

  @override
  String get recurring_autoPayOnDueDate => 'Auto pay on Due date';

  @override
  String get recurring_autoPayEnabledSub =>
      'Automatically recorded on due date';

  @override
  String get recurring_autoPayDisabledSub =>
      'Automatically record this payment when due';

  @override
  String get recurring_autoPayTime => 'Auto pay time';

  @override
  String get recurring_reminderEnabledSub =>
      'You\'ll be notified on the due date';

  @override
  String get recurring_reminderDisabledSub =>
      'Get notified when a payment is due';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Extra heads-up 2 days early at the same time';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Also get notified 2 days before the due date';

  @override
  String get recurring_addRecurringBtn => 'Add Recurring';

  @override
  String get recurring_paymentDetails => 'Payment Details';

  @override
  String get recurring_linkedAccount => 'Linked Account';

  @override
  String get recurring_deletedAccount => 'Deleted Account';

  @override
  String get recurring_frequency => 'Frequency';

  @override
  String get recurring_type => 'Type';

  @override
  String get recurring_startDate => 'Start Date';

  @override
  String get recurring_nextDueDate => 'Next Due Date';

  @override
  String get recurring_autoPay => 'Auto Pay';

  @override
  String get recurring_reminder => 'Reminder';

  @override
  String get recurring_endDate => 'End Date';

  @override
  String get recurring_totalValue => 'Total Value';

  @override
  String get recurring_notes => 'Notes';

  @override
  String get recurring_amountVaries => 'Varies';

  @override
  String get recurring_upcomingPayments => 'Upcoming Payments';

  @override
  String recurring_remainingCount(String count) {
    return '$count remaining';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'All installments completed';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num of $total';
  }

  @override
  String get recurring_paymentPaid => 'Payment Paid';

  @override
  String get recurring_paymentSkipped => 'Payment Skipped';

  @override
  String get presets_transfer => 'Transfer';

  @override
  String get presets_selectDifferentAccounts =>
      'Please select different source and destination accounts.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Target Amount in $currency (Optional)';
  }

  @override
  String get transactions_transfers => 'Transfers';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText items selected',
      one: '1 item selected',
    );
    return '$_temp0';
  }

  @override
  String get transactions_dateRangeAny => 'Any period';

  @override
  String get transactions_dateRange => 'Period';

  @override
  String get transactions_dateRangeClear => 'Clear period';

  @override
  String transactions_entriesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String transactions_dayEntries(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get transactions_splitBadge => 'Split';

  @override
  String transactions_splitParts(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get transactions_repeatsBadge => 'Repeats';

  @override
  String transactions_feeTag(String amount) {
    return 'Fee $amount';
  }

  @override
  String transactions_transferRoute(String from, String to) {
    return '$from to $to';
  }

  @override
  String get transactions_loanReceived => 'Loan received';

  @override
  String get transactions_certificateTag => 'Certificate';

  @override
  String get transactions_debtsSection => 'Debts & lending';

  @override
  String get transactions_moreFilters => 'More filters';

  @override
  String get transactions_instalmentsFilter => 'Instalments';

  @override
  String get transactions_clearSelection => 'Clear selection';

  @override
  String get transactions_transferTitle => 'Transfer Transaction';

  @override
  String get transactions_transferBody =>
      'This transaction is part of an account transfer. Individual legs cannot be modified directly to preserve balance integrity. Would you like to delete this transfer?';

  @override
  String get transactions_deleteTransfer => 'Delete Transfer';

  @override
  String get transactions_transferDeleted => 'Transfer deleted';

  @override
  String get transactions_certTitle => 'Certificate Transaction';

  @override
  String get transactions_certBody =>
      'This transaction is linked to a time deposit / certificate. To keep principal and yield ledgers in sync, manage it from the Certificates screen.';

  @override
  String get transactions_viewCertificate => 'View Certificate';

  @override
  String get transactions_openCertificates => 'Open Certificates';

  @override
  String get transactions_loanFallback => 'Loan';

  @override
  String get transactions_loanPayment => 'Loan Payment';

  @override
  String get transactions_goalContribution => 'Goal Contribution';

  @override
  String get transactions_goalWithdrawal => 'Goal Withdrawal';

  @override
  String get calendar_repayment => 'Repayment';

  @override
  String get calendar_transfersDue => 'Recurring Transfers Due';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Accounts';

  @override
  String get accounts_tabCards => 'Cards';

  @override
  String get accounts_addCardBtn => 'Add Card';

  @override
  String get accounts_addNewCardBtn => 'Add New Card';

  @override
  String get accounts_editCard => 'Edit Card';

  @override
  String get accounts_cardNameHint => 'Card Name (e.g. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Debit Card';

  @override
  String get accounts_prepaidCard => 'Prepaid Card';

  @override
  String get accounts_pinToWidget => 'Pin to Widget';

  @override
  String get accounts_unpinFromWidget => 'Unpin from Widget';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'You cannot pin more than $count accounts';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Please select a linked bank account for this debit card.';

  @override
  String get accounts_debitSharesBalance =>
      'Debit cards share balance with their linked bank account.';

  @override
  String get accounts_linkedBankRequired => 'Linked Bank Account (Required)';

  @override
  String get accounts_amountCurrentlyOwed => 'Amount Currently Owed';

  @override
  String get accounts_initialAmountOwed => 'Initial Amount Owed';

  @override
  String get accounts_cardDebtHint => 'Saved as debt on this card';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Next cycle closes around day $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Spot price (${karat}k gold/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Weight × purity';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'Account has $count active recurring payments. Please reassign or delete them first.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'Account has $count active loans. Please reassign or delete them first.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'Account has $count active certificates. Please redeem or delete them first.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'Account has $count unsettled lend/borrow records. Please settle them first.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'Account is referenced by $count savings contributions. Please reassign or delete them first.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'Account is used by $count transaction presets. Please reassign or delete them first.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'Account is linked to $count cards. Please unlink or delete them first.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Please select an account or card.';

  @override
  String get add_transaction_balanced => 'Balanced';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText similar transactions already exist:',
      one: 'A similar transaction already exists:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets budgets · $goals goals';
  }

  @override
  String get budget_savingsGoalsCaps => 'SAVINGS GOALS';

  @override
  String budget_percentSaved(String percent) {
    return '$percent saved';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'of $amount target';
  }

  @override
  String get budget_goalsTab => 'Goals';

  @override
  String get budget_completed => 'Completed';

  @override
  String get savings_newGoal => 'New Savings Goal';

  @override
  String get savings_editGoal => 'Edit Savings Goal';

  @override
  String get certificates_activePrincipal => 'Active Principal';

  @override
  String get certificates_activeCount => 'Active Count';

  @override
  String certificates_linkedBank(String name) {
    return 'Linked: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Yield: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Matures: $date';
  }

  @override
  String get certificates_settledCaps => 'SETTLED';

  @override
  String get certificates_activeCaps => 'ACTIVE';

  @override
  String get certificates_annualRate => 'Annual Rate';

  @override
  String get certificates_periodicYieldLabel => 'Periodic Yield';

  @override
  String get certificates_maturedAndSettled => 'Certificate Matured & Settled';

  @override
  String get certificates_payoutOverride => 'Payout (override)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Day ($from-$to)';
  }

  @override
  String get certificates_noBankAccounts =>
      'No Bank Accounts available. Please create a bank account to receive payouts.';

  @override
  String get certificates_selectLinkedBank =>
      'Please select a linked Bank Account.';

  @override
  String get creditCard_noFundingAccounts =>
      'No bank or cash accounts available to fund payment.';

  @override
  String get creditCard_processing => 'Processing...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Pay $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth => 'Debt / Loan Payments in Period';

  @override
  String get insights_spendingForecast => 'Spending Forecast';

  @override
  String get insights_forecastPrefix => 'At this rate, you\'ll spend ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' by the end of $month — $days days left.';
  }

  @override
  String insights_periodVsPrevious(String current, String previous) {
    return '$current vs $previous';
  }

  @override
  String insights_forecastSuffixPeriod(String days) {
    return ' by the end of this period — $days days left.';
  }

  @override
  String get insights_forecastDisclaimer =>
      'Projection based on spending so far, doesn\'t include upcoming recurring bills.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Based on the first $days days — accuracy improves as the period goes on.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Proj: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent of budget)';
  }

  @override
  String get insights_outstanding => 'Outstanding';

  @override
  String get insights_monthlyObligation => 'Monthly Obligation';

  @override
  String get loans_principal => 'Principal';

  @override
  String get loans_interestRate => 'Interest Rate';

  @override
  String get loans_duration => 'Duration';

  @override
  String get loans_transferTo => 'Transfer Loan Amount To';

  @override
  String get loans_payFrom => 'Pay Installments From';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Due: Day $day @ $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count active';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count financial tools & preferences';
  }

  @override
  String get more_totalWealthCaps => 'TOTAL WEALTH';

  @override
  String get more_liveNetWorthSub =>
      'Live aggregated net worth across all holdings';

  @override
  String more_assetsAmount(String amount) {
    return 'Assets: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Liabilities: $amount';
  }

  @override
  String get netWorth_debtFree => 'Debt-free';

  @override
  String get netWorth_showLess => 'Show Less';

  @override
  String netWorth_showAll(String count) {
    return 'Show All ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Zero liabilities recorded — $zero in total. This counts card debt, loan balances, borrowed money and instalments still to be billed.';
  }

  @override
  String get netWorth_lentDebts => 'Lent/Debts';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Assets: $assets · Accounts: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Name is required';

  @override
  String get onboarding_popularCurrencies => 'Popular Currencies';

  @override
  String get onboarding_debitCardNextStep =>
      'You can add a debit card for this bank account in the next step';

  @override
  String get onboarding_addDebitCardTitle => 'Add a Debit Card';

  @override
  String get onboarding_addDebitCardDesc =>
      'Link a debit card to your new bank account for effortless expense tracking.';

  @override
  String get onboarding_cardName => 'Card Name';

  @override
  String get onboarding_cardholderName => 'Cardholder Name';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Last $digits Digits';
  }

  @override
  String get onboarding_cardColor => 'Card Color';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'of $total days with zero spend';
  }

  @override
  String get wrapped_savingsRateLabel => 'Savings Rate';

  @override
  String get wrapped_topCategoryLabel => 'Top Category';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Zero-Spend Days';

  @override
  String get wrapped_footerTag => '★ Private & Offline Financial Mastery ★';

  @override
  String get yearly_tapToExpand => 'Tap to expand';

  @override
  String get yearly_noDataBadge => 'No Data';

  @override
  String get export_formatHeader => 'EXPORT FORMAT';

  @override
  String export_pdfPeriod(String range) {
    return 'Period: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Currency: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Generated: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String get export_pdfTotalAssets => 'Total Assets';

  @override
  String get export_pdfTotalLiabilities => 'Total Liabilities';

  @override
  String get export_pdfCurrentNetWorth => 'Current Net Worth';

  @override
  String get export_pdfCategory => 'Category';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% of Total Expenses';

  @override
  String get backup_encryptedTitle => 'Encrypted Backup';

  @override
  String get backup_encryptedPrompt =>
      'Enter the password used to encrypt this backup file:';

  @override
  String get backup_password => 'Password';

  @override
  String get backup_confirmPassword => 'Confirm Password';

  @override
  String get backup_decryptContinue => 'Decrypt & Continue';

  @override
  String get backup_chooseRestoreMode => 'Choose Restore Mode';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Select whether you want to restore the entire backup or only specific financial data.';

  @override
  String get backup_selectiveRestore => 'Selective Restore';

  @override
  String get backup_selectiveRestoreDesc =>
      'Choose specific entities without erasing your other data or settings.';

  @override
  String get backup_fullRestore => 'Full Restore';

  @override
  String get backup_fullRestoreDesc =>
      'Completely replaces all current database tables and settings with backup data.';

  @override
  String get backup_selectiveBackup => 'Selective Backup';

  @override
  String get backup_selectiveBackupBtn => 'Selective Backup...';

  @override
  String get backup_selectiveBackupDesc =>
      'Choose the financial data entities you want to export into JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Selected data restored successfully!';

  @override
  String get backup_savingsGoals => 'Savings Goals';

  @override
  String get backup_savingsContributions => 'Savings Contributions';

  @override
  String get backup_encryptionDisabled => 'Backup encryption disabled';

  @override
  String get backup_encryptionEnabled => 'Backup encryption enabled';

  @override
  String backup_encryptionFailed(String error) {
    return 'Failed to enable encryption: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Encrypt Auto Backups';

  @override
  String get backup_encryptAutoDesc =>
      'Protect your auto-backups with AES-GCM-256 encryption. If you forget this password, your backups cannot be restored.';

  @override
  String get backup_passwordEmpty => 'Password cannot be empty';

  @override
  String get backup_passwordsMismatch => 'Passwords do not match';

  @override
  String get backup_setPassword => 'Set Password';

  @override
  String backup_autoCreated(String file) {
    return 'Auto backup created: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Auto backup failed: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Nightly at ~$time AM to a chosen folder';
  }

  @override
  String get backup_noFolderSelected => 'No folder selected';

  @override
  String get backup_keepCopies => 'Keep copies:';

  @override
  String get backup_encryptAes => 'Encrypt backup (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Failed: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Last: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Backing up...';

  @override
  String get backup_backUpNow => 'Back Up Now';

  @override
  String backup_androidIdleNote(String time) {
    return 'Runs at ~$time AM. Android may delay it while the phone is idle.';
  }

  @override
  String get backup_selectAll => 'Select All';

  @override
  String get backup_deselectAll => 'Deselect All';

  @override
  String get backup_selectiveSaved => 'Selective backup saved successfully!';

  @override
  String backup_exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Export Selected ($count) Entities';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Restore Selected ($count) Entities';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Only the selected items will be restored. Your other accounts, transactions, and settings remain untouched.';

  @override
  String backup_countInBackup(String count) {
    return '$count in backup';
  }

  @override
  String get backup_entityTxSplitsPresets => 'Transactions, Splits & Presets';

  @override
  String get backup_entityRecurringHistory => 'Recurring Payments & History';

  @override
  String get backup_entityLoansPayments => 'Loans & Payments';

  @override
  String get backup_entityLentContacts => 'Lent Money & Contacts';

  @override
  String get backup_entityAssetsValuables => 'Assets & Valuables';

  @override
  String get backup_entityWishlistGoals => 'Wishlist & Savings Goals';

  @override
  String get common_perDay => '/ day';

  @override
  String common_daysShort(String count) {
    return '$count d';
  }

  @override
  String get common_splitCaps => 'SPLIT';

  @override
  String budget_deletedCategory(String name) {
    return 'Deleted $name';
  }

  @override
  String get loans_paymentDeleted => 'Payment deleted';

  @override
  String get loans_editPayment => 'Edit payment';

  @override
  String get loans_paymentUpdated => 'Payment updated';

  @override
  String get loans_confirmPaymentTitle => 'Log this payment?';

  @override
  String get loans_confirmEditPaymentTitle => 'Save these changes?';

  @override
  String loans_confirmPaymentCharge(String amount, String account) {
    return '$amount will be taken from $account.';
  }

  @override
  String get loans_confirmPaymentNoCharge => 'No account will be charged.';

  @override
  String loans_confirmPaymentRemaining(String amount) {
    return 'Remaining on this loan after the payment: $amount.';
  }

  @override
  String certificates_collectionDayLabel(String frequency, String day) {
    return '$frequency (Day $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount on $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Credit Card Bill Payment — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Main Bank';

  @override
  String get onboarding_defaultCardholder => 'QIRSH MEMBER';

  @override
  String get onboarding_defaultUser => 'User';

  @override
  String get export_excelSheetName => 'Transactions';

  @override
  String get export_headerDate => 'Date';

  @override
  String get export_headerDescription => 'Description';

  @override
  String get export_headerType => 'Type';

  @override
  String get export_headerAmount => 'Amount';

  @override
  String get export_headerCurrency => 'Currency';

  @override
  String get export_headerAccount => 'Account';

  @override
  String get export_headerCategory => 'Category';

  @override
  String get export_headerSubcategory => 'Subcategory';

  @override
  String get export_headerNote => 'Note';

  @override
  String get cat_food_exp => 'Food & Dining';

  @override
  String get cat_transport => 'Transport';

  @override
  String get cat_shopping => 'Shopping';

  @override
  String get cat_bills => 'Bills & Utilities';

  @override
  String get cat_health => 'Health';

  @override
  String get cat_entertainment => 'Entertainment';

  @override
  String get cat_education => 'Education';

  @override
  String get cat_personal => 'Personal Care';

  @override
  String get cat_salary => 'Salary';

  @override
  String get cat_freelance => 'Freelance';

  @override
  String get cat_investments => 'Investments';

  @override
  String get cat_gifts => 'Gifts';

  @override
  String get cat_other_inc => 'Other Income';

  @override
  String get cat_other_exp => 'Other Expense';

  @override
  String get cat_sys_transfer => 'Transfer';

  @override
  String get cat_sys_investment => 'Investment';

  @override
  String get sub_groceries => 'Groceries';

  @override
  String get sub_restaurants => 'Restaurants';

  @override
  String get sub_delivery => 'Delivery';

  @override
  String get sub_coffee_tea => 'Coffee & Tea';

  @override
  String get sub_fuel => 'Fuel';

  @override
  String get sub_public_transit => 'Public Transit';

  @override
  String get sub_taxi_ride => 'Taxi & Ride';

  @override
  String get sub_maintenance => 'Maintenance';

  @override
  String get sub_parking_tolls => 'Parking & Tolls';

  @override
  String get sub_clothing => 'Clothing';

  @override
  String get sub_electronics => 'Electronics';

  @override
  String get sub_home_furniture => 'Home & Furniture';

  @override
  String get sub_gifts => 'Gifts';

  @override
  String get sub_electricity => 'Electricity';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Water';

  @override
  String get sub_phone => 'Phone';

  @override
  String get sub_medicine => 'Medicine';

  @override
  String get sub_doctor => 'Doctor';

  @override
  String get sub_movies => 'Movies';

  @override
  String get sub_games => 'Games';

  @override
  String get sub_subscriptions => 'Subscriptions';

  @override
  String get notif_overBudgetTitle => '🚨 Over Budget';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount over your $period limit';
  }

  @override
  String get notif_goalReachedTitle => ' Goal Reached';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'You reached your goal of $amount for $name!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Certificate Payout Due';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 Upcoming Certificate Payout';

  @override
  String notif_certPayoutBody(String name) {
    return '$name interest return is due today.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return '$name interest return is due in 2 days.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Bill Due Today';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Bill Due Soon';

  @override
  String get notif_dailyReminderTitle => '📝 Daily Reminder';

  @override
  String get notif_dailyReminderBody =>
      'Don\'t forget to log today\'s spending.';

  @override
  String notif_updateReadyTitle(String version) {
    return 'Qirsh update $version is ready';
  }

  @override
  String get notif_updateReadyBody => 'Tap to see what\'s new and update.';

  @override
  String get notif_updateChannelName => 'App updates';

  @override
  String get notif_updateChannelDescription =>
      'A notice when a newer build of Qirsh is published.';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji Due: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Loan Payment Due';

  @override
  String notif_loanPaymentDueBody(String name) {
    return '$name installment is due today.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Auto Backup Failed';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Qirsh was unable to create your scheduled backup: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return '$amount transfer is due';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return '$amount income is due';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return '$amount payment is due';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Your $name bill is due today.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Your $name bill is due in 2 days.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount you lent to $name is due today';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount you borrowed from $name is due today';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return '$amount transfer due in 2 days';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount expected in 2 days';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount due in 2 days';
  }

  @override
  String get outlook_title => 'Outlook';

  @override
  String get outlook_availableNow => 'Available now';

  @override
  String get outlook_safeToSpend => 'Safe to spend this month';

  @override
  String get outlook_reserve => 'Minimum reserve';

  @override
  String get outlook_editReserve => 'Tap to change';

  @override
  String get outlook_closing => 'Projected';

  @override
  String get outlook_income => 'In';

  @override
  String get outlook_bills => 'Bills';

  @override
  String get outlook_variable => 'Variable';

  @override
  String get outlook_opening => 'Opening balance';

  @override
  String get outlook_nothingScheduled => 'Nothing scheduled this month.';

  @override
  String get outlook_variableEstimate => 'Estimated variable spending';

  @override
  String get outlook_netChange => 'Net change';

  @override
  String get outlook_estimateNote =>
      'Estimates use your last three months of spending after scheduled bills. Scheduled items come from recurring payments, installment plans, loans and credit-card statements.';

  @override
  String get outlook_reserveTitle => 'Minimum cash reserve';

  @override
  String get outlook_reserveBody =>
      'Money you do not want to spend. It is kept out of safe-to-spend.';

  @override
  String get outlook_save => 'Save';

  @override
  String get outlook_subtitle => 'Three-month cash-flow plan';

  @override
  String get outlook_safeToSpendNow => 'Safe to spend';

  @override
  String get outlook_committed => 'Committed';

  @override
  String outlook_committedOf(String committed, String available) {
    return '$committed of $available already committed';
  }

  @override
  String outlook_untilPayday(String date, String days) {
    return 'Until payday on $date, $days days away';
  }

  @override
  String get outlook_untilMonthEnd => 'Until the end of the month';

  @override
  String get outlook_nextPayday => 'Next payday';

  @override
  String get outlook_noPayday =>
      'Add a recurring income so the plan can count to your payday';

  @override
  String outlook_inDays(String days) {
    return 'in $days days';
  }

  @override
  String get outlook_whatIf => 'What if';

  @override
  String get outlook_spend => 'I spend';

  @override
  String get outlook_receive => 'I receive';

  @override
  String get outlook_whatIfHint =>
      'Enter an amount to see what it does to your free money.';

  @override
  String outlook_afterThat(String amount) {
    return 'After that: $amount free';
  }

  @override
  String get outlook_keepsReserve => 'Your reserve stays untouched.';

  @override
  String outlook_dipsReserve(String amount) {
    return 'That is $amount into your reserve.';
  }

  @override
  String get outlook_upcoming => 'Upcoming';

  @override
  String outlook_next45(String days) {
    return 'Next $days days';
  }

  @override
  String outlook_nothingUpcoming(String days) {
    return 'Nothing scheduled in the next $days days.';
  }

  @override
  String get outlook_projection => 'Longer view';

  @override
  String get outlook_projectionSub =>
      'Three months of scheduled bills against your spending';

  @override
  String outlook_shortfall(String amount) {
    return 'Short by $amount before payday. Reduce a commitment or lower your reserve.';
  }

  @override
  String get outlook_kindIncome => 'Income';

  @override
  String get outlook_kindBill => 'Bill';

  @override
  String get outlook_kindInstallment => 'Instalment';

  @override
  String get outlook_kindLoan => 'Loan';

  @override
  String get outlook_kindCard => 'Card';

  @override
  String get outlook_kindSavings => 'Savings';

  @override
  String outlook_committedBeforePayday(
      Object amount, Object available, Object date) {
    return '$amount of the $available in hand is already claimed before payday on $date.';
  }

  @override
  String get outlook_leftOutAll =>
      'No circle is counted in this forecast: no turn month is set on any of them.';

  @override
  String outlook_assumesNoPayout(String names) {
    return 'Assumes no payout from $names: the turn date has passed and no payout is recorded.';
  }

  @override
  String outlook_leftOutNoTurn(Object names) {
    return 'Left out of this forecast: $names. No turn month is set on the circle yet.';
  }

  @override
  String outlook_dueInHorizon(String amount, String months) {
    return '$amount due over the next $months months';
  }

  @override
  String outlook_horizonMonths(String months) {
    return 'Next $months months';
  }

  @override
  String outlook_shortBy(String amount) {
    return 'Short by $amount';
  }

  @override
  String outlook_shortBody(String date, String balance, String reserve) {
    return 'Your balance is projected to reach $balance on $date, below your $reserve reserve.';
  }

  @override
  String get outlook_whatBreaksIt => 'What breaks it';

  @override
  String outlook_lowPoint(String amount, String date) {
    return 'Lowest point: $amount on $date';
  }

  @override
  String get outlook_total => 'Total';

  @override
  String gam3ya_payoutNoTurn(String amount) {
    return 'Payout $amount, turn not set';
  }

  @override
  String get gam3ya_turnRow => 'Your turn';

  @override
  String get gam3ya_turnNotSet => 'Not set yet';

  @override
  String gam3ya_turnValue(String month, String date) {
    return 'Month $month · $date';
  }

  @override
  String gam3ya_turnDerived(String date) {
    return 'From the payout on $date';
  }

  @override
  String get gam3ya_turnUnsetHint => 'Not counted in the forecast';

  @override
  String gam3ya_payoutAmount(Object amount) {
    return 'Payout $amount';
  }

  @override
  String gam3ya_overdueLine(int count, String countText, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText overdue · oldest $date',
      one: '$countText overdue · oldest $date',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_potReceived => 'Pot received';

  @override
  String get gam3ya_title => 'Gam3ya';

  @override
  String get gam3ya_subtitle => 'Rotating savings circles';

  @override
  String get gam3ya_empty =>
      'No circles yet. Add the gam3ya you are part of and its instalments will show up in your plan.';

  @override
  String get gam3ya_add => 'New circle';

  @override
  String get gam3ya_edit => 'Edit circle';

  @override
  String get gam3ya_name => 'Name';

  @override
  String get gam3ya_monthly => 'Monthly amount';

  @override
  String get gam3ya_months => 'Months';

  @override
  String get gam3ya_start => 'First month';

  @override
  String get gam3ya_paid => 'Months already paid';

  @override
  String get gam3ya_turn => 'Your turn (month)';

  @override
  String get gam3ya_turnHint =>
      'The month you take the pot, counted from the first month.';

  @override
  String get gam3ya_remaining => 'Remaining';

  @override
  String get gam3ya_payout => 'Payout';

  @override
  String gam3ya_dueSoon(String date) {
    return 'Next instalment $date';
  }

  @override
  String get gam3ya_finished => 'All instalments paid';

  @override
  String get gam3ya_payoutReadyToLog => 'Payout due';

  @override
  String gam3ya_payoutReady(String amount, String date) {
    return 'Your payout of $amount is due since $date.';
  }

  @override
  String get gam3ya_payoutReceived => 'Payout received.';

  @override
  String get gam3ya_markReceived => 'Mark received';

  @override
  String gam3ya_ofPaid(String paid, String total) {
    return '$paid of $total months paid';
  }

  @override
  String get gam3ya_delete => 'Delete';

  @override
  String get gam3ya_deleteBody =>
      'Remove this circle? Its instalments stop showing in your plan.';

  @override
  String get gam3ya_cancel => 'Cancel';

  @override
  String get gam3ya_save => 'Save';

  @override
  String get savings_monthlyTargetOptional => 'Monthly saving target';

  @override
  String get savings_monthlyTargetHint =>
      'Optional. Used in your cash-flow plan instead of spreading the rest to the target date.';

  @override
  String get gam3ya_noAccount => 'No account linked';

  @override
  String gam3ya_payoutLine(String amount, String date) {
    return 'Payout $amount on $date';
  }

  @override
  String get gam3ya_periods => 'Contributions';

  @override
  String get gam3ya_periodPaidBaseline => 'Paid (before tracking)';

  @override
  String gam3ya_periodPaidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get gam3ya_markPaid => 'Mark paid';

  @override
  String get gam3ya_unpay => 'Remove payment';

  @override
  String get gam3ya_unpayConfirm =>
      'Remove this payment? The linked transaction will be deleted and the account balance restored.';

  @override
  String get gam3ya_chooseAccount => 'Pay from account';

  @override
  String get gam3ya_members => 'Members';

  @override
  String get gam3ya_adminFeeShort => 'Admin fee';

  @override
  String get gam3ya_adminFee => 'Total admin fee';

  @override
  String get gam3ya_frequency => 'Contribution frequency';

  @override
  String get gam3ya_freqMonthly => 'Monthly';

  @override
  String get gam3ya_freqBiweekly => 'Every 2 weeks';

  @override
  String get gam3ya_freqWeekly => 'Weekly';

  @override
  String get gam3ya_autoPay => 'Auto-pay from linked account';

  @override
  String get gam3ya_autoPayNeedsAccount =>
      'Link an account to enable auto-pay.';

  @override
  String get gam3ya_reminder => 'Payment reminder';

  @override
  String get gam3ya_linkedAccount => 'Linked account';

  @override
  String get card_instalments => 'Instalment plans';

  @override
  String get card_instalmentsAddCard => 'Add credit card';

  @override
  String get card_instalmentEveryN => 'Every (months)';

  @override
  String get card_instalmentInterestPct => 'Interest / admin fee (optional)';

  @override
  String get card_instalmentDownPayment => 'Down payment (optional)';

  @override
  String card_instalmentDownPaymentDesc(String name) {
    return '$name (down payment)';
  }

  @override
  String card_instalmentTotalCost(String amount) {
    return 'Total cost $amount';
  }

  @override
  String get cardDetail_reconcile => 'Reconcile balance';

  @override
  String get cardDetail_reconcileMatches => 'Matches its transactions';

  @override
  String cardDetail_reconcileStored(Object amount) {
    return 'Stored $amount';
  }

  @override
  String cardDetail_reconcileComputed(Object amount) {
    return 'Transactions say $amount';
  }

  @override
  String cardDetail_reconcileBodyStored(Object amount) {
    return 'Stored balance: $amount';
  }

  @override
  String cardDetail_reconcileBodyFrom(Object count) {
    return 'From $count transaction(s)';
  }

  @override
  String cardDetail_reconcileBodyChange(Object amount) {
    return 'Change: $amount';
  }

  @override
  String get cardDetail_reconcileNote =>
      'Only the card balance changes. No transaction is added or removed. If you entered an opening balance when creating this card, it will be removed too.';

  @override
  String cardDetail_reconcileWillSet(Object amount) {
    return 'Reconcile will set the balance to $amount and record the difference.';
  }

  @override
  String get cardDetail_reconcileApply => 'Apply';

  @override
  String get cardDetail_linkedAccount => 'Linked account';

  @override
  String get cardDetail_expiry => 'Expiry';

  @override
  String get cardDetail_statementDate => 'Statement date';

  @override
  String cardDetail_nextStatement(Object date) {
    return 'Next statement $date';
  }

  @override
  String get cardDetail_dueDate => 'Due date';

  @override
  String get cardDetail_recentTransactions => 'Recent transactions';

  @override
  String get cardDetail_noTransactions => 'No transactions on this card yet.';

  @override
  String get card_instalmentsNone => 'No instalment plans on this card yet.';

  @override
  String get card_instalmentNew => 'New instalment purchase';

  @override
  String card_instalmentLeft(String remaining, String total) {
    return '$remaining of $total payments left';
  }

  @override
  String card_instalmentMonthly(String amount) {
    return '$amount / month';
  }

  @override
  String get card_instalmentTotal => 'Total amount';

  @override
  String get card_instalmentMonths => 'Months';

  @override
  String card_instalmentFirst(String date) {
    return 'First payment $date';
  }

  @override
  String get card_instalmentStatementCycle => 'Bill on statement day';

  @override
  String card_instalmentStatementCycleSub(String day) {
    return 'Each instalment posts on day $day of the month, this card\'s statement day.';
  }

  @override
  String get card_instalmentCategory => 'Category';

  @override
  String card_instalmentPerMonth(String amount) {
    return '$amount per month';
  }

  @override
  String get card_instalmentSave => 'Create plan';

  @override
  String get card_instalmentHint =>
      'Each monthly instalment is recorded as an expense on this card when it comes due.';

  @override
  String get card_instalmentDesc => 'What did you buy?';

  @override
  String get card_instalmentsNoCards =>
      'Add a credit card first, then instalment purchases can be planned here.';

  @override
  String get netWorth_gam3yaSavings => 'Gam3ya savings';

  @override
  String get lended_payment_record => 'Record payment';

  @override
  String get lended_payment_amount => 'Amount';

  @override
  String get lended_payment_date => 'Date';

  @override
  String get lended_payment_note => 'Note (optional)';

  @override
  String get lended_payment_saved => 'Payment recorded';

  @override
  String lended_paidOf(Object paid, Object total) {
    return 'Paid $paid of $total';
  }

  @override
  String get add_transaction_hideKeypad => 'Hide keypad';

  @override
  String get add_transaction_transferFeeOptional => 'Transfer fee (optional)';

  @override
  String get add_transaction_feeChargedTo => 'Fee charged to';

  @override
  String get add_transaction_feeOtherAccount => 'Other account';

  @override
  String get cat_sys_transfer_fee => 'Transfer fee';

  @override
  String get add_transaction_repeatThis => 'Repeat this payment';

  @override
  String add_transaction_repeatCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText payments in total',
      one: '1 payment in total',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeDate => 'Change date';

  @override
  String transactions_dateChangedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $countText items to the new date',
      one: 'Moved 1 item to the new date',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_selectCategory => 'Select Category';

  @override
  String get add_transaction_selectSubcategory => 'Select Subcategory';

  @override
  String get add_transaction_subDefault => 'Default';

  @override
  String get add_transaction_subUpcoming => 'Upcoming';

  @override
  String get add_transaction_subRepetitive => 'Repetitive';

  @override
  String get add_transaction_upcomingHint =>
      'Scheduled for the picked date. Nothing is logged yet.';

  @override
  String get add_transaction_splitAccounts => 'Split across accounts';

  @override
  String get add_transaction_splitAccountsAdd => 'Add account';

  @override
  String get add_transaction_extraFeeOptional => 'Extra fee (optional)';

  @override
  String get add_transaction_feePaidFrom => 'Fee paid from';

  @override
  String get add_transaction_sameAccount => 'Same account';

  @override
  String get add_transaction_otherAccount => 'Other account';

  @override
  String get add_transaction_time => 'Time';

  @override
  String get add_transaction_accountSplitNeedTwo =>
      'Pick at least two accounts';

  @override
  String get add_transaction_accountSplitUnique =>
      'Each account can be used once';

  @override
  String get more_sectionMoney => 'Money';

  @override
  String more_accountsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get more_cards => 'Cards';

  @override
  String more_cardsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String more_circlesSub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText circles',
      one: '1 circle',
    );
    return '$_temp0';
  }

  @override
  String more_plansSub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String more_recurringSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get period_selectPeriod => 'Select Period';

  @override
  String get period_allTime => 'All Time';

  @override
  String get period_cycle => 'Cycle';

  @override
  String get period_pastDays => 'Past Days';

  @override
  String get period_dateRange => 'Date Range';

  @override
  String get period_beginning => 'Beginning';

  @override
  String get period_from => 'From';

  @override
  String get period_to => 'To';

  @override
  String get period_clear => 'Clear';

  @override
  String get period_apply => 'Apply';

  @override
  String period_pastNDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days',
      one: '1 day',
    );
    return 'Past $_temp0';
  }

  @override
  String get period_today => 'Today';

  @override
  String get period_every => 'Every';

  @override
  String get home_netWorth => 'Net Worth';

  @override
  String home_transactionsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get home_debtsLoans => 'Debts & Loans';

  @override
  String get card_noEndDate => 'No end date';

  @override
  String get home_owedToYou => 'People owe you';

  @override
  String get home_youOwe => 'You owe people';

  @override
  String home_activeCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String home_circlesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText circles',
      one: '1 circle',
    );
    return '$_temp0';
  }

  @override
  String home_cardsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get home_perMonth => 'per month';

  @override
  String get insights_byAccount => 'By Account';

  @override
  String get transactions_bulkEdit => 'Edit';

  @override
  String get bulkEdit_chooseField => 'Change one thing for all selected';

  @override
  String get bulkEdit_date => 'Date';

  @override
  String get bulkEdit_category => 'Category';

  @override
  String get bulkEdit_amount => 'Amount';

  @override
  String get bulkEdit_account => 'Account';

  @override
  String get bulkEdit_title => 'Title';

  @override
  String get bulkEdit_note => 'Note';

  @override
  String bulkEdit_appliesTo(String applied, String total) {
    return 'Applies to $applied of $total selected';
  }

  @override
  String bulkEdit_updatedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated $countText transactions',
      one: 'Updated 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get bulkEdit_noEligible =>
      'None of the selected transactions can change this';

  @override
  String get bulkEdit_tapToChoose => 'Tap to choose';

  @override
  String get bulkEdit_pickFields =>
      'Turn on what you want to change. The rest stays as it is.';

  @override
  String get bulkEdit_dateTime => 'Date & time';

  @override
  String get bulkEdit_keepDate => 'Keep each date';

  @override
  String get bulkEdit_keepTime => 'Keep each time';

  @override
  String get bulkEdit_timeHint =>
      'Leave the time alone and every transaction keeps its own.';

  @override
  String bulkEdit_nOfM(String applied, String total) {
    return '$applied of $total';
  }

  @override
  String bulkEdit_changesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get bulkEdit_nothingSelected => 'Turn on a field to change it';

  @override
  String get bulkEdit_mixed => 'Mixed';

  @override
  String get bulkEdit_none => 'None';

  @override
  String get bulkEdit_reasonTransferCategory => 'A transfer has no category';

  @override
  String get bulkEdit_reasonTransferMoney =>
      'A transfer moves one amount between its two accounts';

  @override
  String get bulkEdit_reasonSplitCategory =>
      'A split payment keeps its own categories';

  @override
  String get bulkEdit_reasonSplitMoney =>
      'A split payment keeps its own amount and account';

  @override
  String get bulkEdit_transferAmount => 'Transfer amount';

  @override
  String get bulkEdit_feeAmount => 'Fee';

  @override
  String get bulkEdit_feeAccount => 'Fee account';

  @override
  String get bulkEdit_feeAmountHint =>
      'The fee stays on the transfer. This changes what it came to.';

  @override
  String get bulkEdit_reasonNoFee => 'This transfer carried no fee';

  @override
  String get bulkEdit_noteClears => 'Leave it empty to clear the note';

  @override
  String get bulkEdit_titleEmpty => 'A title cannot be empty';

  @override
  String get accountDetail_transactions => 'Transactions';

  @override
  String get accountDetail_linkedCards => 'Linked cards';

  @override
  String get accountDetail_linkedAccount => 'Linked account';

  @override
  String get accountDetail_empty => 'No transactions in this period';

  @override
  String get accounts_linkedCard => 'Linked card';

  @override
  String get accounts_linkedCardSub =>
      'Add a debit or credit card linked to this bank';

  @override
  String get payConfirm_payTitle => 'Confirm payment';

  @override
  String get payConfirm_amount => 'Amount';

  @override
  String get payConfirm_amountReceived => 'Amount received';

  @override
  String get payConfirm_confirmDeposit => 'Confirm deposit';

  @override
  String get payConfirm_skipTitle => 'Confirm skip';

  @override
  String get payConfirm_date => 'Date';

  @override
  String get payConfirm_time => 'Time';

  @override
  String get payConfirm_skipNote =>
      'A skipped payment moves the schedule on but does not count as paid.';

  @override
  String get payEdit_title => 'Edit payment';

  @override
  String get payEdit_status => 'Status';

  @override
  String get payEdit_save => 'Save';

  @override
  String get payEdit_delete => 'Delete and restore to Upcoming';

  @override
  String get payEdit_alsoRemoveExpense => 'Also remove the expense it recorded';

  @override
  String get payEdit_deleted => 'Restored to Upcoming';

  @override
  String get payEdit_paidAmount => 'Amount';

  @override
  String get debts_borrowed => 'Borrowed';

  @override
  String get debts_lent => 'Lent';

  @override
  String get gam3ya_logPaymentTitle => 'Log payment';

  @override
  String get gam3ya_logPayoutTitle => 'Log payout';

  @override
  String get gam3ya_editPeriodTitle => 'Edit contribution';

  @override
  String get gam3ya_skip => 'Skip';

  @override
  String get gam3ya_skipped => 'Skipped';

  @override
  String get gam3ya_amount => 'Amount';

  @override
  String get gam3ya_account => 'Account';

  @override
  String get gam3ya_payoutTo => 'Receive into';

  @override
  String get gam3ya_note => 'Note';

  @override
  String get gam3ya_markAsPaid => 'Mark as paid';

  @override
  String gam3ya_periodSkipped(String date) {
    return 'Skipped $date';
  }

  @override
  String get gam3ya_perMonthActive => 'per month';

  @override
  String get gam3ya_totalAmount => 'Total amount';

  @override
  String get gam3ya_endDate => 'End date';

  @override
  String get add_transaction_deposit => 'Deposit (not income)';

  @override
  String get add_transaction_withdraw => 'Withdraw (not spending)';

  @override
  String get picker_balancePrefix => 'Balance';

  @override
  String get gam3ya_editPayoutTitle => 'Edit payout log';

  @override
  String get gam3ya_markUnreceived => 'Mark unreceived (undo)';

  @override
  String get accountDetail_net => 'Net';

  @override
  String get accountDetail_netThisPeriod => 'Net this period';

  @override
  String get accountDetail_beforeThat => 'Before that';

  @override
  String get accountDetail_dayMovement => 'Movement';

  @override
  String get accountDetail_transfers => 'Transfers';

  @override
  String get accountDetail_linkedItems => 'Linked gam3ya, loans & recurring';

  @override
  String get accountDetail_filterAll => 'All';

  @override
  String get accountDetail_filterDw => 'Money in / out';

  @override
  String get accountDetail_search => 'Search transactions';

  @override
  String get lended_payment_repay => 'Repay debt';

  @override
  String get lended_payment_receive => 'Receive debt payment';

  @override
  String get lended_payment_flipToLent =>
      'The extra amount turns this into money you lent';

  @override
  String get lended_payment_flipToBorrowed =>
      'The extra amount turns this into money you borrowed';

  @override
  String get netWorth_gam3yaPendingNote =>
      'pending payout, not counted in net worth';

  @override
  String get analysis_title => 'Analysis';

  @override
  String get analysis_subtitle => 'This month, year, Wrapped';

  @override
  String get analysis_tabMonth => 'This month';

  @override
  String get analysis_tabTrends => 'Trends';

  @override
  String get analysis_tabYear => 'Year by year';

  @override
  String get analysis_tabWrapped => 'Wrapped';

  @override
  String get analysis_savingsRate => 'Savings rate';

  @override
  String get analysis_empty => 'Nothing to analyse yet';

  @override
  String get analysis_emptySub =>
      'Record one transaction and this screen fills in on its own';

  @override
  String insights_percentKept(String percent) {
    return '$percent of income kept';
  }

  @override
  String gam3ya_headerSub(int circles, String circlesText) {
    String _temp0 = intl.Intl.pluralLogic(
      circles,
      locale: localeName,
      other: '$circlesText circles',
      one: '1 circle',
      zero: 'No circles',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_filterAll => 'All';

  @override
  String get gam3ya_filterDue => 'Owed';

  @override
  String get gam3ya_filterPaid => 'Paid up';

  @override
  String get gam3ya_noneInView => 'Nothing in this view';

  @override
  String gam3ya_nextDueLine(String date, String amount) {
    return 'Next due $date · $amount';
  }

  @override
  String gam3ya_payoutOn(String date) {
    return 'Pays out on $date';
  }

  @override
  String card_instalmentsHeaderSub(String plans, String amount) {
    return '$plans plans · $amount this month';
  }

  @override
  String gam3ya_monthsLeft(String count) {
    return '$count months left';
  }

  @override
  String gam3ya_monthsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText months',
      one: '$countText month',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_fullyPaid => 'Fully paid';

  @override
  String get card_instalmentNewShort => 'New plan';

  @override
  String accounts_headerSub(String accounts, String cards) {
    return '$accounts · $cards';
  }

  @override
  String get accounts_totalBalanceSub =>
      'Cash and bank minus card balances, excluding the accounts you left out of totals';

  @override
  String accounts_cardsCountedHere(String amount) {
    return 'Already counted: $amount owed on cards';
  }

  @override
  String accounts_countLabel(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardCountLabel(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get accounts_cardsOwedLabel => 'Owed';

  @override
  String get accounts_cardsAvailableLabel => 'Credit available';

  @override
  String accounts_cardsCounted(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardsExcluded(num count, Object countText, Object names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards, $names left out',
      one: '1 card, $names left out',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardDueLine(String day, String amount) {
    return 'Due day $day · $amount';
  }

  @override
  String get accounts_dueDayLabel => 'Due day';

  @override
  String accounts_cardsBalanceCounted(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cards, their balance',
      one: '1 card, its balance',
    );
    return '$_temp0';
  }

  @override
  String get accounts_cardsBalanceOne => 'one card, its balance';

  @override
  String accounts_cardsBalanceExcluded(Object count, Object names) {
    return '$count cards, $names left out';
  }

  @override
  String get update_markTooltip => 'A newer build is ready';

  @override
  String get update_markLabel => 'Update';

  @override
  String get update_title => 'Update Qirsh';

  @override
  String update_titleVersion(Object version) {
    return 'Qirsh $version';
  }

  @override
  String update_runningVersion(Object version) {
    return 'You are on $version';
  }

  @override
  String get update_now => 'Update';

  @override
  String get update_wait => 'Please wait';

  @override
  String get update_downloadingShort => 'Downloading';

  @override
  String update_downloading(Object percent) {
    return 'Downloading $percent%';
  }

  @override
  String get update_ready => 'Downloaded. Android\'s own confirmation is next.';

  @override
  String get update_systemStep =>
      'The download stays inside the app. Android shows its own confirmation before anything is installed.';

  @override
  String get update_permission =>
      'Android needs one permission first: allow installs from Qirsh in the screen that opens. It is a one-time switch and it is Android\'s, not the app\'s.';

  @override
  String get update_openSettings => 'Open the setting';

  @override
  String update_failed(Object reason) {
    return 'The download did not finish: $reason. Nothing was installed.';
  }

  @override
  String get update_retry => 'Try again';

  @override
  String get update_differentApp =>
      'This update is for a different app. Nothing was installed: the build on the release carries another package id, so installing it would put a second copy of the app beside this one instead of updating it. Install it by hand from the release page if that is what you want.';

  @override
  String get update_refused =>
      'Android refused the package. That happens when the new build is signed with a different key than the one installed, and the app cannot work around it: install it by hand once, from the file the app downloaded.';

  @override
  String get version_stateUnknown => 'Not checked yet';

  @override
  String get version_copied => 'Version copied';

  @override
  String get version_sheetTitle => 'Version';

  @override
  String get version_sheetName => 'Name';

  @override
  String get version_sheetBuild => 'Build';

  @override
  String version_sheetBehind(String count) {
    return '$count builds behind';
  }

  @override
  String get version_sheetCouldNotCheck => 'Could not reach the release feed';

  @override
  String version_sheetLastSeen(String build) {
    return 'Last answer: build $build';
  }

  @override
  String get update_checking => 'Checking for a newer build';

  @override
  String get correction_title => 'Balance correction';

  @override
  String get correction_deposit => 'Deposit';

  @override
  String get correction_withdrawal => 'Withdrawal';

  @override
  String get cashew_reviewTitle => 'Review import';

  @override
  String get cashew_reviewBanner =>
      'Nothing is saved until you press Import. Check every line and change what you need.';

  @override
  String get cashew_accountsTitle => 'Accounts';

  @override
  String get cashew_newAccount => 'New account';

  @override
  String get cashew_existingAccount => 'Already here';

  @override
  String get cashew_all => 'All';

  @override
  String get cashew_needsYou => 'Needs your call';

  @override
  String get cashew_matched => 'Matched';

  @override
  String get cashew_chooseCategory => 'Choose a category';

  @override
  String cashew_leftToDecide(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText lines without a category',
      one: '1 line without a category',
    );
    return '$_temp0';
  }

  @override
  String cashew_importButton(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $countText transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String cashew_importedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count transactions',
      one: 'Imported 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get cashew_rateNote =>
      'Some lines are in another currency. They will be converted at the current rate, which is what the app always does; a historical rate is not available.';

  @override
  String get cashew_transfer => 'Transfer';

  @override
  String get cashew_skip => 'Leave out';

  @override
  String get cashew_restore => 'Bring back';

  @override
  String get cashewImport_fileEmpty => 'That file is empty.';

  @override
  String get cashewImport_notACashewFile =>
      'That file is not a Cashew export. Pick the file Cashew writes from Import and Export.';

  @override
  String get cashewImport_missingTable =>
      'That Cashew data file is missing a table the import needs. Export it again from Cashew.';

  @override
  String get cashewImport_cannotOpen =>
      'The file could not be opened from where it sits. Export it again and pick it from Downloads.';

  @override
  String get cashewImport_wrongFileType =>
      'Pick the file Cashew exports: its data file (.sql) or its CSV (.csv).';

  @override
  String get cashew_skipped => 'Left out';

  @override
  String cashew_notPaid(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText rows are not paid yet and are not part of this import',
      one: '1 row is not paid yet and is not part of this import',
    );
    return '$_temp0';
  }

  @override
  String get cashew_selected => 'selected';

  @override
  String get cashew_selectAll => 'Select all';

  @override
  String get cashew_clear => 'Clear';

  @override
  String get cashew_edit => 'Edit';

  @override
  String get cashew_confirm => 'Confirm the suggestion';

  @override
  String cashew_suggestions(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText suggestions you have not confirmed',
      one: '1 suggestion you have not confirmed',
    );
    return '$_temp0';
  }

  @override
  String get cashew_bulkTitle => 'Edit the selection';

  @override
  String get cashew_fieldCategory => 'Category';

  @override
  String get cashew_fieldAccount => 'Account';

  @override
  String get cashew_fieldDirection => 'Direction';

  @override
  String get cashew_expense => 'Expense';

  @override
  String get cashew_income => 'Income';

  @override
  String get cashew_fieldDate => 'Date';

  @override
  String get cashew_fieldTime => 'Time';

  @override
  String get cashew_fieldAmount => 'Amount';

  @override
  String get cashew_fieldDescription => 'Description';

  @override
  String get cashew_fieldNote => 'Note';

  @override
  String get cashew_fieldCurrency => 'Currency';

  @override
  String get cashew_apply => 'Apply';

  @override
  String get cashew_keep => 'Leave as is';

  @override
  String get version_stateLatest => 'Latest version';

  @override
  String get version_stateUpdate => 'Update available';

  @override
  String get version_stateOutdated => 'Outdated';

  @override
  String get accounts_cardsOwed => 'Card balances';

  @override
  String get accounts_cardsOwedSub =>
      'What you owe across your cards, excluding the cards you left out of totals';

  @override
  String get accounts_owedLabel => 'Owed';

  @override
  String get calendar_noSpendPill => 'No-spend';

  @override
  String get settings_trash => 'Trash';

  @override
  String get settings_trashEmptySub => 'Deleted items wait here';

  @override
  String settings_trashCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get settings_whatsNew => 'What\'s new';

  @override
  String get settings_whatsNewSub => 'Changes in this version';

  @override
  String get settings_changelog => 'Changelog';

  @override
  String settings_changelogSub(Object count) {
    return 'Every version, newest first ($count)';
  }

  @override
  String get settings_activityLog => 'Activity log';

  @override
  String settings_activityLogSub(String hours) {
    return 'Everything that changed in the last $hours hours';
  }

  @override
  String get activity_title => 'Activity log';

  @override
  String activity_window(String hours) {
    return 'The last $hours hours';
  }

  @override
  String activity_empty(String hours) {
    return 'Nothing has changed in the last $hours hours.';
  }

  @override
  String get activity_added => 'Added';

  @override
  String get activity_edited => 'Edited';

  @override
  String get activity_deleted => 'Deleted';

  @override
  String get activity_restored => 'Restored';

  @override
  String get activity_imported => 'Imported';

  @override
  String get activity_backupRestored => 'Backup restored';

  @override
  String get activity_trashEmptied => 'Trash emptied';

  @override
  String get activity_openTrash => 'in the trash';

  @override
  String get activity_gone => 'That item is no longer there';

  @override
  String recurring_restOfMonth(Object month) {
    return 'Rest of $month';
  }

  @override
  String recurring_perYear(String amount) {
    return '$amount / year';
  }

  @override
  String get recurring_pauseBtn => 'Pause';

  @override
  String get recurring_resumeBtn => 'Resume';

  @override
  String get recurring_pausedBadge => 'Paused';

  @override
  String get recurring_changeDate => 'Change the next date';

  @override
  String get recurring_selectBtn => 'Select';

  @override
  String recurring_paySelected(String count) {
    return 'Pay $count';
  }

  @override
  String recurring_skipSelected(String count) {
    return 'Skip $count';
  }

  @override
  String get recurring_pausedNotice =>
      'A paused series stays out of what is due until you resume it';

  @override
  String more_budgetsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String more_goalsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText goals',
      one: '1 goal',
    );
    return '$_temp0';
  }

  @override
  String home_netChanged(String amount) {
    return '$amount in this period';
  }

  @override
  String home_netChangedToday(String amount) {
    return '$amount today';
  }

  @override
  String home_netChangedSince(String amount, String date) {
    return '$amount since $date';
  }

  @override
  String home_netChangedAllTime(String amount) {
    return '$amount all time';
  }

  @override
  String get home_netUnchangedAllTime => 'No change since you started';

  @override
  String get home_netUnchanged => 'No change in net worth in this period';

  @override
  String get home_netUnchangedToday => 'No change in net worth today';

  @override
  String home_netUnchangedSince(String date) {
    return 'No change in net worth since $date';
  }

  @override
  String home_netAfterDebts(String assets, String debtLabel, String amount) {
    return 'Assets $assets − $debtLabel $amount';
  }

  @override
  String get balanceChanges_title => 'Balance changes';

  @override
  String get balanceChanges_handEditsTitle => 'Hand edits';

  @override
  String get balanceChanges_notSpending => 'Not spending';

  @override
  String get balanceChanges_sourceEdit => 'Edited by hand';

  @override
  String get balanceChanges_sourceReconcile => 'Reconciled with transactions';

  @override
  String get balanceChanges_sourceGold => 'Gold repriced';

  @override
  String balanceChanges_range(String from, String to) {
    return '$from → $to';
  }

  @override
  String card_reconcileRecorded(String amount, String count) {
    return 'Recorded manual changes: $amount ($count)';
  }

  @override
  String get backup_balanceChanges => 'Balance changes';

  @override
  String get entry_pill_split => 'Split';

  @override
  String get entry_pill_splitAccounts => 'Split accounts';

  @override
  String get entry_pill_upcoming => 'Upcoming';

  @override
  String get entry_pill_repeat => 'Repeat';

  @override
  String get entry_review => 'Summary';

  @override
  String get entry_reviewFlags => 'Flags';

  @override
  String get add_transaction_date => 'Date';

  @override
  String get entry_row_extraFee => 'Extra fee';

  @override
  String get entry_row_description => 'Description';

  @override
  String get entry_row_note => 'Note';

  @override
  String get transactions_whatKind => 'What kind of entry';

  @override
  String get transactions_anyCategory => 'Any category';

  @override
  String get transactions_where => 'Where it came from';

  @override
  String get transactions_anyDebt => 'Any';

  @override
  String get transactions_reset => 'Reset';

  @override
  String transactions_filtersOn(Object count) {
    return '$count on';
  }

  @override
  String get transactions_showResults => 'Show results';

  @override
  String get transactions_noFilters => 'No filters on';

  @override
  String get theming_title => 'Theming';

  @override
  String get theming_page => 'Screen ground';

  @override
  String get theming_panels => 'Cards and panels';

  @override
  String get theming_sheets => 'Pop-up sheets';

  @override
  String get theming_header => 'Header';

  @override
  String get theming_preview => 'Preview';

  @override
  String get theming_blend => 'Blend';

  @override
  String get theming_fade => 'Fade';

  @override
  String get theming_subtitle =>
      'Each screen and each panel, in your own colour';

  @override
  String get theming_reset => 'Reset to the app palette';

  @override
  String get theming_screens => 'Each screen';

  @override
  String get theming_screen_home => 'Home';

  @override
  String get theming_screen_transactions => 'Transactions';

  @override
  String get theming_screen_accounts => 'Accounts';

  @override
  String get theming_screen_add => 'Add transaction';

  @override
  String get theming_screen_certificates => 'Certificates';

  @override
  String get theming_screen_gam3ya => 'Gam3ya';

  @override
  String get theming_screen_more => 'More';

  @override
  String get theming_screen_settings => 'Settings';

  @override
  String get bill_pill => 'Bill split';

  @override
  String get bill_whoWasWith => 'Who was with you on this bill';

  @override
  String get bill_hint =>
      'Their part stays out of your own cost. Paid money lands in an account; owed money becomes a debt against them.';

  @override
  String get bill_addPerson => 'Add someone';

  @override
  String get bill_name => 'Name';

  @override
  String get bill_amount => 'Amount';

  @override
  String get bill_paid => 'Paid';

  @override
  String get bill_owed => 'Owes me';

  @override
  String get bill_loan => 'I owe them';

  @override
  String get bill_paidInto => 'Paid into';

  @override
  String get bill_chooseAccount => 'Choose account';

  @override
  String get bill_yourShare => 'Your share';

  @override
  String get bill_remove => 'Remove';

  @override
  String get bill_shares => 'Who was in this bill';

  @override
  String get detail_edit => 'Edit';

  @override
  String get detail_duplicate => 'Duplicate';

  @override
  String get detail_account => 'Account';

  @override
  String get detail_category => 'Category';

  @override
  String get detail_date => 'Date';

  @override
  String get detail_fee => 'Fee';

  @override
  String get detail_note => 'Note';

  @override
  String get picker_splitCategories => 'Split across categories';

  @override
  String get picker_splitAccounts => 'Split across accounts';

  @override
  String get picker_leftToAllocate => 'Left to allocate';

  @override
  String get picker_backToPick => 'Pick one instead';

  @override
  String get picker_applySplit => 'Split';

  @override
  String get picker_modeMultiple => 'Multiple';

  @override
  String get picker_modeSingle => 'Pick 1';

  @override
  String get picker_leftShort => 'Left to allocate';

  @override
  String get picker_voidWarning => 'Choosing one clears the split you made';

  @override
  String get picker_amount => 'Amount';

  @override
  String get picker_subcategories => 'Subcategories';

  @override
  String get picker_dateTimeTitle => 'Date and time';

  @override
  String get picker_timeOfDay => 'Time';

  @override
  String get picker_am => 'AM';

  @override
  String get picker_periodAm => 'AM';

  @override
  String get picker_periodPm => 'PM';

  @override
  String get picker_pm => 'PM';

  @override
  String get picker_done => 'Done';

  @override
  String get split_summaryPrefix => 'Split';

  @override
  String get card_instalmentsThisMonth =>
      'This month, with pending instalments';

  @override
  String get card_instalmentsNextMonthPaid =>
      'Next month, all of this month is paid';

  @override
  String get card_instalmentsPastMonth => 'Past month';

  @override
  String get card_instalmentsUpcomingMonth => 'Upcoming month';

  @override
  String card_instalmentsDueInMonth(String month) {
    return 'Due in $month';
  }

  @override
  String card_instalmentsNoneInMonth(String month) {
    return 'No instalments fall in $month.';
  }

  @override
  String get debt_due => 'Due';

  @override
  String get debt_payment => 'Payment';

  @override
  String get debt_movedMoney => 'Moved money';

  @override
  String get debt_noTransaction => 'No transaction';

  @override
  String debt_allWith(String name) {
    return 'All debts with $name';
  }

  @override
  String get card_instalmentsDueLabel => 'Due this month';

  @override
  String card_instalmentsPlansCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String card_instalmentsRemainingOf(
      Object amount, num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText plans',
      one: '1 plan',
    );
    return '$amount left across $_temp0';
  }

  @override
  String card_instalmentsSetAsideMonths(String amount, String months) {
    return 'Set aside $amount a month for the $months months left';
  }

  @override
  String card_instalmentsSetAsideOneMonth(String amount) {
    return 'Set aside $amount before next month';
  }

  @override
  String card_instalmentsSetAsideTwoMonths(String amount) {
    return 'Set aside $amount a month for the 2 months left';
  }

  @override
  String card_instalmentsSetAsideManyMonths(String amount, String months) {
    return 'Set aside $amount a month for the $months months left';
  }

  @override
  String get card_instalmentsSetAsideDueNow => 'The rest falls due this month';

  @override
  String card_instalmentsRemainingLine(
      String remaining, String total, String month) {
    return '$remaining of $total left · last payment $month';
  }

  @override
  String get calendar_forwardDue => 'Due in the next 30 days';

  @override
  String get payment_groupCashBank => 'Cash & Bank';

  @override
  String get payment_groupEwallets => 'E-wallets';

  @override
  String get payment_groupSavings => 'Savings';

  @override
  String get payment_groupCardsPaylater => 'Cards & Paylater';

  @override
  String get position_empty =>
      'Nothing to show yet. Once you record a transaction or an account, Position starts filling in.';

  @override
  String get position_safeToSpend => 'Safe to spend';

  @override
  String position_nowLines(Object available, Object committed, Object days) {
    return '$available available · $committed claimed · $days days to the end of the window';
  }

  @override
  String position_shortfall(Object amount) {
    return '$amount short before the plan ends';
  }

  @override
  String get position_netWorth => 'Net worth';

  @override
  String get position_reserve => 'Reserve';

  @override
  String position_due30(Object amount, Object days) {
    return '$amount due in $days days';
  }

  @override
  String position_due30Sub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText commitments',
      one: '1 commitment',
    );
    return '$_temp0';
  }

  @override
  String get position_partBills => 'Bills';

  @override
  String get position_partInstalments => 'Instalments';

  @override
  String get position_partLoans => 'Loans';

  @override
  String get position_partOwed => 'Owed to people';

  @override
  String get position_partSavings => 'Savings and circles';

  @override
  String get position_spent => 'Spent';

  @override
  String get position_transfers => 'Transfers';

  @override
  String get position_income => 'Income';

  @override
  String get position_biggestExpense => 'Biggest expense';

  @override
  String get position_fullAnalysis => 'Full analysis';

  @override
  String get position_available => 'Available';

  @override
  String get position_committed => 'Committed';

  @override
  String position_until(Object date) {
    return 'before $date';
  }

  @override
  String get position_lowest => 'Lowest point';

  @override
  String position_assumedNoPayout(Object name) {
    return '$name: the circle is assumed not to pay out';
  }

  @override
  String position_leftOutNoTurn(Object name) {
    return '$name: no turn month, so it is left out';
  }

  @override
  String get position_cash => 'Cash';

  @override
  String get position_gold => 'Gold';

  @override
  String get position_assets => 'Assets';

  @override
  String get position_certificates => 'Certificates';

  @override
  String get position_lent => 'Money lent out';

  @override
  String get position_overdrawnAccounts => 'Overdrawn accounts';

  @override
  String get position_cards => 'Cards';

  @override
  String get position_loans => 'Loans';

  @override
  String get position_instalments => 'Instalments';

  @override
  String get position_circles => 'Circles';

  @override
  String get position_savingsGoals => 'Savings goals';

  @override
  String get position_totalAssets => 'Total assets';

  @override
  String get position_borrowed => 'Borrowed from people';

  @override
  String get position_totalLiabilities => 'Total liabilities';

  @override
  String get position_circlesNotCounted => 'Circles (not counted in net worth)';

  @override
  String get position_addAsset => 'Add an asset';

  @override
  String position_itemsCount(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get position_variable => 'Living estimate';

  @override
  String get position_nothingThatDay => 'Nothing on this day';

  @override
  String get position_tab => 'Position';

  @override
  String get position_title => 'Position';

  @override
  String get position_subtitle =>
      'What you can spend, what comes next, and what came before';

  @override
  String get position_bandNow => 'NOW';

  @override
  String get position_bandNext => 'NEXT';

  @override
  String get position_bandPast => 'PAST';

  @override
  String get backup_importFromCashew => 'Import from Cashew (.sql or .csv)';

  @override
  String get settings_sectionDisplay => 'Display';

  @override
  String get settings_sectionTransactions => 'Transactions';

  @override
  String get settings_sectionData => 'Data & backup';

  @override
  String get settings_sectionSecurity => 'Security';

  @override
  String get settings_reminders => 'Reminders';

  @override
  String get settings_remindersCards => 'Cards';

  @override
  String get settings_remindersCardsSub => 'Before a card bill is due';

  @override
  String get settings_remindersLoans => 'Loans';

  @override
  String get settings_remindersLoansSub => 'Before a loan instalment';

  @override
  String get settings_remindersCertificates => 'Certificates';

  @override
  String get settings_remindersCertificatesSub => 'When a payout is due';

  @override
  String get settings_remindersRecurring => 'Recurring payments';

  @override
  String get settings_remindersRecurringSub =>
      'When a recurring payment is due';

  @override
  String get settings_remindersLended => 'Money lent and borrowed';

  @override
  String get settings_remindersLendedSub => 'When a repayment is due';

  @override
  String get settings_reminderLead => 'Remind me';

  @override
  String settings_reminderLeadDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get settings_testNotification => 'Test notification';

  @override
  String get settings_testNotificationSub =>
      'Checks that notifications work on this phone';

  @override
  String get settings_testNotificationSent => 'Sent just now';

  @override
  String get settings_testNotificationBlocked =>
      'Notifications are off in the phone settings';

  @override
  String get settings_dataCounts => 'Your data';

  @override
  String settings_dataCountsLine(String tx, String accounts, String cats) {
    return '$tx transactions · $accounts accounts · $cats categories';
  }

  @override
  String get settings_suggestCategory => 'Suggest a category from the note';

  @override
  String get settings_suggestCategorySub =>
      'From your own history, on the device';

  @override
  String get settings_appLock => 'App lock';

  @override
  String get settings_appLockSub => 'A PIN when the app opens';

  @override
  String get settings_appLockDelay => 'Lock after';

  @override
  String settings_appLockDelayMinutes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get settings_pinSet => 'Set a PIN';

  @override
  String get settings_pinChange => 'Change PIN';

  @override
  String get settings_pinTitle => 'PIN';

  @override
  String get settings_pinConfirm => 'Confirm the PIN';

  @override
  String get settings_pinWrong => 'Wrong PIN';

  @override
  String get settings_textSize => 'Text size';

  @override
  String get settings_textSizeSub => 'The size of figures and text in the app';

  @override
  String get settings_textSizePreview => '12,345.67 EGP';

  @override
  String get settings_defaultPeriod => 'Default period';

  @override
  String get settings_defaultPeriodSub => 'The period the app opens on';

  @override
  String settings_ratesUpdated(String when) {
    return 'Rates updated $when';
  }

  @override
  String get settings_ratesRefresh => 'Refresh rates';

  @override
  String get settings_ratesNever => 'Not fetched yet';

  @override
  String get settings_backupState => 'Auto backup';

  @override
  String get settings_backupStateOff => 'Off';

  @override
  String settings_backupStateOn(String when) {
    return 'On · last copy $when';
  }

  @override
  String get settings_ageToday => 'today';

  @override
  String get settings_ageYesterday => 'yesterday';

  @override
  String settings_ageDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settings_backupStaleNudge =>
      'Nudge me when the last copy is older than';

  @override
  String get settings_trashRetention => 'Trash retention';

  @override
  String settings_trashRetentionDays(String count) {
    return '$count days';
  }

  @override
  String get settings_keepFor => 'Keep for';

  @override
  String get settings_trashAuto => 'Auto-delete old items';

  @override
  String get settings_trashAutoSub =>
      'Items older than the period below are removed for good';

  @override
  String get cashew_alreadyImportedTitle => 'This file was already imported';

  @override
  String cashew_alreadyImportedBody(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It wrote $countText rows.',
      one: 'It wrote 1 row.',
    );
    return '$_temp0';
  }

  @override
  String cashew_batchEditedRows(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText of those rows you have edited since.',
      one: '1 of those rows you have edited since.',
    );
    return '$_temp0';
  }

  @override
  String get cashew_batchFoundTitle =>
      'Rows from this file are already in your ledger';

  @override
  String get cashew_batchFoundBody =>
      'Adopt them to mark them as one import, or replace them with this import. Nothing changes until you choose.';

  @override
  String get cashew_batchIdentical => 'Identical';

  @override
  String get cashew_batchOtherCategory => 'Filed under another category';

  @override
  String get cashew_batchOtherAmount => 'Different amount';

  @override
  String get cashew_adopt => 'Adopt these rows';

  @override
  String get cashew_replace => 'Replace with this import';

  @override
  String get cashew_cancel => 'Cancel';

  @override
  String cashew_adopted(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adopted $countText rows.',
      one: 'Adopted 1 row.',
    );
    return '$_temp0';
  }

  @override
  String get cashew_batchesTitle => 'Imported batches';

  @override
  String get cashew_batchesUnnamed => 'Cashew import';

  @override
  String get cashew_batchRemove => 'Remove this import';

  @override
  String get cashew_batchRemoveBody =>
      'The rows this import wrote are removed and their balances reversed. Rows you have edited since are kept.';

  @override
  String cashew_batchRemoved(Object kept, Object removed) {
    return 'Removed $removed, kept $kept rows you had edited.';
  }

  @override
  String get whatsNew_title => 'What\'s new';

  @override
  String get whatsNew_silence => 'Don\'t show again';

  @override
  String get whatsNew_done => 'Done';

  @override
  String get whatsNew_tour => 'Take a quick tour (optional)';

  @override
  String get whatsNew_skip => 'Skip';

  @override
  String get whatsNew_next => 'Next';

  @override
  String get whatsNew_finish => 'Finish';

  @override
  String get whatsNew_earlier => 'Earlier versions';

  @override
  String get whatsNew_moreInChangelog =>
      'Older versions are in Settings › Changelog';

  @override
  String get whatsNew_signature => 'Built by Mohamed Ashraf';

  @override
  String get whatsNew_basedOn => 'Based on Expensy by Mina Android, GPL-3.0';

  @override
  String get whatsNew_tourStep1Title => 'Home bubbles';

  @override
  String get whatsNew_tourStep1Body =>
      'Each bubble is an account. Bigger means a bigger share of your total, and the percentage is on it. Tap one to open it.';

  @override
  String get whatsNew_tourStep2Title => 'Debts & Lending';

  @override
  String get whatsNew_tourStep2Body =>
      'One hub with tabs: All, Owed to me, I owe, Loans. Put people in folders like Family Home.';

  @override
  String get whatsNew_tourOpenDebts => 'Open Debts & Lending';

  @override
  String get whatsNew_tourStep3Title => 'Cards';

  @override
  String get whatsNew_tourStep3Body =>
      'Open a card to see statement and due dates, instalments by month, and Reconcile balance if a balance drifts.';

  @override
  String get whatsNew_tourOpenAccounts => 'Open Accounts';

  @override
  String get whatsNew_tourStep4Title => 'Filters';

  @override
  String get whatsNew_tourStep4Body =>
      'On Transactions, the filter button has account and debt chips with colour dots, Min and Max, and a separate Adjustments section.';

  @override
  String get whatsNew_tourOpenTransactions => 'Open Transactions';

  @override
  String get whatsNew_tourStep5Title => 'Come back any time';

  @override
  String get whatsNew_tourStep5Body =>
      'Settings > About > What\'s new reopens this card, and Settings > Changelog holds every version.';

  @override
  String whatsNew_stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String whatsNew_changes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get whatsNew_kindAdded => 'Added';

  @override
  String get whatsNew_kindChanged => 'Changed';

  @override
  String get whatsNew_kindFixed => 'Fixed';

  @override
  String get whatsNew_kindRemoved => 'Removed';

  @override
  String get lock_title => 'Qirsh is locked';

  @override
  String get lock_subtitle => 'Enter the four digits';

  @override
  String get lock_wrong => 'Wrong PIN';

  @override
  String get lock_setTitle => 'Choose a PIN';

  @override
  String get lock_setSubtitle =>
      'Four digits, asked for every time the app opens';

  @override
  String get lock_confirmTitle => 'Repeat the PIN';

  @override
  String get lock_confirmSubtitle => 'Type the same four digits again';

  @override
  String get lock_mismatch => 'The two do not match';

  @override
  String get settings_appLockChange => 'Change the PIN';

  @override
  String get settings_appLockRecovery =>
      'A PIN cannot be recovered. The lock is never written into a backup, so reinstalling and restoring a copy comes back open.';

  @override
  String get settings_textSizeSmall => 'Small';

  @override
  String get settings_textSizeNormal => 'Normal';

  @override
  String get settings_textSizeLarge => 'Large';

  @override
  String get settings_periodAsLeft => 'As you left it';

  @override
  String get settings_periodThisMonth => 'This month';

  @override
  String settings_periodLast30(String count) {
    return 'Last $count days';
  }

  @override
  String get settings_periodAll => 'All time';

  @override
  String get presets_title => 'Templates';

  @override
  String presets_count(String count) {
    return '$count templates';
  }

  @override
  String get presets_filterAll => 'All';

  @override
  String get presets_duplicate => 'Duplicate';

  @override
  String get presets_deleteTitle => 'Delete this template?';

  @override
  String presets_deleteBody(String title) {
    return '\"$title\" will be removed. You can undo this straight after.';
  }

  @override
  String get presets_emptyWhat =>
      'A template saves a transaction you make often, so it is one tap instead of a form.';

  @override
  String get presets_seeAll => 'See all';

  @override
  String get common_delete => 'Delete';

  @override
  String get presets_starterCoffee => 'Coffee';

  @override
  String get presets_starterTransport => 'Transport';

  @override
  String get presets_starterGroceries => 'Groceries';

  @override
  String get presets_starterInternet => 'Internet';

  @override
  String get presets_amountFixed => 'Fixed amount';

  @override
  String get presets_amountAsk => 'Ask each time';

  @override
  String get presets_note => 'Note (optional)';

  @override
  String get presets_saveAsTemplate => 'Save as template';

  @override
  String get bank_title => 'Bank messages';

  @override
  String get bank_settingsTitle => 'Bank messages';

  @override
  String get bank_settingsSubtitle =>
      'Read the messages the bank sends about your card, and review what the app understood';

  @override
  String get bank_introTitle => 'The app reads what the bank already sent you';

  @override
  String get bank_introBody =>
      'Each message from a sender you list below is kept exactly as it arrived, and read for its amount, its currency, whether it was a charge or a payment, the card\'s last four digits, the merchant and the date. Nothing is added to your accounts until you accept that message on the review screen.';

  @override
  String get bank_introLimit =>
      'The app sees only messages that reach this phone, and only from the senders you name here. A message that arrives while the phone is off, or one the bank never sent, cannot be read.';

  @override
  String get bank_permissionTitle => 'Reading the messages';

  @override
  String get bank_permissionOn =>
      'The app may read messages. It reads only the senders you list below.';

  @override
  String get bank_permissionOff =>
      'The app cannot read messages yet. Android will ask once; the app stores nothing until you allow it.';

  @override
  String get bank_permissionGranted => 'Allowed';

  @override
  String get bank_allow => 'Allow reading messages';

  @override
  String get bank_sendersTitle => 'Whose messages are the bank\'s';

  @override
  String get bank_sendersSub =>
      'Add the sender id the bank signs its messages with, such as CIB, or the number it writes from. Matching ignores spaces, dashes and the country code.';

  @override
  String get bank_senderHint => 'CIB, or a number';

  @override
  String get bank_addSender => 'Add sender';

  @override
  String get bank_noSenders =>
      'No sender added yet. The reader stays idle until you add one.';

  @override
  String get bank_scanNow => 'Read the messages now';

  @override
  String get bank_scanning => 'Reading…';

  @override
  String get bank_scanNothingNew => 'No new message from these senders.';

  @override
  String get bank_reviewTitle => 'Review';

  @override
  String get bank_reviewShowDecided => 'Show decided messages';

  @override
  String bank_reviewPending(int count) {
    return 'Waiting for your decision: $count';
  }

  @override
  String get bank_reviewNonePending => 'Nothing is waiting for a decision';

  @override
  String get bank_reviewRule =>
      'Accepting writes the entry the message describes. Rejecting writes nothing, and keeps the message out of the next scan.';

  @override
  String get bank_reviewEmpty =>
      'No message is waiting. Read the messages from the previous screen.';

  @override
  String get bank_reviewEmptyAll => 'No message has been read yet.';

  @override
  String bank_reviewWithCount(int count) {
    return 'Review the messages ($count)';
  }

  @override
  String get bank_reviewAll => 'Open the review screen';

  @override
  String get bank_accept => 'Accept';

  @override
  String get bank_reject => 'Reject';

  @override
  String get bank_stateAccepted => 'Accepted';

  @override
  String get bank_stateRejected => 'Rejected';

  @override
  String get bank_factAmount => 'Amount';

  @override
  String get bank_factCard => 'Card';

  @override
  String get bank_factMerchant => 'Merchant';

  @override
  String get bank_factDate => 'Date';

  @override
  String get bank_factMinimum => 'Minimum due';

  @override
  String get bank_factDue => 'Due date';

  @override
  String get bank_notUnderstood =>
      'Not enough was understood from this message to write an entry. It can still be accepted or rejected.';

  @override
  String get bank_kindCharge => 'A charge on the card';

  @override
  String get bank_kindPayment => 'A payment to the card';

  @override
  String get bank_kindStatement => 'A statement';

  @override
  String get bank_kindUnknown => 'An unrecognised message';

  @override
  String get bank_decidedRejected => 'Rejected. Nothing was written.';

  @override
  String get bank_decidedEntry => 'Accepted. The entry was added to the card.';

  @override
  String get bank_decidedAlready =>
      'Accepted. This amount is already recorded on that day, so nothing was added.';

  @override
  String get bank_decidedNeedsAccount =>
      'The card this message names is not in the app. Nothing was written.';

  @override
  String get bank_decidedNothing => 'Accepted. This message adds no entry.';

  @override
  String get bank_statementSourceBank => 'from the bank';

  @override
  String get bank_statementSourceTyped => 'typed';

  @override
  String get bank_statementSourceCalculated => 'calculated';

  @override
  String get bank_kindTransfer => 'A transfer between your accounts';

  @override
  String get bank_factFrom => 'From';

  @override
  String get bank_factTo => 'To';

  @override
  String get bank_factFee => 'Fee';

  @override
  String get bank_transferUnclear =>
      'This reads as a transfer, but one end is not an account in the app. Nothing is written until you choose the account.';

  @override
  String get bank_edit => 'Edit';

  @override
  String get bank_decidedTransfer =>
      'Accepted. The transfer was written, with its fee inside it.';

  @override
  String get bank_decidedNeedsDestination =>
      'Nothing was written: this reads as a transfer, so both accounts have to be chosen first.';

  @override
  String get bank_editTitle => 'Edit the entry';

  @override
  String get bank_editAmount => 'Amount';

  @override
  String get bank_editDescription => 'Description';

  @override
  String get bank_editAccount => 'Account';

  @override
  String get bank_editTransfer => 'This is a transfer';

  @override
  String get bank_editTransferSub =>
      'Money moving between two of your accounts, not a payment to someone else.';

  @override
  String get bank_editToAccount => 'To account';

  @override
  String get bank_editFee => 'Fee';

  @override
  String get bank_editFeeSub =>
      'Kept inside the transfer, never a row of its own.';

  @override
  String get bank_editCategory => 'Category';

  @override
  String get bank_editDate => 'Date';

  @override
  String get bank_editSave => 'Save';

  @override
  String get bank_editNotePending =>
      'The message stays in review with these values until you accept it.';

  @override
  String get bank_editNoteAccepted =>
      'Saving rewrites the entry this message wrote. The old entry goes to the trash, so it can be brought back.';

  @override
  String get bank_labSwitch => 'Bank message reader';

  @override
  String get bank_labSwitchSub =>
      'Read the bank\'s messages and review what the app understood before anything is written';

  @override
  String get bank_pairExact => 'One transfer, found by its two messages';

  @override
  String get bank_pairProbable => 'Probably one transfer, with a fee';

  @override
  String get bank_pairConfirm => 'This is one transfer';

  @override
  String get bank_decidedNeedsCategory =>
      'Nothing was written: this charge needs a category first.';

  @override
  String get bank_mapTitle => 'Which account each sender is about';

  @override
  String get bank_mapSub =>
      'Used when a message does not carry the card\'s last four digits. A message that still cannot be placed stays in review.';

  @override
  String get bank_mapNone => 'Not set';

  @override
  String get bank_gapTitle => 'The transfer gap';

  @override
  String get bank_gapSub =>
      'Money leaving one account and arriving in another, for the same amount, inside this gap, is one transfer.';

  @override
  String get bank_scanWindowTitle => 'How far back the first read goes';

  @override
  String get bank_scanWindowSub =>
      'A first read is a list you have to get through, so it does not start at the beginning of time.';

  @override
  String bank_months(String count) {
    return '$count months';
  }

  @override
  String bank_minutes(String count) {
    return '$count minutes';
  }

  @override
  String bank_hours(String count) {
    return '$count hours';
  }

  @override
  String get bank_clearTitle => 'Clear the messages I have decided about';

  @override
  String get bank_clearSub =>
      'Removes the messages already accepted or rejected. The entries they wrote stay.';

  @override
  String bank_cleared(String count) {
    return 'Removed $count message(s).';
  }

  @override
  String get bank_unitMonthOne => 'month';

  @override
  String get bank_unitMonthFew => 'months';

  @override
  String get bank_unitMonthMany => 'months';

  @override
  String get bank_unitHourOne => 'hour';

  @override
  String get bank_unitHourFew => 'hours';

  @override
  String get bank_unitHourMany => 'hours';

  @override
  String get bank_unitMinuteOne => 'minute';

  @override
  String get bank_unitMinuteFew => 'minutes';

  @override
  String get bank_unitMinuteMany => 'minutes';

  @override
  String get bank_unitMessageOne => 'message';

  @override
  String get bank_unitMessageFew => 'messages';

  @override
  String get bank_unitMessageMany => 'messages';

  @override
  String get bank_reviewPendingPrefix => 'Waiting for your decision:';

  @override
  String get bank_unitMonthTwo => 'months';

  @override
  String get bank_unitHourTwo => 'hours';

  @override
  String get bank_unitMinuteTwo => 'minutes';

  @override
  String get bank_unitMessageTwo => 'messages';

  @override
  String get bank_decidedStatementMessage =>
      'Accepted. Nothing was written: your statement comes by email, so the figure on the card is the one you type.';

  @override
  String get bank_statementByEmail =>
      'This is a statement. It arrives in your email, so the card\'s figure is the one you type - accepting writes nothing.';

  @override
  String get bank_statementEntryTitle => 'Statement balance';

  @override
  String get bank_statementEntryIntro =>
      'Your statement arrives in your email. Type the amount here with the statement it belongs to; the card page shows it while that statement is the open one, and goes back to its own calculation once the cycle moves on.';

  @override
  String get bank_statementEntryAmount => 'Statement amount';

  @override
  String get bank_statementEntryDate => 'Statement date';

  @override
  String get bank_statementEntrySave => 'Save';

  @override
  String get bank_statementEntryClear =>
      'Clear it, and use the calculated figure';

  @override
  String bank_statementEntryCalculated(String amount) {
    return 'The app\'s own figure right now: $amount';
  }

  @override
  String get bank_statementEditHint => 'Tap to type the statement amount';
}
