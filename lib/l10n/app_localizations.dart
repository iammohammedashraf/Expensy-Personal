import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh')
  ];

  /// No description provided for @home_cardBalancesCaption.
  ///
  /// In en, this message translates to:
  /// **'card balances'**
  String get home_cardBalancesCaption;

  /// No description provided for @home_liabilitiesCaption.
  ///
  /// In en, this message translates to:
  /// **'liabilities'**
  String get home_liabilitiesCaption;

  /// No description provided for @home_personalDebtsLoans.
  ///
  /// In en, this message translates to:
  /// **'Personal debts & loans'**
  String get home_personalDebtsLoans;

  /// No description provided for @creditCard_dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{days} day} other{{days} days}}'**
  String creditCard_dayCount(int count, String days);

  /// No description provided for @creditCard_overdueDays.
  ///
  /// In en, this message translates to:
  /// **'Overdue ({days})'**
  String creditCard_overdueDays(String days);

  /// No description provided for @accountDetail_addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get accountDetail_addExpense;

  /// No description provided for @accountDetail_addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get accountDetail_addIncome;

  /// No description provided for @home_netWithGoals.
  ///
  /// In en, this message translates to:
  /// **'Assets {assets} + goals {saved}'**
  String home_netWithGoals(String assets, String saved);

  /// No description provided for @home_netComposition.
  ///
  /// In en, this message translates to:
  /// **'Assets {assets} + goals {saved} − {debtLabel} {debts}'**
  String home_netComposition(
      String assets, String saved, String debtLabel, String debts);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Qirsh'**
  String get appTitle;

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settings_appearance;

  /// No description provided for @settings_theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settings_theme;

  /// No description provided for @settings_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settings_system;

  /// No description provided for @settings_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settings_light;

  /// No description provided for @settings_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settings_dark;

  /// No description provided for @settings_amoledTitle.
  ///
  /// In en, this message translates to:
  /// **'Pure Black (AMOLED)'**
  String get settings_amoledTitle;

  /// No description provided for @settings_amoledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Forces black backgrounds in dark mode'**
  String get settings_amoledSubtitle;

  /// Display setting: which numeral set every figure is written in
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get settings_digits;

  /// Subtitle of the digits setting, shown in every language including English
  ///
  /// In en, this message translates to:
  /// **'Arabic-Indic digits follow the app language. Turn this on to write 123 everywhere.'**
  String get settings_digitsSub;

  /// Digits setting: let the interface language pick the numeral set
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settings_digitsAuto;

  /// Digits setting: write Western digits in every language
  ///
  /// In en, this message translates to:
  /// **'123 Latin'**
  String get settings_digitsLatin;

  /// System default option in settings
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settings_systemDefault;

  /// Dynamic Color toggle title
  ///
  /// In en, this message translates to:
  /// **'Dynamic Color'**
  String get settings_dynamicColor;

  /// Dynamic Color toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Use system wallpaper colors'**
  String get settings_dynamicColorSubtitle;

  /// Accent Color title
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get settings_accentColor;

  /// Accent Color subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose a seed color for the app'**
  String get settings_accentColorSubtitle;

  /// No description provided for @settings_appFont.
  ///
  /// In en, this message translates to:
  /// **'App Font'**
  String get settings_appFont;

  /// No description provided for @settings_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settings_currency;

  /// No description provided for @settings_defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get settings_defaultCurrency;

  /// No description provided for @settings_preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settings_preferences;

  /// No description provided for @settings_weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week Starts On'**
  String get settings_weekStartsOn;

  /// No description provided for @settings_monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get settings_monday;

  /// No description provided for @settings_sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get settings_sunday;

  /// No description provided for @settings_hideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide Balance'**
  String get settings_hideBalance;

  /// No description provided for @settings_hideBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show ••••• instead of amounts'**
  String get settings_hideBalanceSubtitle;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settings_profile;

  /// No description provided for @settings_displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get settings_displayName;

  /// No description provided for @settings_notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settings_notSet;

  /// No description provided for @settings_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// No description provided for @settings_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settings_version;

  /// No description provided for @settings_privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settings_privacy;

  /// No description provided for @settings_privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All data stored locally — {percent}% offline'**
  String settings_privacySubtitle(String percent);

  /// No description provided for @settings_github.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get settings_github;

  /// No description provided for @settings_githubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get settings_githubSubtitle;

  /// No description provided for @settings_developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settings_developer;

  /// No description provided for @settings_developerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover more projects by Mina Android'**
  String get settings_developerSubtitle;

  /// No description provided for @settings_githubProfile.
  ///
  /// In en, this message translates to:
  /// **'GitHub Profile'**
  String get settings_githubProfile;

  /// No description provided for @settings_developerWebsite.
  ///
  /// In en, this message translates to:
  /// **'Developer Website'**
  String get settings_developerWebsite;

  /// No description provided for @settings_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settings_close;

  /// No description provided for @settings_yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settings_yourName;

  /// No description provided for @settings_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settings_cancel;

  /// No description provided for @settings_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settings_save;

  /// No description provided for @recurring_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses ({count})'**
  String recurring_expenses(Object count);

  /// No description provided for @recurring_incomeList.
  ///
  /// In en, this message translates to:
  /// **'Income ({count})'**
  String recurring_incomeList(Object count);

  /// No description provided for @recurring_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurring_monthly;

  /// No description provided for @recurring_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurring_weekly;

  /// No description provided for @recurring_noRecurringExpenses.
  ///
  /// In en, this message translates to:
  /// **'No recurring expenses'**
  String get recurring_noRecurringExpenses;

  /// No description provided for @recurring_noRecurringIncome.
  ///
  /// In en, this message translates to:
  /// **'No recurring income'**
  String get recurring_noRecurringIncome;

  /// No description provided for @recurring_addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get recurring_addExpense;

  /// No description provided for @recurring_addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get recurring_addIncome;

  /// No description provided for @recurring_tapPlusToAddOne.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get recurring_tapPlusToAddOne;

  /// No description provided for @recurring_nextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String recurring_nextDue(Object date);

  /// No description provided for @recurring_fromOngoing.
  ///
  /// In en, this message translates to:
  /// **'From {date} · Ongoing'**
  String recurring_fromOngoing(Object date);

  /// No description provided for @recurring_paidPayments.
  ///
  /// In en, this message translates to:
  /// **'{paid}/{total} paid'**
  String recurring_paidPayments(Object paid, Object total);

  /// No description provided for @recurring_totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String recurring_totalAmount(Object amount);

  /// No description provided for @recurring_overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue!'**
  String get recurring_overdue;

  /// No description provided for @recurring_dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get recurring_dueToday;

  /// No description provided for @recurring_dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days}d'**
  String recurring_dueInDays(Object days);

  /// No description provided for @recurring_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get recurring_edit;

  /// No description provided for @recurring_skipBtn.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recurring_skipBtn;

  /// No description provided for @recurring_nextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurring_nextDate(Object date);

  /// No description provided for @recurring_pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get recurring_pay;

  /// No description provided for @recurring_del.
  ///
  /// In en, this message translates to:
  /// **'Del'**
  String get recurring_del;

  /// No description provided for @recurring_historyCount.
  ///
  /// In en, this message translates to:
  /// **'History ({count})'**
  String recurring_historyCount(Object count);

  /// No description provided for @recurring_paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get recurring_paymentHistory;

  /// No description provided for @recurring_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable it in Settings → Apps → Qirsh → Notifications.'**
  String get recurring_notificationPermissionDenied;

  /// No description provided for @recurring_remindMeAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get recurring_remindMeAt;

  /// No description provided for @recurring_editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit Recurring'**
  String get recurring_editRecurring;

  /// No description provided for @recurring_addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add a Recurring Payment'**
  String get recurring_addRecurring;

  /// No description provided for @recurring_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recurring_name;

  /// No description provided for @recurring_amountPerPayment.
  ///
  /// In en, this message translates to:
  /// **'Amount per payment'**
  String get recurring_amountPerPayment;

  /// No description provided for @recurring_firstDate.
  ///
  /// In en, this message translates to:
  /// **'First: {date}'**
  String recurring_firstDate(Object date);

  /// No description provided for @recurring_lastDate.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String recurring_lastDate(Object date);

  /// No description provided for @recurring_noLastPaymentOngoing.
  ///
  /// In en, this message translates to:
  /// **'No last payment (ongoing)'**
  String get recurring_noLastPaymentOngoing;

  /// No description provided for @accountsOverview_title.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsOverview_title;

  /// No description provided for @accountsOverview_subtitle.
  ///
  /// In en, this message translates to:
  /// **'What you can spend, and what you set aside'**
  String get accountsOverview_subtitle;

  /// No description provided for @accountsOverview_owned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get accountsOverview_owned;

  /// No description provided for @accountsOverview_cardsNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Cards are not in this figure - they owe {amount}'**
  String accountsOverview_cardsNotCounted(String amount);

  /// No description provided for @accountsOverview_counted.
  ///
  /// In en, this message translates to:
  /// **'{counted} of {total} counted'**
  String accountsOverview_counted(String counted, String total);

  /// No description provided for @accountsOverview_spendableNow.
  ///
  /// In en, this message translates to:
  /// **'Spendable now'**
  String get accountsOverview_spendableNow;

  /// No description provided for @accountsOverview_setAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get accountsOverview_setAside;

  /// No description provided for @accountsOverview_leftOut.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get accountsOverview_leftOut;

  /// No description provided for @accountsOverview_notCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get accountsOverview_notCounted;

  /// No description provided for @accountsOverview_leftOutLine.
  ///
  /// In en, this message translates to:
  /// **'{name} left out · {amount}'**
  String accountsOverview_leftOutLine(String name, String amount);

  /// No description provided for @accountsOverview_leftOutMore.
  ///
  /// In en, this message translates to:
  /// **'{name} +{count} more left out · {amount}'**
  String accountsOverview_leftOutMore(String name, String count, String amount);

  /// No description provided for @accountsOverview_include.
  ///
  /// In en, this message translates to:
  /// **'Count this account again'**
  String get accountsOverview_include;

  /// No description provided for @accountsOverview_exclude.
  ///
  /// In en, this message translates to:
  /// **'Leave this account out of the total'**
  String get accountsOverview_exclude;

  /// No description provided for @accounts_setAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get accounts_setAside;

  /// No description provided for @accounts_setAsideHint.
  ///
  /// In en, this message translates to:
  /// **'Kept apart from what you can spend now, still yours'**
  String get accounts_setAsideHint;

  /// No description provided for @accounts_refreshExchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Refresh exchange rates'**
  String get accounts_refreshExchangeRates;

  /// No description provided for @accounts_noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get accounts_noAccounts;

  /// No description provided for @accounts_tapPlusToAddYourFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first account'**
  String get accounts_tapPlusToAddYourFirst;

  /// No description provided for @accounts_fetchingExchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Fetching exchange rates…'**
  String get accounts_fetchingExchangeRates;

  /// No description provided for @accounts_exchangeRatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates unavailable (offline). Balances shown in native currency.'**
  String get accounts_exchangeRatesUnavailable;

  /// No description provided for @accounts_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get accounts_unknown;

  /// No description provided for @accounts_ratesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates updated {timeStr} · Tap ↺ to refresh'**
  String accounts_ratesUpdated(Object timeStr);

  /// No description provided for @accounts_goldCaps.
  ///
  /// In en, this message translates to:
  /// **'GOLD'**
  String get accounts_goldCaps;

  /// No description provided for @accounts_balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accounts_balance;

  /// No description provided for @accounts_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get accounts_income;

  /// No description provided for @accounts_movedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Moved this month'**
  String get accounts_movedThisMonth;

  /// No description provided for @accounts_noMovementThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing moved in this account this month'**
  String get accounts_noMovementThisMonth;

  /// No description provided for @accounts_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get accounts_expense;

  /// No description provided for @accounts_txs.
  ///
  /// In en, this message translates to:
  /// **'Txs'**
  String get accounts_txs;

  /// No description provided for @accounts_value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get accounts_value;

  /// No description provided for @accounts_karat.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get accounts_karat;

  /// No description provided for @accounts_pure.
  ///
  /// In en, this message translates to:
  /// **'{percentage} pure'**
  String accounts_pure(Object percentage);

  /// No description provided for @accounts_weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get accounts_weightLabel;

  /// No description provided for @accounts_perGram.
  ///
  /// In en, this message translates to:
  /// **'Per gram'**
  String get accounts_perGram;

  /// No description provided for @accounts_bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accounts_bank;

  /// No description provided for @accounts_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accounts_cash;

  /// No description provided for @accounts_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accounts_savings;

  /// No description provided for @accounts_paylater.
  ///
  /// In en, this message translates to:
  /// **'Paylater card'**
  String get accounts_paylater;

  /// The card kind in the card form: the plain word, not 'Credit Card'.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get card_kindCredit;

  /// The card kind in the card form: the plain word, not 'Debit Card'.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get card_kindDebit;

  /// The card kind in the card form: the plain word.
  ///
  /// In en, this message translates to:
  /// **'Prepaid'**
  String get card_kindPrepaid;

  /// The card kind in the card form, named as the thing a Valu card is: paying in instalments.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get card_kindPaylater;

  /// No description provided for @accounts_walletPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Wallet phone number (optional)'**
  String get accounts_walletPhoneOptional;

  /// No description provided for @accounts_savingsTargetOptional.
  ///
  /// In en, this message translates to:
  /// **'Savings target (optional)'**
  String get accounts_savingsTargetOptional;

  /// No description provided for @accounts_savingsYieldOptional.
  ///
  /// In en, this message translates to:
  /// **'Annual yield (optional)'**
  String get accounts_savingsYieldOptional;

  /// No description provided for @accounts_savingsLockUntilOptional.
  ///
  /// In en, this message translates to:
  /// **'Locked until (optional)'**
  String get accounts_savingsLockUntilOptional;

  /// No description provided for @accounts_savingsLockedUntil.
  ///
  /// In en, this message translates to:
  /// **'Locked until {date}'**
  String accounts_savingsLockedUntil(String date);

  /// No description provided for @accounts_currentlyOwedOptional.
  ///
  /// In en, this message translates to:
  /// **'Currently owed (optional)'**
  String get accounts_currentlyOwedOptional;

  /// No description provided for @accounts_creditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get accounts_creditCard;

  /// No description provided for @accounts_eWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get accounts_eWallet;

  /// No description provided for @accounts_gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get accounts_gold;

  /// No description provided for @accounts_editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get accounts_editAccount;

  /// No description provided for @accounts_addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add New Account'**
  String get accounts_addAccount;

  /// No description provided for @accounts_accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accounts_accountName;

  /// No description provided for @accounts_weightInGrams.
  ///
  /// In en, this message translates to:
  /// **'Weight in grams'**
  String get accounts_weightInGrams;

  /// No description provided for @accounts_initialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get accounts_initialBalance;

  /// No description provided for @accounts_wontCountTowardYourHome.
  ///
  /// In en, this message translates to:
  /// **'Won\'t count toward your home screen total'**
  String get accounts_wontCountTowardYourHome;

  /// No description provided for @accounts_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get accounts_saveChanges;

  /// No description provided for @accounts_addAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accounts_addAccountBtn;

  /// No description provided for @accounts_fetchingGoldPrice.
  ///
  /// In en, this message translates to:
  /// **'Fetching gold price…'**
  String get accounts_fetchingGoldPrice;

  /// No description provided for @accounts_goldPriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gold price unavailable — check your connection'**
  String get accounts_goldPriceUnavailable;

  /// No description provided for @lended_person_owesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String lended_person_owesYou(Object name);

  /// No description provided for @lended_person_youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String lended_person_youOwe(Object name);

  /// No description provided for @lended_person_allSettledUp.
  ///
  /// In en, this message translates to:
  /// **'All settled up'**
  String get lended_person_allSettledUp;

  /// No description provided for @lended_person_noRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get lended_person_noRecordsYet;

  /// No description provided for @lended_person_tapPlusToLog.
  ///
  /// In en, this message translates to:
  /// **'Tap + to log money lent or borrowed'**
  String get lended_person_tapPlusToLog;

  /// No description provided for @lended_person_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get lended_person_name;

  /// No description provided for @lended_person_folderOptional.
  ///
  /// In en, this message translates to:
  /// **'Folder (optional, e.g. Family Home)'**
  String get lended_person_folderOptional;

  /// No description provided for @lended_person_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get lended_person_notesOptional;

  /// No description provided for @lended_person_lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get lended_person_lent;

  /// No description provided for @lended_person_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get lended_person_borrowed;

  /// No description provided for @lended_person_overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue!'**
  String get lended_person_overdue;

  /// No description provided for @lended_person_due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String lended_person_due(Object date);

  /// No description provided for @lended_person_reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String lended_person_reminderAt(Object time);

  /// No description provided for @lended_person_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable it in Settings → Apps → Qirsh → Notifications.'**
  String get lended_person_notificationPermissionDenied;

  /// No description provided for @lended_person_remindMeAtPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get lended_person_remindMeAtPrompt;

  /// No description provided for @lended_person_editRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit Record'**
  String get lended_person_editRecord;

  /// No description provided for @lended_person_addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get lended_person_addRecord;

  /// No description provided for @lended_person_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get lended_person_amount;

  /// No description provided for @lended_person_dueColon.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String lended_person_dueColon(Object date);

  /// No description provided for @lended_person_dateColon.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String lended_person_dateColon(Object date);

  /// No description provided for @lended_settle_title.
  ///
  /// In en, this message translates to:
  /// **'Settle in full?'**
  String get lended_settle_title;

  /// No description provided for @lended_settle_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String lended_settle_remaining(Object amount);

  /// No description provided for @lended_settle_impact.
  ///
  /// In en, this message translates to:
  /// **'{account}: {before} → {after}'**
  String lended_settle_impact(Object account, Object before, Object after);

  /// No description provided for @lended_settle_impactNone.
  ///
  /// In en, this message translates to:
  /// **'No account is linked, so no balance will change.'**
  String get lended_settle_impactNone;

  /// No description provided for @lended_settle_status.
  ///
  /// In en, this message translates to:
  /// **'The record will be marked as settled.'**
  String get lended_settle_status;

  /// No description provided for @lended_settle_full.
  ///
  /// In en, this message translates to:
  /// **'Settle in full'**
  String get lended_settle_full;

  /// No description provided for @lended_settle_partial.
  ///
  /// In en, this message translates to:
  /// **'Partial payment'**
  String get lended_settle_partial;

  /// No description provided for @lended_person_noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get lended_person_noDueDate;

  /// No description provided for @lended_person_setDueFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a due date first'**
  String get lended_person_setDueFirst;

  /// No description provided for @lended_person_notifiedOnDue.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get lended_person_notifiedOnDue;

  /// No description provided for @lended_person_getNotifiedWhenDue.
  ///
  /// In en, this message translates to:
  /// **'Get notified when this is due'**
  String get lended_person_getNotifiedWhenDue;

  /// No description provided for @lended_person_thatTimePassed.
  ///
  /// In en, this message translates to:
  /// **'That time today has already passed — you\'ll be notified shortly instead.'**
  String get lended_person_thatTimePassed;

  /// No description provided for @lended_person_notificationFiresOn.
  ///
  /// In en, this message translates to:
  /// **'Notification fires on {date} at {time}.'**
  String lended_person_notificationFiresOn(Object date, Object time);

  /// No description provided for @lended_person_saveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_person_saveChangesBtn;

  /// No description provided for @lended_person_addRecordBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get lended_person_addRecordBtn;

  /// No description provided for @transactions_searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions...'**
  String get transactions_searchTransactions;

  /// No description provided for @transactions_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transactions_all;

  /// No description provided for @transactions_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactions_income;

  /// No description provided for @transactions_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get transactions_expenses;

  /// No description provided for @transactions_lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get transactions_lent;

  /// No description provided for @transactions_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get transactions_borrowed;

  /// No description provided for @transactions_noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get transactions_noTransactions;

  /// No description provided for @transactions_tapPlusToAddOne.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get transactions_tapPlusToAddOne;

  /// No description provided for @transactions_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get transactions_today;

  /// The word before a day header's figure in the transactions list: it is what came in minus what went out, not the account movement.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get transactions_dayNet;

  /// No description provided for @transactions_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get transactions_yesterday;

  /// No description provided for @transactions_lentTo.
  ///
  /// In en, this message translates to:
  /// **'Lent to {name}'**
  String transactions_lentTo(Object name);

  /// No description provided for @transactions_borrowedFrom.
  ///
  /// In en, this message translates to:
  /// **'Borrowed from {name}'**
  String transactions_borrowedFrom(Object name);

  /// No description provided for @transactions_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get transactions_unknown;

  /// No description provided for @transactions_due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String transactions_due(Object date);

  /// No description provided for @transactions_unsettled.
  ///
  /// In en, this message translates to:
  /// **'Unsettled'**
  String get transactions_unsettled;

  /// No description provided for @onboarding_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: the file may be corrupted or not a Qirsh backup.'**
  String get onboarding_restoreFailed;

  /// No description provided for @onboarding_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_continue;

  /// No description provided for @onboarding_getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboarding_getStarted;

  /// No description provided for @onboarding_yourPersonalTracker.
  ///
  /// In en, this message translates to:
  /// **'Your personal, {percent}% offline finance tracker.\nAlready have a backup from another device or a previous install?'**
  String onboarding_yourPersonalTracker(String percent);

  /// No description provided for @onboarding_restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get onboarding_restoring;

  /// No description provided for @onboarding_chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Backup File'**
  String get onboarding_chooseBackupFile;

  /// No description provided for @onboarding_letsGetYouSetUp.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you set up'**
  String get onboarding_letsGetYouSetUp;

  /// No description provided for @onboarding_yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboarding_yourName;

  /// No description provided for @onboarding_accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get onboarding_accountName;

  /// No description provided for @onboarding_bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get onboarding_bank;

  /// No description provided for @onboarding_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get onboarding_cash;

  /// No description provided for @onboarding_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get onboarding_savings;

  /// No description provided for @onboarding_credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get onboarding_credit;

  /// No description provided for @onboarding_wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get onboarding_wallet;

  /// No description provided for @onboarding_startingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting Balance'**
  String get onboarding_startingBalance;

  /// No description provided for @categories_moveRowsTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One entry is filed here. Where should it go?} other{{count} entries are filed here. Where should they go?}}'**
  String categories_moveRowsTo(num count);

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_move.
  ///
  /// In en, this message translates to:
  /// **'Move and delete'**
  String get common_move;

  /// No description provided for @categories_systemCannotDelete.
  ///
  /// In en, this message translates to:
  /// **'This is one of the app’s own categories and cannot be deleted'**
  String get categories_systemCannotDelete;

  /// No description provided for @picker_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get picker_next;

  /// No description provided for @backup_integrityTitle.
  ///
  /// In en, this message translates to:
  /// **'Data integrity'**
  String get backup_integrityTitle;

  /// No description provided for @backup_integritySub.
  ///
  /// In en, this message translates to:
  /// **'Check for records that point at something that no longer exists'**
  String get backup_integritySub;

  /// No description provided for @backup_integrityClean.
  ///
  /// In en, this message translates to:
  /// **'Nothing points at a record that is missing.'**
  String get backup_integrityClean;

  /// No description provided for @backup_integrityFound.
  ///
  /// In en, this message translates to:
  /// **'{count} links point at a record that is missing'**
  String backup_integrityFound(Object count);

  /// No description provided for @backup_replaceDataWarning.
  ///
  /// In en, this message translates to:
  /// **'This will replace ALL your current data with the backup.\nThis cannot be undone.'**
  String get backup_replaceDataWarning;

  /// No description provided for @backup_whatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get backup_whatsIncluded;

  /// No description provided for @backup_backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Every backup includes all of your data — accounts, transactions, recurring payments and their pay/skip history, budgets, wishlist items, lent & borrowed people and records, assets, categories, and app settings.'**
  String get backup_backupDescription;

  /// No description provided for @backup_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get backup_saving;

  /// No description provided for @backup_saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save Backup'**
  String get backup_saveBackup;

  /// No description provided for @backup_restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get backup_restoring;

  /// No description provided for @backup_restoreBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get backup_restoreBackupBtn;

  /// No description provided for @backup_restoreWarningText.
  ///
  /// In en, this message translates to:
  /// **'Compatible with backups from any app version. Missing fields are filled with safe defaults.'**
  String get backup_restoreWarningText;

  /// No description provided for @backup_included.
  ///
  /// In en, this message translates to:
  /// **'included'**
  String get backup_included;

  /// No description provided for @backup_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get backup_accounts;

  /// No description provided for @backup_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get backup_transactions;

  /// No description provided for @backup_recurringPayments.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments'**
  String get backup_recurringPayments;

  /// No description provided for @backup_recurringHistory.
  ///
  /// In en, this message translates to:
  /// **'Recurring History'**
  String get backup_recurringHistory;

  /// No description provided for @backup_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get backup_budgets;

  /// No description provided for @backup_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get backup_wishlist;

  /// No description provided for @backup_lentPeople.
  ///
  /// In en, this message translates to:
  /// **'Lent/Borrowed — People'**
  String get backup_lentPeople;

  /// No description provided for @backup_lentRecords.
  ///
  /// In en, this message translates to:
  /// **'Lent/Borrowed — Records'**
  String get backup_lentRecords;

  /// No description provided for @backup_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get backup_assets;

  /// No description provided for @backup_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get backup_categories;

  /// No description provided for @backup_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get backup_settings;

  /// No description provided for @backup_backupSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully:\n{savedPath}'**
  String backup_backupSavedSuccessfully(Object savedPath);

  /// No description provided for @backup_backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backup_backupFailed(Object error);

  /// No description provided for @backup_upgradedFrom.
  ///
  /// In en, this message translates to:
  /// **' (upgraded from v{originalVersion} → v{schemaVersion})'**
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion);

  /// No description provided for @backup_dataRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully!{vLabel}'**
  String backup_dataRestoredSuccessfully(Object vLabel);

  /// No description provided for @backup_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String backup_restoreFailed(Object error);

  /// No description provided for @backup_restoreFailedCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: the file may be corrupted or not a Qirsh backup.'**
  String get backup_restoreFailedCorrupted;

  /// No description provided for @budget_noBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get budget_noBudgetsYet;

  /// No description provided for @budget_tapToAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Tap + to set a spending limit per category'**
  String get budget_tapToAddBudget;

  /// No description provided for @budget_budgeted.
  ///
  /// In en, this message translates to:
  /// **'Budgeted'**
  String get budget_budgeted;

  /// No description provided for @budget_budgetedPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Budgeted per month'**
  String get budget_budgetedPerMonth;

  /// No description provided for @budget_leftToSpend.
  ///
  /// In en, this message translates to:
  /// **'Left to Spend'**
  String get budget_leftToSpend;

  /// No description provided for @budget_spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budget_spent;

  /// No description provided for @budget_spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get budget_spentThisMonth;

  /// No description provided for @budget_overLimit.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get budget_overLimit;

  /// No description provided for @budget_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get budget_unknown;

  /// No description provided for @budget_weeklyLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budget_weeklyLabel;

  /// No description provided for @budget_monthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budget_monthlyLabel;

  /// No description provided for @budget_overAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budget_overAmount(Object amount);

  /// No description provided for @budget_leftAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budget_leftAmount(Object amount);

  /// No description provided for @budget_percentUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent} used'**
  String budget_percentUsed(Object percent);

  /// No description provided for @budget_editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get budget_editBudget;

  /// No description provided for @budget_setBudget.
  ///
  /// In en, this message translates to:
  /// **'Add New Budget'**
  String get budget_setBudget;

  /// No description provided for @budget_budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budget amount'**
  String get budget_budgetAmount;

  /// No description provided for @budget_previewFor.
  ///
  /// In en, this message translates to:
  /// **'Preview for \"{catName}\"'**
  String budget_previewFor(Object catName);

  /// No description provided for @budget_spentAmount.
  ///
  /// In en, this message translates to:
  /// **'Spent: {amount}'**
  String budget_spentAmount(Object amount);

  /// No description provided for @budget_ofAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String budget_ofAmount(Object amount);

  /// No description provided for @budget_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get budget_saveChanges;

  /// No description provided for @budget_budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget_budget;

  /// No description provided for @budget_rollover.
  ///
  /// In en, this message translates to:
  /// **'Rollover (Envelope)'**
  String get budget_rollover;

  /// No description provided for @budget_rolloverDesc.
  ///
  /// In en, this message translates to:
  /// **'Carry forward unused surplus or deficits to the next period'**
  String get budget_rolloverDesc;

  /// No description provided for @budget_rolloverBadge.
  ///
  /// In en, this message translates to:
  /// **'Rollover'**
  String get budget_rolloverBadge;

  /// No description provided for @budget_base.
  ///
  /// In en, this message translates to:
  /// **'Base: {amount}'**
  String budget_base(Object amount);

  /// No description provided for @budget_rolloverFrom.
  ///
  /// In en, this message translates to:
  /// **'Rollover ({period}): {amount}'**
  String budget_rolloverFrom(Object period, Object amount);

  /// No description provided for @budget_totalAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total Available: {amount}'**
  String budget_totalAvailable(Object amount);

  /// No description provided for @budget_lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get budget_lastWeek;

  /// No description provided for @pacing_dailyBudget.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get pacing_dailyBudget;

  /// No description provided for @pacing_safeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend: {amount}/day ({days} left)'**
  String pacing_safeToSpend(Object amount, Object days);

  /// No description provided for @pacing_caution.
  ///
  /// In en, this message translates to:
  /// **'Pacing fast — limit to {amount}/day'**
  String pacing_caution(Object amount);

  /// No description provided for @pacing_overPaced.
  ///
  /// In en, this message translates to:
  /// **'Pace Alert — slow down to stay in budget'**
  String get pacing_overPaced;

  /// No description provided for @pacing_budgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'Budget reached — no daily allowance left'**
  String get pacing_budgetExhausted;

  /// No description provided for @netWorth_gam3yaCommitment.
  ///
  /// In en, this message translates to:
  /// **'Committed to circles'**
  String get netWorth_gam3yaCommitment;

  /// No description provided for @goals_noPlan.
  ///
  /// In en, this message translates to:
  /// **'No date and no monthly target, so the forecast cannot plan for it'**
  String get goals_noPlan;

  /// No description provided for @pacing_afterCommitted.
  ///
  /// In en, this message translates to:
  /// **'after {amount} due by {date}'**
  String pacing_afterCommitted(Object amount, Object date);

  /// No description provided for @pacing_onTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get pacing_onTrack;

  /// No description provided for @pacing_fast.
  ///
  /// In en, this message translates to:
  /// **'Pacing fast'**
  String get pacing_fast;

  /// No description provided for @pacing_alert.
  ///
  /// In en, this message translates to:
  /// **'Pace alert'**
  String get pacing_alert;

  /// No description provided for @pacing_daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String pacing_daysLeft(Object days);

  /// No description provided for @pacing_setBudgetPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap to set budget limits →'**
  String get pacing_setBudgetPrompt;

  /// No description provided for @pacing_dailyAvgPace.
  ///
  /// In en, this message translates to:
  /// **'Daily Pace'**
  String get pacing_dailyAvgPace;

  /// No description provided for @pacing_perDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String pacing_perDay(Object amount);

  /// No description provided for @calendar_title.
  ///
  /// In en, this message translates to:
  /// **'Financial Calendar'**
  String get calendar_title;

  /// No description provided for @calendar_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily spending heatmap & due dates'**
  String get calendar_subtitle;

  /// No description provided for @calendar_zeroSpendDays.
  ///
  /// In en, this message translates to:
  /// **'{count} Zero-Spend Days'**
  String calendar_zeroSpendDays(Object count);

  /// No description provided for @calendar_zeroSpendDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Zero-Spend Day!'**
  String get calendar_zeroSpendDayTitle;

  /// No description provided for @calendar_zeroSpendDayDesc.
  ///
  /// In en, this message translates to:
  /// **'Great job maintaining financial discipline with no expenses today.'**
  String get calendar_zeroSpendDayDesc;

  /// No description provided for @calendar_billsDue.
  ///
  /// In en, this message translates to:
  /// **'Bills & Subscriptions Due'**
  String get calendar_billsDue;

  /// No description provided for @calendar_loansDue.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments Due'**
  String get calendar_loansDue;

  /// No description provided for @calendar_forwardBills.
  ///
  /// In en, this message translates to:
  /// **'Bills & subscriptions'**
  String get calendar_forwardBills;

  /// No description provided for @calendar_forwardLoans.
  ///
  /// In en, this message translates to:
  /// **'Loan payments'**
  String get calendar_forwardLoans;

  /// Card statements due in the next 30 days, on the calendar.
  ///
  /// In en, this message translates to:
  /// **'Card statements'**
  String get calendar_forwardCards;

  /// No description provided for @calendar_lendedDue.
  ///
  /// In en, this message translates to:
  /// **'Expected Repayments'**
  String get calendar_lendedDue;

  /// No description provided for @calendar_dayTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions ({count})'**
  String calendar_dayTransactions(Object count);

  /// No description provided for @calendar_noActivity.
  ///
  /// In en, this message translates to:
  /// **'No transactions or obligations on this date'**
  String get calendar_noActivity;

  /// No description provided for @calendar_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendar_today;

  /// No description provided for @calendar_averageDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily avg: {amount}'**
  String calendar_averageDaily(Object amount);

  /// No description provided for @wrapped_title.
  ///
  /// In en, this message translates to:
  /// **'Qirsh Wrapped'**
  String get wrapped_title;

  /// No description provided for @wrapped_bannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month} Wrapped is ready!'**
  String wrapped_bannerTitle(Object month);

  /// No description provided for @wrapped_bannerSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to explore your monthly financial story'**
  String get wrapped_bannerSub;

  /// No description provided for @wrapped_theBigPicture.
  ///
  /// In en, this message translates to:
  /// **'The Big Picture'**
  String get wrapped_theBigPicture;

  /// No description provided for @wrapped_howMoneyMoved.
  ///
  /// In en, this message translates to:
  /// **'Here is how your money moved in {month}'**
  String wrapped_howMoneyMoved(Object month);

  /// No description provided for @wrapped_totalInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get wrapped_totalInflow;

  /// No description provided for @wrapped_totalOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get wrapped_totalOutflow;

  /// No description provided for @wrapped_netSavings.
  ///
  /// In en, this message translates to:
  /// **'Net Saved'**
  String get wrapped_netSavings;

  /// No description provided for @wrapped_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate: {rate}'**
  String wrapped_savingsRate(Object rate);

  /// No description provided for @wrapped_topCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Where Did It Go?'**
  String get wrapped_topCategoryTitle;

  /// No description provided for @wrapped_topCategorySub.
  ///
  /// In en, this message translates to:
  /// **'Your top spending category was {category}'**
  String wrapped_topCategorySub(Object category);

  /// No description provided for @wrapped_topCategoryShare.
  ///
  /// In en, this message translates to:
  /// **'{percent} of your total spending'**
  String wrapped_topCategoryShare(Object percent);

  /// No description provided for @wrapped_biggestSplurgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Biggest Splurge'**
  String get wrapped_biggestSplurgeTitle;

  /// No description provided for @wrapped_biggestSplurgeSub.
  ///
  /// In en, this message translates to:
  /// **'Your single largest expense of the month'**
  String get wrapped_biggestSplurgeSub;

  /// No description provided for @wrapped_noSplurge.
  ///
  /// In en, this message translates to:
  /// **'No splurges! You had zero expenses this month.'**
  String get wrapped_noSplurge;

  /// No description provided for @wrapped_heroHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero Habit'**
  String get wrapped_heroHabitTitle;

  /// No description provided for @wrapped_zeroSpendAchieved.
  ///
  /// In en, this message translates to:
  /// **'{count} Zero-Spend Days'**
  String wrapped_zeroSpendAchieved(Object count);

  /// No description provided for @wrapped_heroHabitDesc.
  ///
  /// In en, this message translates to:
  /// **'You achieved {count} days with zero expenses. Outstanding financial discipline!'**
  String wrapped_heroHabitDesc(Object count);

  /// No description provided for @wrapped_receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Statement'**
  String get wrapped_receiptTitle;

  /// No description provided for @wrapped_obscureToggle.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts for sharing'**
  String get wrapped_obscureToggle;

  /// No description provided for @wrapped_showToggle.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get wrapped_showToggle;

  /// No description provided for @wrapped_replay.
  ///
  /// In en, this message translates to:
  /// **'Replay Story'**
  String get wrapped_replay;

  /// No description provided for @insights_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get insights_other;

  /// No description provided for @insights_noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get insights_noDataYet;

  /// No description provided for @compare_nothingToCompare.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare'**
  String get compare_nothingToCompare;

  /// No description provided for @insights_addSomeTransactions.
  ///
  /// In en, this message translates to:
  /// **'Add some transactions to see insights'**
  String get insights_addSomeTransactions;

  /// No description provided for @insights_thisMonthVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month vs Last Month'**
  String get insights_thisMonthVsLastMonth;

  /// No description provided for @insights_dailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average'**
  String get insights_dailyAverage;

  /// No description provided for @insights_perDayBasedOn.
  ///
  /// In en, this message translates to:
  /// **'per day · based on {days} days in this period'**
  String insights_perDayBasedOn(Object days);

  /// No description provided for @insights_incomeVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expenses'**
  String get insights_incomeVsExpenses;

  /// No description provided for @insights_incomeAmount.
  ///
  /// In en, this message translates to:
  /// **'Income {amount}'**
  String insights_incomeAmount(Object amount);

  /// No description provided for @insights_expensesAmount.
  ///
  /// In en, this message translates to:
  /// **'Expenses {amount}'**
  String insights_expensesAmount(Object amount);

  /// No description provided for @insights_percentSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent} saved this month'**
  String insights_percentSaved(Object percent);

  /// No description provided for @insights_topSpendingCategories.
  ///
  /// In en, this message translates to:
  /// **'Top Spending Categories'**
  String get insights_topSpendingCategories;

  /// No description provided for @insights_percentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent} of total'**
  String insights_percentOfTotal(Object percent);

  /// No description provided for @insights_biggestExpenseThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Biggest Expense in Period'**
  String get insights_biggestExpenseThisMonth;

  /// No description provided for @insights_categoryTrends.
  ///
  /// In en, this message translates to:
  /// **'Category Trends (vs Last Month)'**
  String get insights_categoryTrends;

  /// No description provided for @insights_12MonthTrend.
  ///
  /// In en, this message translates to:
  /// **'12-Month Trend'**
  String get insights_12MonthTrend;

  /// No description provided for @insights_incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get insights_incomeLabel;

  /// No description provided for @insights_expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get insights_expensesLabel;

  /// No description provided for @categories_expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categories_expenseLabel;

  /// No description provided for @categories_incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categories_incomeLabel;

  /// No description provided for @categories_editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categories_editCategory;

  /// No description provided for @categories_addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get categories_addCategory;

  /// No description provided for @categories_nameArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic name (optional)'**
  String get categories_nameArabic;

  /// No description provided for @categories_nameArabicHint.
  ///
  /// In en, this message translates to:
  /// **'Shown when the app is in Arabic'**
  String get categories_nameArabicHint;

  /// No description provided for @categories_categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categories_categoryName;

  /// No description provided for @categories_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get categories_saveChanges;

  /// No description provided for @statistics_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get statistics_other;

  /// No description provided for @statistics_allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get statistics_allAccounts;

  /// No description provided for @statistics_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get statistics_income;

  /// No description provided for @statistics_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statistics_expenses;

  /// No description provided for @statistics_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get statistics_expense;

  /// No description provided for @statistics_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get statistics_net;

  /// No description provided for @statistics_6MonthOverviewAccount.
  ///
  /// In en, this message translates to:
  /// **'6-Month Overview · {accountName}'**
  String statistics_6MonthOverviewAccount(Object accountName);

  /// No description provided for @statistics_6MonthOverview.
  ///
  /// In en, this message translates to:
  /// **'6-Month Overview'**
  String get statistics_6MonthOverview;

  /// No description provided for @statistics_percentOfBudget.
  ///
  /// In en, this message translates to:
  /// **'{percent} of budget'**
  String statistics_percentOfBudget(Object percent);

  /// No description provided for @add_transaction_editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get add_transaction_editTransaction;

  /// No description provided for @add_transaction_addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Enter Transaction'**
  String get add_transaction_addTransaction;

  /// No description provided for @add_transaction_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get add_transaction_amount;

  /// No description provided for @add_transaction_conversionPreview.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} will be deducted from {accountName}'**
  String add_transaction_conversionPreview(Object accountName, Object amount);

  /// No description provided for @add_transaction_accountFallback.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get add_transaction_accountFallback;

  /// No description provided for @add_transaction_descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get add_transaction_descriptionOptional;

  /// No description provided for @add_transaction_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get add_transaction_noteOptional;

  /// No description provided for @add_transaction_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get add_transaction_saveChanges;

  /// No description provided for @more_statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get more_statistics;

  /// No description provided for @more_statisticsSub.
  ///
  /// In en, this message translates to:
  /// **'Charts & monthly summary'**
  String get more_statisticsSub;

  /// No description provided for @more_insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get more_insights;

  /// No description provided for @more_insightsSub.
  ///
  /// In en, this message translates to:
  /// **'Trends, averages & category analysis'**
  String get more_insightsSub;

  /// No description provided for @more_currencyConverter.
  ///
  /// In en, this message translates to:
  /// **'Currency Converter'**
  String get more_currencyConverter;

  /// No description provided for @more_currencyConverterSub.
  ///
  /// In en, this message translates to:
  /// **'Convert between currencies instantly'**
  String get more_currencyConverterSub;

  /// No description provided for @more_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get more_wishlist;

  /// No description provided for @more_wishlistSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String more_wishlistSub(num count);

  /// No description provided for @more_lentMoney.
  ///
  /// In en, this message translates to:
  /// **'Lent Money'**
  String get more_lentMoney;

  /// No description provided for @more_lentMoneySub.
  ///
  /// In en, this message translates to:
  /// **'{count} outstanding'**
  String more_lentMoneySub(Object count);

  /// No description provided for @more_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get more_assets;

  /// No description provided for @more_assetsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String more_assetsSub(num count);

  /// No description provided for @more_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get more_categories;

  /// No description provided for @more_categoriesSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{countText} categories}}'**
  String more_categoriesSub(int count, String countText);

  /// No description provided for @more_hubDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get more_hubDebts;

  /// No description provided for @more_hubInstalments.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get more_hubInstalments;

  /// No description provided for @more_exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get more_exportTransactions;

  /// No description provided for @more_exportTransactionsSub.
  ///
  /// In en, this message translates to:
  /// **'Save as Excel (.xlsx)'**
  String get more_exportTransactionsSub;

  /// No description provided for @more_backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get more_backupRestore;

  /// No description provided for @more_backupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Save or load your data'**
  String get more_backupRestoreSub;

  /// No description provided for @more_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get more_settings;

  /// No description provided for @more_settingsSub.
  ///
  /// In en, this message translates to:
  /// **'Theme, currency & preferences'**
  String get more_settingsSub;

  /// No description provided for @more_sectionTools.
  ///
  /// In en, this message translates to:
  /// **'Financial Tools'**
  String get more_sectionTools;

  /// No description provided for @more_sectionAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics & Insights'**
  String get more_sectionAnalytics;

  /// No description provided for @more_sectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences & Data'**
  String get more_sectionPreferences;

  /// No description provided for @home_greeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name} 👋'**
  String home_greeting(Object name);

  /// No description provided for @home_there.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get home_there;

  /// No description provided for @home_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get home_income;

  /// No description provided for @home_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get home_expenses;

  /// No description provided for @home_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get home_net;

  /// No description provided for @wishlist_noItems.
  ///
  /// In en, this message translates to:
  /// **'No wishlist items'**
  String get wishlist_noItems;

  /// No description provided for @wishlist_noItemsSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add items you\'re saving for'**
  String get wishlist_noItemsSub;

  /// No description provided for @wishlist_editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get wishlist_editItem;

  /// No description provided for @wishlist_addWishlistItem.
  ///
  /// In en, this message translates to:
  /// **'Add Wishlist Item'**
  String get wishlist_addWishlistItem;

  /// No description provided for @wishlist_itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get wishlist_itemName;

  /// No description provided for @wishlist_targetPrice.
  ///
  /// In en, this message translates to:
  /// **'Target Price'**
  String get wishlist_targetPrice;

  /// No description provided for @wishlist_priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get wishlist_priorityLow;

  /// No description provided for @wishlist_priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get wishlist_priorityMedium;

  /// No description provided for @wishlist_priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get wishlist_priorityHigh;

  /// No description provided for @wishlist_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get wishlist_notesOptional;

  /// No description provided for @wishlist_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get wishlist_saveChanges;

  /// No description provided for @wishlist_addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get wishlist_addItem;

  /// No description provided for @wishlist_fundThisItem.
  ///
  /// In en, this message translates to:
  /// **'Fund Item'**
  String get wishlist_fundThisItem;

  /// No description provided for @wishlist_funded.
  ///
  /// In en, this message translates to:
  /// **'{percent} funded ({saved} / {target})'**
  String wishlist_funded(String percent, String saved, String target);

  /// No description provided for @wishlist_goalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal Achieved — Ready to Buy!'**
  String get wishlist_goalAchieved;

  /// No description provided for @wishlist_buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get wishlist_buyNow;

  /// No description provided for @wishlist_purchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Wishlist Item'**
  String get wishlist_purchaseTitle;

  /// No description provided for @wishlist_purchasePrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you want to record an expense transaction to deduct this purchase from an account?'**
  String get wishlist_purchasePrompt;

  /// No description provided for @wishlist_recordAndDeduct.
  ///
  /// In en, this message translates to:
  /// **'Record & Deduct'**
  String get wishlist_recordAndDeduct;

  /// No description provided for @wishlist_markPurchasedOnly.
  ///
  /// In en, this message translates to:
  /// **'Mark Purchased Only'**
  String get wishlist_markPurchasedOnly;

  /// No description provided for @wishlist_itemPurchased.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" marked as purchased!'**
  String wishlist_itemPurchased(String name);

  /// No description provided for @wishlist_viewGoal.
  ///
  /// In en, this message translates to:
  /// **'View Savings Goal'**
  String get wishlist_viewGoal;

  /// No description provided for @savings_linkedWishlist.
  ///
  /// In en, this message translates to:
  /// **'Linked to Wishlist: {item}'**
  String savings_linkedWishlist(String item);

  /// No description provided for @lended_theyOweMe.
  ///
  /// In en, this message translates to:
  /// **'They Owe Me'**
  String get lended_theyOweMe;

  /// No description provided for @lended_iOweThem.
  ///
  /// In en, this message translates to:
  /// **'I Owe Them'**
  String get lended_iOweThem;

  /// No description provided for @lended_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get lended_net;

  /// No description provided for @lended_noOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one yet'**
  String get lended_noOneYet;

  /// No description provided for @lended_noOneYetSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a person you lend to or borrow from'**
  String get lended_noOneYetSub;

  /// No description provided for @lended_owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get lended_owesYou;

  /// No description provided for @lended_youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get lended_youOwe;

  /// No description provided for @lended_settledUp.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get lended_settledUp;

  /// No description provided for @lended_noActiveRecords.
  ///
  /// In en, this message translates to:
  /// **'No active records'**
  String get lended_noActiveRecords;

  /// No description provided for @lended_activeRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active record} other{{countText} active records}}'**
  String lended_activeRecords(int count, String countText);

  /// No description provided for @lended_editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get lended_editPerson;

  /// No description provided for @lended_addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get lended_addPerson;

  /// No description provided for @lended_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get lended_name;

  /// No description provided for @lended_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get lended_notesOptional;

  /// No description provided for @lended_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_saveChanges;

  /// No description provided for @assets_totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get assets_totalAssets;

  /// No description provided for @assets_items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get assets_items;

  /// No description provided for @assets_noAssetsYet.
  ///
  /// In en, this message translates to:
  /// **'No assets yet'**
  String get assets_noAssetsYet;

  /// No description provided for @assets_noAssetsYetSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a product or asset'**
  String get assets_noAssetsYetSub;

  /// No description provided for @assets_editAsset.
  ///
  /// In en, this message translates to:
  /// **'Edit Asset'**
  String get assets_editAsset;

  /// No description provided for @assets_addAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get assets_addAsset;

  /// No description provided for @assets_productAssetName.
  ///
  /// In en, this message translates to:
  /// **'Product / Asset Name'**
  String get assets_productAssetName;

  /// No description provided for @assets_value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get assets_value;

  /// No description provided for @assets_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get assets_notesOptional;

  /// No description provided for @assets_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get assets_saveChanges;

  /// No description provided for @currency_converter_loadingRates.
  ///
  /// In en, this message translates to:
  /// **'Loading exchange rates…'**
  String get currency_converter_loadingRates;

  /// No description provided for @currency_converter_ratesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates unavailable. Connect to the internet and sync.'**
  String get currency_converter_ratesUnavailable;

  /// No description provided for @currency_converter_rateAgeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get currency_converter_rateAgeJustNow;

  /// No description provided for @currency_converter_rateAgeMins.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String currency_converter_rateAgeMins(Object minutes);

  /// No description provided for @currency_converter_rateAgeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String currency_converter_rateAgeHours(Object hours);

  /// No description provided for @currency_converter_rateAgeDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String currency_converter_rateAgeDays(Object days);

  /// No description provided for @currency_converter_commonConversions.
  ///
  /// In en, this message translates to:
  /// **'Common Conversions from {fromCurrency}'**
  String currency_converter_commonConversions(Object fromCurrency);

  /// No description provided for @transfer_fromAcc.
  ///
  /// In en, this message translates to:
  /// **'From ({currency})'**
  String transfer_fromAcc(Object currency);

  /// No description provided for @transfer_toAcc.
  ///
  /// In en, this message translates to:
  /// **'To ({currency})'**
  String transfer_toAcc(Object currency);

  /// No description provided for @transfer_exchangeRatesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates not loaded — amount will be transferred as-is'**
  String get transfer_exchangeRatesNotLoaded;

  /// No description provided for @transfer_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transfer_amount;

  /// No description provided for @transfer_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transfer_noteOptional;

  /// No description provided for @export_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get export_from;

  /// No description provided for @export_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get export_to;

  /// No description provided for @export_txCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction in range} other{{countText} transactions in range}}'**
  String export_txCount(int count, String countText);

  /// No description provided for @export_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {path}'**
  String export_saved(Object path);

  /// No description provided for @export_complete.
  ///
  /// In en, this message translates to:
  /// **'Export complete'**
  String get export_complete;

  /// No description provided for @export_exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get export_exporting;

  /// No description provided for @export_exportAsExcel.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel'**
  String get export_exportAsExcel;

  /// No description provided for @shared_widgets_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String shared_widgets_deleteConfirm(Object name);

  /// No description provided for @picker_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get picker_search;

  /// No description provided for @shared_widgets_searchByCode.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name...'**
  String get shared_widgets_searchByCode;

  /// No description provided for @accounts_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts_accounts;

  /// No description provided for @accounts_totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get accounts_totalBalance;

  /// No description provided for @accounts_excluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get accounts_excluded;

  /// No description provided for @accounts_goldPriceNotYetLoade.
  ///
  /// In en, this message translates to:
  /// **'Gold price not yet loaded. Wait a moment and try again.'**
  String get accounts_goldPriceNotYetLoade;

  /// No description provided for @accounts_accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accounts_accountType;

  /// No description provided for @accounts_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accounts_currency;

  /// No description provided for @accounts_goldPurityKarat.
  ///
  /// In en, this message translates to:
  /// **'Gold Purity (Karat)'**
  String get accounts_goldPurityKarat;

  /// No description provided for @accounts_weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get accounts_weight;

  /// No description provided for @accounts_excludeFromTotalBala.
  ///
  /// In en, this message translates to:
  /// **'Exclude from Total Balance'**
  String get accounts_excludeFromTotalBala;

  /// Toggle to prevent bank account from linking with a card and restore manual balance and exclude toggle
  ///
  /// In en, this message translates to:
  /// **'Don\'t link to Card'**
  String get accounts_dontLinkToCard;

  /// Subtitle describing the Don't link to Card toggle
  ///
  /// In en, this message translates to:
  /// **'Manage this account\'s balance manually and prevent cards from linking to it'**
  String get accounts_dontLinkToCardDesc;

  /// No description provided for @accounts_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get accounts_color;

  /// No description provided for @accounts_liveGoldValue.
  ///
  /// In en, this message translates to:
  /// **'Live Gold Value'**
  String get accounts_liveGoldValue;

  /// No description provided for @accounts_enterWeightAboveToSe.
  ///
  /// In en, this message translates to:
  /// **'Enter weight above to see value'**
  String get accounts_enterWeightAboveToSe;

  /// No description provided for @add_transaction_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get add_transaction_expense;

  /// No description provided for @add_transaction_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get add_transaction_income;

  /// No description provided for @add_transaction_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get add_transaction_account;

  /// No description provided for @add_transaction_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get add_transaction_category;

  /// No description provided for @assets_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets_assets;

  /// No description provided for @backup_restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get backup_restoreBackup;

  /// No description provided for @backup_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backup_cancel;

  /// No description provided for @backup_replaceData.
  ///
  /// In en, this message translates to:
  /// **'Replace Data'**
  String get backup_replaceData;

  /// No description provided for @backup_backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backup_backupRestore;

  /// No description provided for @backup_everythingAlways.
  ///
  /// In en, this message translates to:
  /// **'Everything, always'**
  String get backup_everythingAlways;

  /// No description provided for @backup_createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get backup_createBackup;

  /// No description provided for @backup_saveAsJson.
  ///
  /// In en, this message translates to:
  /// **'Save as JSON'**
  String get backup_saveAsJson;

  /// No description provided for @backup_exportsAllAppDataToA.
  ///
  /// In en, this message translates to:
  /// **'Exports ALL app data to a portable file'**
  String get backup_exportsAllAppDataToA;

  /// No description provided for @backup_restoreBackup_.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get backup_restoreBackup_;

  /// No description provided for @backup_loadFromJson.
  ///
  /// In en, this message translates to:
  /// **'Load from JSON'**
  String get backup_loadFromJson;

  /// No description provided for @backup_picksABackupFileAndR.
  ///
  /// In en, this message translates to:
  /// **'Picks a backup file and restores it'**
  String get backup_picksABackupFileAndR;

  /// No description provided for @backup_thisOverwritesAllCur.
  ///
  /// In en, this message translates to:
  /// **'This overwrites ALL current data.'**
  String get backup_thisOverwritesAllCur;

  /// No description provided for @budget_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budget_budgets;

  /// No description provided for @budget_empty.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get budget_empty;

  /// No description provided for @budget_overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budget_overBudget;

  /// No description provided for @budget_thisCategoryAlreadyH.
  ///
  /// In en, this message translates to:
  /// **'This category already has a budget. Tap it to edit.'**
  String get budget_thisCategoryAlreadyH;

  /// No description provided for @budget_period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get budget_period;

  /// No description provided for @budget_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budget_monthly;

  /// No description provided for @budget_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budget_weekly;

  /// No description provided for @budget_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get budget_category;

  /// No description provided for @categories_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories_categories;

  /// No description provided for @categories_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categories_expense;

  /// No description provided for @categories_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categories_income;

  /// No description provided for @categories_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categories_color;

  /// No description provided for @categories_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categories_icon;

  /// No description provided for @categories_autoBasedOnName.
  ///
  /// In en, this message translates to:
  /// **'Auto (based on name)'**
  String get categories_autoBasedOnName;

  /// No description provided for @categories_expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get categories_expenseCategories;

  /// No description provided for @categories_incomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income Categories'**
  String get categories_incomeCategories;

  /// No description provided for @currency_converter_currencyConverter.
  ///
  /// In en, this message translates to:
  /// **'Currency Converter'**
  String get currency_converter_currencyConverter;

  /// No description provided for @currency_converter_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get currency_converter_amount;

  /// No description provided for @currency_converter_convertedTo.
  ///
  /// In en, this message translates to:
  /// **'Converted to'**
  String get currency_converter_convertedTo;

  /// No description provided for @export_exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get export_exportTransactions;

  /// No description provided for @export_dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get export_dateRange;

  /// No description provided for @export_formatExcelXlsx.
  ///
  /// In en, this message translates to:
  /// **'Format: Excel (.xlsx)'**
  String get export_formatExcelXlsx;

  /// No description provided for @export_exportAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF Report'**
  String get export_exportAsPdf;

  /// No description provided for @export_formatPdf.
  ///
  /// In en, this message translates to:
  /// **'Format: PDF Financial Report (.pdf)'**
  String get export_formatPdf;

  /// No description provided for @export_pdfGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF...'**
  String get export_pdfGenerating;

  /// No description provided for @export_pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Report'**
  String get export_pdfTitle;

  /// No description provided for @export_pdfSummary.
  ///
  /// In en, this message translates to:
  /// **'Executive Summary'**
  String get export_pdfSummary;

  /// No description provided for @export_pdfInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get export_pdfInflow;

  /// No description provided for @export_pdfOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get export_pdfOutflow;

  /// No description provided for @export_pdfNet.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get export_pdfNet;

  /// No description provided for @export_pdfSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get export_pdfSavingsRate;

  /// No description provided for @export_pdfCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get export_pdfCategoryBreakdown;

  /// No description provided for @export_pdfTransactions.
  ///
  /// In en, this message translates to:
  /// **'Itemized Transactions'**
  String get export_pdfTransactions;

  /// No description provided for @export_pdfNetWorthBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets & Liabilities'**
  String get export_pdfNetWorthBreakdown;

  /// No description provided for @export_pdfShare.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get export_pdfShare;

  /// No description provided for @export_pdfPrint.
  ///
  /// In en, this message translates to:
  /// **'Print / Preview'**
  String get export_pdfPrint;

  /// No description provided for @export_pdfGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by Qirsh • Private & Offline'**
  String get export_pdfGeneratedBy;

  /// No description provided for @home_totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get home_totalBalance;

  /// No description provided for @home_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get home_accounts;

  /// No description provided for @home_recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get home_recentTransactions;

  /// No description provided for @home_noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get home_noTransactionsYet;

  /// No description provided for @home_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get home_add;

  /// No description provided for @home_goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get home_goodMorning;

  /// No description provided for @home_goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get home_goodAfternoon;

  /// No description provided for @home_goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get home_goodEvening;

  /// No description provided for @home_transferAction.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get home_transferAction;

  /// No description provided for @home_converterAction.
  ///
  /// In en, this message translates to:
  /// **'Converter'**
  String get home_converterAction;

  /// No description provided for @home_insightsAction.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get home_insightsAction;

  /// No description provided for @home_calendarAction.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get home_calendarAction;

  /// No description provided for @home_forecastAction.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get home_forecastAction;

  /// No description provided for @home_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get home_manage;

  /// No description provided for @home_seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get home_seeAll;

  /// No description provided for @home_addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get home_addAccount;

  /// No description provided for @home_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get home_cards;

  /// No description provided for @home_addCard.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get home_addCard;

  /// No description provided for @home_monthlyOverview.
  ///
  /// In en, this message translates to:
  /// **'Monthly Overview'**
  String get home_monthlyOverview;

  /// No description provided for @home_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get home_savingsRate;

  /// No description provided for @insights_insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights_insights;

  /// No description provided for @lended_person_deletePerson.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get lended_person_deletePerson;

  /// No description provided for @lended_person_editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get lended_person_editPerson;

  /// No description provided for @lended_person_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get lended_person_color;

  /// No description provided for @lended_person_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_person_saveChanges;

  /// No description provided for @lended_person_settled.
  ///
  /// In en, this message translates to:
  /// **'SETTLED'**
  String get lended_person_settled;

  /// No description provided for @lended_person_settle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get lended_person_settle;

  /// No description provided for @lended_person_setADueDateFirstToEn.
  ///
  /// In en, this message translates to:
  /// **'Set a due date first to enable reminders.'**
  String get lended_person_setADueDateFirstToEn;

  /// No description provided for @lended_person_iLent.
  ///
  /// In en, this message translates to:
  /// **'I Lent'**
  String get lended_person_iLent;

  /// No description provided for @lended_person_iBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I Borrowed'**
  String get lended_person_iBorrowed;

  /// No description provided for @lended_person_accountOptional.
  ///
  /// In en, this message translates to:
  /// **'Account (optional)'**
  String get lended_person_accountOptional;

  /// No description provided for @lended_person_dueDateReminder.
  ///
  /// In en, this message translates to:
  /// **'Due Date Reminder'**
  String get lended_person_dueDateReminder;

  /// No description provided for @lended_person_remindMeAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get lended_person_remindMeAt;

  /// No description provided for @lended_person_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get lended_person_active;

  /// No description provided for @lended_person_settled_.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get lended_person_settled_;

  /// No description provided for @lended_lentMoney.
  ///
  /// In en, this message translates to:
  /// **'Lent Money'**
  String get lended_lentMoney;

  /// No description provided for @lended_overdue.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get lended_overdue;

  /// No description provided for @lended_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get lended_color;

  /// No description provided for @more_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more_more;

  /// No description provided for @onboarding_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboarding_back;

  /// No description provided for @onboarding_welcomeToExpensy.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Qirsh!'**
  String get onboarding_welcomeToExpensy;

  /// No description provided for @onboarding_restoreABackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a Backup'**
  String get onboarding_restoreABackup;

  /// No description provided for @onboarding_loadAPreviouslySaved.
  ///
  /// In en, this message translates to:
  /// **'Load a previously saved Qirsh JSON file'**
  String get onboarding_loadAPreviouslySaved;

  /// No description provided for @onboarding_or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get onboarding_or;

  /// No description provided for @onboarding_startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start Fresh'**
  String get onboarding_startFresh;

  /// No description provided for @onboarding_firstWhatShouldWeCal.
  ///
  /// In en, this message translates to:
  /// **'First, what should we call you?'**
  String get onboarding_firstWhatShouldWeCal;

  /// No description provided for @onboarding_defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get onboarding_defaultCurrency;

  /// No description provided for @onboarding_thisWillBeUsedAcross.
  ///
  /// In en, this message translates to:
  /// **'This will be used across the app.\nYou can change it later in Settings.'**
  String get onboarding_thisWillBeUsedAcross;

  /// No description provided for @onboarding_searchAllCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Search all currencies'**
  String get onboarding_searchAllCurrencies;

  /// No description provided for @onboarding_yourFirstAccount.
  ///
  /// In en, this message translates to:
  /// **'Your First Account'**
  String get onboarding_yourFirstAccount;

  /// No description provided for @onboarding_setUpYourMainAccount.
  ///
  /// In en, this message translates to:
  /// **'Set up your main account to start tracking.'**
  String get onboarding_setUpYourMainAccount;

  /// No description provided for @onboarding_accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get onboarding_accountType;

  /// No description provided for @onboarding_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get onboarding_currency;

  /// No description provided for @onboarding_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get onboarding_color;

  /// No description provided for @recurring_recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurring_recurring;

  /// No description provided for @recurring_income.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get recurring_income;

  /// No description provided for @recurring_2D.
  ///
  /// In en, this message translates to:
  /// **'−{days}d'**
  String recurring_2D(String days);

  /// No description provided for @recurring_skipNextPayment.
  ///
  /// In en, this message translates to:
  /// **'Skip Next Payment?'**
  String get recurring_skipNextPayment;

  /// No description provided for @recurring_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recurring_cancel;

  /// No description provided for @recurring_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recurring_skip;

  /// No description provided for @recurring_noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get recurring_noHistoryYet;

  /// No description provided for @recurring_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get recurring_expense;

  /// No description provided for @recurring_income_.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get recurring_income_;

  /// No description provided for @recurring_every.
  ///
  /// In en, this message translates to:
  /// **'Every '**
  String get recurring_every;

  /// No description provided for @recurring_days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get recurring_days;

  /// No description provided for @recurring_weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get recurring_weeks;

  /// No description provided for @recurring_months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get recurring_months;

  /// No description provided for @recurring_years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get recurring_years;

  /// No description provided for @recurring_payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get recurring_payments;

  /// No description provided for @recurring_totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get recurring_totalCost;

  /// No description provided for @recurring_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get recurring_account;

  /// No description provided for @recurring_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recurring_category;

  /// No description provided for @recurring_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get recurring_paymentReminder;

  /// No description provided for @recurring_notificationWillFire.
  ///
  /// In en, this message translates to:
  /// **'Notification will fire on the next due date at this time.'**
  String get recurring_notificationWillFire;

  /// No description provided for @recurring_remind2DaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind 2 days before'**
  String get recurring_remind2DaysBefore;

  /// No description provided for @statistics_statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics_statistics;

  /// No description provided for @statistics_expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by Category'**
  String get statistics_expensesByCategory;

  /// No description provided for @transactions_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions_transactions;

  /// No description provided for @transactions_settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get transactions_settled;

  /// No description provided for @transfer_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer_transfer;

  /// No description provided for @transfer_from.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get transfer_from;

  /// No description provided for @transfer_to.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get transfer_to;

  /// No description provided for @transfer_enterAnAmountToSeeTh.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to see the conversion'**
  String get transfer_enterAnAmountToSeeTh;

  /// No description provided for @wishlist_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlist_wishlist;

  /// No description provided for @wishlist_priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get wishlist_priority;

  /// No description provided for @shared_widgets_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get shared_widgets_delete;

  /// No description provided for @shared_widgets_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get shared_widgets_cancel;

  /// No description provided for @shared_widgets_delete_.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shared_widgets_delete_;

  /// No description provided for @shared_widgets_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get shared_widgets_none;

  /// No description provided for @shared_widgets_selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get shared_widgets_selectCurrency;

  /// No description provided for @main_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get main_home;

  /// No description provided for @main_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get main_transactions;

  /// No description provided for @main_recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get main_recurring;

  /// No description provided for @main_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get main_accounts;

  /// No description provided for @main_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get main_budgets;

  /// No description provided for @main_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get main_more;

  /// No description provided for @nav_debts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get nav_debts;

  /// No description provided for @nav_customizeTabs.
  ///
  /// In en, this message translates to:
  /// **'Customize tabs'**
  String get nav_customizeTabs;

  /// No description provided for @nav_customizeTabsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder tabs and pin the modules you use most.'**
  String get nav_customizeTabsSubtitle;

  /// No description provided for @nav_tabShown.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get nav_tabShown;

  /// No description provided for @nav_tabHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get nav_tabHidden;

  /// No description provided for @nav_resetTabs.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get nav_resetTabs;

  /// No description provided for @home_customizeSections.
  ///
  /// In en, this message translates to:
  /// **'Customize home'**
  String get home_customizeSections;

  /// No description provided for @home_customizeSectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder dashboard sections or hide the ones you do not use.'**
  String get home_customizeSectionsSubtitle;

  /// No description provided for @homeSection_quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeSection_quickActions;

  /// No description provided for @homeSection_cashFlow.
  ///
  /// In en, this message translates to:
  /// **'Monthly cash flow'**
  String get homeSection_cashFlow;

  /// No description provided for @homeSection_safeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get homeSection_safeToSpend;

  /// No description provided for @homeSection_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get homeSection_cards;

  /// No description provided for @homeSection_presets.
  ///
  /// In en, this message translates to:
  /// **'Quick log presets'**
  String get homeSection_presets;

  /// No description provided for @homeSection_recentTx.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get homeSection_recentTx;

  /// No description provided for @onboarding_chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get onboarding_chooseLanguage;

  /// No description provided for @error_required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get error_required;

  /// No description provided for @recurring_subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions ({count})'**
  String recurring_subscriptions(Object count);

  /// No description provided for @recurring_installments.
  ///
  /// In en, this message translates to:
  /// **'Installments ({count})'**
  String recurring_installments(Object count);

  /// No description provided for @recurring_recurringType.
  ///
  /// In en, this message translates to:
  /// **'Recurring Type'**
  String get recurring_recurringType;

  /// No description provided for @recurring_subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get recurring_subscription;

  /// No description provided for @recurring_installment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get recurring_installment;

  /// No description provided for @recurring_installmentsRequireEndDate.
  ///
  /// In en, this message translates to:
  /// **'Installments must have a final payment date.'**
  String get recurring_installmentsRequireEndDate;

  /// No description provided for @backup_importFromOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Import from Other Apps'**
  String get backup_importFromOtherApps;

  /// No description provided for @backup_importDescription.
  ///
  /// In en, this message translates to:
  /// **'Import data from supported apps'**
  String get backup_importDescription;

  /// No description provided for @backup_importFromGreenStash.
  ///
  /// In en, this message translates to:
  /// **'Import from GreenStash (.json)'**
  String get backup_importFromGreenStash;

  /// No description provided for @backup_automaticBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic Backup'**
  String get backup_automaticBackup;

  /// No description provided for @backup_dailyAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Daily Auto Backup'**
  String get backup_dailyAutoBackup;

  /// No description provided for @backup_runsDailyAt.
  ///
  /// In en, this message translates to:
  /// **'Runs daily at {time}'**
  String backup_runsDailyAt(String time);

  /// No description provided for @backup_lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String backup_lastBackup(String time);

  /// No description provided for @backup_savingTo.
  ///
  /// In en, this message translates to:
  /// **'Saving to: {path}'**
  String backup_savingTo(String path);

  /// No description provided for @backup_changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change Time'**
  String get backup_changeTime;

  /// No description provided for @backup_changeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change Folder'**
  String get backup_changeFolder;

  /// No description provided for @budget_budgetsAndGoals.
  ///
  /// In en, this message translates to:
  /// **'Budgets & Goals'**
  String get budget_budgetsAndGoals;

  /// No description provided for @onboarding_restoreGreenStash.
  ///
  /// In en, this message translates to:
  /// **'Restore from GreenStash (.json)'**
  String get onboarding_restoreGreenStash;

  /// No description provided for @savings_goalNotFound.
  ///
  /// In en, this message translates to:
  /// **'Goal not found'**
  String get savings_goalNotFound;

  /// No description provided for @savings_savedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get savings_savedSoFar;

  /// No description provided for @savings_target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get savings_target;

  /// No description provided for @savings_targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target Date: {date}'**
  String savings_targetDate(String date);

  /// No description provided for @savings_contribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get savings_contribute;

  /// No description provided for @savings_withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get savings_withdraw;

  /// No description provided for @savings_noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts available. Please add an account first.'**
  String get savings_noAccounts;

  /// No description provided for @settings_budgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget Alerts'**
  String get settings_budgetAlerts;

  /// No description provided for @settings_budgetAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Notify when a budget or goal is reached'**
  String get settings_budgetAlertsSub;

  /// No description provided for @settings_dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminder'**
  String get settings_dailyReminder;

  /// No description provided for @settings_dailyReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Remind to log transactions daily'**
  String get settings_dailyReminderSub;

  /// No description provided for @settings_reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get settings_reminderTime;

  /// No description provided for @settings_hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get settings_hapticFeedback;

  /// No description provided for @settings_hapticFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on interactions'**
  String get settings_hapticFeedbackSub;

  /// No description provided for @savings_saveGoal.
  ///
  /// In en, this message translates to:
  /// **'Save Goal'**
  String get savings_saveGoal;

  /// No description provided for @more_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get more_loans;

  /// No description provided for @more_loansSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active loan} other{{count} active loans}}'**
  String more_loansSub(num count);

  /// No description provided for @loans_title.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans_title;

  /// No description provided for @loans_addLoan.
  ///
  /// In en, this message translates to:
  /// **'Add Loan'**
  String get loans_addLoan;

  /// No description provided for @loans_editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan'**
  String get loans_editLoan;

  /// No description provided for @loans_loanName.
  ///
  /// In en, this message translates to:
  /// **'Loan Name'**
  String get loans_loanName;

  /// No description provided for @loans_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get loans_amount;

  /// No description provided for @loans_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get loans_startDate;

  /// No description provided for @loans_endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get loans_endDate;

  /// No description provided for @loans_interestRateOptional.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (Optional)'**
  String get loans_interestRateOptional;

  /// No description provided for @loans_interestModePercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get loans_interestModePercent;

  /// No description provided for @loans_interestModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get loans_interestModeFixed;

  /// No description provided for @loans_interestFixedOptional.
  ///
  /// In en, this message translates to:
  /// **'Total interest amount (optional)'**
  String get loans_interestFixedOptional;

  /// No description provided for @loans_interestTiming.
  ///
  /// In en, this message translates to:
  /// **'Interest timing'**
  String get loans_interestTiming;

  /// No description provided for @loans_interestTimingAmortized.
  ///
  /// In en, this message translates to:
  /// **'Split across months'**
  String get loans_interestTimingAmortized;

  /// No description provided for @loans_interestTimingUpfront.
  ///
  /// In en, this message translates to:
  /// **'Upfront (first payment)'**
  String get loans_interestTimingUpfront;

  /// No description provided for @loans_interestTimingDeferred.
  ///
  /// In en, this message translates to:
  /// **'Deferred (last payment)'**
  String get loans_interestTimingDeferred;

  /// No description provided for @loans_firstPayment.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get loans_firstPayment;

  /// No description provided for @loans_lastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last payment'**
  String get loans_lastPayment;

  /// No description provided for @loans_account.
  ///
  /// In en, this message translates to:
  /// **'Linked Account'**
  String get loans_account;

  /// No description provided for @loans_monthlyPayment.
  ///
  /// In en, this message translates to:
  /// **'Monthly Payment'**
  String get loans_monthlyPayment;

  /// No description provided for @loans_totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get loans_totalPayable;

  /// No description provided for @loans_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get loans_remaining;

  /// No description provided for @loans_paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get loans_paid;

  /// No description provided for @loans_logPayment.
  ///
  /// In en, this message translates to:
  /// **'Log Payment'**
  String get loans_logPayment;

  /// No description provided for @loans_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get loans_paymentReminder;

  /// No description provided for @loans_reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Reminder Day'**
  String get loans_reminderDay;

  /// No description provided for @loans_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get loans_notes;

  /// No description provided for @loans_saveLoan.
  ///
  /// In en, this message translates to:
  /// **'Save Loan'**
  String get loans_saveLoan;

  /// No description provided for @loans_deleteLoan.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan'**
  String get loans_deleteLoan;

  /// No description provided for @loans_settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get loans_settled;

  /// No description provided for @loans_durationMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String loans_durationMonths(num count);

  /// No description provided for @loans_paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get loans_paymentHistory;

  /// No description provided for @loans_noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments logged yet'**
  String get loans_noPayments;

  /// No description provided for @loans_outstandingDebt.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Debt'**
  String get loans_outstandingDebt;

  /// No description provided for @loans_monthlyObligation.
  ///
  /// In en, this message translates to:
  /// **'Monthly Obligation'**
  String get loans_monthlyObligation;

  /// No description provided for @insights_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get insights_loans;

  /// No description provided for @backup_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get backup_loans;

  /// No description provided for @backup_loanPayments.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get backup_loanPayments;

  /// No description provided for @more_yearlyAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Yearly Analysis'**
  String get more_yearlyAnalysis;

  /// No description provided for @more_yearlyAnalysisSub.
  ///
  /// In en, this message translates to:
  /// **'Month-by-month cash flow forecast'**
  String get more_yearlyAnalysisSub;

  /// No description provided for @yearly_title.
  ///
  /// In en, this message translates to:
  /// **'Yearly Analysis'**
  String get yearly_title;

  /// No description provided for @yearly_recurringExp.
  ///
  /// In en, this message translates to:
  /// **'Recurring Expenses'**
  String get yearly_recurringExp;

  /// No description provided for @yearly_recurringInc.
  ///
  /// In en, this message translates to:
  /// **'Recurring Income'**
  String get yearly_recurringInc;

  /// No description provided for @yearly_loans.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get yearly_loans;

  /// No description provided for @yearly_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed Due'**
  String get yearly_borrowed;

  /// No description provided for @yearly_lentDue.
  ///
  /// In en, this message translates to:
  /// **'Lent Due Back'**
  String get yearly_lentDue;

  /// No description provided for @yearly_inflow.
  ///
  /// In en, this message translates to:
  /// **'Inflows'**
  String get yearly_inflow;

  /// No description provided for @yearly_outflow.
  ///
  /// In en, this message translates to:
  /// **'Outflows'**
  String get yearly_outflow;

  /// No description provided for @yearly_netFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Flow'**
  String get yearly_netFlow;

  /// No description provided for @yearly_totalInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get yearly_totalInflow;

  /// No description provided for @yearly_totalOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get yearly_totalOutflow;

  /// No description provided for @yearly_netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get yearly_netCashFlow;

  /// No description provided for @yearly_noData.
  ///
  /// In en, this message translates to:
  /// **'No projected activity yet'**
  String get yearly_noData;

  /// No description provided for @yearly_noDataSub.
  ///
  /// In en, this message translates to:
  /// **'Add recurring payments, loans, or lent money with due dates to see a forecast'**
  String get yearly_noDataSub;

  /// No description provided for @budget_addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add Budget'**
  String get budget_addBudget;

  /// No description provided for @budget_addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Savings Goal'**
  String get budget_addGoal;

  /// No description provided for @add_transaction_possibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get add_transaction_possibleDuplicate;

  /// No description provided for @add_transaction_goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get add_transaction_goBack;

  /// No description provided for @add_transaction_saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get add_transaction_saveAnyway;

  /// No description provided for @loans_confirmDeleteLoan.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this loan and all its payments?'**
  String get loans_confirmDeleteLoan;

  /// No description provided for @loans_deletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete Payment'**
  String get loans_deletePayment;

  /// No description provided for @loans_confirmDeletePayment.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this payment record?'**
  String get loans_confirmDeletePayment;

  /// No description provided for @split_transactions_title.
  ///
  /// In en, this message translates to:
  /// **'Split Categories'**
  String get split_transactions_title;

  /// No description provided for @split_transactions_badge.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split_transactions_badge;

  /// No description provided for @split_transactions_addSplit.
  ///
  /// In en, this message translates to:
  /// **'Add Split'**
  String get split_transactions_addSplit;

  /// No description provided for @split_transactions_removeSplit.
  ///
  /// In en, this message translates to:
  /// **'Remove Split'**
  String get split_transactions_removeSplit;

  /// No description provided for @split_transactions_allocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated'**
  String get split_transactions_allocated;

  /// No description provided for @split_transactions_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get split_transactions_remaining;

  /// No description provided for @split_transactions_fillRemaining.
  ///
  /// In en, this message translates to:
  /// **'Fill Remaining'**
  String get split_transactions_fillRemaining;

  /// No description provided for @split_transactions_breakdown.
  ///
  /// In en, this message translates to:
  /// **'Split Breakdown'**
  String get split_transactions_breakdown;

  /// No description provided for @split_transactions_mismatchError.
  ///
  /// In en, this message translates to:
  /// **'Split amounts must equal the total amount.'**
  String get split_transactions_mismatchError;

  /// No description provided for @netWorth_title.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorth_title;

  /// No description provided for @netWorth_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Track total assets, liabilities & wealth over time'**
  String get netWorth_subtitle;

  /// No description provided for @netWorth_current.
  ///
  /// In en, this message translates to:
  /// **'Current Net Worth'**
  String get netWorth_current;

  /// No description provided for @netWorth_trend.
  ///
  /// In en, this message translates to:
  /// **'Net Worth Trend'**
  String get netWorth_trend;

  /// No description provided for @netWorth_totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get netWorth_totalAssets;

  /// No description provided for @netWorth_totalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get netWorth_totalLiabilities;

  /// No description provided for @netWorth_liquidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash & Bank Accounts'**
  String get netWorth_liquidCash;

  /// No description provided for @netWorth_goldValuation.
  ///
  /// In en, this message translates to:
  /// **'Physical Gold'**
  String get netWorth_goldValuation;

  /// No description provided for @netWorth_fixedAssets.
  ///
  /// In en, this message translates to:
  /// **'Property & Investments'**
  String get netWorth_fixedAssets;

  /// No description provided for @netWorth_moneyLent.
  ///
  /// In en, this message translates to:
  /// **'Money Lent (Receivables)'**
  String get netWorth_moneyLent;

  /// No description provided for @netWorth_creditDebt.
  ///
  /// In en, this message translates to:
  /// **'Credit Cards & Overdraft'**
  String get netWorth_creditDebt;

  /// No description provided for @netWorth_loanDebt.
  ///
  /// In en, this message translates to:
  /// **'Loans Payable'**
  String get netWorth_loanDebt;

  /// No description provided for @netWorth_moneyBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Money Borrowed (Payables)'**
  String get netWorth_moneyBorrowed;

  /// No description provided for @netWorth_assetBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets Breakdown'**
  String get netWorth_assetBreakdown;

  /// No description provided for @netWorth_liabilityBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Liabilities Breakdown'**
  String get netWorth_liabilityBreakdown;

  /// No description provided for @netWorth_noHistory.
  ///
  /// In en, this message translates to:
  /// **'Net worth history will build up automatically over time as daily snapshots are recorded.'**
  String get netWorth_noHistory;

  /// No description provided for @netWorth_debtRatio.
  ///
  /// In en, this message translates to:
  /// **'Debt Ratio'**
  String get netWorth_debtRatio;

  /// No description provided for @netWorth_quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get netWorth_quickActions;

  /// No description provided for @netWorth_history.
  ///
  /// In en, this message translates to:
  /// **'Snapshot History'**
  String get netWorth_history;

  /// No description provided for @creditCard_utilization.
  ///
  /// In en, this message translates to:
  /// **'Credit Utilization'**
  String get creditCard_utilization;

  /// No description provided for @creditCard_availableCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit available'**
  String get creditCard_availableCredit;

  /// No description provided for @creditCard_limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get creditCard_limit;

  /// No description provided for @creditCard_statementBalance.
  ///
  /// In en, this message translates to:
  /// **'Statement Balance'**
  String get creditCard_statementBalance;

  /// No description provided for @creditCard_stillToBeBilled.
  ///
  /// In en, this message translates to:
  /// **'Still to be billed (instalments)'**
  String get creditCard_stillToBeBilled;

  /// No description provided for @creditCard_stillToBeBilledShort.
  ///
  /// In en, this message translates to:
  /// **'Still to be billed'**
  String get creditCard_stillToBeBilledShort;

  /// No description provided for @creditCard_availableAfterInstalments.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get creditCard_availableAfterInstalments;

  /// No description provided for @creditCard_nothingDueNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing due now'**
  String get creditCard_nothingDueNow;

  /// No description provided for @creditCard_nextDueOn.
  ///
  /// In en, this message translates to:
  /// **'Next {amount} on {date}'**
  String creditCard_nextDueOn(Object amount, Object date);

  /// No description provided for @creditCard_unbilledBalance.
  ///
  /// In en, this message translates to:
  /// **'Unbilled'**
  String get creditCard_unbilledBalance;

  /// No description provided for @creditCard_payBill.
  ///
  /// In en, this message translates to:
  /// **'Pay Card Bill'**
  String get creditCard_payBill;

  /// No description provided for @creditCard_allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up! No balance due'**
  String get creditCard_allCaughtUp;

  /// No description provided for @creditCard_payBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay Credit Card Bill'**
  String get creditCard_payBillTitle;

  /// No description provided for @creditCard_payFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Pay From Account'**
  String get creditCard_payFromAccount;

  /// No description provided for @creditCard_paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount'**
  String get creditCard_paymentAmount;

  /// No description provided for @creditCard_fullStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement Balance'**
  String get creditCard_fullStatement;

  /// No description provided for @creditCard_fullBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get creditCard_fullBalance;

  /// No description provided for @creditCard_minPayment.
  ///
  /// In en, this message translates to:
  /// **'Minimum Payment'**
  String get creditCard_minPayment;

  /// No description provided for @creditCard_customAmount.
  ///
  /// In en, this message translates to:
  /// **'Custom Amount'**
  String get creditCard_customAmount;

  /// No description provided for @creditCard_paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} towards {cardName}'**
  String creditCard_paymentSuccess(String amount, String cardName);

  /// No description provided for @creditCard_insufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds available balance'**
  String get creditCard_insufficientFunds;

  /// No description provided for @creditCard_invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid payment amount'**
  String get creditCard_invalidAmount;

  /// No description provided for @onboarding_skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboarding_skipForNow;

  /// No description provided for @onboarding_addCard.
  ///
  /// In en, this message translates to:
  /// **'Add a Card'**
  String get onboarding_addCard;

  /// No description provided for @onboarding_skipCardDesc.
  ///
  /// In en, this message translates to:
  /// **'You can skip this if you don\'t want to add a card right now.'**
  String get onboarding_skipCardDesc;

  /// No description provided for @onboarding_cardNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Card Name (e.g. Visa Platinum)'**
  String get onboarding_cardNameLabel;

  /// No description provided for @onboarding_debitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit Card'**
  String get onboarding_debitCard;

  /// No description provided for @onboarding_creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit'**
  String get onboarding_creditLimit;

  /// No description provided for @onboarding_amountUsed.
  ///
  /// In en, this message translates to:
  /// **'Amount Used'**
  String get onboarding_amountUsed;

  /// No description provided for @accounts_cardHolderOptional.
  ///
  /// In en, this message translates to:
  /// **'Card Holder Name (Optional)'**
  String get accounts_cardHolderOptional;

  /// No description provided for @accounts_last4Digits.
  ///
  /// In en, this message translates to:
  /// **'Last {digits}'**
  String accounts_last4Digits(String digits);

  /// No description provided for @accounts_expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date (MM/YY)'**
  String get accounts_expiryDate;

  /// No description provided for @accounts_creditLimitOptional.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit'**
  String get accounts_creditLimitOptional;

  /// No description provided for @accounts_minPaymentOptional.
  ///
  /// In en, this message translates to:
  /// **'Min. Payment'**
  String get accounts_minPaymentOptional;

  /// No description provided for @accounts_statementDayOptional.
  ///
  /// In en, this message translates to:
  /// **'Statement Day'**
  String get accounts_statementDayOptional;

  /// No description provided for @accounts_statementDayExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. {day}'**
  String accounts_statementDayExample(String day);

  /// No description provided for @accounts_dueDayOptional.
  ///
  /// In en, this message translates to:
  /// **'Due Day'**
  String get accounts_dueDayOptional;

  /// No description provided for @accounts_dueDayExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. {day}'**
  String accounts_dueDayExample(String day);

  /// No description provided for @accounts_linkedAccountOptional.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account'**
  String get accounts_linkedAccountOptional;

  /// No description provided for @accounts_excludeCardBalance.
  ///
  /// In en, this message translates to:
  /// **'Exclude card balance from account balance'**
  String get accounts_excludeCardBalance;

  /// No description provided for @accounts_excludeCardBalanceDesc.
  ///
  /// In en, this message translates to:
  /// **'This card\'s balance will not be added to its linked bank account.'**
  String get accounts_excludeCardBalanceDesc;

  /// No description provided for @accounts_cardHolderHeader.
  ///
  /// In en, this message translates to:
  /// **'CARD HOLDER'**
  String get accounts_cardHolderHeader;

  /// No description provided for @accounts_expHeader.
  ///
  /// In en, this message translates to:
  /// **'EXP'**
  String get accounts_expHeader;

  /// No description provided for @accounts_notifyOnDueDate.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get accounts_notifyOnDueDate;

  /// No description provided for @accounts_notifyWhenDue.
  ///
  /// In en, this message translates to:
  /// **'Get notified when payment is due'**
  String get accounts_notifyWhenDue;

  /// No description provided for @accounts_remind2DaysBeforeDesc.
  ///
  /// In en, this message translates to:
  /// **'Get an advance heads-up 2 days before due date'**
  String get accounts_remind2DaysBeforeDesc;

  /// No description provided for @accounts_targetSaved.
  ///
  /// In en, this message translates to:
  /// **'Target / Saved'**
  String get accounts_targetSaved;

  /// No description provided for @transactions_selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} selected} other{{countText} selected}}'**
  String transactions_selectedCount(int count, String countText);

  /// No description provided for @transactions_changeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change Category'**
  String get transactions_changeCategory;

  /// No description provided for @transactions_deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected'**
  String get transactions_deleteSelected;

  /// No description provided for @transactions_advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get transactions_advancedFilters;

  /// No description provided for @transactions_clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get transactions_clearAll;

  /// No description provided for @transactions_amountRange.
  ///
  /// In en, this message translates to:
  /// **'Amount Range'**
  String get transactions_amountRange;

  /// No description provided for @transactions_minAmount.
  ///
  /// In en, this message translates to:
  /// **'Min Amount'**
  String get transactions_minAmount;

  /// No description provided for @transactions_maxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max Amount'**
  String get transactions_maxAmount;

  /// No description provided for @transactions_applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get transactions_applyFilters;

  /// No description provided for @presets_new.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get presets_new;

  /// No description provided for @presets_presetName.
  ///
  /// In en, this message translates to:
  /// **'Template name (e.g. Morning coffee)'**
  String get presets_presetName;

  /// No description provided for @presets_defaultAmount.
  ///
  /// In en, this message translates to:
  /// **'Default Amount'**
  String get presets_defaultAmount;

  /// No description provided for @savings_goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal Name'**
  String get savings_goalName;

  /// No description provided for @savings_goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. New Car, Vacation'**
  String get savings_goalNameHint;

  /// No description provided for @savings_targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target Amount'**
  String get savings_targetAmount;

  /// No description provided for @savings_targetDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Target Date (Optional)'**
  String get savings_targetDateOptional;

  /// No description provided for @savings_selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get savings_selectDate;

  /// No description provided for @savings_amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get savings_amountRequired;

  /// No description provided for @savings_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get savings_noteOptional;

  /// No description provided for @loans_skipInstallment.
  ///
  /// In en, this message translates to:
  /// **'Skip the next loan installment?'**
  String get loans_skipInstallment;

  /// No description provided for @recurring_confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recurring payment?'**
  String get recurring_confirmDelete;

  /// No description provided for @export_formatExcelOption.
  ///
  /// In en, this message translates to:
  /// **'Excel (.xlsx)'**
  String get export_formatExcelOption;

  /// No description provided for @export_formatPdfOption.
  ///
  /// In en, this message translates to:
  /// **'PDF Report'**
  String get export_formatPdfOption;

  /// No description provided for @export_pdfNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions recorded within this date range.'**
  String get export_pdfNoTransactions;

  /// No description provided for @savings_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savings_saved;

  /// No description provided for @export_pdfDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get export_pdfDate;

  /// No description provided for @export_pdfDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get export_pdfDescription;

  /// No description provided for @accounts_noCardsYet.
  ///
  /// In en, this message translates to:
  /// **'No Cards'**
  String get accounts_noCardsYet;

  /// No description provided for @accounts_tapToAddCard.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first card'**
  String get accounts_tapToAddCard;

  /// No description provided for @savings_noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No Savings Goals'**
  String get savings_noGoalsYet;

  /// No description provided for @savings_tapToAddGoal.
  ///
  /// In en, this message translates to:
  /// **'Tap + to set a new goal'**
  String get savings_tapToAddGoal;

  /// No description provided for @netWorth_recordSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Record Snapshot'**
  String get netWorth_recordSnapshot;

  /// No description provided for @netWorth_snapshotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Snapshot recorded'**
  String get netWorth_snapshotRecorded;

  /// No description provided for @savings_noContributionsYet.
  ///
  /// In en, this message translates to:
  /// **'No contributions yet'**
  String get savings_noContributionsYet;

  /// No description provided for @creditCard_closesStatementBillingCycle.
  ///
  /// In en, this message translates to:
  /// **'Closes current statement billing cycle'**
  String get creditCard_closesStatementBillingCycle;

  /// No description provided for @creditCard_clearsTotalDebt.
  ///
  /// In en, this message translates to:
  /// **'Clears total card debt in full'**
  String get creditCard_clearsTotalDebt;

  /// No description provided for @creditCard_requiredMinPayment.
  ///
  /// In en, this message translates to:
  /// **'Required minimum payment'**
  String get creditCard_requiredMinPayment;

  /// No description provided for @creditCard_specifyCustomAmount.
  ///
  /// In en, this message translates to:
  /// **'Specify custom payment amount'**
  String get creditCard_specifyCustomAmount;

  /// No description provided for @common_itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String common_itemDeleted(String name);

  /// No description provided for @common_accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get common_accountDeleted;

  /// No description provided for @common_cardDeleted.
  ///
  /// In en, this message translates to:
  /// **'Card deleted'**
  String get common_cardDeleted;

  /// No description provided for @common_transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get common_transactionDeleted;

  /// No description provided for @common_recordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Record deleted'**
  String get common_recordDeleted;

  /// No description provided for @common_paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get common_paymentDeleted;

  /// No description provided for @loans_skippedInstallment.
  ///
  /// In en, this message translates to:
  /// **'Skipped loan installment'**
  String get loans_skippedInstallment;

  /// No description provided for @loans_loggedPayment.
  ///
  /// In en, this message translates to:
  /// **'Logged payment of {amount}'**
  String loans_loggedPayment(String amount);

  /// No description provided for @loans_notificationsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Notifications permission required'**
  String get loans_notificationsPermissionRequired;

  /// No description provided for @creditCard_selectFundingAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select a funding account'**
  String get creditCard_selectFundingAccount;

  /// No description provided for @presets_presetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Preset updated'**
  String get presets_presetUpdated;

  /// No description provided for @presets_presetAdded.
  ///
  /// In en, this message translates to:
  /// **'Preset added'**
  String get presets_presetAdded;

  /// No description provided for @presets_presetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get presets_presetDeleted;

  /// No description provided for @transactions_deletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 item} other{Deleted {countText} items}}'**
  String transactions_deletedCount(int count, String countText);

  /// No description provided for @split_atLeastTwoCategories.
  ///
  /// In en, this message translates to:
  /// **'At least 2 categories required for split.'**
  String get split_atLeastTwoCategories;

  /// No description provided for @split_categoryAndAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Each split item must have a category and amount > {zero}.'**
  String split_categoryAndAmountRequired(String zero);

  /// No description provided for @presets_addQuickPresets.
  ///
  /// In en, this message translates to:
  /// **'Add 1-Tap Quick Presets'**
  String get presets_addQuickPresets;

  /// No description provided for @presets_quickPresetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Log frequent coffees, commute, or meals with one tap'**
  String get presets_quickPresetsDesc;

  /// No description provided for @presets_loggedPreset.
  ///
  /// In en, this message translates to:
  /// **'Logged {title} ({amount})'**
  String presets_loggedPreset(String title, String amount);

  /// No description provided for @presets_createPreset.
  ///
  /// In en, this message translates to:
  /// **'Create template'**
  String get presets_createPreset;

  /// No description provided for @presets_editQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get presets_editQuickPreset;

  /// No description provided for @presets_newQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get presets_newQuickPreset;

  /// No description provided for @savings_addContribution.
  ///
  /// In en, this message translates to:
  /// **'Add Contribution'**
  String get savings_addContribution;

  /// No description provided for @savings_withdrawFromGoal.
  ///
  /// In en, this message translates to:
  /// **'Withdraw from Goal'**
  String get savings_withdrawFromGoal;

  /// No description provided for @savings_contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get savings_contribution;

  /// No description provided for @savings_withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get savings_withdrawal;

  /// No description provided for @savings_unknownAccount.
  ///
  /// In en, this message translates to:
  /// **'Unknown Account'**
  String get savings_unknownAccount;

  /// No description provided for @savings_fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get savings_fromAccount;

  /// No description provided for @savings_toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get savings_toAccount;

  /// No description provided for @presets_quickLog.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get presets_quickLog;

  /// No description provided for @accounts_dueOnDay.
  ///
  /// In en, this message translates to:
  /// **'Due on {day}'**
  String accounts_dueOnDay(String day);

  /// No description provided for @accounts_cannotDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Cannot Delete Account'**
  String get accounts_cannotDeleteAccount;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @payment_noTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'No transaction'**
  String get payment_noTransactionTitle;

  /// No description provided for @payment_noTransactionBody.
  ///
  /// In en, this message translates to:
  /// **'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.'**
  String get payment_noTransactionBody;

  /// No description provided for @certificates_title.
  ///
  /// In en, this message translates to:
  /// **'Time Deposits & Certificates'**
  String get certificates_title;

  /// No description provided for @certificates_addCertificate.
  ///
  /// In en, this message translates to:
  /// **'Add Certificate'**
  String get certificates_addCertificate;

  /// No description provided for @certificates_editCertificate.
  ///
  /// In en, this message translates to:
  /// **'Edit Certificate'**
  String get certificates_editCertificate;

  /// No description provided for @certificates_noCertificates.
  ///
  /// In en, this message translates to:
  /// **'No Certificates Yet'**
  String get certificates_noCertificates;

  /// No description provided for @certificates_noCertificatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your high-yield certificates, deposits, and auto-collected interest returns.'**
  String get certificates_noCertificatesDesc;

  /// No description provided for @certificates_details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get certificates_details;

  /// No description provided for @certificates_perAnnum.
  ///
  /// In en, this message translates to:
  /// **'p.a.'**
  String get certificates_perAnnum;

  /// No description provided for @certificates_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get certificates_active;

  /// No description provided for @certificates_matured.
  ///
  /// In en, this message translates to:
  /// **'Matured'**
  String get certificates_matured;

  /// No description provided for @certificates_amount.
  ///
  /// In en, this message translates to:
  /// **'Principal Amount'**
  String get certificates_amount;

  /// No description provided for @certificates_collectionType.
  ///
  /// In en, this message translates to:
  /// **'Interest Collection'**
  String get certificates_collectionType;

  /// No description provided for @certificates_collectedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Collected So Far'**
  String get certificates_collectedSoFar;

  /// No description provided for @certificates_expectedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Expected Return'**
  String get certificates_expectedTotal;

  /// No description provided for @certificates_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get certificates_startDate;

  /// No description provided for @certificates_endDate.
  ///
  /// In en, this message translates to:
  /// **'Maturity Date'**
  String get certificates_endDate;

  /// No description provided for @certificates_redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem Certificate'**
  String get certificates_redeem;

  /// No description provided for @certificates_redeemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to redeem \"{name}\"? The principal of {amount} will be returned to your bank account.'**
  String certificates_redeemConfirm(String name, String amount);

  /// No description provided for @certificates_redeemedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate redeemed and principal returned successfully.'**
  String get certificates_redeemedSuccess;

  /// No description provided for @certificates_name.
  ///
  /// In en, this message translates to:
  /// **'Certificate Name'**
  String get certificates_name;

  /// No description provided for @certificates_interestRate.
  ///
  /// In en, this message translates to:
  /// **'Annual Interest Rate (%)'**
  String get certificates_interestRate;

  /// No description provided for @certificates_linkedBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account'**
  String get certificates_linkedBankAccount;

  /// No description provided for @certificates_periodicYield.
  ///
  /// In en, this message translates to:
  /// **'Periodic Interest Return'**
  String get certificates_periodicYield;

  /// No description provided for @certificates_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payout Reminder Notification'**
  String get certificates_paymentReminder;

  /// No description provided for @certificates_reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get certificates_reminderTime;

  /// No description provided for @certificates_reminder2DaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Reminder 2 days before'**
  String get certificates_reminder2DaysBefore;

  /// No description provided for @certificates_deleteCertificate.
  ///
  /// In en, this message translates to:
  /// **'Delete Certificate'**
  String get certificates_deleteCertificate;

  /// No description provided for @certificates_confirmDeleteCertificate.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this certificate? All associated deposit and interest transactions will be removed and money returned to your account.'**
  String get certificates_confirmDeleteCertificate;

  /// No description provided for @certificates_deleted.
  ///
  /// In en, this message translates to:
  /// **'Certificate deleted'**
  String get certificates_deleted;

  /// No description provided for @onboarding_stayOnTopOfFinances.
  ///
  /// In en, this message translates to:
  /// **'Stay on Top of Your Finances'**
  String get onboarding_stayOnTopOfFinances;

  /// No description provided for @onboarding_stayOnTopOfFinancesDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable timely reminders so you never miss a payment, overdue bill, or budget threshold.'**
  String get onboarding_stayOnTopOfFinancesDesc;

  /// No description provided for @onboarding_featureBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill & Due Date Reminders'**
  String get onboarding_featureBillTitle;

  /// No description provided for @onboarding_featureBillDesc.
  ///
  /// In en, this message translates to:
  /// **'Get alerted before credit card statement dates and loan installments are due.'**
  String get onboarding_featureBillDesc;

  /// No description provided for @onboarding_featureBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Tracking Alerts'**
  String get onboarding_featureBudgetTitle;

  /// No description provided for @onboarding_featureBudgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive alerts when you reach {low}% or {high}% of your category spending limit.'**
  String onboarding_featureBudgetDesc(String low, String high);

  /// No description provided for @onboarding_featureRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring Subscriptions'**
  String get onboarding_featureRecurringTitle;

  /// No description provided for @onboarding_featureRecurringDesc.
  ///
  /// In en, this message translates to:
  /// **'Stay informed before recurring bills and memberships auto-renew.'**
  String get onboarding_featureRecurringDesc;

  /// No description provided for @onboarding_allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get onboarding_allowNotifications;

  /// No description provided for @onboarding_maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get onboarding_maybeLater;

  /// No description provided for @categories_subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get categories_subcategories;

  /// No description provided for @categories_addSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Add Subcategory'**
  String get categories_addSubcategory;

  /// No description provided for @categories_parentCategory.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get categories_parentCategory;

  /// No description provided for @categories_noneRoot.
  ///
  /// In en, this message translates to:
  /// **'None (Top-Level Category)'**
  String get categories_noneRoot;

  /// No description provided for @categories_loadDefaults.
  ///
  /// In en, this message translates to:
  /// **'Load Default Subcategories'**
  String get categories_loadDefaults;

  /// No description provided for @categories_defaultsLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded {count} default subcategories'**
  String categories_defaultsLoaded(String count);

  /// No description provided for @categories_defaultsAlreadyLoaded.
  ///
  /// In en, this message translates to:
  /// **'Default subcategories are already loaded'**
  String get categories_defaultsAlreadyLoaded;

  /// No description provided for @statistics_byCategory.
  ///
  /// In en, this message translates to:
  /// **'By Category'**
  String get statistics_byCategory;

  /// No description provided for @statistics_bySubcategory.
  ///
  /// In en, this message translates to:
  /// **'By Subcategory'**
  String get statistics_bySubcategory;

  /// No description provided for @backup_importFromTrackWallet.
  ///
  /// In en, this message translates to:
  /// **'Import from TrackWallet (.csv)'**
  String get backup_importFromTrackWallet;

  /// No description provided for @backup_importedTransactions.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} transactions successfully!'**
  String backup_importedTransactions(String count);

  /// No description provided for @onboarding_restoreTrackWallet.
  ///
  /// In en, this message translates to:
  /// **'Import from TrackWallet (.csv)'**
  String get onboarding_restoreTrackWallet;

  /// No description provided for @transfer_categoryLocked.
  ///
  /// In en, this message translates to:
  /// **'Transfers between accounts - a locked category, applied to every transfer'**
  String get transfer_categoryLocked;

  /// No description provided for @loans_noLoans.
  ///
  /// In en, this message translates to:
  /// **'No loans tracked yet'**
  String get loans_noLoans;

  /// No description provided for @loans_noLoansSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to track mortgages, personal loans, or installments'**
  String get loans_noLoansSub;

  /// No description provided for @certificates_noCertificatesSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to track bank certificates and fixed deposits'**
  String get certificates_noCertificatesSub;

  /// No description provided for @common_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get common_undo;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get common_required;

  /// No description provided for @common_invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get common_invalid;

  /// No description provided for @common_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// No description provided for @common_on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get common_on;

  /// No description provided for @upcoming_sectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming_sectionTitle;

  /// No description provided for @chip_split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get chip_split;

  /// No description provided for @coming_moreCount.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String coming_moreCount(String count);

  /// No description provided for @coming_soonTitle.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get coming_soonTitle;

  /// No description provided for @coming_soonLine.
  ///
  /// In en, this message translates to:
  /// **'{count} due soon'**
  String coming_soonLine(String count);

  /// No description provided for @coming_title.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get coming_title;

  /// No description provided for @coming_line.
  ///
  /// In en, this message translates to:
  /// **'{count} coming'**
  String coming_line(String count);

  /// No description provided for @upcoming_pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get upcoming_pay;

  /// No description provided for @upcoming_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get upcoming_edit;

  /// No description provided for @upcoming_deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get upcoming_deposit;

  /// No description provided for @acct_groupCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get acct_groupCash;

  /// No description provided for @acct_groupBanks.
  ///
  /// In en, this message translates to:
  /// **'Banks'**
  String get acct_groupBanks;

  /// No description provided for @acct_groupSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get acct_groupSavings;

  /// No description provided for @acct_groupWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get acct_groupWallets;

  /// No description provided for @acct_groupCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get acct_groupCards;

  /// No description provided for @acct_groupPaylater.
  ///
  /// In en, this message translates to:
  /// **'Pay later'**
  String get acct_groupPaylater;

  /// No description provided for @acct_groupGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get acct_groupGold;

  /// No description provided for @bill_peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String bill_peopleCount(Object count);

  /// No description provided for @common_enabledAt.
  ///
  /// In en, this message translates to:
  /// **'Enabled ({time})'**
  String common_enabledAt(String time);

  /// No description provided for @common_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get common_disabled;

  /// No description provided for @freq_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freq_daily;

  /// No description provided for @freq_yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get freq_yearly;

  /// No description provided for @recurring_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers ({count})'**
  String recurring_transfers(Object count);

  /// No description provided for @recurring_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get recurring_transfer;

  /// No description provided for @recurring_transferCaps.
  ///
  /// In en, this message translates to:
  /// **'TRANSFER'**
  String get recurring_transferCaps;

  /// No description provided for @recurring_noRecurringTransfers.
  ///
  /// In en, this message translates to:
  /// **'No recurring transfers'**
  String get recurring_noRecurringTransfers;

  /// No description provided for @recurring_subtitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subscriptions & recurring'**
  String recurring_subtitleCount(String count);

  /// No description provided for @recurring_perWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} / week'**
  String recurring_perWeek(String amount);

  /// No description provided for @recurring_perMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get recurring_perMonth;

  /// No description provided for @recurring_fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get recurring_fromAccount;

  /// No description provided for @recurring_toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get recurring_toAccount;

  /// No description provided for @recurring_targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target Amount ({currency})'**
  String recurring_targetAmount(String currency);

  /// No description provided for @recurring_autoPayAt.
  ///
  /// In en, this message translates to:
  /// **'Auto Pay at'**
  String get recurring_autoPayAt;

  /// No description provided for @recurring_autoPayOnDueDate.
  ///
  /// In en, this message translates to:
  /// **'Auto pay on Due date'**
  String get recurring_autoPayOnDueDate;

  /// No description provided for @recurring_autoPayEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically recorded on due date'**
  String get recurring_autoPayEnabledSub;

  /// No description provided for @recurring_autoPayDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically record this payment when due'**
  String get recurring_autoPayDisabledSub;

  /// No description provided for @recurring_autoPayTime.
  ///
  /// In en, this message translates to:
  /// **'Auto pay time'**
  String get recurring_autoPayTime;

  /// No description provided for @recurring_reminderEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get recurring_reminderEnabledSub;

  /// No description provided for @recurring_reminderDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Get notified when a payment is due'**
  String get recurring_reminderDisabledSub;

  /// No description provided for @recurring_earlyReminderEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'Extra heads-up 2 days early at the same time'**
  String get recurring_earlyReminderEnabledSub;

  /// No description provided for @recurring_earlyReminderDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Also get notified 2 days before the due date'**
  String get recurring_earlyReminderDisabledSub;

  /// No description provided for @recurring_addRecurringBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Recurring'**
  String get recurring_addRecurringBtn;

  /// No description provided for @recurring_paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get recurring_paymentDetails;

  /// No description provided for @recurring_linkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Account'**
  String get recurring_linkedAccount;

  /// No description provided for @recurring_deletedAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleted Account'**
  String get recurring_deletedAccount;

  /// No description provided for @recurring_frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get recurring_frequency;

  /// No description provided for @recurring_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get recurring_type;

  /// No description provided for @recurring_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get recurring_startDate;

  /// No description provided for @recurring_nextDueDate.
  ///
  /// In en, this message translates to:
  /// **'Next Due Date'**
  String get recurring_nextDueDate;

  /// No description provided for @recurring_autoPay.
  ///
  /// In en, this message translates to:
  /// **'Auto Pay'**
  String get recurring_autoPay;

  /// No description provided for @recurring_reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get recurring_reminder;

  /// No description provided for @recurring_endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get recurring_endDate;

  /// No description provided for @recurring_totalValue.
  ///
  /// In en, this message translates to:
  /// **'Total Value'**
  String get recurring_totalValue;

  /// No description provided for @recurring_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get recurring_notes;

  /// No description provided for @recurring_amountVaries.
  ///
  /// In en, this message translates to:
  /// **'Varies'**
  String get recurring_amountVaries;

  /// No description provided for @recurring_upcomingPayments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Payments'**
  String get recurring_upcomingPayments;

  /// No description provided for @recurring_remainingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String recurring_remainingCount(String count);

  /// No description provided for @recurring_allInstallmentsCompleted.
  ///
  /// In en, this message translates to:
  /// **'All installments completed'**
  String get recurring_allInstallmentsCompleted;

  /// No description provided for @recurring_installmentOf.
  ///
  /// In en, this message translates to:
  /// **'#{num} of {total}'**
  String recurring_installmentOf(String num, String total);

  /// No description provided for @recurring_paymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment Paid'**
  String get recurring_paymentPaid;

  /// No description provided for @recurring_paymentSkipped.
  ///
  /// In en, this message translates to:
  /// **'Payment Skipped'**
  String get recurring_paymentSkipped;

  /// No description provided for @presets_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get presets_transfer;

  /// No description provided for @presets_selectDifferentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Please select different source and destination accounts.'**
  String get presets_selectDifferentAccounts;

  /// No description provided for @presets_targetAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Target Amount in {currency} (Optional)'**
  String presets_targetAmountOptional(String currency);

  /// No description provided for @transactions_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transactions_transfers;

  /// No description provided for @transactions_selectedItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item selected} other{{countText} items selected}}'**
  String transactions_selectedItemsCount(int count, String countText);

  /// No description provided for @transactions_dateRangeAny.
  ///
  /// In en, this message translates to:
  /// **'Any period'**
  String get transactions_dateRangeAny;

  /// No description provided for @transactions_dateRange.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get transactions_dateRange;

  /// No description provided for @transactions_dateRangeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear period'**
  String get transactions_dateRangeClear;

  /// No description provided for @transactions_entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{countText} entries}}'**
  String transactions_entriesCount(int count, String countText);

  /// No description provided for @transactions_dayEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{countText} entries}}'**
  String transactions_dayEntries(int count, String countText);

  /// No description provided for @transactions_splitBadge.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get transactions_splitBadge;

  /// No description provided for @transactions_splitParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{countText} parts}}'**
  String transactions_splitParts(int count, String countText);

  /// No description provided for @transactions_repeatsBadge.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get transactions_repeatsBadge;

  /// No description provided for @transactions_feeTag.
  ///
  /// In en, this message translates to:
  /// **'Fee {amount}'**
  String transactions_feeTag(String amount);

  /// No description provided for @transactions_transferRoute.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String transactions_transferRoute(String from, String to);

  /// No description provided for @transactions_loanReceived.
  ///
  /// In en, this message translates to:
  /// **'Loan received'**
  String get transactions_loanReceived;

  /// No description provided for @transactions_certificateTag.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get transactions_certificateTag;

  /// No description provided for @transactions_debtsSection.
  ///
  /// In en, this message translates to:
  /// **'Debts & lending'**
  String get transactions_debtsSection;

  /// No description provided for @transactions_moreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get transactions_moreFilters;

  /// No description provided for @transactions_instalmentsFilter.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get transactions_instalmentsFilter;

  /// No description provided for @transactions_clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get transactions_clearSelection;

  /// No description provided for @transactions_transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Transaction'**
  String get transactions_transferTitle;

  /// No description provided for @transactions_transferBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction is part of an account transfer. Individual legs cannot be modified directly to preserve balance integrity. Would you like to delete this transfer?'**
  String get transactions_transferBody;

  /// No description provided for @transactions_deleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete Transfer'**
  String get transactions_deleteTransfer;

  /// No description provided for @transactions_transferDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transfer deleted'**
  String get transactions_transferDeleted;

  /// No description provided for @transactions_certTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate Transaction'**
  String get transactions_certTitle;

  /// No description provided for @transactions_certBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction is linked to a time deposit / certificate. To keep principal and yield ledgers in sync, manage it from the Certificates screen.'**
  String get transactions_certBody;

  /// No description provided for @transactions_viewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View Certificate'**
  String get transactions_viewCertificate;

  /// No description provided for @transactions_openCertificates.
  ///
  /// In en, this message translates to:
  /// **'Open Certificates'**
  String get transactions_openCertificates;

  /// No description provided for @transactions_loanFallback.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get transactions_loanFallback;

  /// No description provided for @transactions_loanPayment.
  ///
  /// In en, this message translates to:
  /// **'Loan Payment'**
  String get transactions_loanPayment;

  /// No description provided for @transactions_goalContribution.
  ///
  /// In en, this message translates to:
  /// **'Goal Contribution'**
  String get transactions_goalContribution;

  /// No description provided for @transactions_goalWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Goal Withdrawal'**
  String get transactions_goalWithdrawal;

  /// No description provided for @calendar_repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get calendar_repayment;

  /// No description provided for @calendar_transfersDue.
  ///
  /// In en, this message translates to:
  /// **'Recurring Transfers Due'**
  String get calendar_transfersDue;

  /// No description provided for @accounts_subtitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{countText} accounts}}'**
  String accounts_subtitleCount(int count, String countText);

  /// No description provided for @accounts_tabAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts_tabAccounts;

  /// No description provided for @accounts_tabCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get accounts_tabCards;

  /// No description provided for @accounts_addCardBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get accounts_addCardBtn;

  /// No description provided for @accounts_addNewCardBtn.
  ///
  /// In en, this message translates to:
  /// **'Add New Card'**
  String get accounts_addNewCardBtn;

  /// No description provided for @accounts_editCard.
  ///
  /// In en, this message translates to:
  /// **'Edit Card'**
  String get accounts_editCard;

  /// No description provided for @accounts_cardNameHint.
  ///
  /// In en, this message translates to:
  /// **'Card Name (e.g. Visa Platinum)'**
  String get accounts_cardNameHint;

  /// No description provided for @accounts_debitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit Card'**
  String get accounts_debitCard;

  /// No description provided for @accounts_prepaidCard.
  ///
  /// In en, this message translates to:
  /// **'Prepaid Card'**
  String get accounts_prepaidCard;

  /// No description provided for @accounts_pinToWidget.
  ///
  /// In en, this message translates to:
  /// **'Pin to Widget'**
  String get accounts_pinToWidget;

  /// No description provided for @accounts_unpinFromWidget.
  ///
  /// In en, this message translates to:
  /// **'Unpin from Widget'**
  String get accounts_unpinFromWidget;

  /// No description provided for @accounts_maxPinnedWarning.
  ///
  /// In en, this message translates to:
  /// **'You cannot pin more than {count} accounts'**
  String accounts_maxPinnedWarning(String count);

  /// No description provided for @accounts_selectLinkedBank.
  ///
  /// In en, this message translates to:
  /// **'Please select a linked bank account for this debit card.'**
  String get accounts_selectLinkedBank;

  /// No description provided for @accounts_debitSharesBalance.
  ///
  /// In en, this message translates to:
  /// **'Debit cards share balance with their linked bank account.'**
  String get accounts_debitSharesBalance;

  /// No description provided for @accounts_linkedBankRequired.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account (Required)'**
  String get accounts_linkedBankRequired;

  /// No description provided for @accounts_amountCurrentlyOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount Currently Owed'**
  String get accounts_amountCurrentlyOwed;

  /// No description provided for @accounts_initialAmountOwed.
  ///
  /// In en, this message translates to:
  /// **'Initial Amount Owed'**
  String get accounts_initialAmountOwed;

  /// No description provided for @accounts_cardDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Saved as debt on this card'**
  String get accounts_cardDebtHint;

  /// No description provided for @accounts_nextCycleCloses.
  ///
  /// In en, this message translates to:
  /// **'Next cycle closes around day {day}'**
  String accounts_nextCycleCloses(String day);

  /// No description provided for @accounts_spotPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Spot price ({karat}k gold/g)'**
  String accounts_spotPriceLabel(String karat);

  /// No description provided for @accounts_weightTimesPurity.
  ///
  /// In en, this message translates to:
  /// **'Weight × purity'**
  String get accounts_weightTimesPurity;

  /// No description provided for @accounts_blockDeleteRecurring.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active recurring payments. Please reassign or delete them first.'**
  String accounts_blockDeleteRecurring(String count);

  /// No description provided for @accounts_blockDeleteLoans.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active loans. Please reassign or delete them first.'**
  String accounts_blockDeleteLoans(String count);

  /// No description provided for @accounts_blockDeleteCertificates.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active certificates. Please redeem or delete them first.'**
  String accounts_blockDeleteCertificates(String count);

  /// No description provided for @accounts_blockDeleteLended.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} unsettled lend/borrow records. Please settle them first.'**
  String accounts_blockDeleteLended(String count);

  /// No description provided for @accounts_blockDeleteSavings.
  ///
  /// In en, this message translates to:
  /// **'Account is referenced by {count} savings contributions. Please reassign or delete them first.'**
  String accounts_blockDeleteSavings(String count);

  /// No description provided for @accounts_blockDeletePresets.
  ///
  /// In en, this message translates to:
  /// **'Account is used by {count} transaction presets. Please reassign or delete them first.'**
  String accounts_blockDeletePresets(String count);

  /// No description provided for @accounts_blockDeleteCards.
  ///
  /// In en, this message translates to:
  /// **'Account is linked to {count} cards. Please unlink or delete them first.'**
  String accounts_blockDeleteCards(String count);

  /// No description provided for @add_transaction_selectAccountOrCard.
  ///
  /// In en, this message translates to:
  /// **'Please select an account or card.'**
  String get add_transaction_selectAccountOrCard;

  /// No description provided for @add_transaction_balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get add_transaction_balanced;

  /// No description provided for @add_transaction_similarExists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{A similar transaction already exists:} other{{countText} similar transactions already exist:}}'**
  String add_transaction_similarExists(int count, String countText);

  /// No description provided for @budget_goalsCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{budgets} budgets · {goals} goals'**
  String budget_goalsCountSubtitle(String budgets, String goals);

  /// No description provided for @budget_savingsGoalsCaps.
  ///
  /// In en, this message translates to:
  /// **'SAVINGS GOALS'**
  String get budget_savingsGoalsCaps;

  /// No description provided for @budget_percentSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent} saved'**
  String budget_percentSaved(String percent);

  /// No description provided for @budget_ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {amount} target'**
  String budget_ofTarget(String amount);

  /// No description provided for @budget_goalsTab.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get budget_goalsTab;

  /// No description provided for @budget_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get budget_completed;

  /// No description provided for @savings_newGoal.
  ///
  /// In en, this message translates to:
  /// **'New Savings Goal'**
  String get savings_newGoal;

  /// No description provided for @savings_editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit Savings Goal'**
  String get savings_editGoal;

  /// No description provided for @certificates_activePrincipal.
  ///
  /// In en, this message translates to:
  /// **'Active Principal'**
  String get certificates_activePrincipal;

  /// No description provided for @certificates_activeCount.
  ///
  /// In en, this message translates to:
  /// **'Active Count'**
  String get certificates_activeCount;

  /// No description provided for @certificates_linkedBank.
  ///
  /// In en, this message translates to:
  /// **'Linked: {name}'**
  String certificates_linkedBank(String name);

  /// No description provided for @certificates_yieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Yield: {amount} ({type})'**
  String certificates_yieldSummary(String amount, String type);

  /// No description provided for @certificates_maturesOn.
  ///
  /// In en, this message translates to:
  /// **'Matures: {date}'**
  String certificates_maturesOn(String date);

  /// No description provided for @certificates_settledCaps.
  ///
  /// In en, this message translates to:
  /// **'SETTLED'**
  String get certificates_settledCaps;

  /// No description provided for @certificates_activeCaps.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get certificates_activeCaps;

  /// No description provided for @certificates_annualRate.
  ///
  /// In en, this message translates to:
  /// **'Annual Rate'**
  String get certificates_annualRate;

  /// No description provided for @certificates_periodicYieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Periodic Yield'**
  String get certificates_periodicYieldLabel;

  /// No description provided for @certificates_maturedAndSettled.
  ///
  /// In en, this message translates to:
  /// **'Certificate Matured & Settled'**
  String get certificates_maturedAndSettled;

  /// No description provided for @certificates_payoutOverride.
  ///
  /// In en, this message translates to:
  /// **'Payout (override)'**
  String get certificates_payoutOverride;

  /// No description provided for @certificates_dayRange.
  ///
  /// In en, this message translates to:
  /// **'Day ({from}-{to})'**
  String certificates_dayRange(String from, String to);

  /// No description provided for @certificates_noBankAccounts.
  ///
  /// In en, this message translates to:
  /// **'No Bank Accounts available. Please create a bank account to receive payouts.'**
  String get certificates_noBankAccounts;

  /// No description provided for @certificates_selectLinkedBank.
  ///
  /// In en, this message translates to:
  /// **'Please select a linked Bank Account.'**
  String get certificates_selectLinkedBank;

  /// No description provided for @creditCard_noFundingAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank or cash accounts available to fund payment.'**
  String get creditCard_noFundingAccounts;

  /// No description provided for @creditCard_processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get creditCard_processing;

  /// No description provided for @creditCard_payAmountBtn.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String creditCard_payAmountBtn(String amount);

  /// No description provided for @insights_loanPaymentsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Debt / Loan Payments in Period'**
  String get insights_loanPaymentsThisMonth;

  /// No description provided for @insights_spendingForecast.
  ///
  /// In en, this message translates to:
  /// **'Spending Forecast'**
  String get insights_spendingForecast;

  /// No description provided for @insights_forecastPrefix.
  ///
  /// In en, this message translates to:
  /// **'At this rate, you\'ll spend '**
  String get insights_forecastPrefix;

  /// No description provided for @insights_forecastSuffix.
  ///
  /// In en, this message translates to:
  /// **' by the end of {month} — {days} days left.'**
  String insights_forecastSuffix(String month, String days);

  /// No description provided for @insights_periodVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'{current} vs {previous}'**
  String insights_periodVsPrevious(String current, String previous);

  /// No description provided for @insights_forecastSuffixPeriod.
  ///
  /// In en, this message translates to:
  /// **' by the end of this period — {days} days left.'**
  String insights_forecastSuffixPeriod(String days);

  /// No description provided for @insights_forecastDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Projection based on spending so far, doesn\'t include upcoming recurring bills.'**
  String get insights_forecastDisclaimer;

  /// No description provided for @insights_forecastAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Based on the first {days} days — accuracy improves as the period goes on.'**
  String insights_forecastAccuracy(String days);

  /// No description provided for @insights_projAmount.
  ///
  /// In en, this message translates to:
  /// **'Proj: {amount}'**
  String insights_projAmount(String amount);

  /// No description provided for @insights_projOfBudget.
  ///
  /// In en, this message translates to:
  /// **' ({percent} of budget)'**
  String insights_projOfBudget(String percent);

  /// No description provided for @insights_outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get insights_outstanding;

  /// No description provided for @insights_monthlyObligation.
  ///
  /// In en, this message translates to:
  /// **'Monthly Obligation'**
  String get insights_monthlyObligation;

  /// No description provided for @loans_principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get loans_principal;

  /// No description provided for @loans_interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate'**
  String get loans_interestRate;

  /// No description provided for @loans_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get loans_duration;

  /// No description provided for @loans_transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer Loan Amount To'**
  String get loans_transferTo;

  /// No description provided for @loans_payFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay Installments From'**
  String get loans_payFrom;

  /// No description provided for @loans_dueDayTime.
  ///
  /// In en, this message translates to:
  /// **'Due: Day {day} @ {time}'**
  String loans_dueDayTime(String day, String time);

  /// No description provided for @more_activeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String more_activeCount(String count);

  /// No description provided for @more_toolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} financial tools & preferences'**
  String more_toolsSubtitle(String count);

  /// No description provided for @more_totalWealthCaps.
  ///
  /// In en, this message translates to:
  /// **'TOTAL WEALTH'**
  String get more_totalWealthCaps;

  /// No description provided for @more_liveNetWorthSub.
  ///
  /// In en, this message translates to:
  /// **'Live aggregated net worth across all holdings'**
  String get more_liveNetWorthSub;

  /// No description provided for @more_assetsAmount.
  ///
  /// In en, this message translates to:
  /// **'Assets: {amount}'**
  String more_assetsAmount(String amount);

  /// No description provided for @more_liabilitiesAmount.
  ///
  /// In en, this message translates to:
  /// **'Liabilities: {amount}'**
  String more_liabilitiesAmount(String amount);

  /// No description provided for @netWorth_debtFree.
  ///
  /// In en, this message translates to:
  /// **'Debt-free'**
  String get netWorth_debtFree;

  /// No description provided for @netWorth_showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get netWorth_showLess;

  /// No description provided for @netWorth_showAll.
  ///
  /// In en, this message translates to:
  /// **'Show All ({count})'**
  String netWorth_showAll(String count);

  /// No description provided for @netWorth_zeroLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Zero liabilities recorded — {zero} in total. This counts card debt, loan balances, borrowed money and instalments still to be billed.'**
  String netWorth_zeroLiabilities(String zero);

  /// No description provided for @netWorth_lentDebts.
  ///
  /// In en, this message translates to:
  /// **'Lent/Debts'**
  String get netWorth_lentDebts;

  /// No description provided for @netWorth_snapBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets: {assets} · Accounts: {accounts}'**
  String netWorth_snapBreakdown(String assets, String accounts);

  /// No description provided for @onboarding_nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get onboarding_nameRequired;

  /// No description provided for @onboarding_popularCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Popular Currencies'**
  String get onboarding_popularCurrencies;

  /// No description provided for @onboarding_debitCardNextStep.
  ///
  /// In en, this message translates to:
  /// **'You can add a debit card for this bank account in the next step'**
  String get onboarding_debitCardNextStep;

  /// No description provided for @onboarding_addDebitCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Debit Card'**
  String get onboarding_addDebitCardTitle;

  /// No description provided for @onboarding_addDebitCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Link a debit card to your new bank account for effortless expense tracking.'**
  String get onboarding_addDebitCardDesc;

  /// No description provided for @onboarding_cardName.
  ///
  /// In en, this message translates to:
  /// **'Card Name'**
  String get onboarding_cardName;

  /// No description provided for @onboarding_cardholderName.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get onboarding_cardholderName;

  /// No description provided for @onboarding_last4Digits.
  ///
  /// In en, this message translates to:
  /// **'Last {digits} Digits'**
  String onboarding_last4Digits(String digits);

  /// No description provided for @onboarding_cardColor.
  ///
  /// In en, this message translates to:
  /// **'Card Color'**
  String get onboarding_cardColor;

  /// No description provided for @wrapped_zeroSpendOfDays.
  ///
  /// In en, this message translates to:
  /// **'of {total} days with zero spend'**
  String wrapped_zeroSpendOfDays(String total);

  /// No description provided for @wrapped_savingsRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get wrapped_savingsRateLabel;

  /// No description provided for @wrapped_topCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Top Category'**
  String get wrapped_topCategoryLabel;

  /// No description provided for @wrapped_zeroSpendDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Zero-Spend Days'**
  String get wrapped_zeroSpendDaysLabel;

  /// No description provided for @wrapped_footerTag.
  ///
  /// In en, this message translates to:
  /// **'★ Private & Offline Financial Mastery ★'**
  String get wrapped_footerTag;

  /// No description provided for @yearly_tapToExpand.
  ///
  /// In en, this message translates to:
  /// **'Tap to expand'**
  String get yearly_tapToExpand;

  /// No description provided for @yearly_noDataBadge.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get yearly_noDataBadge;

  /// No description provided for @export_formatHeader.
  ///
  /// In en, this message translates to:
  /// **'EXPORT FORMAT'**
  String get export_formatHeader;

  /// No description provided for @export_pdfPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {range}'**
  String export_pdfPeriod(String range);

  /// No description provided for @export_pdfCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency: {currency}'**
  String export_pdfCurrency(String currency);

  /// No description provided for @export_pdfGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String export_pdfGenerated(String date);

  /// No description provided for @export_pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String export_pdfPageOf(String page, String total);

  /// No description provided for @export_pdfTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get export_pdfTotalAssets;

  /// No description provided for @export_pdfTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get export_pdfTotalLiabilities;

  /// No description provided for @export_pdfCurrentNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Current Net Worth'**
  String get export_pdfCurrentNetWorth;

  /// No description provided for @export_pdfCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get export_pdfCategory;

  /// No description provided for @export_pdfAmountHeader.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String export_pdfAmountHeader(String currency);

  /// No description provided for @export_pdfPercentOfExpenses.
  ///
  /// In en, this message translates to:
  /// **'% of Total Expenses'**
  String get export_pdfPercentOfExpenses;

  /// No description provided for @backup_encryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get backup_encryptedTitle;

  /// No description provided for @backup_encryptedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used to encrypt this backup file:'**
  String get backup_encryptedPrompt;

  /// No description provided for @backup_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backup_password;

  /// No description provided for @backup_confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get backup_confirmPassword;

  /// No description provided for @backup_decryptContinue.
  ///
  /// In en, this message translates to:
  /// **'Decrypt & Continue'**
  String get backup_decryptContinue;

  /// No description provided for @backup_chooseRestoreMode.
  ///
  /// In en, this message translates to:
  /// **'Choose Restore Mode'**
  String get backup_chooseRestoreMode;

  /// No description provided for @backup_chooseRestoreModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Select whether you want to restore the entire backup or only specific financial data.'**
  String get backup_chooseRestoreModeDesc;

  /// No description provided for @backup_selectiveRestore.
  ///
  /// In en, this message translates to:
  /// **'Selective Restore'**
  String get backup_selectiveRestore;

  /// No description provided for @backup_selectiveRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose specific entities without erasing your other data or settings.'**
  String get backup_selectiveRestoreDesc;

  /// No description provided for @backup_fullRestore.
  ///
  /// In en, this message translates to:
  /// **'Full Restore'**
  String get backup_fullRestore;

  /// No description provided for @backup_fullRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Completely replaces all current database tables and settings with backup data.'**
  String get backup_fullRestoreDesc;

  /// No description provided for @backup_selectiveBackup.
  ///
  /// In en, this message translates to:
  /// **'Selective Backup'**
  String get backup_selectiveBackup;

  /// No description provided for @backup_selectiveBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Selective Backup...'**
  String get backup_selectiveBackupBtn;

  /// No description provided for @backup_selectiveBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the financial data entities you want to export into JSON.'**
  String get backup_selectiveBackupDesc;

  /// No description provided for @backup_selectedRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Selected data restored successfully!'**
  String get backup_selectedRestoredSuccess;

  /// No description provided for @backup_savingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings Goals'**
  String get backup_savingsGoals;

  /// No description provided for @backup_savingsContributions.
  ///
  /// In en, this message translates to:
  /// **'Savings Contributions'**
  String get backup_savingsContributions;

  /// No description provided for @backup_encryptionDisabled.
  ///
  /// In en, this message translates to:
  /// **'Backup encryption disabled'**
  String get backup_encryptionDisabled;

  /// No description provided for @backup_encryptionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Backup encryption enabled'**
  String get backup_encryptionEnabled;

  /// No description provided for @backup_encryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to enable encryption: {error}'**
  String backup_encryptionFailed(String error);

  /// No description provided for @backup_encryptAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt Auto Backups'**
  String get backup_encryptAutoTitle;

  /// No description provided for @backup_encryptAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Protect your auto-backups with AES-GCM-256 encryption. If you forget this password, your backups cannot be restored.'**
  String get backup_encryptAutoDesc;

  /// No description provided for @backup_passwordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get backup_passwordEmpty;

  /// No description provided for @backup_passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get backup_passwordsMismatch;

  /// No description provided for @backup_setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get backup_setPassword;

  /// No description provided for @backup_autoCreated.
  ///
  /// In en, this message translates to:
  /// **'Auto backup created: {file}'**
  String backup_autoCreated(String file);

  /// No description provided for @backup_autoFailed.
  ///
  /// In en, this message translates to:
  /// **'Auto backup failed: {error}'**
  String backup_autoFailed(String error);

  /// No description provided for @backup_nightlySchedule.
  ///
  /// In en, this message translates to:
  /// **'Nightly at ~{time} AM to a chosen folder'**
  String backup_nightlySchedule(String time);

  /// No description provided for @backup_noFolderSelected.
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get backup_noFolderSelected;

  /// No description provided for @backup_keepCopies.
  ///
  /// In en, this message translates to:
  /// **'Keep copies:'**
  String get backup_keepCopies;

  /// No description provided for @backup_encryptAes.
  ///
  /// In en, this message translates to:
  /// **'Encrypt backup (AES-GCM)'**
  String get backup_encryptAes;

  /// No description provided for @backup_failedError.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String backup_failedError(String error);

  /// No description provided for @backup_lastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last: {date} ({kb} KB)'**
  String backup_lastSuccess(String date, String kb);

  /// No description provided for @backup_backingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up...'**
  String get backup_backingUp;

  /// No description provided for @backup_backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back Up Now'**
  String get backup_backUpNow;

  /// No description provided for @backup_androidIdleNote.
  ///
  /// In en, this message translates to:
  /// **'Runs at ~{time} AM. Android may delay it while the phone is idle.'**
  String backup_androidIdleNote(String time);

  /// No description provided for @backup_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get backup_selectAll;

  /// No description provided for @backup_deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get backup_deselectAll;

  /// No description provided for @backup_selectiveSaved.
  ///
  /// In en, this message translates to:
  /// **'Selective backup saved successfully!'**
  String get backup_selectiveSaved;

  /// No description provided for @backup_exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String backup_exportFailed(String error);

  /// No description provided for @backup_exportSelected.
  ///
  /// In en, this message translates to:
  /// **'Export Selected ({count}) Entities'**
  String backup_exportSelected(String count);

  /// No description provided for @backup_restoreSelected.
  ///
  /// In en, this message translates to:
  /// **'Restore Selected ({count}) Entities'**
  String backup_restoreSelected(String count);

  /// No description provided for @backup_selectiveRestoreNote.
  ///
  /// In en, this message translates to:
  /// **'Only the selected items will be restored. Your other accounts, transactions, and settings remain untouched.'**
  String get backup_selectiveRestoreNote;

  /// No description provided for @backup_countInBackup.
  ///
  /// In en, this message translates to:
  /// **'{count} in backup'**
  String backup_countInBackup(String count);

  /// No description provided for @backup_entityTxSplitsPresets.
  ///
  /// In en, this message translates to:
  /// **'Transactions, Splits & Presets'**
  String get backup_entityTxSplitsPresets;

  /// No description provided for @backup_entityRecurringHistory.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments & History'**
  String get backup_entityRecurringHistory;

  /// No description provided for @backup_entityLoansPayments.
  ///
  /// In en, this message translates to:
  /// **'Loans & Payments'**
  String get backup_entityLoansPayments;

  /// No description provided for @backup_entityLentContacts.
  ///
  /// In en, this message translates to:
  /// **'Lent Money & Contacts'**
  String get backup_entityLentContacts;

  /// No description provided for @backup_entityAssetsValuables.
  ///
  /// In en, this message translates to:
  /// **'Assets & Valuables'**
  String get backup_entityAssetsValuables;

  /// No description provided for @backup_entityWishlistGoals.
  ///
  /// In en, this message translates to:
  /// **'Wishlist & Savings Goals'**
  String get backup_entityWishlistGoals;

  /// No description provided for @common_perDay.
  ///
  /// In en, this message translates to:
  /// **'/ day'**
  String get common_perDay;

  /// No description provided for @common_daysShort.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String common_daysShort(String count);

  /// No description provided for @common_splitCaps.
  ///
  /// In en, this message translates to:
  /// **'SPLIT'**
  String get common_splitCaps;

  /// No description provided for @budget_deletedCategory.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String budget_deletedCategory(String name);

  /// No description provided for @loans_paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get loans_paymentDeleted;

  /// No description provided for @loans_editPayment.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get loans_editPayment;

  /// No description provided for @loans_paymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated'**
  String get loans_paymentUpdated;

  /// No description provided for @loans_confirmPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Log this payment?'**
  String get loans_confirmPaymentTitle;

  /// No description provided for @loans_confirmEditPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Save these changes?'**
  String get loans_confirmEditPaymentTitle;

  /// No description provided for @loans_confirmPaymentCharge.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be taken from {account}.'**
  String loans_confirmPaymentCharge(String amount, String account);

  /// No description provided for @loans_confirmPaymentNoCharge.
  ///
  /// In en, this message translates to:
  /// **'No account will be charged.'**
  String get loans_confirmPaymentNoCharge;

  /// No description provided for @loans_confirmPaymentRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining on this loan after the payment: {amount}.'**
  String loans_confirmPaymentRemaining(String amount);

  /// No description provided for @certificates_collectionDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{frequency} (Day {day})'**
  String certificates_collectionDayLabel(String frequency, String day);

  /// No description provided for @add_transaction_duplicateItem.
  ///
  /// In en, this message translates to:
  /// **'• {amount} on {date}{desc}'**
  String add_transaction_duplicateItem(String amount, String date, String desc);

  /// No description provided for @creditCard_billPaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Bill Payment — {name}'**
  String creditCard_billPaymentDesc(String name);

  /// No description provided for @onboarding_defaultBankName.
  ///
  /// In en, this message translates to:
  /// **'Main Bank'**
  String get onboarding_defaultBankName;

  /// No description provided for @onboarding_defaultCardholder.
  ///
  /// In en, this message translates to:
  /// **'QIRSH MEMBER'**
  String get onboarding_defaultCardholder;

  /// No description provided for @onboarding_defaultUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get onboarding_defaultUser;

  /// No description provided for @export_excelSheetName.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get export_excelSheetName;

  /// No description provided for @export_headerDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get export_headerDate;

  /// No description provided for @export_headerDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get export_headerDescription;

  /// No description provided for @export_headerType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get export_headerType;

  /// No description provided for @export_headerAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get export_headerAmount;

  /// No description provided for @export_headerCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get export_headerCurrency;

  /// No description provided for @export_headerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get export_headerAccount;

  /// No description provided for @export_headerCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get export_headerCategory;

  /// No description provided for @export_headerSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get export_headerSubcategory;

  /// No description provided for @export_headerNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get export_headerNote;

  /// No description provided for @cat_food_exp.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get cat_food_exp;

  /// No description provided for @cat_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get cat_transport;

  /// No description provided for @cat_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get cat_shopping;

  /// No description provided for @cat_bills.
  ///
  /// In en, this message translates to:
  /// **'Bills & Utilities'**
  String get cat_bills;

  /// No description provided for @cat_health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get cat_health;

  /// No description provided for @cat_entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get cat_entertainment;

  /// No description provided for @cat_education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get cat_education;

  /// No description provided for @cat_personal.
  ///
  /// In en, this message translates to:
  /// **'Personal Care'**
  String get cat_personal;

  /// No description provided for @cat_salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get cat_salary;

  /// No description provided for @cat_freelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get cat_freelance;

  /// No description provided for @cat_investments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get cat_investments;

  /// No description provided for @cat_gifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get cat_gifts;

  /// No description provided for @cat_other_inc.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get cat_other_inc;

  /// No description provided for @cat_other_exp.
  ///
  /// In en, this message translates to:
  /// **'Other Expense'**
  String get cat_other_exp;

  /// No description provided for @cat_sys_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get cat_sys_transfer;

  /// No description provided for @cat_sys_investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get cat_sys_investment;

  /// No description provided for @sub_groceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get sub_groceries;

  /// No description provided for @sub_restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get sub_restaurants;

  /// No description provided for @sub_delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get sub_delivery;

  /// No description provided for @sub_coffee_tea.
  ///
  /// In en, this message translates to:
  /// **'Coffee & Tea'**
  String get sub_coffee_tea;

  /// No description provided for @sub_fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get sub_fuel;

  /// No description provided for @sub_public_transit.
  ///
  /// In en, this message translates to:
  /// **'Public Transit'**
  String get sub_public_transit;

  /// No description provided for @sub_taxi_ride.
  ///
  /// In en, this message translates to:
  /// **'Taxi & Ride'**
  String get sub_taxi_ride;

  /// No description provided for @sub_maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get sub_maintenance;

  /// No description provided for @sub_parking_tolls.
  ///
  /// In en, this message translates to:
  /// **'Parking & Tolls'**
  String get sub_parking_tolls;

  /// No description provided for @sub_clothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get sub_clothing;

  /// No description provided for @sub_electronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get sub_electronics;

  /// No description provided for @sub_home_furniture.
  ///
  /// In en, this message translates to:
  /// **'Home & Furniture'**
  String get sub_home_furniture;

  /// No description provided for @sub_gifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get sub_gifts;

  /// No description provided for @sub_electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get sub_electricity;

  /// No description provided for @sub_internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get sub_internet;

  /// No description provided for @sub_water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get sub_water;

  /// No description provided for @sub_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get sub_phone;

  /// No description provided for @sub_medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get sub_medicine;

  /// No description provided for @sub_doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get sub_doctor;

  /// No description provided for @sub_movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get sub_movies;

  /// No description provided for @sub_games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get sub_games;

  /// No description provided for @sub_subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get sub_subscriptions;

  /// No description provided for @notif_overBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'🚨 Over Budget'**
  String get notif_overBudgetTitle;

  /// No description provided for @notif_overBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'{category} — {amount} over your {period} limit'**
  String notif_overBudgetBody(String category, String amount, String period);

  /// No description provided for @notif_goalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **' Goal Reached'**
  String get notif_goalReachedTitle;

  /// No description provided for @notif_goalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your goal of {amount} for {name}!'**
  String notif_goalReachedBody(String amount, String name);

  /// No description provided for @notif_certPayoutDueTitle.
  ///
  /// In en, this message translates to:
  /// **'📈 Certificate Payout Due'**
  String get notif_certPayoutDueTitle;

  /// No description provided for @notif_certPayoutUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'📈 Upcoming Certificate Payout'**
  String get notif_certPayoutUpcomingTitle;

  /// No description provided for @notif_certPayoutBody.
  ///
  /// In en, this message translates to:
  /// **'{name} interest return is due today.'**
  String notif_certPayoutBody(String name);

  /// No description provided for @notif_certPayoutSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{name} interest return is due in 2 days.'**
  String notif_certPayoutSoonBody(String name);

  /// No description provided for @notif_creditBillDueTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'💳 Bill Due Today'**
  String get notif_creditBillDueTodayTitle;

  /// No description provided for @notif_creditBillDueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'💳 Bill Due Soon'**
  String get notif_creditBillDueSoonTitle;

  /// No description provided for @notif_dailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'📝 Daily Reminder'**
  String get notif_dailyReminderTitle;

  /// No description provided for @notif_dailyReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to log today\'s spending.'**
  String get notif_dailyReminderBody;

  /// No description provided for @notif_updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Qirsh update {version} is ready'**
  String notif_updateReadyTitle(String version);

  /// No description provided for @notif_updateReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to see what\'s new and update.'**
  String get notif_updateReadyBody;

  /// No description provided for @notif_updateChannelName.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get notif_updateChannelName;

  /// No description provided for @notif_updateChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A notice when a newer build of Qirsh is published.'**
  String get notif_updateChannelDescription;

  /// No description provided for @notif_lendedDueTitle.
  ///
  /// In en, this message translates to:
  /// **'{emoji} Due: {name}'**
  String notif_lendedDueTitle(String emoji, String name);

  /// No description provided for @notif_loanPaymentDueTitle.
  ///
  /// In en, this message translates to:
  /// **'🏦 Loan Payment Due'**
  String get notif_loanPaymentDueTitle;

  /// No description provided for @notif_loanPaymentDueBody.
  ///
  /// In en, this message translates to:
  /// **'{name} installment is due today.'**
  String notif_loanPaymentDueBody(String name);

  /// No description provided for @notif_autoBackupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup Failed'**
  String get notif_autoBackupFailedTitle;

  /// No description provided for @notif_autoBackupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Qirsh was unable to create your scheduled backup: {error}'**
  String notif_autoBackupFailedBody(String error);

  /// No description provided for @notif_recurringTransferBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} transfer is due'**
  String notif_recurringTransferBody(String amount);

  /// No description provided for @notif_recurringIncomeBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} income is due'**
  String notif_recurringIncomeBody(String amount);

  /// No description provided for @notif_recurringExpenseBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} payment is due'**
  String notif_recurringExpenseBody(String amount);

  /// No description provided for @notif_creditBillDueTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} bill is due today.'**
  String notif_creditBillDueTodayBody(String name);

  /// No description provided for @notif_creditBillDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} bill is due in 2 days.'**
  String notif_creditBillDueSoonBody(String name);

  /// No description provided for @notif_lendedLentDueBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} you lent to {name} is due today'**
  String notif_lendedLentDueBody(String amount, String name);

  /// No description provided for @notif_lendedBorrowedDueBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} you borrowed from {name} is due today'**
  String notif_lendedBorrowedDueBody(String amount, String name);

  /// No description provided for @notif_recurringTransferDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} transfer due in 2 days'**
  String notif_recurringTransferDueSoonBody(String amount);

  /// No description provided for @notif_recurringIncomeDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} expected in 2 days'**
  String notif_recurringIncomeDueSoonBody(String amount);

  /// No description provided for @notif_recurringExpenseDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} due in 2 days'**
  String notif_recurringExpenseDueSoonBody(String amount);

  /// No description provided for @outlook_title.
  ///
  /// In en, this message translates to:
  /// **'Outlook'**
  String get outlook_title;

  /// No description provided for @outlook_availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get outlook_availableNow;

  /// No description provided for @outlook_safeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend this month'**
  String get outlook_safeToSpend;

  /// No description provided for @outlook_reserve.
  ///
  /// In en, this message translates to:
  /// **'Minimum reserve'**
  String get outlook_reserve;

  /// No description provided for @outlook_editReserve.
  ///
  /// In en, this message translates to:
  /// **'Tap to change'**
  String get outlook_editReserve;

  /// No description provided for @outlook_closing.
  ///
  /// In en, this message translates to:
  /// **'Projected'**
  String get outlook_closing;

  /// No description provided for @outlook_income.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get outlook_income;

  /// No description provided for @outlook_bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get outlook_bills;

  /// No description provided for @outlook_variable.
  ///
  /// In en, this message translates to:
  /// **'Variable'**
  String get outlook_variable;

  /// No description provided for @outlook_opening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get outlook_opening;

  /// No description provided for @outlook_nothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled this month.'**
  String get outlook_nothingScheduled;

  /// No description provided for @outlook_variableEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated variable spending'**
  String get outlook_variableEstimate;

  /// No description provided for @outlook_netChange.
  ///
  /// In en, this message translates to:
  /// **'Net change'**
  String get outlook_netChange;

  /// No description provided for @outlook_estimateNote.
  ///
  /// In en, this message translates to:
  /// **'Estimates use your last three months of spending after scheduled bills. Scheduled items come from recurring payments, installment plans, loans and credit-card statements.'**
  String get outlook_estimateNote;

  /// No description provided for @outlook_reserveTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimum cash reserve'**
  String get outlook_reserveTitle;

  /// No description provided for @outlook_reserveBody.
  ///
  /// In en, this message translates to:
  /// **'Money you do not want to spend. It is kept out of safe-to-spend.'**
  String get outlook_reserveBody;

  /// No description provided for @outlook_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get outlook_save;

  /// No description provided for @outlook_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Three-month cash-flow plan'**
  String get outlook_subtitle;

  /// No description provided for @outlook_safeToSpendNow.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get outlook_safeToSpendNow;

  /// No description provided for @outlook_committed.
  ///
  /// In en, this message translates to:
  /// **'Committed'**
  String get outlook_committed;

  /// No description provided for @outlook_committedOf.
  ///
  /// In en, this message translates to:
  /// **'{committed} of {available} already committed'**
  String outlook_committedOf(String committed, String available);

  /// No description provided for @outlook_untilPayday.
  ///
  /// In en, this message translates to:
  /// **'Until payday on {date}, {days} days away'**
  String outlook_untilPayday(String date, String days);

  /// No description provided for @outlook_untilMonthEnd.
  ///
  /// In en, this message translates to:
  /// **'Until the end of the month'**
  String get outlook_untilMonthEnd;

  /// No description provided for @outlook_nextPayday.
  ///
  /// In en, this message translates to:
  /// **'Next payday'**
  String get outlook_nextPayday;

  /// No description provided for @outlook_noPayday.
  ///
  /// In en, this message translates to:
  /// **'Add a recurring income so the plan can count to your payday'**
  String get outlook_noPayday;

  /// No description provided for @outlook_inDays.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String outlook_inDays(String days);

  /// No description provided for @outlook_whatIf.
  ///
  /// In en, this message translates to:
  /// **'What if'**
  String get outlook_whatIf;

  /// No description provided for @outlook_spend.
  ///
  /// In en, this message translates to:
  /// **'I spend'**
  String get outlook_spend;

  /// No description provided for @outlook_receive.
  ///
  /// In en, this message translates to:
  /// **'I receive'**
  String get outlook_receive;

  /// No description provided for @outlook_whatIfHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to see what it does to your free money.'**
  String get outlook_whatIfHint;

  /// No description provided for @outlook_afterThat.
  ///
  /// In en, this message translates to:
  /// **'After that: {amount} free'**
  String outlook_afterThat(String amount);

  /// No description provided for @outlook_keepsReserve.
  ///
  /// In en, this message translates to:
  /// **'Your reserve stays untouched.'**
  String get outlook_keepsReserve;

  /// No description provided for @outlook_dipsReserve.
  ///
  /// In en, this message translates to:
  /// **'That is {amount} into your reserve.'**
  String outlook_dipsReserve(String amount);

  /// No description provided for @outlook_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get outlook_upcoming;

  /// No description provided for @outlook_next45.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String outlook_next45(String days);

  /// No description provided for @outlook_nothingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled in the next {days} days.'**
  String outlook_nothingUpcoming(String days);

  /// No description provided for @outlook_projection.
  ///
  /// In en, this message translates to:
  /// **'Longer view'**
  String get outlook_projection;

  /// No description provided for @outlook_projectionSub.
  ///
  /// In en, this message translates to:
  /// **'Three months of scheduled bills against your spending'**
  String get outlook_projectionSub;

  /// No description provided for @outlook_shortfall.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount} before payday. Reduce a commitment or lower your reserve.'**
  String outlook_shortfall(String amount);

  /// No description provided for @outlook_kindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get outlook_kindIncome;

  /// No description provided for @outlook_kindBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get outlook_kindBill;

  /// No description provided for @outlook_kindInstallment.
  ///
  /// In en, this message translates to:
  /// **'Instalment'**
  String get outlook_kindInstallment;

  /// No description provided for @outlook_kindLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get outlook_kindLoan;

  /// No description provided for @outlook_kindCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get outlook_kindCard;

  /// No description provided for @outlook_kindSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get outlook_kindSavings;

  /// No description provided for @outlook_committedBeforePayday.
  ///
  /// In en, this message translates to:
  /// **'{amount} of the {available} in hand is already claimed before payday on {date}.'**
  String outlook_committedBeforePayday(
      Object amount, Object available, Object date);

  /// No description provided for @outlook_leftOutAll.
  ///
  /// In en, this message translates to:
  /// **'No circle is counted in this forecast: no turn month is set on any of them.'**
  String get outlook_leftOutAll;

  /// No description provided for @outlook_assumesNoPayout.
  ///
  /// In en, this message translates to:
  /// **'Assumes no payout from {names}: the turn date has passed and no payout is recorded.'**
  String outlook_assumesNoPayout(String names);

  /// No description provided for @outlook_leftOutNoTurn.
  ///
  /// In en, this message translates to:
  /// **'Left out of this forecast: {names}. No turn month is set on the circle yet.'**
  String outlook_leftOutNoTurn(Object names);

  /// No description provided for @outlook_dueInHorizon.
  ///
  /// In en, this message translates to:
  /// **'{amount} due over the next {months} months'**
  String outlook_dueInHorizon(String amount, String months);

  /// No description provided for @outlook_horizonMonths.
  ///
  /// In en, this message translates to:
  /// **'Next {months} months'**
  String outlook_horizonMonths(String months);

  /// No description provided for @outlook_shortBy.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}'**
  String outlook_shortBy(String amount);

  /// No description provided for @outlook_shortBody.
  ///
  /// In en, this message translates to:
  /// **'Your balance is projected to reach {balance} on {date}, below your {reserve} reserve.'**
  String outlook_shortBody(String date, String balance, String reserve);

  /// No description provided for @outlook_whatBreaksIt.
  ///
  /// In en, this message translates to:
  /// **'What breaks it'**
  String get outlook_whatBreaksIt;

  /// No description provided for @outlook_lowPoint.
  ///
  /// In en, this message translates to:
  /// **'Lowest point: {amount} on {date}'**
  String outlook_lowPoint(String amount, String date);

  /// No description provided for @outlook_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get outlook_total;

  /// No description provided for @gam3ya_payoutNoTurn.
  ///
  /// In en, this message translates to:
  /// **'Payout {amount}, turn not set'**
  String gam3ya_payoutNoTurn(String amount);

  /// No description provided for @gam3ya_turnRow.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get gam3ya_turnRow;

  /// No description provided for @gam3ya_turnNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get gam3ya_turnNotSet;

  /// No description provided for @gam3ya_turnValue.
  ///
  /// In en, this message translates to:
  /// **'Month {month} · {date}'**
  String gam3ya_turnValue(String month, String date);

  /// No description provided for @gam3ya_turnDerived.
  ///
  /// In en, this message translates to:
  /// **'From the payout on {date}'**
  String gam3ya_turnDerived(String date);

  /// No description provided for @gam3ya_turnUnsetHint.
  ///
  /// In en, this message translates to:
  /// **'Not counted in the forecast'**
  String get gam3ya_turnUnsetHint;

  /// No description provided for @gam3ya_payoutAmount.
  ///
  /// In en, this message translates to:
  /// **'Payout {amount}'**
  String gam3ya_payoutAmount(Object amount);

  /// No description provided for @gam3ya_overdueLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} overdue · oldest {date}} other{{countText} overdue · oldest {date}}}'**
  String gam3ya_overdueLine(int count, String countText, String date);

  /// No description provided for @gam3ya_potReceived.
  ///
  /// In en, this message translates to:
  /// **'Pot received'**
  String get gam3ya_potReceived;

  /// No description provided for @gam3ya_title.
  ///
  /// In en, this message translates to:
  /// **'Gam3ya'**
  String get gam3ya_title;

  /// No description provided for @gam3ya_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Rotating savings circles'**
  String get gam3ya_subtitle;

  /// No description provided for @gam3ya_empty.
  ///
  /// In en, this message translates to:
  /// **'No circles yet. Add the gam3ya you are part of and its instalments will show up in your plan.'**
  String get gam3ya_empty;

  /// No description provided for @gam3ya_add.
  ///
  /// In en, this message translates to:
  /// **'New circle'**
  String get gam3ya_add;

  /// No description provided for @gam3ya_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit circle'**
  String get gam3ya_edit;

  /// No description provided for @gam3ya_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get gam3ya_name;

  /// No description provided for @gam3ya_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly amount'**
  String get gam3ya_monthly;

  /// No description provided for @gam3ya_months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get gam3ya_months;

  /// No description provided for @gam3ya_start.
  ///
  /// In en, this message translates to:
  /// **'First month'**
  String get gam3ya_start;

  /// No description provided for @gam3ya_paid.
  ///
  /// In en, this message translates to:
  /// **'Months already paid'**
  String get gam3ya_paid;

  /// No description provided for @gam3ya_turn.
  ///
  /// In en, this message translates to:
  /// **'Your turn (month)'**
  String get gam3ya_turn;

  /// No description provided for @gam3ya_turnHint.
  ///
  /// In en, this message translates to:
  /// **'The month you take the pot, counted from the first month.'**
  String get gam3ya_turnHint;

  /// No description provided for @gam3ya_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get gam3ya_remaining;

  /// No description provided for @gam3ya_payout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get gam3ya_payout;

  /// No description provided for @gam3ya_dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Next instalment {date}'**
  String gam3ya_dueSoon(String date);

  /// No description provided for @gam3ya_finished.
  ///
  /// In en, this message translates to:
  /// **'All instalments paid'**
  String get gam3ya_finished;

  /// No description provided for @gam3ya_payoutReadyToLog.
  ///
  /// In en, this message translates to:
  /// **'Payout due'**
  String get gam3ya_payoutReadyToLog;

  /// No description provided for @gam3ya_payoutReady.
  ///
  /// In en, this message translates to:
  /// **'Your payout of {amount} is due since {date}.'**
  String gam3ya_payoutReady(String amount, String date);

  /// No description provided for @gam3ya_payoutReceived.
  ///
  /// In en, this message translates to:
  /// **'Payout received.'**
  String get gam3ya_payoutReceived;

  /// No description provided for @gam3ya_markReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark received'**
  String get gam3ya_markReceived;

  /// No description provided for @gam3ya_ofPaid.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} months paid'**
  String gam3ya_ofPaid(String paid, String total);

  /// No description provided for @gam3ya_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get gam3ya_delete;

  /// No description provided for @gam3ya_deleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this circle? Its instalments stop showing in your plan.'**
  String get gam3ya_deleteBody;

  /// No description provided for @gam3ya_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gam3ya_cancel;

  /// No description provided for @gam3ya_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get gam3ya_save;

  /// No description provided for @savings_monthlyTargetOptional.
  ///
  /// In en, this message translates to:
  /// **'Monthly saving target'**
  String get savings_monthlyTargetOptional;

  /// No description provided for @savings_monthlyTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Used in your cash-flow plan instead of spreading the rest to the target date.'**
  String get savings_monthlyTargetHint;

  /// No description provided for @gam3ya_noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account linked'**
  String get gam3ya_noAccount;

  /// No description provided for @gam3ya_payoutLine.
  ///
  /// In en, this message translates to:
  /// **'Payout {amount} on {date}'**
  String gam3ya_payoutLine(String amount, String date);

  /// No description provided for @gam3ya_periods.
  ///
  /// In en, this message translates to:
  /// **'Contributions'**
  String get gam3ya_periods;

  /// No description provided for @gam3ya_periodPaidBaseline.
  ///
  /// In en, this message translates to:
  /// **'Paid (before tracking)'**
  String get gam3ya_periodPaidBaseline;

  /// No description provided for @gam3ya_periodPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String gam3ya_periodPaidOn(String date);

  /// No description provided for @gam3ya_markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get gam3ya_markPaid;

  /// No description provided for @gam3ya_unpay.
  ///
  /// In en, this message translates to:
  /// **'Remove payment'**
  String get gam3ya_unpay;

  /// No description provided for @gam3ya_unpayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment? The linked transaction will be deleted and the account balance restored.'**
  String get gam3ya_unpayConfirm;

  /// No description provided for @gam3ya_chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Pay from account'**
  String get gam3ya_chooseAccount;

  /// No description provided for @gam3ya_members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get gam3ya_members;

  /// No description provided for @gam3ya_adminFeeShort.
  ///
  /// In en, this message translates to:
  /// **'Admin fee'**
  String get gam3ya_adminFeeShort;

  /// No description provided for @gam3ya_adminFee.
  ///
  /// In en, this message translates to:
  /// **'Total admin fee'**
  String get gam3ya_adminFee;

  /// No description provided for @gam3ya_frequency.
  ///
  /// In en, this message translates to:
  /// **'Contribution frequency'**
  String get gam3ya_frequency;

  /// No description provided for @gam3ya_freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get gam3ya_freqMonthly;

  /// No description provided for @gam3ya_freqBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get gam3ya_freqBiweekly;

  /// No description provided for @gam3ya_freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get gam3ya_freqWeekly;

  /// No description provided for @gam3ya_autoPay.
  ///
  /// In en, this message translates to:
  /// **'Auto-pay from linked account'**
  String get gam3ya_autoPay;

  /// No description provided for @gam3ya_autoPayNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Link an account to enable auto-pay.'**
  String get gam3ya_autoPayNeedsAccount;

  /// No description provided for @gam3ya_reminder.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get gam3ya_reminder;

  /// No description provided for @gam3ya_linkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked account'**
  String get gam3ya_linkedAccount;

  /// No description provided for @card_instalments.
  ///
  /// In en, this message translates to:
  /// **'Instalment plans'**
  String get card_instalments;

  /// No description provided for @card_instalmentsAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add credit card'**
  String get card_instalmentsAddCard;

  /// No description provided for @card_instalmentEveryN.
  ///
  /// In en, this message translates to:
  /// **'Every (months)'**
  String get card_instalmentEveryN;

  /// No description provided for @card_instalmentInterestPct.
  ///
  /// In en, this message translates to:
  /// **'Interest / admin fee (optional)'**
  String get card_instalmentInterestPct;

  /// No description provided for @card_instalmentDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Down payment (optional)'**
  String get card_instalmentDownPayment;

  /// No description provided for @card_instalmentDownPaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'{name} (down payment)'**
  String card_instalmentDownPaymentDesc(String name);

  /// No description provided for @card_instalmentTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost {amount}'**
  String card_instalmentTotalCost(String amount);

  /// No description provided for @cardDetail_reconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile balance'**
  String get cardDetail_reconcile;

  /// No description provided for @cardDetail_reconcileMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches its transactions'**
  String get cardDetail_reconcileMatches;

  /// No description provided for @cardDetail_reconcileStored.
  ///
  /// In en, this message translates to:
  /// **'Stored {amount}'**
  String cardDetail_reconcileStored(Object amount);

  /// No description provided for @cardDetail_reconcileComputed.
  ///
  /// In en, this message translates to:
  /// **'Transactions say {amount}'**
  String cardDetail_reconcileComputed(Object amount);

  /// No description provided for @cardDetail_reconcileBodyStored.
  ///
  /// In en, this message translates to:
  /// **'Stored balance: {amount}'**
  String cardDetail_reconcileBodyStored(Object amount);

  /// No description provided for @cardDetail_reconcileBodyFrom.
  ///
  /// In en, this message translates to:
  /// **'From {count} transaction(s)'**
  String cardDetail_reconcileBodyFrom(Object count);

  /// No description provided for @cardDetail_reconcileBodyChange.
  ///
  /// In en, this message translates to:
  /// **'Change: {amount}'**
  String cardDetail_reconcileBodyChange(Object amount);

  /// No description provided for @cardDetail_reconcileNote.
  ///
  /// In en, this message translates to:
  /// **'Only the card balance changes. No transaction is added or removed. If you entered an opening balance when creating this card, it will be removed too.'**
  String get cardDetail_reconcileNote;

  /// No description provided for @cardDetail_reconcileWillSet.
  ///
  /// In en, this message translates to:
  /// **'Reconcile will set the balance to {amount} and record the difference.'**
  String cardDetail_reconcileWillSet(Object amount);

  /// No description provided for @cardDetail_reconcileApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cardDetail_reconcileApply;

  /// No description provided for @cardDetail_linkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked account'**
  String get cardDetail_linkedAccount;

  /// No description provided for @cardDetail_expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get cardDetail_expiry;

  /// No description provided for @cardDetail_statementDate.
  ///
  /// In en, this message translates to:
  /// **'Statement date'**
  String get cardDetail_statementDate;

  /// The next statement date, shown while the card owes nothing.
  ///
  /// In en, this message translates to:
  /// **'Next statement {date}'**
  String cardDetail_nextStatement(Object date);

  /// No description provided for @cardDetail_dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get cardDetail_dueDate;

  /// No description provided for @cardDetail_recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get cardDetail_recentTransactions;

  /// No description provided for @cardDetail_noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions on this card yet.'**
  String get cardDetail_noTransactions;

  /// No description provided for @card_instalmentsNone.
  ///
  /// In en, this message translates to:
  /// **'No instalment plans on this card yet.'**
  String get card_instalmentsNone;

  /// No description provided for @card_instalmentNew.
  ///
  /// In en, this message translates to:
  /// **'New instalment purchase'**
  String get card_instalmentNew;

  /// No description provided for @card_instalmentLeft.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} payments left'**
  String card_instalmentLeft(String remaining, String total);

  /// No description provided for @card_instalmentMonthly.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String card_instalmentMonthly(String amount);

  /// No description provided for @card_instalmentTotal.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get card_instalmentTotal;

  /// No description provided for @card_instalmentMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get card_instalmentMonths;

  /// No description provided for @card_instalmentFirst.
  ///
  /// In en, this message translates to:
  /// **'First payment {date}'**
  String card_instalmentFirst(String date);

  /// No description provided for @card_instalmentStatementCycle.
  ///
  /// In en, this message translates to:
  /// **'Bill on statement day'**
  String get card_instalmentStatementCycle;

  /// No description provided for @card_instalmentStatementCycleSub.
  ///
  /// In en, this message translates to:
  /// **'Each instalment posts on day {day} of the month, this card\'s statement day.'**
  String card_instalmentStatementCycleSub(String day);

  /// No description provided for @card_instalmentCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get card_instalmentCategory;

  /// No description provided for @card_instalmentPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} per month'**
  String card_instalmentPerMonth(String amount);

  /// No description provided for @card_instalmentSave.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get card_instalmentSave;

  /// No description provided for @card_instalmentHint.
  ///
  /// In en, this message translates to:
  /// **'Each monthly instalment is recorded as an expense on this card when it comes due.'**
  String get card_instalmentHint;

  /// No description provided for @card_instalmentDesc.
  ///
  /// In en, this message translates to:
  /// **'What did you buy?'**
  String get card_instalmentDesc;

  /// No description provided for @card_instalmentsNoCards.
  ///
  /// In en, this message translates to:
  /// **'Add a credit card first, then instalment purchases can be planned here.'**
  String get card_instalmentsNoCards;

  /// No description provided for @netWorth_gam3yaSavings.
  ///
  /// In en, this message translates to:
  /// **'Gam3ya savings'**
  String get netWorth_gam3yaSavings;

  /// No description provided for @lended_payment_record.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get lended_payment_record;

  /// No description provided for @lended_payment_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get lended_payment_amount;

  /// No description provided for @lended_payment_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get lended_payment_date;

  /// No description provided for @lended_payment_note.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get lended_payment_note;

  /// No description provided for @lended_payment_saved.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get lended_payment_saved;

  /// No description provided for @lended_paidOf.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} of {total}'**
  String lended_paidOf(Object paid, Object total);

  /// No description provided for @add_transaction_hideKeypad.
  ///
  /// In en, this message translates to:
  /// **'Hide keypad'**
  String get add_transaction_hideKeypad;

  /// No description provided for @add_transaction_transferFeeOptional.
  ///
  /// In en, this message translates to:
  /// **'Transfer fee (optional)'**
  String get add_transaction_transferFeeOptional;

  /// No description provided for @add_transaction_feeChargedTo.
  ///
  /// In en, this message translates to:
  /// **'Fee charged to'**
  String get add_transaction_feeChargedTo;

  /// No description provided for @add_transaction_feeOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Other account'**
  String get add_transaction_feeOtherAccount;

  /// No description provided for @cat_sys_transfer_fee.
  ///
  /// In en, this message translates to:
  /// **'Transfer fee'**
  String get cat_sys_transfer_fee;

  /// No description provided for @add_transaction_repeatThis.
  ///
  /// In en, this message translates to:
  /// **'Repeat this payment'**
  String get add_transaction_repeatThis;

  /// No description provided for @add_transaction_repeatCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment in total} other{{countText} payments in total}}'**
  String add_transaction_repeatCount(int count, String countText);

  /// No description provided for @transactions_changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get transactions_changeDate;

  /// No description provided for @transactions_dateChangedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 item to the new date} other{Moved {countText} items to the new date}}'**
  String transactions_dateChangedCount(int count, String countText);

  /// No description provided for @add_transaction_selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get add_transaction_selectCategory;

  /// No description provided for @add_transaction_selectSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Select Subcategory'**
  String get add_transaction_selectSubcategory;

  /// No description provided for @add_transaction_subDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get add_transaction_subDefault;

  /// No description provided for @add_transaction_subUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get add_transaction_subUpcoming;

  /// No description provided for @add_transaction_subRepetitive.
  ///
  /// In en, this message translates to:
  /// **'Repetitive'**
  String get add_transaction_subRepetitive;

  /// No description provided for @add_transaction_upcomingHint.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for the picked date. Nothing is logged yet.'**
  String get add_transaction_upcomingHint;

  /// No description provided for @add_transaction_splitAccounts.
  ///
  /// In en, this message translates to:
  /// **'Split across accounts'**
  String get add_transaction_splitAccounts;

  /// No description provided for @add_transaction_splitAccountsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get add_transaction_splitAccountsAdd;

  /// No description provided for @add_transaction_extraFeeOptional.
  ///
  /// In en, this message translates to:
  /// **'Extra fee (optional)'**
  String get add_transaction_extraFeeOptional;

  /// No description provided for @add_transaction_feePaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Fee paid from'**
  String get add_transaction_feePaidFrom;

  /// No description provided for @add_transaction_sameAccount.
  ///
  /// In en, this message translates to:
  /// **'Same account'**
  String get add_transaction_sameAccount;

  /// No description provided for @add_transaction_otherAccount.
  ///
  /// In en, this message translates to:
  /// **'Other account'**
  String get add_transaction_otherAccount;

  /// No description provided for @add_transaction_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get add_transaction_time;

  /// No description provided for @add_transaction_accountSplitNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two accounts'**
  String get add_transaction_accountSplitNeedTwo;

  /// No description provided for @add_transaction_accountSplitUnique.
  ///
  /// In en, this message translates to:
  /// **'Each account can be used once'**
  String get add_transaction_accountSplitUnique;

  /// No description provided for @more_sectionMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get more_sectionMoney;

  /// No description provided for @more_accountsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{countText} accounts}}'**
  String more_accountsSub(int count, String countText);

  /// No description provided for @more_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get more_cards;

  /// No description provided for @more_cardsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{countText} cards}}'**
  String more_cardsSub(int count, String countText);

  /// No description provided for @more_circlesSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 circle} other{{countText} circles}}'**
  String more_circlesSub(num count, Object countText);

  /// No description provided for @more_plansSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan} other{{countText} plans}}'**
  String more_plansSub(num count, Object countText);

  /// No description provided for @more_recurringSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{countText} payments}}'**
  String more_recurringSub(int count, String countText);

  /// No description provided for @period_selectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select Period'**
  String get period_selectPeriod;

  /// No description provided for @period_allTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get period_allTime;

  /// No description provided for @period_cycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get period_cycle;

  /// No description provided for @period_pastDays.
  ///
  /// In en, this message translates to:
  /// **'Past Days'**
  String get period_pastDays;

  /// No description provided for @period_dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get period_dateRange;

  /// No description provided for @period_beginning.
  ///
  /// In en, this message translates to:
  /// **'Beginning'**
  String get period_beginning;

  /// No description provided for @period_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get period_from;

  /// No description provided for @period_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get period_to;

  /// No description provided for @period_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get period_clear;

  /// No description provided for @period_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get period_apply;

  /// No description provided for @period_pastNDays.
  ///
  /// In en, this message translates to:
  /// **'Past {count, plural, =1{1 day} other{{countText} days}}'**
  String period_pastNDays(int count, String countText);

  /// No description provided for @period_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get period_today;

  /// No description provided for @period_every.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get period_every;

  /// No description provided for @home_netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get home_netWorth;

  /// No description provided for @home_transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{countText} transactions}}'**
  String home_transactionsCount(int count, String countText);

  /// No description provided for @home_debtsLoans.
  ///
  /// In en, this message translates to:
  /// **'Debts & Loans'**
  String get home_debtsLoans;

  /// Shown for an instalment plan that has no end date, where a remaining count would be.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get card_noEndDate;

  /// No description provided for @home_owedToYou.
  ///
  /// In en, this message translates to:
  /// **'People owe you'**
  String get home_owedToYou;

  /// No description provided for @home_youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe people'**
  String get home_youOwe;

  /// No description provided for @home_activeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{countText} active}}'**
  String home_activeCount(int count, String countText);

  /// No description provided for @home_circlesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 circle} other{{countText} circles}}'**
  String home_circlesCount(int count, String countText);

  /// No description provided for @home_cardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{countText} cards}}'**
  String home_cardsCount(int count, String countText);

  /// No description provided for @home_perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get home_perMonth;

  /// No description provided for @insights_byAccount.
  ///
  /// In en, this message translates to:
  /// **'By Account'**
  String get insights_byAccount;

  /// No description provided for @transactions_bulkEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get transactions_bulkEdit;

  /// No description provided for @bulkEdit_chooseField.
  ///
  /// In en, this message translates to:
  /// **'Change one thing for all selected'**
  String get bulkEdit_chooseField;

  /// No description provided for @bulkEdit_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bulkEdit_date;

  /// No description provided for @bulkEdit_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get bulkEdit_category;

  /// No description provided for @bulkEdit_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bulkEdit_amount;

  /// No description provided for @bulkEdit_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get bulkEdit_account;

  /// No description provided for @bulkEdit_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get bulkEdit_title;

  /// No description provided for @bulkEdit_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get bulkEdit_note;

  /// No description provided for @bulkEdit_appliesTo.
  ///
  /// In en, this message translates to:
  /// **'Applies to {applied} of {total} selected'**
  String bulkEdit_appliesTo(String applied, String total);

  /// No description provided for @bulkEdit_updatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Updated 1 transaction} other{Updated {countText} transactions}}'**
  String bulkEdit_updatedCount(int count, String countText);

  /// No description provided for @bulkEdit_noEligible.
  ///
  /// In en, this message translates to:
  /// **'None of the selected transactions can change this'**
  String get bulkEdit_noEligible;

  /// No description provided for @bulkEdit_tapToChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose'**
  String get bulkEdit_tapToChoose;

  /// No description provided for @bulkEdit_pickFields.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you want to change. The rest stays as it is.'**
  String get bulkEdit_pickFields;

  /// No description provided for @bulkEdit_dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get bulkEdit_dateTime;

  /// No description provided for @bulkEdit_keepDate.
  ///
  /// In en, this message translates to:
  /// **'Keep each date'**
  String get bulkEdit_keepDate;

  /// No description provided for @bulkEdit_keepTime.
  ///
  /// In en, this message translates to:
  /// **'Keep each time'**
  String get bulkEdit_keepTime;

  /// No description provided for @bulkEdit_timeHint.
  ///
  /// In en, this message translates to:
  /// **'Leave the time alone and every transaction keeps its own.'**
  String get bulkEdit_timeHint;

  /// No description provided for @bulkEdit_nOfM.
  ///
  /// In en, this message translates to:
  /// **'{applied} of {total}'**
  String bulkEdit_nOfM(String applied, String total);

  /// No description provided for @bulkEdit_changesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{countText} changes}}'**
  String bulkEdit_changesCount(int count, String countText);

  /// No description provided for @bulkEdit_nothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Turn on a field to change it'**
  String get bulkEdit_nothingSelected;

  /// No description provided for @bulkEdit_mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get bulkEdit_mixed;

  /// No description provided for @bulkEdit_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get bulkEdit_none;

  /// No description provided for @bulkEdit_reasonTransferCategory.
  ///
  /// In en, this message translates to:
  /// **'A transfer has no category'**
  String get bulkEdit_reasonTransferCategory;

  /// No description provided for @bulkEdit_reasonTransferMoney.
  ///
  /// In en, this message translates to:
  /// **'A transfer moves one amount between its two accounts'**
  String get bulkEdit_reasonTransferMoney;

  /// No description provided for @bulkEdit_reasonSplitCategory.
  ///
  /// In en, this message translates to:
  /// **'A split payment keeps its own categories'**
  String get bulkEdit_reasonSplitCategory;

  /// No description provided for @bulkEdit_reasonSplitMoney.
  ///
  /// In en, this message translates to:
  /// **'A split payment keeps its own amount and account'**
  String get bulkEdit_reasonSplitMoney;

  /// No description provided for @bulkEdit_transferAmount.
  ///
  /// In en, this message translates to:
  /// **'Transfer amount'**
  String get bulkEdit_transferAmount;

  /// No description provided for @bulkEdit_feeAmount.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get bulkEdit_feeAmount;

  /// No description provided for @bulkEdit_feeAccount.
  ///
  /// In en, this message translates to:
  /// **'Fee account'**
  String get bulkEdit_feeAccount;

  /// No description provided for @bulkEdit_feeAmountHint.
  ///
  /// In en, this message translates to:
  /// **'The fee stays on the transfer. This changes what it came to.'**
  String get bulkEdit_feeAmountHint;

  /// No description provided for @bulkEdit_reasonNoFee.
  ///
  /// In en, this message translates to:
  /// **'This transfer carried no fee'**
  String get bulkEdit_reasonNoFee;

  /// No description provided for @bulkEdit_noteClears.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty to clear the note'**
  String get bulkEdit_noteClears;

  /// No description provided for @bulkEdit_titleEmpty.
  ///
  /// In en, this message translates to:
  /// **'A title cannot be empty'**
  String get bulkEdit_titleEmpty;

  /// No description provided for @accountDetail_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get accountDetail_transactions;

  /// No description provided for @accountDetail_linkedCards.
  ///
  /// In en, this message translates to:
  /// **'Linked cards'**
  String get accountDetail_linkedCards;

  /// No description provided for @accountDetail_linkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked account'**
  String get accountDetail_linkedAccount;

  /// No description provided for @accountDetail_empty.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period'**
  String get accountDetail_empty;

  /// No description provided for @accounts_linkedCard.
  ///
  /// In en, this message translates to:
  /// **'Linked card'**
  String get accounts_linkedCard;

  /// No description provided for @accounts_linkedCardSub.
  ///
  /// In en, this message translates to:
  /// **'Add a debit or credit card linked to this bank'**
  String get accounts_linkedCardSub;

  /// No description provided for @payConfirm_payTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get payConfirm_payTitle;

  /// No description provided for @payConfirm_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payConfirm_amount;

  /// No description provided for @payConfirm_amountReceived.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get payConfirm_amountReceived;

  /// No description provided for @payConfirm_confirmDeposit.
  ///
  /// In en, this message translates to:
  /// **'Confirm deposit'**
  String get payConfirm_confirmDeposit;

  /// No description provided for @payConfirm_skipTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm skip'**
  String get payConfirm_skipTitle;

  /// No description provided for @payConfirm_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get payConfirm_date;

  /// No description provided for @payConfirm_time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get payConfirm_time;

  /// No description provided for @payConfirm_skipNote.
  ///
  /// In en, this message translates to:
  /// **'A skipped payment moves the schedule on but does not count as paid.'**
  String get payConfirm_skipNote;

  /// No description provided for @payEdit_title.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get payEdit_title;

  /// No description provided for @payEdit_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get payEdit_status;

  /// No description provided for @payEdit_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get payEdit_save;

  /// No description provided for @payEdit_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete and restore to Upcoming'**
  String get payEdit_delete;

  /// No description provided for @payEdit_alsoRemoveExpense.
  ///
  /// In en, this message translates to:
  /// **'Also remove the expense it recorded'**
  String get payEdit_alsoRemoveExpense;

  /// No description provided for @payEdit_deleted.
  ///
  /// In en, this message translates to:
  /// **'Restored to Upcoming'**
  String get payEdit_deleted;

  /// No description provided for @payEdit_paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payEdit_paidAmount;

  /// No description provided for @debts_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get debts_borrowed;

  /// No description provided for @debts_lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get debts_lent;

  /// No description provided for @gam3ya_logPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Log payment'**
  String get gam3ya_logPaymentTitle;

  /// No description provided for @gam3ya_logPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log payout'**
  String get gam3ya_logPayoutTitle;

  /// No description provided for @gam3ya_editPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit contribution'**
  String get gam3ya_editPeriodTitle;

  /// No description provided for @gam3ya_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get gam3ya_skip;

  /// No description provided for @gam3ya_skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get gam3ya_skipped;

  /// No description provided for @gam3ya_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get gam3ya_amount;

  /// No description provided for @gam3ya_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get gam3ya_account;

  /// No description provided for @gam3ya_payoutTo.
  ///
  /// In en, this message translates to:
  /// **'Receive into'**
  String get gam3ya_payoutTo;

  /// No description provided for @gam3ya_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get gam3ya_note;

  /// No description provided for @gam3ya_markAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get gam3ya_markAsPaid;

  /// No description provided for @gam3ya_periodSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped {date}'**
  String gam3ya_periodSkipped(String date);

  /// No description provided for @gam3ya_perMonthActive.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get gam3ya_perMonthActive;

  /// No description provided for @gam3ya_totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get gam3ya_totalAmount;

  /// No description provided for @gam3ya_endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get gam3ya_endDate;

  /// No description provided for @add_transaction_deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit (not income)'**
  String get add_transaction_deposit;

  /// No description provided for @add_transaction_withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw (not spending)'**
  String get add_transaction_withdraw;

  /// No description provided for @picker_balancePrefix.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get picker_balancePrefix;

  /// No description provided for @gam3ya_editPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit payout log'**
  String get gam3ya_editPayoutTitle;

  /// No description provided for @gam3ya_markUnreceived.
  ///
  /// In en, this message translates to:
  /// **'Mark unreceived (undo)'**
  String get gam3ya_markUnreceived;

  /// No description provided for @accountDetail_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get accountDetail_net;

  /// No description provided for @accountDetail_netThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'Net this period'**
  String get accountDetail_netThisPeriod;

  /// No description provided for @accountDetail_beforeThat.
  ///
  /// In en, this message translates to:
  /// **'Before that'**
  String get accountDetail_beforeThat;

  /// Before a day header's figure on the account page: what the day did to this account's balance, transfers and corrections included.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get accountDetail_dayMovement;

  /// No description provided for @accountDetail_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get accountDetail_transfers;

  /// No description provided for @accountDetail_linkedItems.
  ///
  /// In en, this message translates to:
  /// **'Linked gam3ya, loans & recurring'**
  String get accountDetail_linkedItems;

  /// No description provided for @accountDetail_filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get accountDetail_filterAll;

  /// No description provided for @accountDetail_filterDw.
  ///
  /// In en, this message translates to:
  /// **'Money in / out'**
  String get accountDetail_filterDw;

  /// No description provided for @accountDetail_search.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get accountDetail_search;

  /// No description provided for @lended_payment_repay.
  ///
  /// In en, this message translates to:
  /// **'Repay debt'**
  String get lended_payment_repay;

  /// No description provided for @lended_payment_receive.
  ///
  /// In en, this message translates to:
  /// **'Receive debt payment'**
  String get lended_payment_receive;

  /// No description provided for @lended_payment_flipToLent.
  ///
  /// In en, this message translates to:
  /// **'The extra amount turns this into money you lent'**
  String get lended_payment_flipToLent;

  /// No description provided for @lended_payment_flipToBorrowed.
  ///
  /// In en, this message translates to:
  /// **'The extra amount turns this into money you borrowed'**
  String get lended_payment_flipToBorrowed;

  /// No description provided for @netWorth_gam3yaPendingNote.
  ///
  /// In en, this message translates to:
  /// **'pending payout, not counted in net worth'**
  String get netWorth_gam3yaPendingNote;

  /// No description provided for @analysis_title.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysis_title;

  /// No description provided for @analysis_subtitle.
  ///
  /// In en, this message translates to:
  /// **'This month, year, Wrapped'**
  String get analysis_subtitle;

  /// No description provided for @analysis_tabMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get analysis_tabMonth;

  /// No description provided for @analysis_tabTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get analysis_tabTrends;

  /// No description provided for @analysis_tabYear.
  ///
  /// In en, this message translates to:
  /// **'Year by year'**
  String get analysis_tabYear;

  /// No description provided for @analysis_tabWrapped.
  ///
  /// In en, this message translates to:
  /// **'Wrapped'**
  String get analysis_tabWrapped;

  /// No description provided for @analysis_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get analysis_savingsRate;

  /// No description provided for @analysis_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to analyse yet'**
  String get analysis_empty;

  /// No description provided for @analysis_emptySub.
  ///
  /// In en, this message translates to:
  /// **'Record one transaction and this screen fills in on its own'**
  String get analysis_emptySub;

  /// No description provided for @insights_percentKept.
  ///
  /// In en, this message translates to:
  /// **'{percent} of income kept'**
  String insights_percentKept(String percent);

  /// No description provided for @gam3ya_headerSub.
  ///
  /// In en, this message translates to:
  /// **'{circles, plural, =0{No circles} one{1 circle} other{{circlesText} circles}}'**
  String gam3ya_headerSub(int circles, String circlesText);

  /// No description provided for @gam3ya_filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gam3ya_filterAll;

  /// No description provided for @gam3ya_filterDue.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get gam3ya_filterDue;

  /// No description provided for @gam3ya_filterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid up'**
  String get gam3ya_filterPaid;

  /// No description provided for @gam3ya_noneInView.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this view'**
  String get gam3ya_noneInView;

  /// No description provided for @gam3ya_nextDueLine.
  ///
  /// In en, this message translates to:
  /// **'Next due {date} · {amount}'**
  String gam3ya_nextDueLine(String date, String amount);

  /// No description provided for @gam3ya_payoutOn.
  ///
  /// In en, this message translates to:
  /// **'Pays out on {date}'**
  String gam3ya_payoutOn(String date);

  /// No description provided for @card_instalmentsHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'{plans} plans · {amount} this month'**
  String card_instalmentsHeaderSub(String plans, String amount);

  /// No description provided for @gam3ya_monthsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} months left'**
  String gam3ya_monthsLeft(String count);

  /// No description provided for @gam3ya_monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} month} other{{countText} months}}'**
  String gam3ya_monthsCount(int count, String countText);

  /// No description provided for @gam3ya_fullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get gam3ya_fullyPaid;

  /// No description provided for @card_instalmentNewShort.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get card_instalmentNewShort;

  /// No description provided for @accounts_headerSub.
  ///
  /// In en, this message translates to:
  /// **'{accounts} · {cards}'**
  String accounts_headerSub(String accounts, String cards);

  /// No description provided for @accounts_totalBalanceSub.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank minus card balances, excluding the accounts you left out of totals'**
  String get accounts_totalBalanceSub;

  /// No description provided for @accounts_cardsCountedHere.
  ///
  /// In en, this message translates to:
  /// **'Already counted: {amount} owed on cards'**
  String accounts_cardsCountedHere(String amount);

  /// No description provided for @accounts_countLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{countText} accounts}}'**
  String accounts_countLabel(int count, String countText);

  /// No description provided for @accounts_cardCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{countText} cards}}'**
  String accounts_cardCountLabel(int count, String countText);

  /// Cards tab hero, the left figure
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get accounts_cardsOwedLabel;

  /// Cards tab hero, the right figure
  ///
  /// In en, this message translates to:
  /// **'Credit available'**
  String get accounts_cardsAvailableLabel;

  /// Cards tab, under the two figures
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{countText} cards}}'**
  String accounts_cardsCounted(num count, Object countText);

  /// Cards tab, naming the cards the figures leave out
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card, {names} left out} other{{countText} cards, {names} left out}}'**
  String accounts_cardsExcluded(num count, Object countText, Object names);

  /// On a credit card's face: when the money is due and how much
  ///
  /// In en, this message translates to:
  /// **'Due day {day} · {amount}'**
  String accounts_cardDueLine(String day, String amount);

  /// A paylater card's face: the day the money is due
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get accounts_dueDayLabel;

  /// Cards tab hero when no card carries credit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card, its balance} other{{countText} cards, their balance}}'**
  String accounts_cardsBalanceCounted(num count, Object countText);

  /// Cards tab balance hero when a single card is counted
  ///
  /// In en, this message translates to:
  /// **'one card, its balance'**
  String get accounts_cardsBalanceOne;

  /// Cards tab balance hero, naming the cards left out
  ///
  /// In en, this message translates to:
  /// **'{count} cards, {names} left out'**
  String accounts_cardsBalanceExcluded(Object count, Object names);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'A newer build is ready'**
  String get update_markTooltip;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update_markLabel;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Update Qirsh'**
  String get update_title;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Qirsh {version}'**
  String update_titleVersion(Object version);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'You are on {version}'**
  String update_runningVersion(Object version);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update_now;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get update_wait;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get update_downloadingShort;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%'**
  String update_downloading(Object percent);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Downloaded. Android\'s own confirmation is next.'**
  String get update_ready;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'The download stays inside the app. Android shows its own confirmation before anything is installed.'**
  String get update_systemStep;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Android needs one permission first: allow installs from Qirsh in the screen that opens. It is a one-time switch and it is Android\'s, not the app\'s.'**
  String get update_permission;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Open the setting'**
  String get update_openSettings;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'The download did not finish: {reason}. Nothing was installed.'**
  String update_failed(Object reason);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get update_retry;

  /// No description provided for @update_differentApp.
  ///
  /// In en, this message translates to:
  /// **'This update is for a different app. Nothing was installed: the build on the release carries another package id, so installing it would put a second copy of the app beside this one instead of updating it. Install it by hand from the release page if that is what you want.'**
  String get update_differentApp;

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Android refused the package. That happens when the new build is signed with a different key than the one installed, and the app cannot work around it: install it by hand once, from the file the app downloaded.'**
  String get update_refused;

  /// No description provided for @version_stateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get version_stateUnknown;

  /// Snackbar after a long press copies the version line
  ///
  /// In en, this message translates to:
  /// **'Version copied'**
  String get version_copied;

  /// Title of the sheet a tap on the version number opens
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version_sheetTitle;

  /// Row label: the release name of the running build
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get version_sheetName;

  /// Row label: the build number of the running build
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get version_sheetBuild;

  /// How many builds the release feed is ahead of this one
  ///
  /// In en, this message translates to:
  /// **'{count} builds behind'**
  String version_sheetBehind(String count);

  /// The one live check the version sheet runs failed
  ///
  /// In en, this message translates to:
  /// **'Could not reach the release feed'**
  String get version_sheetCouldNotCheck;

  /// The newest build the feed has ever named, when this check failed
  ///
  /// In en, this message translates to:
  /// **'Last answer: build {build}'**
  String version_sheetLastSeen(String build);

  /// In-app updater
  ///
  /// In en, this message translates to:
  /// **'Checking for a newer build'**
  String get update_checking;

  /// No description provided for @correction_title.
  ///
  /// In en, this message translates to:
  /// **'Balance correction'**
  String get correction_title;

  /// No description provided for @correction_deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get correction_deposit;

  /// No description provided for @correction_withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get correction_withdrawal;

  /// No description provided for @cashew_reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get cashew_reviewTitle;

  /// No description provided for @cashew_reviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you press Import. Check every line and change what you need.'**
  String get cashew_reviewBanner;

  /// No description provided for @cashew_accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get cashew_accountsTitle;

  /// No description provided for @cashew_newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get cashew_newAccount;

  /// No description provided for @cashew_existingAccount.
  ///
  /// In en, this message translates to:
  /// **'Already here'**
  String get cashew_existingAccount;

  /// No description provided for @cashew_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cashew_all;

  /// No description provided for @cashew_needsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs your call'**
  String get cashew_needsYou;

  /// No description provided for @cashew_matched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get cashew_matched;

  /// No description provided for @cashew_chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get cashew_chooseCategory;

  /// No description provided for @cashew_leftToDecide.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 line without a category} other{{countText} lines without a category}}'**
  String cashew_leftToDecide(int count, String countText);

  /// No description provided for @cashew_importButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Import 1 transaction} other{Import {countText} transactions}}'**
  String cashew_importButton(int count, String countText);

  /// No description provided for @cashew_importedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Imported 1 transaction} other{Imported {count} transactions}}'**
  String cashew_importedCount(num count);

  /// No description provided for @cashew_rateNote.
  ///
  /// In en, this message translates to:
  /// **'Some lines are in another currency. They will be converted at the current rate, which is what the app always does; a historical rate is not available.'**
  String get cashew_rateNote;

  /// No description provided for @cashew_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get cashew_transfer;

  /// No description provided for @cashew_skip.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get cashew_skip;

  /// No description provided for @cashew_restore.
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get cashew_restore;

  /// No description provided for @cashewImport_fileEmpty.
  ///
  /// In en, this message translates to:
  /// **'That file is empty.'**
  String get cashewImport_fileEmpty;

  /// No description provided for @cashewImport_notACashewFile.
  ///
  /// In en, this message translates to:
  /// **'That file is not a Cashew export. Pick the file Cashew writes from Import and Export.'**
  String get cashewImport_notACashewFile;

  /// No description provided for @cashewImport_missingTable.
  ///
  /// In en, this message translates to:
  /// **'That Cashew data file is missing a table the import needs. Export it again from Cashew.'**
  String get cashewImport_missingTable;

  /// No description provided for @cashewImport_cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'The file could not be opened from where it sits. Export it again and pick it from Downloads.'**
  String get cashewImport_cannotOpen;

  /// No description provided for @cashewImport_wrongFileType.
  ///
  /// In en, this message translates to:
  /// **'Pick the file Cashew exports: its data file (.sql) or its CSV (.csv).'**
  String get cashewImport_wrongFileType;

  /// No description provided for @cashew_skipped.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get cashew_skipped;

  /// No description provided for @cashew_notPaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row is not paid yet and is not part of this import} other{{countText} rows are not paid yet and are not part of this import}}'**
  String cashew_notPaid(int count, String countText);

  /// No description provided for @cashew_selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get cashew_selected;

  /// No description provided for @cashew_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get cashew_selectAll;

  /// No description provided for @cashew_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get cashew_clear;

  /// No description provided for @cashew_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get cashew_edit;

  /// No description provided for @cashew_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the suggestion'**
  String get cashew_confirm;

  /// No description provided for @cashew_suggestions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion you have not confirmed} other{{countText} suggestions you have not confirmed}}'**
  String cashew_suggestions(int count, String countText);

  /// No description provided for @cashew_bulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the selection'**
  String get cashew_bulkTitle;

  /// No description provided for @cashew_fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get cashew_fieldCategory;

  /// No description provided for @cashew_fieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get cashew_fieldAccount;

  /// No description provided for @cashew_fieldDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get cashew_fieldDirection;

  /// No description provided for @cashew_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get cashew_expense;

  /// No description provided for @cashew_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get cashew_income;

  /// No description provided for @cashew_fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get cashew_fieldDate;

  /// No description provided for @cashew_fieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get cashew_fieldTime;

  /// No description provided for @cashew_fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get cashew_fieldAmount;

  /// No description provided for @cashew_fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cashew_fieldDescription;

  /// No description provided for @cashew_fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get cashew_fieldNote;

  /// No description provided for @cashew_fieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get cashew_fieldCurrency;

  /// No description provided for @cashew_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get cashew_apply;

  /// No description provided for @cashew_keep.
  ///
  /// In en, this message translates to:
  /// **'Leave as is'**
  String get cashew_keep;

  /// No description provided for @version_stateLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get version_stateLatest;

  /// No description provided for @version_stateUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get version_stateUpdate;

  /// No description provided for @version_stateOutdated.
  ///
  /// In en, this message translates to:
  /// **'Outdated'**
  String get version_stateOutdated;

  /// Cards tab hero
  ///
  /// In en, this message translates to:
  /// **'Card balances'**
  String get accounts_cardsOwed;

  /// Cards tab hero
  ///
  /// In en, this message translates to:
  /// **'What you owe across your cards, excluding the cards you left out of totals'**
  String get accounts_cardsOwedSub;

  /// What a credit card owes on its face
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get accounts_owedLabel;

  /// Pill label for days with no spending
  ///
  /// In en, this message translates to:
  /// **'No-spend'**
  String get calendar_noSpendPill;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get settings_trash;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Deleted items wait here'**
  String get settings_trashEmptySub;

  /// No description provided for @settings_trashCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{countText} items}}'**
  String settings_trashCount(int count, String countText);

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get settings_whatsNew;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Changes in this version'**
  String get settings_whatsNewSub;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get settings_changelog;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Every version, newest first ({count})'**
  String settings_changelogSub(Object count);

  /// Settings row opening the 24-hour activity log
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get settings_activityLog;

  /// Subtitle of the activity log row
  ///
  /// In en, this message translates to:
  /// **'Everything that changed in the last {hours} hours'**
  String settings_activityLogSub(String hours);

  /// Title of the activity log screen
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activity_title;

  /// The window the activity log covers
  ///
  /// In en, this message translates to:
  /// **'The last {hours} hours'**
  String activity_window(String hours);

  /// Empty state of the activity log
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed in the last {hours} hours.'**
  String activity_empty(String hours);

  /// Activity log action: a record was created
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get activity_added;

  /// Activity log action: a record was changed
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get activity_edited;

  /// Activity log action: a record was deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get activity_deleted;

  /// Activity log action: a record came back from the Trash
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get activity_restored;

  /// Activity log action: an import was applied
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get activity_imported;

  /// Activity log action: a backup was restored
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get activity_backupRestored;

  /// Activity log action: the Trash was emptied
  ///
  /// In en, this message translates to:
  /// **'Trash emptied'**
  String get activity_trashEmptied;

  /// A deleted row that can still be reached through the Trash
  ///
  /// In en, this message translates to:
  /// **'in the trash'**
  String get activity_openTrash;

  /// Tapping an activity row whose object no longer exists
  ///
  /// In en, this message translates to:
  /// **'That item is no longer there'**
  String get activity_gone;

  /// No description provided for @recurring_restOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Rest of {month}'**
  String recurring_restOfMonth(Object month);

  /// No description provided for @recurring_perYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} / year'**
  String recurring_perYear(String amount);

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recurring_pauseBtn;

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recurring_resumeBtn;

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurring_pausedBadge;

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'Change the next date'**
  String get recurring_changeDate;

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get recurring_selectBtn;

  /// No description provided for @recurring_paySelected.
  ///
  /// In en, this message translates to:
  /// **'Pay {count}'**
  String recurring_paySelected(String count);

  /// No description provided for @recurring_skipSelected.
  ///
  /// In en, this message translates to:
  /// **'Skip {count}'**
  String recurring_skipSelected(String count);

  /// Recurring action
  ///
  /// In en, this message translates to:
  /// **'A paused series stays out of what is due until you resume it'**
  String get recurring_pausedNotice;

  /// No description provided for @more_budgetsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{countText} budgets}}'**
  String more_budgetsSub(int count, String countText);

  /// No description provided for @more_goalsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 goal} other{{countText} goals}}'**
  String more_goalsSub(int count, String countText);

  /// No description provided for @home_netChanged.
  ///
  /// In en, this message translates to:
  /// **'{amount} in this period'**
  String home_netChanged(String amount);

  /// No description provided for @home_netChangedToday.
  ///
  /// In en, this message translates to:
  /// **'{amount} today'**
  String home_netChangedToday(String amount);

  /// No description provided for @home_netChangedSince.
  ///
  /// In en, this message translates to:
  /// **'{amount} since {date}'**
  String home_netChangedSince(String amount, String date);

  /// No description provided for @home_netChangedAllTime.
  ///
  /// In en, this message translates to:
  /// **'{amount} all time'**
  String home_netChangedAllTime(String amount);

  /// No description provided for @home_netUnchangedAllTime.
  ///
  /// In en, this message translates to:
  /// **'No change since you started'**
  String get home_netUnchangedAllTime;

  /// Net worth card
  ///
  /// In en, this message translates to:
  /// **'No change in net worth in this period'**
  String get home_netUnchanged;

  /// No description provided for @home_netUnchangedToday.
  ///
  /// In en, this message translates to:
  /// **'No change in net worth today'**
  String get home_netUnchangedToday;

  /// No description provided for @home_netUnchangedSince.
  ///
  /// In en, this message translates to:
  /// **'No change in net worth since {date}'**
  String home_netUnchangedSince(String date);

  /// No description provided for @home_netAfterDebts.
  ///
  /// In en, this message translates to:
  /// **'Assets {assets} − {debtLabel} {amount}'**
  String home_netAfterDebts(String assets, String debtLabel, String amount);

  /// No description provided for @balanceChanges_title.
  ///
  /// In en, this message translates to:
  /// **'Balance changes'**
  String get balanceChanges_title;

  /// No description provided for @balanceChanges_handEditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hand edits'**
  String get balanceChanges_handEditsTitle;

  /// No description provided for @balanceChanges_notSpending.
  ///
  /// In en, this message translates to:
  /// **'Not spending'**
  String get balanceChanges_notSpending;

  /// No description provided for @balanceChanges_sourceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edited by hand'**
  String get balanceChanges_sourceEdit;

  /// No description provided for @balanceChanges_sourceReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconciled with transactions'**
  String get balanceChanges_sourceReconcile;

  /// No description provided for @balanceChanges_sourceGold.
  ///
  /// In en, this message translates to:
  /// **'Gold repriced'**
  String get balanceChanges_sourceGold;

  /// One recorded balance change: what it was and what it became
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String balanceChanges_range(String from, String to);

  /// In the reconcile dialog: how much of the gap is recorded hand-made balance changes
  ///
  /// In en, this message translates to:
  /// **'Recorded manual changes: {amount} ({count})'**
  String card_reconcileRecorded(String amount, String count);

  /// No description provided for @backup_balanceChanges.
  ///
  /// In en, this message translates to:
  /// **'Balance changes'**
  String get backup_balanceChanges;

  /// No description provided for @entry_pill_split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get entry_pill_split;

  /// No description provided for @entry_pill_splitAccounts.
  ///
  /// In en, this message translates to:
  /// **'Split accounts'**
  String get entry_pill_splitAccounts;

  /// No description provided for @entry_pill_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get entry_pill_upcoming;

  /// No description provided for @entry_pill_repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get entry_pill_repeat;

  /// No description provided for @entry_review.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get entry_review;

  /// No description provided for @entry_reviewFlags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get entry_reviewFlags;

  /// No description provided for @add_transaction_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get add_transaction_date;

  /// No description provided for @entry_row_extraFee.
  ///
  /// In en, this message translates to:
  /// **'Extra fee'**
  String get entry_row_extraFee;

  /// No description provided for @entry_row_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get entry_row_description;

  /// No description provided for @entry_row_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get entry_row_note;

  /// No description provided for @transactions_whatKind.
  ///
  /// In en, this message translates to:
  /// **'What kind of entry'**
  String get transactions_whatKind;

  /// No description provided for @transactions_anyCategory.
  ///
  /// In en, this message translates to:
  /// **'Any category'**
  String get transactions_anyCategory;

  /// No description provided for @transactions_where.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get transactions_where;

  /// No description provided for @transactions_anyDebt.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get transactions_anyDebt;

  /// No description provided for @transactions_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get transactions_reset;

  /// No description provided for @transactions_filtersOn.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String transactions_filtersOn(Object count);

  /// No description provided for @transactions_showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get transactions_showResults;

  /// No description provided for @transactions_noFilters.
  ///
  /// In en, this message translates to:
  /// **'No filters on'**
  String get transactions_noFilters;

  /// No description provided for @theming_title.
  ///
  /// In en, this message translates to:
  /// **'Theming'**
  String get theming_title;

  /// No description provided for @theming_page.
  ///
  /// In en, this message translates to:
  /// **'Screen ground'**
  String get theming_page;

  /// No description provided for @theming_panels.
  ///
  /// In en, this message translates to:
  /// **'Cards and panels'**
  String get theming_panels;

  /// No description provided for @theming_sheets.
  ///
  /// In en, this message translates to:
  /// **'Pop-up sheets'**
  String get theming_sheets;

  /// No description provided for @theming_header.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get theming_header;

  /// No description provided for @theming_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get theming_preview;

  /// No description provided for @theming_blend.
  ///
  /// In en, this message translates to:
  /// **'Blend'**
  String get theming_blend;

  /// No description provided for @theming_fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get theming_fade;

  /// No description provided for @theming_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Each screen and each panel, in your own colour'**
  String get theming_subtitle;

  /// No description provided for @theming_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset to the app palette'**
  String get theming_reset;

  /// No description provided for @theming_screens.
  ///
  /// In en, this message translates to:
  /// **'Each screen'**
  String get theming_screens;

  /// No description provided for @theming_screen_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get theming_screen_home;

  /// No description provided for @theming_screen_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get theming_screen_transactions;

  /// No description provided for @theming_screen_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get theming_screen_accounts;

  /// No description provided for @theming_screen_add.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get theming_screen_add;

  /// No description provided for @theming_screen_certificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get theming_screen_certificates;

  /// No description provided for @theming_screen_gam3ya.
  ///
  /// In en, this message translates to:
  /// **'Gam3ya'**
  String get theming_screen_gam3ya;

  /// No description provided for @theming_screen_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get theming_screen_more;

  /// No description provided for @theming_screen_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get theming_screen_settings;

  /// No description provided for @bill_pill.
  ///
  /// In en, this message translates to:
  /// **'Bill split'**
  String get bill_pill;

  /// No description provided for @bill_whoWasWith.
  ///
  /// In en, this message translates to:
  /// **'Who was with you on this bill'**
  String get bill_whoWasWith;

  /// No description provided for @bill_hint.
  ///
  /// In en, this message translates to:
  /// **'Their part stays out of your own cost. Paid money lands in an account; owed money becomes a debt against them.'**
  String get bill_hint;

  /// No description provided for @bill_addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add someone'**
  String get bill_addPerson;

  /// No description provided for @bill_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get bill_name;

  /// No description provided for @bill_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bill_amount;

  /// No description provided for @bill_paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get bill_paid;

  /// No description provided for @bill_owed.
  ///
  /// In en, this message translates to:
  /// **'Owes me'**
  String get bill_owed;

  /// No description provided for @bill_loan.
  ///
  /// In en, this message translates to:
  /// **'I owe them'**
  String get bill_loan;

  /// No description provided for @bill_paidInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into'**
  String get bill_paidInto;

  /// No description provided for @bill_chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get bill_chooseAccount;

  /// No description provided for @bill_yourShare.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get bill_yourShare;

  /// No description provided for @bill_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get bill_remove;

  /// No description provided for @bill_shares.
  ///
  /// In en, this message translates to:
  /// **'Who was in this bill'**
  String get bill_shares;

  /// No description provided for @detail_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get detail_edit;

  /// No description provided for @detail_duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get detail_duplicate;

  /// No description provided for @detail_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get detail_account;

  /// No description provided for @detail_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get detail_category;

  /// No description provided for @detail_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get detail_date;

  /// No description provided for @detail_fee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get detail_fee;

  /// No description provided for @detail_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get detail_note;

  /// No description provided for @picker_splitCategories.
  ///
  /// In en, this message translates to:
  /// **'Split across categories'**
  String get picker_splitCategories;

  /// No description provided for @picker_splitAccounts.
  ///
  /// In en, this message translates to:
  /// **'Split across accounts'**
  String get picker_splitAccounts;

  /// No description provided for @picker_leftToAllocate.
  ///
  /// In en, this message translates to:
  /// **'Left to allocate'**
  String get picker_leftToAllocate;

  /// No description provided for @picker_backToPick.
  ///
  /// In en, this message translates to:
  /// **'Pick one instead'**
  String get picker_backToPick;

  /// No description provided for @picker_applySplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get picker_applySplit;

  /// No description provided for @picker_modeMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple'**
  String get picker_modeMultiple;

  /// No description provided for @picker_modeSingle.
  ///
  /// In en, this message translates to:
  /// **'Pick 1'**
  String get picker_modeSingle;

  /// No description provided for @picker_leftShort.
  ///
  /// In en, this message translates to:
  /// **'Left to allocate'**
  String get picker_leftShort;

  /// No description provided for @picker_voidWarning.
  ///
  /// In en, this message translates to:
  /// **'Choosing one clears the split you made'**
  String get picker_voidWarning;

  /// No description provided for @picker_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get picker_amount;

  /// No description provided for @picker_subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get picker_subcategories;

  /// No description provided for @picker_dateTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get picker_dateTimeTitle;

  /// No description provided for @picker_timeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get picker_timeOfDay;

  /// No description provided for @picker_am.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get picker_am;

  /// No description provided for @picker_periodAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get picker_periodAm;

  /// No description provided for @picker_periodPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get picker_periodPm;

  /// No description provided for @picker_pm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get picker_pm;

  /// No description provided for @picker_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get picker_done;

  /// No description provided for @split_summaryPrefix.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split_summaryPrefix;

  /// The instalment plans block's month pager caption.
  ///
  /// In en, this message translates to:
  /// **'This month, with pending instalments'**
  String get card_instalmentsThisMonth;

  /// The instalment plans block's month pager caption.
  ///
  /// In en, this message translates to:
  /// **'Next month, all of this month is paid'**
  String get card_instalmentsNextMonthPaid;

  /// The instalment plans block's month pager caption.
  ///
  /// In en, this message translates to:
  /// **'Past month'**
  String get card_instalmentsPastMonth;

  /// The instalment plans block's month pager caption.
  ///
  /// In en, this message translates to:
  /// **'Upcoming month'**
  String get card_instalmentsUpcomingMonth;

  /// No description provided for @card_instalmentsDueInMonth.
  ///
  /// In en, this message translates to:
  /// **'Due in {month}'**
  String card_instalmentsDueInMonth(String month);

  /// No description provided for @card_instalmentsNoneInMonth.
  ///
  /// In en, this message translates to:
  /// **'No instalments fall in {month}.'**
  String card_instalmentsNoneInMonth(String month);

  /// The debt page and its payment sheet.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get debt_due;

  /// The debt page and its payment sheet.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get debt_payment;

  /// The debt page and its payment sheet.
  ///
  /// In en, this message translates to:
  /// **'Moved money'**
  String get debt_movedMoney;

  /// The debt page and its payment sheet.
  ///
  /// In en, this message translates to:
  /// **'No transaction'**
  String get debt_noTransaction;

  /// No description provided for @debt_allWith.
  ///
  /// In en, this message translates to:
  /// **'All debts with {name}'**
  String debt_allWith(String name);

  /// The label over the plans screen's month figure.
  ///
  /// In en, this message translates to:
  /// **'Due this month'**
  String get card_instalmentsDueLabel;

  /// No description provided for @card_instalmentsPlansCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 plan} other{{countText} plans}}'**
  String card_instalmentsPlansCount(int count, String countText);

  /// No description provided for @card_instalmentsRemainingOf.
  ///
  /// In en, this message translates to:
  /// **'{amount} left across {count, plural, =1{1 plan} other{{countText} plans}}'**
  String card_instalmentsRemainingOf(
      Object amount, num count, Object countText);

  /// No description provided for @card_instalmentsSetAsideMonths.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} a month for the {months} months left'**
  String card_instalmentsSetAsideMonths(String amount, String months);

  /// No description provided for @card_instalmentsSetAsideOneMonth.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} before next month'**
  String card_instalmentsSetAsideOneMonth(String amount);

  /// No description provided for @card_instalmentsSetAsideTwoMonths.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} a month for the 2 months left'**
  String card_instalmentsSetAsideTwoMonths(String amount);

  /// No description provided for @card_instalmentsSetAsideManyMonths.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} a month for the {months} months left'**
  String card_instalmentsSetAsideManyMonths(String amount, String months);

  /// Beside the instalments month figure when the last payment lands in the current month.
  ///
  /// In en, this message translates to:
  /// **'The rest falls due this month'**
  String get card_instalmentsSetAsideDueNow;

  /// No description provided for @card_instalmentsRemainingLine.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {total} left · last payment {month}'**
  String card_instalmentsRemainingLine(
      String remaining, String total, String month);

  /// What the next 30 days already owe, on the calendar.
  ///
  /// In en, this message translates to:
  /// **'Due in the next 30 days'**
  String get calendar_forwardDue;

  /// No description provided for @payment_groupCashBank.
  ///
  /// In en, this message translates to:
  /// **'Cash & Bank'**
  String get payment_groupCashBank;

  /// No description provided for @payment_groupEwallets.
  ///
  /// In en, this message translates to:
  /// **'E-wallets'**
  String get payment_groupEwallets;

  /// No description provided for @payment_groupSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get payment_groupSavings;

  /// No description provided for @payment_groupCardsPaylater.
  ///
  /// In en, this message translates to:
  /// **'Cards & Paylater'**
  String get payment_groupCardsPaylater;

  /// No description provided for @position_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet. Once you record a transaction or an account, Position starts filling in.'**
  String get position_empty;

  /// No description provided for @position_safeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get position_safeToSpend;

  /// No description provided for @position_nowLines.
  ///
  /// In en, this message translates to:
  /// **'{available} available · {committed} claimed · {days} days to the end of the window'**
  String position_nowLines(Object available, Object committed, Object days);

  /// No description provided for @position_shortfall.
  ///
  /// In en, this message translates to:
  /// **'{amount} short before the plan ends'**
  String position_shortfall(Object amount);

  /// No description provided for @position_netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get position_netWorth;

  /// No description provided for @position_reserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get position_reserve;

  /// No description provided for @position_due30.
  ///
  /// In en, this message translates to:
  /// **'{amount} due in {days} days'**
  String position_due30(Object amount, Object days);

  /// No description provided for @position_due30Sub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 commitment} other{{countText} commitments}}'**
  String position_due30Sub(num count, Object countText);

  /// No description provided for @position_partBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get position_partBills;

  /// No description provided for @position_partInstalments.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get position_partInstalments;

  /// No description provided for @position_partLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get position_partLoans;

  /// No description provided for @position_partOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed to people'**
  String get position_partOwed;

  /// No description provided for @position_partSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings and circles'**
  String get position_partSavings;

  /// No description provided for @position_spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get position_spent;

  /// No description provided for @position_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get position_transfers;

  /// No description provided for @position_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get position_income;

  /// No description provided for @position_biggestExpense.
  ///
  /// In en, this message translates to:
  /// **'Biggest expense'**
  String get position_biggestExpense;

  /// No description provided for @position_fullAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Full analysis'**
  String get position_fullAnalysis;

  /// No description provided for @position_available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get position_available;

  /// No description provided for @position_committed.
  ///
  /// In en, this message translates to:
  /// **'Committed'**
  String get position_committed;

  /// No description provided for @position_until.
  ///
  /// In en, this message translates to:
  /// **'before {date}'**
  String position_until(Object date);

  /// No description provided for @position_lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest point'**
  String get position_lowest;

  /// No description provided for @position_assumedNoPayout.
  ///
  /// In en, this message translates to:
  /// **'{name}: the circle is assumed not to pay out'**
  String position_assumedNoPayout(Object name);

  /// No description provided for @position_leftOutNoTurn.
  ///
  /// In en, this message translates to:
  /// **'{name}: no turn month, so it is left out'**
  String position_leftOutNoTurn(Object name);

  /// No description provided for @position_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get position_cash;

  /// No description provided for @position_gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get position_gold;

  /// No description provided for @position_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get position_assets;

  /// No description provided for @position_certificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get position_certificates;

  /// No description provided for @position_lent.
  ///
  /// In en, this message translates to:
  /// **'Money lent out'**
  String get position_lent;

  /// No description provided for @position_overdrawnAccounts.
  ///
  /// In en, this message translates to:
  /// **'Overdrawn accounts'**
  String get position_overdrawnAccounts;

  /// No description provided for @position_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get position_cards;

  /// No description provided for @position_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get position_loans;

  /// No description provided for @position_instalments.
  ///
  /// In en, this message translates to:
  /// **'Instalments'**
  String get position_instalments;

  /// No description provided for @position_circles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get position_circles;

  /// No description provided for @position_savingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get position_savingsGoals;

  /// No description provided for @position_totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get position_totalAssets;

  /// No description provided for @position_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed from people'**
  String get position_borrowed;

  /// No description provided for @position_totalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total liabilities'**
  String get position_totalLiabilities;

  /// No description provided for @position_circlesNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Circles (not counted in net worth)'**
  String get position_circlesNotCounted;

  /// No description provided for @position_addAsset.
  ///
  /// In en, this message translates to:
  /// **'Add an asset'**
  String get position_addAsset;

  /// No description provided for @position_itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{countText} items}}'**
  String position_itemsCount(num count, Object countText);

  /// No description provided for @position_variable.
  ///
  /// In en, this message translates to:
  /// **'Living estimate'**
  String get position_variable;

  /// No description provided for @position_nothingThatDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get position_nothingThatDay;

  /// No description provided for @position_tab.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position_tab;

  /// No description provided for @position_title.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position_title;

  /// No description provided for @position_subtitle.
  ///
  /// In en, this message translates to:
  /// **'What you can spend, what comes next, and what came before'**
  String get position_subtitle;

  /// No description provided for @position_bandNow.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get position_bandNow;

  /// No description provided for @position_bandNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get position_bandNext;

  /// No description provided for @position_bandPast.
  ///
  /// In en, this message translates to:
  /// **'PAST'**
  String get position_bandPast;

  /// No description provided for @backup_importFromCashew.
  ///
  /// In en, this message translates to:
  /// **'Import from Cashew (.sql or .csv)'**
  String get backup_importFromCashew;

  /// No description provided for @settings_sectionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settings_sectionDisplay;

  /// No description provided for @settings_sectionTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get settings_sectionTransactions;

  /// No description provided for @settings_sectionData.
  ///
  /// In en, this message translates to:
  /// **'Data & backup'**
  String get settings_sectionData;

  /// No description provided for @settings_sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settings_sectionSecurity;

  /// No description provided for @settings_reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settings_reminders;

  /// No description provided for @settings_remindersCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get settings_remindersCards;

  /// No description provided for @settings_remindersCardsSub.
  ///
  /// In en, this message translates to:
  /// **'Before a card bill is due'**
  String get settings_remindersCardsSub;

  /// No description provided for @settings_remindersLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get settings_remindersLoans;

  /// No description provided for @settings_remindersLoansSub.
  ///
  /// In en, this message translates to:
  /// **'Before a loan instalment'**
  String get settings_remindersLoansSub;

  /// No description provided for @settings_remindersCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get settings_remindersCertificates;

  /// No description provided for @settings_remindersCertificatesSub.
  ///
  /// In en, this message translates to:
  /// **'When a payout is due'**
  String get settings_remindersCertificatesSub;

  /// No description provided for @settings_remindersRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring payments'**
  String get settings_remindersRecurring;

  /// No description provided for @settings_remindersRecurringSub.
  ///
  /// In en, this message translates to:
  /// **'When a recurring payment is due'**
  String get settings_remindersRecurringSub;

  /// No description provided for @settings_remindersLended.
  ///
  /// In en, this message translates to:
  /// **'Money lent and borrowed'**
  String get settings_remindersLended;

  /// No description provided for @settings_remindersLendedSub.
  ///
  /// In en, this message translates to:
  /// **'When a repayment is due'**
  String get settings_remindersLendedSub;

  /// No description provided for @settings_reminderLead.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get settings_reminderLead;

  /// No description provided for @settings_reminderLeadDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{countText} days before}}'**
  String settings_reminderLeadDays(int count, String countText);

  /// No description provided for @settings_testNotification.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get settings_testNotification;

  /// No description provided for @settings_testNotificationSub.
  ///
  /// In en, this message translates to:
  /// **'Checks that notifications work on this phone'**
  String get settings_testNotificationSub;

  /// No description provided for @settings_testNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Sent just now'**
  String get settings_testNotificationSent;

  /// No description provided for @settings_testNotificationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in the phone settings'**
  String get settings_testNotificationBlocked;

  /// No description provided for @settings_dataCounts.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settings_dataCounts;

  /// No description provided for @settings_dataCountsLine.
  ///
  /// In en, this message translates to:
  /// **'{tx} transactions · {accounts} accounts · {cats} categories'**
  String settings_dataCountsLine(String tx, String accounts, String cats);

  /// No description provided for @settings_suggestCategory.
  ///
  /// In en, this message translates to:
  /// **'Suggest a category from the note'**
  String get settings_suggestCategory;

  /// No description provided for @settings_suggestCategorySub.
  ///
  /// In en, this message translates to:
  /// **'From your own history, on the device'**
  String get settings_suggestCategorySub;

  /// No description provided for @settings_appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settings_appLock;

  /// No description provided for @settings_appLockSub.
  ///
  /// In en, this message translates to:
  /// **'A PIN when the app opens'**
  String get settings_appLockSub;

  /// No description provided for @settings_appLockDelay.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get settings_appLockDelay;

  /// No description provided for @settings_appLockDelayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{countText} minutes}}'**
  String settings_appLockDelayMinutes(int count, String countText);

  /// No description provided for @settings_pinSet.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get settings_pinSet;

  /// No description provided for @settings_pinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get settings_pinChange;

  /// No description provided for @settings_pinTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get settings_pinTitle;

  /// No description provided for @settings_pinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm the PIN'**
  String get settings_pinConfirm;

  /// No description provided for @settings_pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get settings_pinWrong;

  /// No description provided for @settings_textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settings_textSize;

  /// No description provided for @settings_textSizeSub.
  ///
  /// In en, this message translates to:
  /// **'The size of figures and text in the app'**
  String get settings_textSizeSub;

  /// No description provided for @settings_textSizePreview.
  ///
  /// In en, this message translates to:
  /// **'12,345.67 EGP'**
  String get settings_textSizePreview;

  /// No description provided for @settings_defaultPeriod.
  ///
  /// In en, this message translates to:
  /// **'Default period'**
  String get settings_defaultPeriod;

  /// No description provided for @settings_defaultPeriodSub.
  ///
  /// In en, this message translates to:
  /// **'The period the app opens on'**
  String get settings_defaultPeriodSub;

  /// No description provided for @settings_ratesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates updated {when}'**
  String settings_ratesUpdated(String when);

  /// No description provided for @settings_ratesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh rates'**
  String get settings_ratesRefresh;

  /// No description provided for @settings_ratesNever.
  ///
  /// In en, this message translates to:
  /// **'Not fetched yet'**
  String get settings_ratesNever;

  /// No description provided for @settings_backupState.
  ///
  /// In en, this message translates to:
  /// **'Auto backup'**
  String get settings_backupState;

  /// No description provided for @settings_backupStateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settings_backupStateOff;

  /// No description provided for @settings_backupStateOn.
  ///
  /// In en, this message translates to:
  /// **'On · last copy {when}'**
  String settings_backupStateOn(String when);

  /// No description provided for @settings_ageToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get settings_ageToday;

  /// No description provided for @settings_ageYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get settings_ageYesterday;

  /// No description provided for @settings_ageDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{countText} days}}'**
  String settings_ageDays(int count, String countText);

  /// No description provided for @settings_backupStaleNudge.
  ///
  /// In en, this message translates to:
  /// **'Nudge me when the last copy is older than'**
  String get settings_backupStaleNudge;

  /// No description provided for @settings_trashRetention.
  ///
  /// In en, this message translates to:
  /// **'Trash retention'**
  String get settings_trashRetention;

  /// No description provided for @settings_trashRetentionDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String settings_trashRetentionDays(String count);

  /// No description provided for @settings_keepFor.
  ///
  /// In en, this message translates to:
  /// **'Keep for'**
  String get settings_keepFor;

  /// No description provided for @settings_trashAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-delete old items'**
  String get settings_trashAuto;

  /// No description provided for @settings_trashAutoSub.
  ///
  /// In en, this message translates to:
  /// **'Items older than the period below are removed for good'**
  String get settings_trashAutoSub;

  /// No description provided for @cashew_alreadyImportedTitle.
  ///
  /// In en, this message translates to:
  /// **'This file was already imported'**
  String get cashew_alreadyImportedTitle;

  /// No description provided for @cashew_alreadyImportedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{It wrote 1 row.} other{It wrote {countText} rows.}}'**
  String cashew_alreadyImportedBody(int count, String countText);

  /// No description provided for @cashew_batchEditedRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 of those rows you have edited since.} other{{countText} of those rows you have edited since.}}'**
  String cashew_batchEditedRows(int count, String countText);

  /// No description provided for @cashew_batchFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Rows from this file are already in your ledger'**
  String get cashew_batchFoundTitle;

  /// No description provided for @cashew_batchFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Adopt them to mark them as one import, or replace them with this import. Nothing changes until you choose.'**
  String get cashew_batchFoundBody;

  /// No description provided for @cashew_batchIdentical.
  ///
  /// In en, this message translates to:
  /// **'Identical'**
  String get cashew_batchIdentical;

  /// No description provided for @cashew_batchOtherCategory.
  ///
  /// In en, this message translates to:
  /// **'Filed under another category'**
  String get cashew_batchOtherCategory;

  /// No description provided for @cashew_batchOtherAmount.
  ///
  /// In en, this message translates to:
  /// **'Different amount'**
  String get cashew_batchOtherAmount;

  /// No description provided for @cashew_adopt.
  ///
  /// In en, this message translates to:
  /// **'Adopt these rows'**
  String get cashew_adopt;

  /// No description provided for @cashew_replace.
  ///
  /// In en, this message translates to:
  /// **'Replace with this import'**
  String get cashew_replace;

  /// No description provided for @cashew_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cashew_cancel;

  /// No description provided for @cashew_adopted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Adopted 1 row.} other{Adopted {countText} rows.}}'**
  String cashew_adopted(int count, String countText);

  /// No description provided for @cashew_batchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Imported batches'**
  String get cashew_batchesTitle;

  /// No description provided for @cashew_batchesUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Cashew import'**
  String get cashew_batchesUnnamed;

  /// No description provided for @cashew_batchRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this import'**
  String get cashew_batchRemove;

  /// No description provided for @cashew_batchRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The rows this import wrote are removed and their balances reversed. Rows you have edited since are kept.'**
  String get cashew_batchRemoveBody;

  /// No description provided for @cashew_batchRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {removed}, kept {kept} rows you had edited.'**
  String cashew_batchRemoved(Object kept, Object removed);

  /// The What's new card's title
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew_title;

  /// Hides the card until the next build
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get whatsNew_silence;

  /// Closes the card
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get whatsNew_done;

  /// Opens the optional tour
  ///
  /// In en, this message translates to:
  /// **'Take a quick tour (optional)'**
  String get whatsNew_tour;

  /// Skips the tour
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get whatsNew_skip;

  /// Next tour step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get whatsNew_next;

  /// Last tour step
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get whatsNew_finish;

  /// Heading over the versions he skipped
  ///
  /// In en, this message translates to:
  /// **'Earlier versions'**
  String get whatsNew_earlier;

  /// Shown when the card is capped
  ///
  /// In en, this message translates to:
  /// **'Older versions are in Settings › Changelog'**
  String get whatsNew_moreInChangelog;

  /// Signature under the card
  ///
  /// In en, this message translates to:
  /// **'Built by Mohamed Ashraf'**
  String get whatsNew_signature;

  /// Licence line
  ///
  /// In en, this message translates to:
  /// **'Based on Expensy by Mina Android, GPL-3.0'**
  String get whatsNew_basedOn;

  /// Tour step 1
  ///
  /// In en, this message translates to:
  /// **'Home bubbles'**
  String get whatsNew_tourStep1Title;

  /// Tour step 1
  ///
  /// In en, this message translates to:
  /// **'Each bubble is an account. Bigger means a bigger share of your total, and the percentage is on it. Tap one to open it.'**
  String get whatsNew_tourStep1Body;

  /// Tour step 2
  ///
  /// In en, this message translates to:
  /// **'Debts & Lending'**
  String get whatsNew_tourStep2Title;

  /// Tour step 2
  ///
  /// In en, this message translates to:
  /// **'One hub with tabs: All, Owed to me, I owe, Loans. Put people in folders like Family Home.'**
  String get whatsNew_tourStep2Body;

  /// Tour step 2 action
  ///
  /// In en, this message translates to:
  /// **'Open Debts & Lending'**
  String get whatsNew_tourOpenDebts;

  /// Tour step 3
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get whatsNew_tourStep3Title;

  /// Tour step 3
  ///
  /// In en, this message translates to:
  /// **'Open a card to see statement and due dates, instalments by month, and Reconcile balance if a balance drifts.'**
  String get whatsNew_tourStep3Body;

  /// Tour step 3 action
  ///
  /// In en, this message translates to:
  /// **'Open Accounts'**
  String get whatsNew_tourOpenAccounts;

  /// Tour step 4
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get whatsNew_tourStep4Title;

  /// Tour step 4
  ///
  /// In en, this message translates to:
  /// **'On Transactions, the filter button has account and debt chips with colour dots, Min and Max, and a separate Adjustments section.'**
  String get whatsNew_tourStep4Body;

  /// Tour step 4 action
  ///
  /// In en, this message translates to:
  /// **'Open Transactions'**
  String get whatsNew_tourOpenTransactions;

  /// Tour step 5
  ///
  /// In en, this message translates to:
  /// **'Come back any time'**
  String get whatsNew_tourStep5Title;

  /// Tour step 5
  ///
  /// In en, this message translates to:
  /// **'Settings > About > What\'s new reopens this card, and Settings > Changelog holds every version.'**
  String get whatsNew_tourStep5Body;

  /// Tour progress
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String whatsNew_stepOf(String step, String total);

  /// How many changes one version brought
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{countText} changes}}'**
  String whatsNew_changes(int count, String countText);

  /// Kind heading on the card
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get whatsNew_kindAdded;

  /// Kind heading on the card
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get whatsNew_kindChanged;

  /// Kind heading on the card
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get whatsNew_kindFixed;

  /// Kind heading on the card
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get whatsNew_kindRemoved;

  /// No description provided for @lock_title.
  ///
  /// In en, this message translates to:
  /// **'Qirsh is locked'**
  String get lock_title;

  /// No description provided for @lock_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the four digits'**
  String get lock_subtitle;

  /// No description provided for @lock_wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get lock_wrong;

  /// No description provided for @lock_setTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get lock_setTitle;

  /// No description provided for @lock_setSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Four digits, asked for every time the app opens'**
  String get lock_setSubtitle;

  /// No description provided for @lock_confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat the PIN'**
  String get lock_confirmTitle;

  /// No description provided for @lock_confirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type the same four digits again'**
  String get lock_confirmSubtitle;

  /// No description provided for @lock_mismatch.
  ///
  /// In en, this message translates to:
  /// **'The two do not match'**
  String get lock_mismatch;

  /// No description provided for @settings_appLockChange.
  ///
  /// In en, this message translates to:
  /// **'Change the PIN'**
  String get settings_appLockChange;

  /// No description provided for @settings_appLockRecovery.
  ///
  /// In en, this message translates to:
  /// **'A PIN cannot be recovered. The lock is never written into a backup, so reinstalling and restoring a copy comes back open.'**
  String get settings_appLockRecovery;

  /// No description provided for @settings_textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settings_textSizeSmall;

  /// No description provided for @settings_textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settings_textSizeNormal;

  /// No description provided for @settings_textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settings_textSizeLarge;

  /// No description provided for @settings_periodAsLeft.
  ///
  /// In en, this message translates to:
  /// **'As you left it'**
  String get settings_periodAsLeft;

  /// No description provided for @settings_periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get settings_periodThisMonth;

  /// The default period: the last 30 days. The count arrives already written in the app's numeral set, so an Arabic screen writes ٣٠ and the 123 setting writes 30.
  ///
  /// In en, this message translates to:
  /// **'Last {count} days'**
  String settings_periodLast30(String count);

  /// No description provided for @settings_periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get settings_periodAll;

  /// No description provided for @presets_title.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get presets_title;

  /// No description provided for @presets_count.
  ///
  /// In en, this message translates to:
  /// **'{count} templates'**
  String presets_count(String count);

  /// No description provided for @presets_filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get presets_filterAll;

  /// No description provided for @presets_duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get presets_duplicate;

  /// No description provided for @presets_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this template?'**
  String get presets_deleteTitle;

  /// No description provided for @presets_deleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed. You can undo this straight after.'**
  String presets_deleteBody(String title);

  /// No description provided for @presets_emptyWhat.
  ///
  /// In en, this message translates to:
  /// **'A template saves a transaction you make often, so it is one tap instead of a form.'**
  String get presets_emptyWhat;

  /// No description provided for @presets_seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get presets_seeAll;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @presets_starterCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get presets_starterCoffee;

  /// No description provided for @presets_starterTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get presets_starterTransport;

  /// No description provided for @presets_starterGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get presets_starterGroceries;

  /// No description provided for @presets_starterInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get presets_starterInternet;

  /// No description provided for @presets_amountFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get presets_amountFixed;

  /// No description provided for @presets_amountAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask each time'**
  String get presets_amountAsk;

  /// No description provided for @presets_note.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get presets_note;

  /// No description provided for @presets_saveAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get presets_saveAsTemplate;

  /// No description provided for @bank_title.
  ///
  /// In en, this message translates to:
  /// **'Bank messages'**
  String get bank_title;

  /// No description provided for @bank_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank messages'**
  String get bank_settingsTitle;

  /// No description provided for @bank_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read the messages the bank sends about your card, and review what the app understood'**
  String get bank_settingsSubtitle;

  /// No description provided for @bank_introTitle.
  ///
  /// In en, this message translates to:
  /// **'The app reads what the bank already sent you'**
  String get bank_introTitle;

  /// No description provided for @bank_introBody.
  ///
  /// In en, this message translates to:
  /// **'Each message from a sender you list below is kept exactly as it arrived, and read for its amount, its currency, whether it was a charge or a payment, the card\'s last four digits, the merchant and the date. Nothing is added to your accounts until you accept that message on the review screen.'**
  String get bank_introBody;

  /// No description provided for @bank_introLimit.
  ///
  /// In en, this message translates to:
  /// **'The app sees only messages that reach this phone, and only from the senders you name here. A message that arrives while the phone is off, or one the bank never sent, cannot be read.'**
  String get bank_introLimit;

  /// No description provided for @bank_permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading the messages'**
  String get bank_permissionTitle;

  /// No description provided for @bank_permissionOn.
  ///
  /// In en, this message translates to:
  /// **'The app may read messages. It reads only the senders you list below.'**
  String get bank_permissionOn;

  /// No description provided for @bank_permissionOff.
  ///
  /// In en, this message translates to:
  /// **'The app cannot read messages yet. Android will ask once; the app stores nothing until you allow it.'**
  String get bank_permissionOff;

  /// No description provided for @bank_permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get bank_permissionGranted;

  /// No description provided for @bank_allow.
  ///
  /// In en, this message translates to:
  /// **'Allow reading messages'**
  String get bank_allow;

  /// No description provided for @bank_sendersTitle.
  ///
  /// In en, this message translates to:
  /// **'Whose messages are the bank\'s'**
  String get bank_sendersTitle;

  /// No description provided for @bank_sendersSub.
  ///
  /// In en, this message translates to:
  /// **'Add the sender id the bank signs its messages with, such as CIB, or the number it writes from. Matching ignores spaces, dashes and the country code.'**
  String get bank_sendersSub;

  /// No description provided for @bank_senderHint.
  ///
  /// In en, this message translates to:
  /// **'CIB, or a number'**
  String get bank_senderHint;

  /// No description provided for @bank_addSender.
  ///
  /// In en, this message translates to:
  /// **'Add sender'**
  String get bank_addSender;

  /// No description provided for @bank_noSenders.
  ///
  /// In en, this message translates to:
  /// **'No sender added yet. The reader stays idle until you add one.'**
  String get bank_noSenders;

  /// No description provided for @bank_scanNow.
  ///
  /// In en, this message translates to:
  /// **'Read the messages now'**
  String get bank_scanNow;

  /// No description provided for @bank_scanning.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get bank_scanning;

  /// No description provided for @bank_scanNothingNew.
  ///
  /// In en, this message translates to:
  /// **'No new message from these senders.'**
  String get bank_scanNothingNew;

  /// No description provided for @bank_reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get bank_reviewTitle;

  /// No description provided for @bank_reviewShowDecided.
  ///
  /// In en, this message translates to:
  /// **'Show decided messages'**
  String get bank_reviewShowDecided;

  /// No description provided for @bank_reviewPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision: {count}'**
  String bank_reviewPending(int count);

  /// No description provided for @bank_reviewNonePending.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for a decision'**
  String get bank_reviewNonePending;

  /// No description provided for @bank_reviewRule.
  ///
  /// In en, this message translates to:
  /// **'Accepting writes the entry the message describes. Rejecting writes nothing, and keeps the message out of the next scan.'**
  String get bank_reviewRule;

  /// No description provided for @bank_reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No message is waiting. Read the messages from the previous screen.'**
  String get bank_reviewEmpty;

  /// No description provided for @bank_reviewEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'No message has been read yet.'**
  String get bank_reviewEmptyAll;

  /// No description provided for @bank_reviewWithCount.
  ///
  /// In en, this message translates to:
  /// **'Review the messages ({count})'**
  String bank_reviewWithCount(int count);

  /// No description provided for @bank_reviewAll.
  ///
  /// In en, this message translates to:
  /// **'Open the review screen'**
  String get bank_reviewAll;

  /// No description provided for @bank_accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get bank_accept;

  /// No description provided for @bank_reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get bank_reject;

  /// No description provided for @bank_stateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get bank_stateAccepted;

  /// No description provided for @bank_stateRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get bank_stateRejected;

  /// No description provided for @bank_factAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bank_factAmount;

  /// No description provided for @bank_factCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get bank_factCard;

  /// No description provided for @bank_factMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get bank_factMerchant;

  /// No description provided for @bank_factDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bank_factDate;

  /// No description provided for @bank_factMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum due'**
  String get bank_factMinimum;

  /// No description provided for @bank_factDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get bank_factDue;

  /// No description provided for @bank_notUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Not enough was understood from this message to write an entry. It can still be accepted or rejected.'**
  String get bank_notUnderstood;

  /// No description provided for @bank_kindCharge.
  ///
  /// In en, this message translates to:
  /// **'A charge on the card'**
  String get bank_kindCharge;

  /// No description provided for @bank_kindPayment.
  ///
  /// In en, this message translates to:
  /// **'A payment to the card'**
  String get bank_kindPayment;

  /// No description provided for @bank_kindStatement.
  ///
  /// In en, this message translates to:
  /// **'A statement'**
  String get bank_kindStatement;

  /// No description provided for @bank_kindUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unrecognised message'**
  String get bank_kindUnknown;

  /// No description provided for @bank_decidedRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected. Nothing was written.'**
  String get bank_decidedRejected;

  /// No description provided for @bank_decidedEntry.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The entry was added to the card.'**
  String get bank_decidedEntry;

  /// No description provided for @bank_decidedAlready.
  ///
  /// In en, this message translates to:
  /// **'Accepted. This amount is already recorded on that day, so nothing was added.'**
  String get bank_decidedAlready;

  /// No description provided for @bank_decidedNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'The card this message names is not in the app. Nothing was written.'**
  String get bank_decidedNeedsAccount;

  /// No description provided for @bank_decidedNothing.
  ///
  /// In en, this message translates to:
  /// **'Accepted. This message adds no entry.'**
  String get bank_decidedNothing;

  /// No description provided for @bank_statementSourceBank.
  ///
  /// In en, this message translates to:
  /// **'from the bank'**
  String get bank_statementSourceBank;

  /// No description provided for @bank_statementSourceTyped.
  ///
  /// In en, this message translates to:
  /// **'typed'**
  String get bank_statementSourceTyped;

  /// No description provided for @bank_statementSourceCalculated.
  ///
  /// In en, this message translates to:
  /// **'calculated'**
  String get bank_statementSourceCalculated;

  /// No description provided for @bank_kindTransfer.
  ///
  /// In en, this message translates to:
  /// **'A transfer between your accounts'**
  String get bank_kindTransfer;

  /// No description provided for @bank_factFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get bank_factFrom;

  /// No description provided for @bank_factTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get bank_factTo;

  /// No description provided for @bank_factFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get bank_factFee;

  /// No description provided for @bank_transferUnclear.
  ///
  /// In en, this message translates to:
  /// **'This reads as a transfer, but one end is not an account in the app. Nothing is written until you choose the account.'**
  String get bank_transferUnclear;

  /// No description provided for @bank_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get bank_edit;

  /// No description provided for @bank_decidedTransfer.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The transfer was written, with its fee inside it.'**
  String get bank_decidedTransfer;

  /// No description provided for @bank_decidedNeedsDestination.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written: this reads as a transfer, so both accounts have to be chosen first.'**
  String get bank_decidedNeedsDestination;

  /// No description provided for @bank_editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the entry'**
  String get bank_editTitle;

  /// No description provided for @bank_editAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get bank_editAmount;

  /// No description provided for @bank_editDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get bank_editDescription;

  /// No description provided for @bank_editAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get bank_editAccount;

  /// No description provided for @bank_editTransfer.
  ///
  /// In en, this message translates to:
  /// **'This is a transfer'**
  String get bank_editTransfer;

  /// No description provided for @bank_editTransferSub.
  ///
  /// In en, this message translates to:
  /// **'Money moving between two of your accounts, not a payment to someone else.'**
  String get bank_editTransferSub;

  /// No description provided for @bank_editToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get bank_editToAccount;

  /// No description provided for @bank_editFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get bank_editFee;

  /// No description provided for @bank_editFeeSub.
  ///
  /// In en, this message translates to:
  /// **'Kept inside the transfer, never a row of its own.'**
  String get bank_editFeeSub;

  /// No description provided for @bank_editCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get bank_editCategory;

  /// No description provided for @bank_editDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bank_editDate;

  /// No description provided for @bank_editSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bank_editSave;

  /// No description provided for @bank_editNotePending.
  ///
  /// In en, this message translates to:
  /// **'The message stays in review with these values until you accept it.'**
  String get bank_editNotePending;

  /// No description provided for @bank_editNoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Saving rewrites the entry this message wrote. The old entry goes to the trash, so it can be brought back.'**
  String get bank_editNoteAccepted;

  /// No description provided for @bank_labSwitch.
  ///
  /// In en, this message translates to:
  /// **'Bank message reader'**
  String get bank_labSwitch;

  /// No description provided for @bank_labSwitchSub.
  ///
  /// In en, this message translates to:
  /// **'Read the bank\'s messages and review what the app understood before anything is written'**
  String get bank_labSwitchSub;

  /// No description provided for @bank_pairExact.
  ///
  /// In en, this message translates to:
  /// **'One transfer, found by its two messages'**
  String get bank_pairExact;

  /// No description provided for @bank_pairProbable.
  ///
  /// In en, this message translates to:
  /// **'Probably one transfer, with a fee'**
  String get bank_pairProbable;

  /// No description provided for @bank_pairConfirm.
  ///
  /// In en, this message translates to:
  /// **'This is one transfer'**
  String get bank_pairConfirm;

  /// No description provided for @bank_decidedNeedsCategory.
  ///
  /// In en, this message translates to:
  /// **'Nothing was written: this charge needs a category first.'**
  String get bank_decidedNeedsCategory;

  /// No description provided for @bank_mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Which account each sender is about'**
  String get bank_mapTitle;

  /// No description provided for @bank_mapSub.
  ///
  /// In en, this message translates to:
  /// **'Used when a message does not carry the card\'s last four digits. A message that still cannot be placed stays in review.'**
  String get bank_mapSub;

  /// No description provided for @bank_mapNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get bank_mapNone;

  /// No description provided for @bank_gapTitle.
  ///
  /// In en, this message translates to:
  /// **'The transfer gap'**
  String get bank_gapTitle;

  /// No description provided for @bank_gapSub.
  ///
  /// In en, this message translates to:
  /// **'Money leaving one account and arriving in another, for the same amount, inside this gap, is one transfer.'**
  String get bank_gapSub;

  /// No description provided for @bank_scanWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'How far back the first read goes'**
  String get bank_scanWindowTitle;

  /// No description provided for @bank_scanWindowSub.
  ///
  /// In en, this message translates to:
  /// **'A first read is a list you have to get through, so it does not start at the beginning of time.'**
  String get bank_scanWindowSub;

  /// No description provided for @bank_months.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String bank_months(String count);

  /// No description provided for @bank_minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String bank_minutes(String count);

  /// No description provided for @bank_hours.
  ///
  /// In en, this message translates to:
  /// **'{count} hours'**
  String bank_hours(String count);

  /// No description provided for @bank_clearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the messages I have decided about'**
  String get bank_clearTitle;

  /// No description provided for @bank_clearSub.
  ///
  /// In en, this message translates to:
  /// **'Removes the messages already accepted or rejected. The entries they wrote stay.'**
  String get bank_clearSub;

  /// No description provided for @bank_cleared.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} message(s).'**
  String bank_cleared(String count);

  /// No description provided for @bank_unitMonthOne.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get bank_unitMonthOne;

  /// No description provided for @bank_unitMonthFew.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get bank_unitMonthFew;

  /// No description provided for @bank_unitMonthMany.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get bank_unitMonthMany;

  /// No description provided for @bank_unitHourOne.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get bank_unitHourOne;

  /// No description provided for @bank_unitHourFew.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get bank_unitHourFew;

  /// No description provided for @bank_unitHourMany.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get bank_unitHourMany;

  /// No description provided for @bank_unitMinuteOne.
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get bank_unitMinuteOne;

  /// No description provided for @bank_unitMinuteFew.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get bank_unitMinuteFew;

  /// No description provided for @bank_unitMinuteMany.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get bank_unitMinuteMany;

  /// No description provided for @bank_unitMessageOne.
  ///
  /// In en, this message translates to:
  /// **'message'**
  String get bank_unitMessageOne;

  /// No description provided for @bank_unitMessageFew.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get bank_unitMessageFew;

  /// No description provided for @bank_unitMessageMany.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get bank_unitMessageMany;

  /// No description provided for @bank_reviewPendingPrefix.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision:'**
  String get bank_reviewPendingPrefix;

  /// No description provided for @bank_unitMonthTwo.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get bank_unitMonthTwo;

  /// No description provided for @bank_unitHourTwo.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get bank_unitHourTwo;

  /// No description provided for @bank_unitMinuteTwo.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get bank_unitMinuteTwo;

  /// No description provided for @bank_unitMessageTwo.
  ///
  /// In en, this message translates to:
  /// **'messages'**
  String get bank_unitMessageTwo;

  /// No description provided for @bank_decidedStatementMessage.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Nothing was written: your statement comes by email, so the figure on the card is the one you type.'**
  String get bank_decidedStatementMessage;

  /// No description provided for @bank_statementByEmail.
  ///
  /// In en, this message translates to:
  /// **'This is a statement. It arrives in your email, so the card\'s figure is the one you type - accepting writes nothing.'**
  String get bank_statementByEmail;

  /// No description provided for @bank_statementEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement balance'**
  String get bank_statementEntryTitle;

  /// No description provided for @bank_statementEntryIntro.
  ///
  /// In en, this message translates to:
  /// **'Your statement arrives in your email. Type the amount here with the statement it belongs to; the card page shows it while that statement is the open one, and goes back to its own calculation once the cycle moves on.'**
  String get bank_statementEntryIntro;

  /// No description provided for @bank_statementEntryAmount.
  ///
  /// In en, this message translates to:
  /// **'Statement amount'**
  String get bank_statementEntryAmount;

  /// No description provided for @bank_statementEntryDate.
  ///
  /// In en, this message translates to:
  /// **'Statement date'**
  String get bank_statementEntryDate;

  /// No description provided for @bank_statementEntrySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get bank_statementEntrySave;

  /// No description provided for @bank_statementEntryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear it, and use the calculated figure'**
  String get bank_statementEntryClear;

  /// No description provided for @bank_statementEntryCalculated.
  ///
  /// In en, this message translates to:
  /// **'The app\'s own figure right now: {amount}'**
  String bank_statementEntryCalculated(String amount);

  /// No description provided for @bank_statementEditHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to type the statement amount'**
  String get bank_statementEditHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'bn',
        'de',
        'en',
        'es',
        'fr',
        'hi',
        'it',
        'ja',
        'pt',
        'ru',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
