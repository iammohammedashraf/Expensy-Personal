// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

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
  String get appTitle => 'खर्चा';

  @override
  String get settings_title => 'सेटिंग्स';

  @override
  String get settings_appearance => 'प्रकटन';

  @override
  String get settings_theme => 'थीम';

  @override
  String get settings_system => 'सिस्टम';

  @override
  String get settings_light => 'हल्का';

  @override
  String get settings_dark => 'गहरा';

  @override
  String get settings_amoledTitle => 'प्योर ब्लैक (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'डार्क मोड में काली पृष्ठभूमि को लागू करता है';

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
  String get settings_systemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settings_dynamicColor => 'गतिशील रंग';

  @override
  String get settings_dynamicColorSubtitle =>
      'सिस्टम वॉलपेपर रंगों का उपयोग करें';

  @override
  String get settings_accentColor => 'एक्सेंट रंग';

  @override
  String get settings_accentColorSubtitle => 'ऐप के लिए बीज का रंग चुनें';

  @override
  String get settings_appFont => 'ऐप फ़ॉन्ट';

  @override
  String get settings_currency => 'मुद्रा';

  @override
  String get settings_defaultCurrency => 'डिफ़ॉल्ट मुद्रा';

  @override
  String get settings_preferences => 'प्राथमिकताएं';

  @override
  String get settings_weekStartsOn => 'सप्ताह शुरू होता है';

  @override
  String get settings_monday => 'सोमवार';

  @override
  String get settings_sunday => 'रविवार';

  @override
  String get settings_hideBalance => 'बैलेंस छुपाएं';

  @override
  String get settings_hideBalanceSubtitle => 'राशियों के बजाय ••••• दिखाएं';

  @override
  String get settings_language => 'भाषा';

  @override
  String get settings_profile => 'प्रोफ़ाइल';

  @override
  String get settings_displayName => 'प्रदर्शित नाम';

  @override
  String get settings_notSet => 'सेट नहीं किया गया';

  @override
  String get settings_about => 'के बारे में';

  @override
  String get settings_version => 'संस्करण';

  @override
  String get settings_privacy => 'गोपनीयता';

  @override
  String settings_privacySubtitle(String percent) {
    return 'सभी डेटा स्थानीय रूप से संग्रहीत — 100% ऑफ़लाइन';
  }

  @override
  String get settings_github => 'गिटहब';

  @override
  String get settings_githubSubtitle => 'स्रोत कोड देखें';

  @override
  String get settings_developer => 'डेवलपर';

  @override
  String get settings_developerSubtitle =>
      'Mina Android द्वारा और प्रोजेक्ट्स खोजें';

  @override
  String get settings_githubProfile => 'GitHub प्रोफ़ाइल';

  @override
  String get settings_developerWebsite => 'डेवलपर वेबसाइट';

  @override
  String get settings_close => 'बंद करें';

  @override
  String get settings_yourName => 'आपका नाम';

  @override
  String get settings_cancel => 'रद्द करें';

  @override
  String get settings_save => 'सहेजें';

  @override
  String recurring_expenses(Object count) {
    return 'खर्च ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'आय ($count)';
  }

  @override
  String get recurring_monthly => 'मासिक';

  @override
  String get recurring_weekly => 'साप्ताहिक';

  @override
  String get recurring_noRecurringExpenses => 'कोई आवर्ती खर्च नहीं';

  @override
  String get recurring_noRecurringIncome => 'कोई आवर्ती आय नहीं';

  @override
  String get recurring_addExpense => 'खर्च जोड़ें';

  @override
  String get recurring_addIncome => 'आय जोड़ें';

  @override
  String get recurring_tapPlusToAddOne => 'जोड़ने के लिए + टैप करें';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return '$date से · जारी';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$total में से $paid का भुगतान किया गया';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'कुल: $amount';
  }

  @override
  String get recurring_overdue => 'अतिदेय!';

  @override
  String get recurring_dueToday => 'आज देय';

  @override
  String recurring_dueInDays(Object days) {
    return '$days दिन में देय';
  }

  @override
  String get recurring_edit => 'संपादित करें';

  @override
  String get recurring_skipBtn => 'छोड़ें';

  @override
  String recurring_nextDate(Object date) {
    return 'अगला: $date';
  }

  @override
  String get recurring_pay => 'भुगतान करें';

  @override
  String get recurring_del => 'हटाएं';

  @override
  String recurring_historyCount(Object count) {
    return 'इतिहास ($count)';
  }

  @override
  String get recurring_paymentHistory => 'भुगतान इतिहास';

  @override
  String get recurring_notificationPermissionDenied =>
      'सूचना की अनुमति अस्वीकृत। इसे सेटिंग्स → ऐप्स → Expensy → सूचनाएँ में सक्षम करें।';

  @override
  String get recurring_remindMeAt => 'मुझे याद दिलाएं';

  @override
  String get recurring_editRecurring => 'आवर्ती संपादित करें';

  @override
  String get recurring_addRecurring => 'आवर्ती भुगतान जोड़ें';

  @override
  String get recurring_name => 'नाम';

  @override
  String get recurring_amountPerPayment => 'प्रति भुगतान राशि';

  @override
  String recurring_firstDate(Object date) {
    return 'प्रथम: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'अंतिम: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'कोई अंतिम भुगतान नहीं (जारी)';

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
  String get accounts_refreshExchangeRates => 'विनिमय दरें रीफ़्रेश करें';

  @override
  String get accounts_noAccounts => 'कोई खाते नहीं';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'अपना पहला खाता जोड़ने के लिए + टैप करें';

  @override
  String get accounts_fetchingExchangeRates =>
      'विनिमय दरें प्राप्त की जा रही हैं…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'विनिमय दरें अनुपलब्ध (ऑफ़लाइन)। शेष राशि मूल मुद्रा में दिखाई गई है।';

  @override
  String get accounts_unknown => 'अज्ञात';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'दरें $timeStr अपडेट की गईं · रीफ़्रेश करने के लिए ↺ टैप करें';
  }

  @override
  String get accounts_goldCaps => 'स्वर्ण';

  @override
  String get accounts_balance => 'शेष राशि';

  @override
  String get accounts_income => 'आय';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'खर्च';

  @override
  String get accounts_txs => 'लेन-देन';

  @override
  String get accounts_value => 'मूल्य';

  @override
  String get accounts_karat => 'कैरेट';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage शुद्ध';
  }

  @override
  String get accounts_weightLabel => 'वजन';

  @override
  String get accounts_perGram => 'प्रति ग्राम';

  @override
  String get accounts_bank => 'बैंक';

  @override
  String get accounts_cash => 'नकद';

  @override
  String get accounts_savings => 'बचत';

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
  String get accounts_creditCard => 'क्रेडिट कार्ड';

  @override
  String get accounts_eWallet => 'ई-वॉलेट';

  @override
  String get accounts_gold => 'स्वर्ण';

  @override
  String get accounts_editAccount => 'खाता संपादित करें';

  @override
  String get accounts_addAccount => 'नया खाता जोड़ें';

  @override
  String get accounts_accountName => 'खाता नाम';

  @override
  String get accounts_weightInGrams => 'ग्राम में वजन';

  @override
  String get accounts_initialBalance => 'प्रारंभिक शेष';

  @override
  String get accounts_wontCountTowardYourHome =>
      'आपकी होम स्क्रीन के कुल योग में नहीं गिना जाएगा';

  @override
  String get accounts_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get accounts_addAccountBtn => 'खाता जोड़ें';

  @override
  String get accounts_fetchingGoldPrice => 'सोने की कीमत प्राप्त की जा रही है…';

  @override
  String get accounts_goldPriceUnavailable =>
      'सोने की कीमत अनुपलब्ध — अपना कनेक्शन जांचें';

  @override
  String lended_person_owesYou(Object name) {
    return '$name आप पर बकाया है';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'आप $name पर बकाया हैं';
  }

  @override
  String get lended_person_allSettledUp => 'सब चुकता हो गया';

  @override
  String get lended_person_noRecordsYet => 'अभी कोई रिकॉर्ड नहीं';

  @override
  String get lended_person_tapPlusToLog =>
      'उधार दिए गए या लिए गए पैसे लॉग करने के लिए + टैप करें';

  @override
  String get lended_person_name => 'नाम';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get lended_person_lent => 'उधार दिया';

  @override
  String get lended_person_borrowed => 'उधार लिया';

  @override
  String get lended_person_overdue => 'अतिदेय!';

  @override
  String lended_person_due(Object date) {
    return '$date को देय';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return '$time पर अनुस्मारक';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'सूचना की अनुमति अस्वीकृत। इसे सेटिंग्स → ऐप्स → Expensy → सूचनाएँ में सक्षम करें।';

  @override
  String get lended_person_remindMeAtPrompt => 'मुझे याद दिलाएं';

  @override
  String get lended_person_editRecord => 'रिकॉर्ड संपादित करें';

  @override
  String get lended_person_addRecord => 'रिकॉर्ड जोड़ें';

  @override
  String get lended_person_amount => 'राशि';

  @override
  String lended_person_dueColon(Object date) {
    return 'देय: $date';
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
  String get lended_person_noDueDate => 'कोई देय तिथि नहीं';

  @override
  String get lended_person_setDueFirst => 'पहले देय तिथि सेट करें';

  @override
  String get lended_person_notifiedOnDue => 'आपको देय तिथि पर सूचित किया जाएगा';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'यह देय होने पर सूचना प्राप्त करें';

  @override
  String get lended_person_thatTimePassed =>
      'आज वह समय बीत चुका है — आपको इसके बजाय शीघ्र ही सूचित किया जाएगा।';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'सूचना $date को $time पर आएगी।';
  }

  @override
  String get lended_person_saveChangesBtn => 'परिवर्तन सहेजें';

  @override
  String get lended_person_addRecordBtn => 'रिकॉर्ड जोड़ें';

  @override
  String get transactions_searchTransactions => 'लेन-देन खोजें...';

  @override
  String get transactions_all => 'सभी';

  @override
  String get transactions_income => 'आय';

  @override
  String get transactions_expenses => 'खर्च';

  @override
  String get transactions_lent => 'उधार दिया';

  @override
  String get transactions_borrowed => 'उधार लिया';

  @override
  String get transactions_noTransactions => 'कोई लेन-देन नहीं';

  @override
  String get transactions_tapPlusToAddOne => 'एक जोड़ने के लिए + टैप करें';

  @override
  String get transactions_today => 'आज';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'कल';

  @override
  String transactions_lentTo(Object name) {
    return '$name को उधार दिया';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return '$name से उधार लिया';
  }

  @override
  String get transactions_unknown => 'अज्ञात';

  @override
  String transactions_due(Object date) {
    return '$date को देय';
  }

  @override
  String get transactions_unsettled => 'अनिर्णीत';

  @override
  String get onboarding_restoreFailed =>
      'पुनर्स्थापना विफल: फ़ाइल दूषित हो सकती है या Expensy बैकअप नहीं हो सकती है।';

  @override
  String get onboarding_continue => 'जारी रखें';

  @override
  String get onboarding_getStarted => 'शुरू करें';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'आपका व्यक्तिगत, 100% ऑफ़लाइन वित्त ट्रैकर।\nक्या आपके पास पहले से किसी अन्य डिवाइस या पिछले इंस्टॉल से बैकअप है?';
  }

  @override
  String get onboarding_restoring => 'पुनर्स्थापित किया जा रहा है...';

  @override
  String get onboarding_chooseBackupFile => 'बैकअप फ़ाइल चुनें';

  @override
  String get onboarding_letsGetYouSetUp => 'आइए आपका सेटअप करें';

  @override
  String get onboarding_yourName => 'आपका नाम';

  @override
  String get onboarding_accountName => 'खाता नाम';

  @override
  String get onboarding_bank => 'बैंक';

  @override
  String get onboarding_cash => 'नकद';

  @override
  String get onboarding_savings => 'बचत';

  @override
  String get onboarding_credit => 'क्रेडिट';

  @override
  String get onboarding_wallet => 'वॉलेट';

  @override
  String get onboarding_startingBalance => 'प्रारंभिक शेष';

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
      'यह आपके सभी वर्तमान डेटा को बैकअप से बदल देगा।\nइसे पूर्ववत नहीं किया जा सकता है।';

  @override
  String get backup_whatsIncluded => 'क्या शामिल है';

  @override
  String get backup_backupDescription =>
      'हर बैकअप में आपका सारा डेटा शामिल है — खाते, लेन-देन, आवर्ती भुगतान और उनका भुगतान/छोड़ने का इतिहास, बजट, विशलिस्ट आइटम, उधार दिए गए और लिए गए व्यक्ति और रिकॉर्ड, संपत्तियां, श्रेणियां और ऐप सेटिंग्स।';

  @override
  String get backup_saving => 'सहेजा जा रहा है...';

  @override
  String get backup_saveBackup => 'बैकअप सहेजें';

  @override
  String get backup_restoring => 'पुनर्स्थापित किया जा रहा है...';

  @override
  String get backup_restoreBackupBtn => 'बैकअप पुनर्स्थापित करें';

  @override
  String get backup_restoreWarningText =>
      'किसी भी ऐप संस्करण के बैकअप के साथ संगत। गुम फ़ील्ड सुरक्षित डिफ़ॉल्ट से भरे गए हैं।';

  @override
  String get backup_included => 'शामिल';

  @override
  String get backup_accounts => 'खाते';

  @override
  String get backup_transactions => 'लेन-देन';

  @override
  String get backup_recurringPayments => 'आवर्ती भुगतान';

  @override
  String get backup_recurringHistory => 'आवर्ती इतिहास';

  @override
  String get backup_budgets => 'बजट';

  @override
  String get backup_wishlist => 'विशलिस्ट';

  @override
  String get backup_lentPeople => 'उधार दिया/लिया — लोग';

  @override
  String get backup_lentRecords => 'उधार दिया/लिया — रिकॉर्ड';

  @override
  String get backup_assets => 'संपत्तियां';

  @override
  String get backup_categories => 'श्रेणियां';

  @override
  String get backup_settings => 'सेटिंग्स';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'बैकअप सफलतापूर्वक सहेजा गया:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'बैकअप विफल: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (v$originalVersion से v$schemaVersion में अपग्रेड किया गया)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'डेटा सफलतापूर्वक पुनर्स्थापित किया गया!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'पुनर्स्थापना विफल: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'पुनर्स्थापना विफल: फ़ाइल दूषित हो सकती है या Expensy बैकअप नहीं हो सकती है।';

  @override
  String get budget_noBudgetsYet => 'अभी तक कोई बजट नहीं';

  @override
  String get budget_tapToAddBudget =>
      'प्रति श्रेणी खर्च सीमा निर्धारित करने के लिए + टैप करें';

  @override
  String get budget_budgeted => 'बजट में रखा गया';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'खर्च के लिए शेष';

  @override
  String get budget_spent => 'खर्च किया गया';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'सीमा से अधिक';

  @override
  String get budget_unknown => 'अज्ञात';

  @override
  String get budget_weeklyLabel => 'साप्ताहिक';

  @override
  String get budget_monthlyLabel => 'मासिक';

  @override
  String budget_overAmount(Object amount) {
    return '$amount अधिक';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount शेष';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent उपयोग किया गया';
  }

  @override
  String get budget_editBudget => 'बजट संपादित करें';

  @override
  String get budget_setBudget => 'नया बजट जोड़ें';

  @override
  String get budget_budgetAmount => 'बजट राशि';

  @override
  String budget_previewFor(Object catName) {
    return '\"$catName\" के लिए पूर्वावलोकन';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'खर्च: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return '$amount में से';
  }

  @override
  String get budget_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get budget_budget => 'बजट';

  @override
  String get budget_rollover => 'रोलओवर (लिफाफा)';

  @override
  String get budget_rolloverDesc =>
      'अप्रयुक्त अधिशेष या घाटे को अगली अवधि में ले जाएं';

  @override
  String get budget_rolloverBadge => 'रोलओवर';

  @override
  String budget_base(Object amount) {
    return 'आधार: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'रोलओवर ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'कुल उपलब्ध: $amount';
  }

  @override
  String get budget_lastWeek => 'पिछला सप्ताह';

  @override
  String get pacing_dailyBudget => 'सुरक्षित दैनिक खर्च';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'सुरक्षित खर्च: $amount/दिन ($days दिन शेष)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'खर्च की गति तेज — $amount/दिन तक सीमित रखें';
  }

  @override
  String get pacing_overPaced =>
      'गति चेतावनी — बजट में रहने के लिए खर्च धीमा करें';

  @override
  String get pacing_budgetExhausted => 'बजट समाप्त — कोई दैनिक भत्ता शेष नहीं';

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
  String get pacing_onTrack => 'नियंत्रण में';

  @override
  String get pacing_fast => 'तेज गति';

  @override
  String get pacing_alert => 'गति चेतावनी';

  @override
  String pacing_daysLeft(Object days) {
    return '$days दिन शेष';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'बजट सीमा निर्धारित करने के लिए टैप करें →';

  @override
  String get pacing_dailyAvgPace => 'दैनिक गति';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / दिन';
  }

  @override
  String get calendar_title => 'वित्तीय कैलेंडर';

  @override
  String get calendar_subtitle => 'दैनिक खर्च हीटमैप और देय तिथियां';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count शून्य-खर्च दिन';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'शून्य-खर्च दिवस!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'शानदार वित्तीय अनुशासन! आज कोई खर्च नहीं हुआ।';

  @override
  String get calendar_billsDue => 'देय बिल और सदस्यताएँ';

  @override
  String get calendar_loansDue => 'देय ऋण किश्तें';

  @override
  String get calendar_forwardBills => 'बिल और सदस्यताएँ';

  @override
  String get calendar_forwardLoans => 'ऋण किस्तें';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'अपेक्षित पुनर्भुगतान';

  @override
  String calendar_dayTransactions(Object count) {
    return 'लेन-देन ($count)';
  }

  @override
  String get calendar_noActivity => 'इस तिथि पर कोई लेन-देन या देयता नहीं है';

  @override
  String get calendar_today => 'आज';

  @override
  String calendar_averageDaily(Object amount) {
    return 'दैनिक औसत: $amount';
  }

  @override
  String get wrapped_title => 'Expensy रैप्ड';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'आपका $month का रैप तैयार है!';
  }

  @override
  String get wrapped_bannerSub =>
      'अपनी मासिक वित्तीय कहानी देखने के लिए टैप करें';

  @override
  String get wrapped_theBigPicture => 'पूरी तस्वीर';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return '$month में आपके पैसे का प्रवाह इस प्रकार रहा';
  }

  @override
  String get wrapped_totalInflow => 'कुल आय';

  @override
  String get wrapped_totalOutflow => 'कुल व्यय';

  @override
  String get wrapped_netSavings => 'शुद्ध बचत';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'बचत दर: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'पैसा कहाँ खर्च हुआ?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'आपकी शीर्ष खर्च श्रेणी $category थी';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return 'आपके कुल खर्च का $percent';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'सबसे बड़ा खर्च';

  @override
  String get wrapped_biggestSplurgeSub => 'महीने का आपका सबसे बड़ा खर्च';

  @override
  String get wrapped_noSplurge =>
      'कोई बड़ा खर्च नहीं! इस महीने आपका कोई खर्च नहीं था।';

  @override
  String get wrapped_heroHabitTitle => 'हीरो आदत';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count शून्य खर्च वाले दिन';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'आपने शून्य खर्च के साथ $count दिन हासिल किए। उत्कृष्ट वित्तीय अनुशासन!';
  }

  @override
  String get wrapped_receiptTitle => 'मासिक विवरण';

  @override
  String get wrapped_obscureToggle => 'साझा करने के लिए राशि छुपाएं';

  @override
  String get wrapped_showToggle => 'राशि दिखाएं';

  @override
  String get wrapped_replay => 'कहानी फिर से चलाएं';

  @override
  String get insights_other => 'अन्य';

  @override
  String get insights_noDataYet => 'अभी कोई डेटा नहीं';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'इनसाइट देखने के लिए कुछ लेन-देन जोड़ें';

  @override
  String get insights_thisMonthVsLastMonth => 'इस महीने बनाम पिछले महीने';

  @override
  String get insights_dailyAverage => 'दैनिक औसत';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'प्रति दिन · इस महीने के $days दिनों के आधार पर';
  }

  @override
  String get insights_incomeVsExpenses => 'आय बनाम खर्च';

  @override
  String insights_incomeAmount(Object amount) {
    return 'आय $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'खर्च $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return 'इस महीने $percent बचाया गया';
  }

  @override
  String get insights_topSpendingCategories => 'शीर्ष खर्च श्रेणियां';

  @override
  String insights_percentOfTotal(Object percent) {
    return 'कुल का $percent';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'इस महीने का सबसे बड़ा खर्च';

  @override
  String get insights_categoryTrends =>
      'श्रेणी रुझान (पिछले महीने की तुलना में)';

  @override
  String get insights_12MonthTrend => '12-महीने का रुझान';

  @override
  String get insights_incomeLabel => 'आय';

  @override
  String get insights_expensesLabel => 'खर्च';

  @override
  String get categories_expenseLabel => 'खर्च';

  @override
  String get categories_incomeLabel => 'आय';

  @override
  String get categories_editCategory => 'श्रेणी संपादित करें';

  @override
  String get categories_addCategory => 'श्रेणी जोड़ें';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'श्रेणी का नाम';

  @override
  String get categories_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get statistics_other => 'अन्य';

  @override
  String get statistics_allAccounts => 'सभी खाते';

  @override
  String get statistics_income => 'आय';

  @override
  String get statistics_expenses => 'खर्च';

  @override
  String get statistics_expense => 'खर्च';

  @override
  String get statistics_net => 'शुद्ध';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return '6-महीने का अवलोकन · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-महीने का अवलोकन';

  @override
  String statistics_percentOfBudget(Object percent) {
    return 'बजट का $percent';
  }

  @override
  String get add_transaction_editTransaction => 'लेन-देन संपादित करें';

  @override
  String get add_transaction_addTransaction => 'लेन-देन दर्ज करें';

  @override
  String get add_transaction_amount => 'राशि';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount $accountName से काटे जाएंगे';
  }

  @override
  String get add_transaction_accountFallback => 'खाता';

  @override
  String get add_transaction_descriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String get add_transaction_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get add_transaction_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get more_statistics => 'आँकड़े';

  @override
  String get more_statisticsSub => 'चार्ट और मासिक सारांश';

  @override
  String get more_insights => 'इनसाइट';

  @override
  String get more_insightsSub => 'रुझान, औसत और श्रेणी विश्लेषण';

  @override
  String get more_currencyConverter => 'मुद्रा परिवर्तक';

  @override
  String get more_currencyConverterSub => 'तुरंत मुद्राओं के बीच कनवर्ट करें';

  @override
  String get more_wishlist => 'विशलिस्ट';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'उधार दिया गया पैसा';

  @override
  String more_lentMoneySub(Object count) {
    return '$count बकाया';
  }

  @override
  String get more_assets => 'संपत्तियां';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count संपत्तियां',
      one: '1 संपत्ति',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'श्रेणियां';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count श्रेणियां',
      one: '1 श्रेणी',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'लेन-देन निर्यात करें';

  @override
  String get more_exportTransactionsSub => 'एक्सेल (.xlsx) के रूप में सहेजें';

  @override
  String get more_backupRestore => 'बैकअप और पुनर्स्थापना';

  @override
  String get more_backupRestoreSub => 'अपना डेटा सहेजें या लोड करें';

  @override
  String get more_settings => 'सेटिंग्स';

  @override
  String get more_settingsSub => 'थीम, मुद्रा और प्राथमिकताएं';

  @override
  String get more_sectionTools => 'वित्तीय उपकरण';

  @override
  String get more_sectionAnalytics => 'विश्लेषण और अंतर्दृष्टि';

  @override
  String get more_sectionPreferences => 'प्राथमिकताएं और डेटा';

  @override
  String home_greeting(Object name) {
    return 'नमस्ते, $name 👋';
  }

  @override
  String get home_there => 'वहाँ';

  @override
  String get home_income => 'आय';

  @override
  String get home_expenses => 'खर्च';

  @override
  String get home_net => 'शुद्ध';

  @override
  String get wishlist_noItems => 'कोई विशलिस्ट आइटम नहीं';

  @override
  String get wishlist_noItemsSub =>
      'आप जिन चीज़ों के लिए बचत कर रहे हैं उन्हें जोड़ने के लिए + टैप करें';

  @override
  String get wishlist_editItem => 'आइटम संपादित करें';

  @override
  String get wishlist_addWishlistItem => 'विशलिस्ट आइटम जोड़ें';

  @override
  String get wishlist_itemName => 'आइटम का नाम';

  @override
  String get wishlist_targetPrice => 'लक्ष्य मूल्य';

  @override
  String get wishlist_priorityLow => 'कम';

  @override
  String get wishlist_priorityMedium => 'मध्यम';

  @override
  String get wishlist_priorityHigh => 'उच्च';

  @override
  String get wishlist_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get wishlist_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get wishlist_addItem => 'आइटम जोड़ें';

  @override
  String get wishlist_fundThisItem => 'फंड करें';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent फंड हुआ ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'लक्ष्य पूरा हुआ — खरीदने के लिए तैयार!';

  @override
  String get wishlist_buyNow => 'अभी खरीदें';

  @override
  String get wishlist_purchaseTitle => 'इच्छा सूची आइटम खरीदें';

  @override
  String get wishlist_purchasePrompt =>
      'क्या आप इस खरीदारी को खाते से घटाने के लिए व्यय लेनदेन दर्ज करना चाहते हैं?';

  @override
  String get wishlist_recordAndDeduct => 'दर्ज करें और काटें';

  @override
  String get wishlist_markPurchasedOnly => 'केवल खरीदा हुआ चिह्नित करें';

  @override
  String wishlist_itemPurchased(String name) {
    return '\"$name\" को खरीदा हुआ चिह्नित किया गया!';
  }

  @override
  String get wishlist_viewGoal => 'बचत लक्ष्य देखें';

  @override
  String savings_linkedWishlist(String item) {
    return 'इच्छा सूची से जुड़ा: $item';
  }

  @override
  String get lended_theyOweMe => 'उन पर मेरा बकाया है';

  @override
  String get lended_iOweThem => 'मुझ पर उनका बकाया है';

  @override
  String get lended_net => 'शुद्ध';

  @override
  String get lended_noOneYet => 'अभी कोई नहीं';

  @override
  String get lended_noOneYetSub =>
      'उधार देने या लेने वाले व्यक्ति को जोड़ने के लिए + टैप करें';

  @override
  String get lended_owesYou => 'आप पर बकाया है';

  @override
  String get lended_youOwe => 'आप बकाया हैं';

  @override
  String get lended_settledUp => 'चुकता हो गया';

  @override
  String get lended_noActiveRecords => 'कोई सक्रिय रिकॉर्ड नहीं';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय रिकॉर्ड',
      one: '1 सक्रिय रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'व्यक्ति को संपादित करें';

  @override
  String get lended_addPerson => 'व्यक्ति जोड़ें';

  @override
  String get lended_name => 'नाम';

  @override
  String get lended_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get lended_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get assets_totalAssets => 'कुल संपत्तियां';

  @override
  String get assets_items => 'आइटम';

  @override
  String get assets_noAssetsYet => 'अभी कोई संपत्तियां नहीं';

  @override
  String get assets_noAssetsYetSub =>
      'उत्पाद या संपत्ति जोड़ने के लिए + टैप करें';

  @override
  String get assets_editAsset => 'संपत्ति संपादित करें';

  @override
  String get assets_addAsset => 'संपत्ति जोड़ें';

  @override
  String get assets_productAssetName => 'उत्पाद / संपत्ति का नाम';

  @override
  String get assets_value => 'मूल्य';

  @override
  String get assets_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get assets_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get currency_converter_loadingRates =>
      'विनिमय दरें लोड की जा रही हैं…';

  @override
  String get currency_converter_ratesUnavailable =>
      'विनिमय दरें अनुपलब्ध। इंटरनेट से कनेक्ट करें और सिंक करें।';

  @override
  String get currency_converter_rateAgeJustNow => 'अभी-अभी';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '$hours घंटे पहले';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return '$days दिन पहले';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return '$fromCurrency से सामान्य रूपांतरण';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'से ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'में ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'विनिमय दरें लोड नहीं हुईं — राशि को ज्यों का त्यों स्थानांतरित किया जाएगा';

  @override
  String get transfer_amount => 'राशि';

  @override
  String get transfer_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get export_from => 'से';

  @override
  String get export_to => 'तक';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अवधि में $count लेनदेन',
      one: 'अवधि में 1 लेनदेन',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'सहेजा गया: $path';
  }

  @override
  String get export_complete => 'निर्यात पूरा हुआ';

  @override
  String get export_exporting => 'निर्यात किया जा रहा है...';

  @override
  String get export_exportAsExcel => 'एक्सेल के रूप में निर्यात करें';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return '\"$name\" को हटाएं? इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'कोड या नाम से खोजें...';

  @override
  String get accounts_accounts => 'खाते';

  @override
  String get accounts_totalBalance => 'कुल शेष';

  @override
  String get accounts_excluded => 'बाहर रखा गया';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'सोने की कीमत अभी लोड नहीं हुई है। एक पल रुकें और पुनः प्रयास करें।';

  @override
  String get accounts_accountType => 'खाता प्रकार';

  @override
  String get accounts_currency => 'मुद्रा';

  @override
  String get accounts_goldPurityKarat => 'सोने की शुद्धता (कैरेट)';

  @override
  String get accounts_weight => 'वजन';

  @override
  String get accounts_excludeFromTotalBala => 'कुल शेष से बाहर रखें';

  @override
  String get accounts_dontLinkToCard => 'कार्ड से लिंक न करें';

  @override
  String get accounts_dontLinkToCardDesc =>
      'इस खाते की शेष राशि मैन्युअल रूप से प्रबंधित करें और कार्ड को लिंक होने से रोकें';

  @override
  String get accounts_color => 'रंग';

  @override
  String get accounts_liveGoldValue => 'लाइव सोने का मूल्य';

  @override
  String get accounts_enterWeightAboveToSe =>
      'मूल्य देखने के लिए ऊपर वजन दर्ज करें';

  @override
  String get add_transaction_expense => 'खर्च';

  @override
  String get add_transaction_income => 'आय';

  @override
  String get add_transaction_account => 'खाता';

  @override
  String get add_transaction_category => 'श्रेणी';

  @override
  String get assets_assets => 'संपत्ति';

  @override
  String get backup_restoreBackup => 'बैकअप पुनर्स्थापित करें?';

  @override
  String get backup_cancel => 'रद्द करें';

  @override
  String get backup_replaceData => 'डेटा बदलें';

  @override
  String get backup_backupRestore => 'बैकअप और पुनर्स्थापना';

  @override
  String get backup_everythingAlways => 'सब कुछ, हमेशा';

  @override
  String get backup_createBackup => 'बैकअप बनाएं';

  @override
  String get backup_saveAsJson => 'JSON के रूप में सहेजें';

  @override
  String get backup_exportsAllAppDataToA =>
      'पोर्टेबल फ़ाइल में सभी ऐप डेटा निर्यात करता है';

  @override
  String get backup_restoreBackup_ => 'बैकअप पुनर्स्थापित करें';

  @override
  String get backup_loadFromJson => 'JSON से लोड करें';

  @override
  String get backup_picksABackupFileAndR =>
      'एक बैकअप फ़ाइल चुनता है और उसे पुनर्स्थापित करता है';

  @override
  String get backup_thisOverwritesAllCur =>
      'यह सभी वर्तमान डेटा को अधिलेखित कर देगा।';

  @override
  String get budget_budgets => 'बजट';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'बजट से अधिक';

  @override
  String get budget_thisCategoryAlreadyH =>
      'इस श्रेणी में पहले से ही एक बजट है। संपादित करने के लिए टैप करें।';

  @override
  String get budget_period => 'अवधि';

  @override
  String get budget_monthly => 'मासिक';

  @override
  String get budget_weekly => 'साप्ताहिक';

  @override
  String get budget_category => 'श्रेणी';

  @override
  String get categories_categories => 'श्रेणियां';

  @override
  String get categories_expense => 'खर्च';

  @override
  String get categories_income => 'आय';

  @override
  String get categories_color => 'रंग';

  @override
  String get categories_icon => 'आइकन';

  @override
  String get categories_autoBasedOnName => 'ऑटो (नाम के आधार पर)';

  @override
  String get categories_expenseCategories => 'खर्च श्रेणियां';

  @override
  String get categories_incomeCategories => 'आय श्रेणियां';

  @override
  String get currency_converter_currencyConverter => 'मुद्रा परिवर्तक';

  @override
  String get currency_converter_amount => 'राशि';

  @override
  String get currency_converter_convertedTo => 'में परिवर्तित';

  @override
  String get export_exportTransactions => 'लेनदेन निर्यात करें';

  @override
  String get export_dateRange => 'तिथि सीमा';

  @override
  String get export_formatExcelXlsx => 'प्रारूप: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'PDF रिपोर्ट के रूप में निर्यात करें';

  @override
  String get export_formatPdf => 'प्रारूप: PDF वित्तीय रिपोर्ट (.pdf)';

  @override
  String get export_pdfGenerating => 'PDF तैयार किया जा रहा है...';

  @override
  String get export_pdfTitle => 'वित्तीय रिपोर्ट';

  @override
  String get export_pdfSummary => 'कार्यकारी सारांश';

  @override
  String get export_pdfInflow => 'कुल आय';

  @override
  String get export_pdfOutflow => 'कुल व्यय';

  @override
  String get export_pdfNet => 'शुद्ध बचत';

  @override
  String get export_pdfSavingsRate => 'बचत दर';

  @override
  String get export_pdfCategoryBreakdown => 'श्रेणीवार विवरण';

  @override
  String get export_pdfTransactions => 'विस्तृत लेनदेन';

  @override
  String get export_pdfNetWorthBreakdown => 'परिसंपत्तियां और देनदारियां';

  @override
  String get export_pdfShare => 'रिपोर्ट साझा करें';

  @override
  String get export_pdfPrint => 'प्रिंट / पूर्वावलोकन';

  @override
  String get export_pdfGeneratedBy =>
      'Expensy द्वारा निर्मित • निजी और ऑफ़लाइन';

  @override
  String get home_totalBalance => 'कुल शेष';

  @override
  String get home_accounts => 'खाते';

  @override
  String get home_recentTransactions => 'हाल के लेनदेन';

  @override
  String get home_noTransactionsYet => 'अभी तक कोई लेनदेन नहीं';

  @override
  String get home_add => 'जोड़ें';

  @override
  String get home_goodMorning => 'शुभ प्रभात';

  @override
  String get home_goodAfternoon => 'शुभ दोपहर';

  @override
  String get home_goodEvening => 'शुभ संध्या';

  @override
  String get home_transferAction => 'स्थानांतरण';

  @override
  String get home_converterAction => 'कनवर्टर';

  @override
  String get home_insightsAction => 'इनसाइट्स';

  @override
  String get home_calendarAction => 'कैलेंडर';

  @override
  String get home_forecastAction => 'पूर्वानुमान';

  @override
  String get home_manage => 'प्रबंधित करें';

  @override
  String get home_seeAll => 'सभी देखें';

  @override
  String get home_addAccount => 'खाता जोड़ें';

  @override
  String get home_cards => 'कार्ड';

  @override
  String get home_addCard => 'कार्ड जोड़ें';

  @override
  String get home_monthlyOverview => 'मासिक अवलोकन';

  @override
  String get home_savingsRate => 'बचत दर';

  @override
  String get insights_insights => 'अंतर्दृष्टि';

  @override
  String get lended_person_deletePerson => 'व्यक्ति को हटाएं';

  @override
  String get lended_person_editPerson => 'व्यक्ति संपादित करें';

  @override
  String get lended_person_color => 'रंग';

  @override
  String get lended_person_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get lended_person_settled => 'निपटाया गया';

  @override
  String get lended_person_settle => 'निपटान करें';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'रिमाइंडर सक्षम करने के लिए पहले एक नियत तिथि निर्धारित करें।';

  @override
  String get lended_person_iLent => 'मैंने उधार दिया';

  @override
  String get lended_person_iBorrowed => 'मैंने उधार लिया';

  @override
  String get lended_person_accountOptional => 'खाता (वैकल्पिक)';

  @override
  String get lended_person_dueDateReminder => 'नियत तिथि रिमाइंडर';

  @override
  String get lended_person_remindMeAt => 'मुझे याद दिलाएं';

  @override
  String get lended_person_active => 'सक्रिय';

  @override
  String get lended_person_settled_ => 'निपटाया गया';

  @override
  String get lended_lentMoney => 'उधार दिया गया पैसा';

  @override
  String get lended_overdue => 'अतिदेय';

  @override
  String get lended_color => 'रंग';

  @override
  String get more_more => 'अधिक';

  @override
  String get onboarding_back => 'पीछे';

  @override
  String get onboarding_welcomeToExpensy => 'Expensy में आपका स्वागत है!';

  @override
  String get onboarding_restoreABackup => 'एक बैकअप पुनर्स्थापित करें';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'पहले सहेजी गई Expensy JSON फ़ाइल लोड करें';

  @override
  String get onboarding_or => 'या';

  @override
  String get onboarding_startFresh => 'नई शुरुआत करें';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'सबसे पहले, हम आपको क्या बुलाएं?';

  @override
  String get onboarding_defaultCurrency => 'डिफ़ॉल्ट मुद्रा';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'इसका उपयोग पूरे ऐप में किया जाएगा।\nआप इसे बाद में सेटिंग्स में बदल सकते हैं।';

  @override
  String get onboarding_searchAllCurrencies => 'सभी मुद्राएं खोजें';

  @override
  String get onboarding_yourFirstAccount => 'आपका पहला खाता';

  @override
  String get onboarding_setUpYourMainAccount =>
      'ट्रैकिंग शुरू करने के लिए अपना मुख्य खाता सेट करें।';

  @override
  String get onboarding_accountType => 'खाता प्रकार';

  @override
  String get onboarding_currency => 'मुद्रा';

  @override
  String get onboarding_color => 'रंग';

  @override
  String get recurring_recurring => 'आवर्ती';

  @override
  String get recurring_income => 'आय';

  @override
  String recurring_2D(String days) {
    return '−2द';
  }

  @override
  String get recurring_skipNextPayment => 'अगला भुगतान छोड़ें?';

  @override
  String get recurring_cancel => 'रद्द करें';

  @override
  String get recurring_skip => 'छोड़ें';

  @override
  String get recurring_noHistoryYet => 'अभी तक कोई इतिहास नहीं';

  @override
  String get recurring_expense => 'खर्च';

  @override
  String get recurring_income_ => 'आय';

  @override
  String get recurring_every => 'हर ';

  @override
  String get recurring_days => 'दिन';

  @override
  String get recurring_weeks => 'सप्ताह';

  @override
  String get recurring_months => 'महीने';

  @override
  String get recurring_years => 'साल';

  @override
  String get recurring_payments => 'भुगतान';

  @override
  String get recurring_totalCost => 'कुल लागत';

  @override
  String get recurring_account => 'खाता';

  @override
  String get recurring_category => 'श्रेणी';

  @override
  String get recurring_paymentReminder => 'भुगतान रिमाइंडर';

  @override
  String get recurring_notificationWillFire =>
      'इस समय अगली नियत तिथि पर अधिसूचना फायर होगी।';

  @override
  String get recurring_remind2DaysBefore => '2 दिन पहले याद दिलाएं';

  @override
  String get statistics_statistics => 'आंकड़े';

  @override
  String get statistics_expensesByCategory => 'श्रेणी के अनुसार खर्च';

  @override
  String get transactions_transactions => 'लेनदेन';

  @override
  String get transactions_settled => 'निपटाया गया';

  @override
  String get transfer_transfer => 'स्थानांतरण';

  @override
  String get transfer_from => 'से';

  @override
  String get transfer_to => 'तक';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'रूपांतरण देखने के लिए राशि दर्ज करें';

  @override
  String get wishlist_wishlist => 'इच्छा सूची';

  @override
  String get wishlist_priority => 'प्राथमिकता';

  @override
  String get shared_widgets_delete => 'हटाएं?';

  @override
  String get shared_widgets_cancel => 'रद्द करें';

  @override
  String get shared_widgets_delete_ => 'हटाएं';

  @override
  String get shared_widgets_none => 'कोई नहीं';

  @override
  String get shared_widgets_selectCurrency => 'मुद्रा चुनें';

  @override
  String get main_home => 'होम';

  @override
  String get main_transactions => 'लेन-देन';

  @override
  String get main_recurring => 'आवर्ती';

  @override
  String get main_accounts => 'खाते';

  @override
  String get main_budgets => 'बजट';

  @override
  String get main_more => 'अधिक';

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
  String get onboarding_chooseLanguage => 'भाषा चुनें';

  @override
  String get error_required => 'यह फ़ील्ड आवश्यक है';

  @override
  String recurring_subscriptions(Object count) {
    return 'सदस्यता ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'किस्तें ($count)';
  }

  @override
  String get recurring_recurringType => 'आवर्ती प्रकार';

  @override
  String get recurring_subscription => 'सदस्यता';

  @override
  String get recurring_installment => 'किस्त';

  @override
  String get recurring_installmentsRequireEndDate =>
      'किस्तों की अंतिम भुगतान तिथि होनी चाहिए।';

  @override
  String get backup_importFromOtherApps => 'अन्य ऐप्स से आयात करें';

  @override
  String get backup_importDescription => 'समर्थित ऐप्स से डेटा आयात करें';

  @override
  String get backup_importFromGreenStash => 'GreenStash से आयात करें (.json)';

  @override
  String get backup_automaticBackup => 'स्वचालित बैकअप';

  @override
  String get backup_dailyAutoBackup => 'दैनिक ऑटो बैकअप';

  @override
  String backup_runsDailyAt(String time) {
    return 'प्रतिदिन $time बजे चलता है';
  }

  @override
  String backup_lastBackup(String time) {
    return 'अंतिम बैकअप: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'सहेजने का स्थान: $path';
  }

  @override
  String get backup_changeTime => 'समय बदलें';

  @override
  String get backup_changeFolder => 'फ़ोल्डर बदलें';

  @override
  String get budget_budgetsAndGoals => 'बजट और लक्ष्य';

  @override
  String get onboarding_restoreGreenStash =>
      'ग्रीनस्टैश (.json) से पुनर्स्थापित करें';

  @override
  String get savings_goalNotFound => 'लक्ष्य नहीं मिला';

  @override
  String get savings_savedSoFar => 'अब तक सहेजा गया';

  @override
  String get savings_target => 'लक्ष्य';

  @override
  String savings_targetDate(String date) {
    return 'लक्ष्य तिथि: $date';
  }

  @override
  String get savings_contribute => 'योगदान दें';

  @override
  String get savings_withdraw => 'वापस लेना';

  @override
  String get savings_noAccounts =>
      'कोई खाता उपलब्ध नहीं. कृपया पहले एक खाता जोड़ें.';

  @override
  String get settings_budgetAlerts => 'बजट अलर्ट';

  @override
  String get settings_budgetAlertsSub =>
      'बजट या लक्ष्य पूरा होने पर सूचित करें';

  @override
  String get settings_dailyReminder => 'दैनिक अनुस्मारक';

  @override
  String get settings_dailyReminderSub =>
      'प्रतिदिन लेन-देन लॉग करने की याद दिलाएँ';

  @override
  String get settings_reminderTime => 'अनुस्मारक समय';

  @override
  String get settings_hapticFeedback => 'हैप्टिक राय';

  @override
  String get settings_hapticFeedbackSub => 'बातचीत पर कंपन';

  @override
  String get savings_saveGoal => 'लक्ष्य सहेजें';

  @override
  String get more_loans => 'ऋण';

  @override
  String more_loansSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय ऋण',
      one: '1 सक्रिय ऋण',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'ऋण';

  @override
  String get loans_addLoan => 'ऋण जोड़ें';

  @override
  String get loans_editLoan => 'ऋण संपादित करें';

  @override
  String get loans_loanName => 'ऋण का नाम';

  @override
  String get loans_amount => 'राशि';

  @override
  String get loans_startDate => 'प्रारंभ तिथि';

  @override
  String get loans_endDate => 'समाप्ति तिथि';

  @override
  String get loans_interestRateOptional => 'ब्याज दर (वैकल्पिक)';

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
  String get loans_account => 'लिंक किया गया खाता';

  @override
  String get loans_monthlyPayment => 'मासिक किस्त';

  @override
  String get loans_totalPayable => 'कुल देय राशि';

  @override
  String get loans_remaining => 'शेष';

  @override
  String get loans_paid => 'भुगतान किया गया';

  @override
  String get loans_logPayment => 'भुगतान दर्ज करें';

  @override
  String get loans_paymentReminder => 'भुगतान अनुस्मारक';

  @override
  String get loans_reminderDay => 'अनुस्मारक दिन';

  @override
  String get loans_notes => 'नोट्स';

  @override
  String get loans_saveLoan => 'ऋण सहेजें';

  @override
  String get loans_deleteLoan => 'ऋण हटाएं';

  @override
  String get loans_settled => 'चुकता';

  @override
  String loans_durationMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'भुगतान इतिहास';

  @override
  String get loans_noPayments => 'अभी तक कोई भुगतान दर्ज नहीं किया गया';

  @override
  String get loans_outstandingDebt => 'बकाया ऋण';

  @override
  String get loans_monthlyObligation => 'मासिक दायित्व';

  @override
  String get insights_loans => 'ऋण';

  @override
  String get backup_loans => 'ऋण';

  @override
  String get backup_loanPayments => 'ऋण भुगतान';

  @override
  String get more_yearlyAnalysis => 'वार्षिक विश्लेषण';

  @override
  String get more_yearlyAnalysisSub => 'माह-दर-माह कैश फ्लो पूर्वानुमान';

  @override
  String get yearly_title => 'वार्षिक विश्लेषण';

  @override
  String get yearly_recurringExp => 'आवर्ती खर्च';

  @override
  String get yearly_recurringInc => 'आवर्ती आय';

  @override
  String get yearly_loans => 'ऋण भुगतान';

  @override
  String get yearly_borrowed => 'देय ऋण';

  @override
  String get yearly_lentDue => 'प्राप्य धन';

  @override
  String get yearly_inflow => 'आवक';

  @override
  String get yearly_outflow => 'जावक';

  @override
  String get yearly_netFlow => 'शुद्ध प्रवाह';

  @override
  String get yearly_totalInflow => 'कुल आवक';

  @override
  String get yearly_totalOutflow => 'कुल जावक';

  @override
  String get yearly_netCashFlow => 'शुद्ध कैश फ्लो';

  @override
  String get yearly_noData => 'अभी तक कोई अनुमानित गतिविधि नहीं';

  @override
  String get yearly_noDataSub =>
      'पूर्वानुमान देखने के लिए आवर्ती भुगतान, ऋण या नियत तिथि वाले उधार जोड़ें';

  @override
  String get budget_addBudget => 'बजट जोड़ें';

  @override
  String get budget_addGoal => 'बचत लक्ष्य जोड़ें';

  @override
  String get add_transaction_possibleDuplicate => 'संभावित डुप्लिकेट';

  @override
  String get add_transaction_goBack => 'वापस जाएं';

  @override
  String get add_transaction_saveAnyway => 'फिर भी सहेजें';

  @override
  String get loans_confirmDeleteLoan =>
      'क्या आप वाकई इस ऋण और इसके सभी भुगतानों को हटाना चाहते हैं?';

  @override
  String get loans_deletePayment => 'भुगतान हटाएं';

  @override
  String get loans_confirmDeletePayment =>
      'क्या आप वाकई इस भुगतान रिकॉर्ड को हटाना चाहते हैं?';

  @override
  String get split_transactions_title => 'श्रेणियां विभाजित करें';

  @override
  String get split_transactions_badge => 'विभाजित';

  @override
  String get split_transactions_addSplit => 'विभाजन जोड़ें';

  @override
  String get split_transactions_removeSplit => 'विभाजन हटाएं';

  @override
  String get split_transactions_allocated => 'आवंटित';

  @override
  String get split_transactions_remaining => 'शेष';

  @override
  String get split_transactions_fillRemaining => 'शेष भरें';

  @override
  String get split_transactions_breakdown => 'विभाजन विवरण';

  @override
  String get split_transactions_mismatchError =>
      'विभाजन राशि कुल राशि के बराबर होनी चाहिए।';

  @override
  String get netWorth_title => 'कुल संपत्ति';

  @override
  String get netWorth_subtitle =>
      'समय के साथ कुल संपत्ति, देनदारियों और संपत्ति को ट्रैक करें';

  @override
  String get netWorth_current => 'वर्तमान कुल संपत्ति';

  @override
  String get netWorth_trend => 'कुल संपत्ति का रुझान';

  @override
  String get netWorth_totalAssets => 'कुल संपत्ति';

  @override
  String get netWorth_totalLiabilities => 'कुल देनदारियां';

  @override
  String get netWorth_liquidCash => 'नकद और बैंक खाते';

  @override
  String get netWorth_goldValuation => 'भौतिक सोना';

  @override
  String get netWorth_fixedAssets => 'संपत्ति और निवेश';

  @override
  String get netWorth_moneyLent => 'उधार दिया गया धन (प्राप्य)';

  @override
  String get netWorth_creditDebt => 'क्रेडिट कार्ड और ओवरड्राफ्ट';

  @override
  String get netWorth_loanDebt => 'देय ऋण';

  @override
  String get netWorth_moneyBorrowed => 'उधार लिया गया धन (देय)';

  @override
  String get netWorth_assetBreakdown => 'संपत्ति का विवरण';

  @override
  String get netWorth_liabilityBreakdown => 'देनदारियों का विवरण';

  @override
  String get netWorth_noHistory =>
      'दैनिक स्नैपशॉट रिकॉर्ड होने पर कुल संपत्ति का इतिहास स्वतः बन जाएगा।';

  @override
  String get netWorth_debtRatio => 'ऋण अनुपात';

  @override
  String get netWorth_quickActions => 'त्वरित कार्रवाई';

  @override
  String get netWorth_history => 'स्नैपशॉट इतिहास';

  @override
  String get creditCard_utilization => 'क्रेडिट उपयोग';

  @override
  String get creditCard_availableCredit => 'उपलब्ध';

  @override
  String get creditCard_limit => 'सीमा';

  @override
  String get creditCard_statementBalance => 'स्टेटमेंट शेष';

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
  String get creditCard_unbilledBalance => 'गैर-बिलित शेष';

  @override
  String get creditCard_payBill => 'कार्ड बिल का भुगतान करें';

  @override
  String get creditCard_allCaughtUp => 'सब चुकता है! कोई देय राशि नहीं';

  @override
  String get creditCard_payBillTitle => 'क्रेडिट कार्ड बिल भरें';

  @override
  String get creditCard_payFromAccount => 'खाते से भुगतान करें';

  @override
  String get creditCard_paymentAmount => 'भुगतान राशि';

  @override
  String get creditCard_fullStatement => 'स्टेटमेंट शेष';

  @override
  String get creditCard_fullBalance => 'कुल शेष';

  @override
  String get creditCard_minPayment => 'न्यूनतम भुगतान';

  @override
  String get creditCard_customAmount => 'कस्टम राशि';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '$cardName को $amount का भुगतान किया गया';
  }

  @override
  String get creditCard_insufficientFunds => 'राशि उपलब्ध शेष से अधिक है';

  @override
  String get creditCard_invalidAmount => 'कृपया एक मान्य भुगतान राशि दर्ज करें';

  @override
  String get onboarding_skipForNow => 'अभी के लिए छोड़ें';

  @override
  String get onboarding_addCard => 'कार्ड जोड़ें';

  @override
  String get onboarding_skipCardDesc =>
      'यदि आप अभी कार्ड नहीं जोड़ना चाहते हैं तो इसे छोड़ सकते हैं।';

  @override
  String get onboarding_cardNameLabel => 'कार्ड का नाम (उदा. वीजा प्लेटिनम)';

  @override
  String get onboarding_debitCard => 'डेबिट कार्ड';

  @override
  String get onboarding_creditLimit => 'क्रेडिट सीमा';

  @override
  String get onboarding_amountUsed => 'उपयोग की गई राशि';

  @override
  String get accounts_cardHolderOptional => 'कार्डधारक का नाम (वैकल्पिक)';

  @override
  String accounts_last4Digits(String digits) {
    return 'अंतिम 4 अंक';
  }

  @override
  String get accounts_expiryDate => 'समाप्ति तिथि (MM/YY)';

  @override
  String get accounts_creditLimitOptional => 'क्रेडिट सीमा (वैकल्पिक)';

  @override
  String get accounts_minPaymentOptional => 'न्यूनतम भुगतान (वैकल्पिक)';

  @override
  String get accounts_statementDayOptional => 'स्टेटमेंट दिन (वैकल्पिक)';

  @override
  String accounts_statementDayExample(String day) {
    return 'उदा. 20';
  }

  @override
  String get accounts_dueDayOptional => 'नियत दिन (वैकल्पिक)';

  @override
  String accounts_dueDayExample(String day) {
    return 'उदा. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'लिंक किया गया बैंक खाता (वैकल्पिक)';

  @override
  String get accounts_excludeCardBalance =>
      'खाता शेष से कार्ड शेष को बाहर रखें';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'इस कार्ड का शेष लिंक किए गए बैंक खाते में नहीं जोड़ा जाएगा।';

  @override
  String get accounts_cardHolderHeader => 'कार्ड धारक';

  @override
  String get accounts_expHeader => 'समाप्ति';

  @override
  String get accounts_notifyOnDueDate => 'आपको नियत तिथि पर सूचित किया जाएगा';

  @override
  String get accounts_notifyWhenDue => 'भुगतान देय होने पर सूचना प्राप्त करें';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'नियत तिथि से 2 दिन पहले अग्रिम सूचना प्राप्त करें';

  @override
  String get accounts_targetSaved => 'लक्ष्य / सहेजा गया';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चयनित',
      one: '1 चयनित',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'श्रेणी बदलें';

  @override
  String get transactions_deleteSelected => 'चयनित हटाएं';

  @override
  String get transactions_advancedFilters => 'उन्नत फ़िल्टर';

  @override
  String get transactions_clearAll => 'सभी साफ़ करें';

  @override
  String get transactions_amountRange => 'राशि सीमा';

  @override
  String get transactions_minAmount => 'न्यूनतम राशि';

  @override
  String get transactions_maxAmount => 'अधिकतम राशि';

  @override
  String get transactions_applyFilters => 'फ़िल्टर लागू करें';

  @override
  String get presets_new => 'नया';

  @override
  String get presets_presetName => 'प्रीसेट नाम (उदा. सुबह की कॉफी)';

  @override
  String get presets_defaultAmount => 'डिफ़ॉल्ट राशि';

  @override
  String get savings_goalName => 'लक्ष्य का नाम';

  @override
  String get savings_goalNameHint => 'उदा. नई कार, छुट्टियां';

  @override
  String get savings_targetAmount => 'लक्ष्य राशि';

  @override
  String get savings_targetDateOptional => 'लक्ष्य तिथि (वैकल्पिक)';

  @override
  String get savings_selectDate => 'तिथि चुनें';

  @override
  String get savings_amountRequired => 'राशि आवश्यक है';

  @override
  String get savings_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get loans_skipInstallment => 'अगली ऋण किस्त छोड़ें?';

  @override
  String get recurring_confirmDelete =>
      'क्या आप वाकई इस आवर्ती भुगतान को हटाना चाहते हैं?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF रिपोर्ट';

  @override
  String get export_pdfNoTransactions =>
      'इस तिथि सीमा के भीतर कोई लेनदेन दर्ज नहीं किया गया।';

  @override
  String get savings_saved => 'बचत की गई';

  @override
  String get export_pdfDate => 'दिनांक';

  @override
  String get export_pdfDescription => 'विवरण';

  @override
  String get accounts_noCardsYet => 'कोई कार्ड नहीं';

  @override
  String get accounts_tapToAddCard =>
      'अपना पहला कार्ड जोड़ने के लिए + पर टैप करें';

  @override
  String get savings_noGoalsYet => 'कोई बचत लक्ष्य नहीं';

  @override
  String get savings_tapToAddGoal =>
      'नया लक्ष्य निर्धारित करने के लिए + पर टैप करें';

  @override
  String get netWorth_recordSnapshot => 'स्नैपशॉट रिकॉर्ड करें';

  @override
  String get netWorth_snapshotRecorded => 'स्नैपशॉट रिकॉर्ड किया गया';

  @override
  String get savings_noContributionsYet => 'अभी तक कोई योगदान नहीं';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'वर्तमान विवरण बिलिंग चक्र बंद करता है';

  @override
  String get creditCard_clearsTotalDebt => 'कार्ड का कुल ऋण पूरी तरह चुकाता है';

  @override
  String get creditCard_requiredMinPayment => 'न्यूनतम आवश्यक भुगतान';

  @override
  String get creditCard_specifyCustomAmount =>
      'कस्टम भुगतान राशि निर्दिष्ट करें';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" हटा दिया गया';
  }

  @override
  String get common_accountDeleted => 'खाता हटा दिया गया';

  @override
  String get common_cardDeleted => 'कार्ड हटा दिया गया';

  @override
  String get common_transactionDeleted => 'लेन-देन हटा दिया गया';

  @override
  String get common_recordDeleted => 'रिकॉर्ड हटा दिया गया';

  @override
  String get common_paymentDeleted => 'भुगतान हटा दिया गया';

  @override
  String get loans_skippedInstallment => 'ऋण किस्त छोड़ दी गई';

  @override
  String loans_loggedPayment(String amount) {
    return '$amount का भुगतान दर्ज किया गया';
  }

  @override
  String get loans_notificationsPermissionRequired => 'सूचना अनुमति आवश्यक है';

  @override
  String get creditCard_selectFundingAccount => 'कृपया एक फंडिंग खाता चुनें';

  @override
  String get presets_presetUpdated => 'प्रीसेट अपडेट किया गया';

  @override
  String get presets_presetAdded => 'प्रीसेट जोड़ा गया';

  @override
  String get presets_presetDeleted => 'प्रीसेट हटा दिया गया';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText आइटम हटाए गए',
      one: '1 आइटम हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'विभाजन के लिए कम से कम 2 श्रेणियां आवश्यक हैं।';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'प्रत्येक विभाजित मद में एक श्रेणी और राशि > 0 होनी चाहिए।';
  }

  @override
  String get presets_addQuickPresets => '1-टैप त्वरित प्रीसेट जोड़ें';

  @override
  String get presets_quickPresetsDesc =>
      'एक टैप से लगातार कॉफी, यात्रा या भोजन व्यय दर्ज करें';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '$title ($amount) दर्ज किया गया';
  }

  @override
  String get presets_createPreset => 'प्रीसेट बनाएं';

  @override
  String get presets_editQuickPreset => 'त्वरित प्रीसेट संपादित करें';

  @override
  String get presets_newQuickPreset => 'नया त्वरित प्रीसेट';

  @override
  String get savings_addContribution => 'योगदान जोड़ें';

  @override
  String get savings_withdrawFromGoal => 'लक्ष्य से निकालें';

  @override
  String get savings_contribution => 'योगदान';

  @override
  String get savings_withdrawal => 'निकासी';

  @override
  String get savings_unknownAccount => 'अज्ञात खाता';

  @override
  String get savings_fromAccount => 'खाते से';

  @override
  String get savings_toAccount => 'खाते में';

  @override
  String get presets_quickLog => 'त्वरित लॉग';

  @override
  String accounts_dueOnDay(String day) {
    return '$day को देय';
  }

  @override
  String get accounts_cannotDeleteAccount => 'खाता हटाया नहीं जा सकता';

  @override
  String get common_ok => 'ठीक है';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'मियादी जमा और प्रमाण पत्र';

  @override
  String get certificates_addCertificate => 'प्रमाण पत्र जोड़ें';

  @override
  String get certificates_editCertificate => 'प्रमाण पत्र संपादित करें';

  @override
  String get certificates_noCertificates => 'अभी कोई प्रमाण पत्र नहीं है';

  @override
  String get certificates_noCertificatesDesc =>
      'अपने उच्च-उपज प्रमाणपत्रों, जमाओं और स्वचालित ब्याज रिटर्न को ट्रैक करें।';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'सक्रिय';

  @override
  String get certificates_matured => 'परिपक्व';

  @override
  String get certificates_amount => 'मूल राशि';

  @override
  String get certificates_collectionType => 'ब्याज संग्रह';

  @override
  String get certificates_collectedSoFar => 'अब तक प्राप्त';

  @override
  String get certificates_expectedTotal => 'कुल अपेक्षित रिटर्न';

  @override
  String get certificates_startDate => 'शुरुआती तारीख';

  @override
  String get certificates_endDate => 'परिपक्वता तारीख';

  @override
  String get certificates_redeem => 'प्रमाण पत्र भुनाएं';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'क्या आप निश्चित रूप से \"$name\" भुनाना चाहते हैं? $amount की मूल राशि आपके बैंक खाते में वापस आ जाएगी।';
  }

  @override
  String get certificates_redeemedSuccess =>
      'प्रमाण पत्र सफलतापूर्वक भुनाया गया और मूल राशि वापस कर दी गई।';

  @override
  String get certificates_name => 'प्रमाण पत्र का नाम';

  @override
  String get certificates_interestRate => 'वार्षिक ब्याज दर (%)';

  @override
  String get certificates_linkedBankAccount => 'लिंक किया गया बैंक खाता';

  @override
  String get certificates_periodicYield => 'आवधिक ब्याज रिटर्न';

  @override
  String get certificates_paymentReminder => 'भुगतान अनुस्मारक अधिसूचना';

  @override
  String get certificates_reminderTime => 'अनुस्मारक समय';

  @override
  String get certificates_reminder2DaysBefore => '2 दिन पहले अनुस्मारक';

  @override
  String get certificates_deleteCertificate => 'प्रमाण पत्र हटाएं';

  @override
  String get certificates_confirmDeleteCertificate =>
      'क्या आप निश्चित रूप से इस प्रमाण पत्र को हटाना चाहते हैं? सभी संबंधित लेन-देन हटा दिए जाएंगे और राशि आपके खाते में वापस आ जाएगी।';

  @override
  String get certificates_deleted => 'प्रमाण पत्र हटा दिया गया';

  @override
  String get onboarding_stayOnTopOfFinances => 'अपने वित्त पर नियंत्रण रखें';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'समय पर अनुस्मारक सक्षम करें ताकि आप कोई भुगतान, देय बिल या बजट सीमा न चूकें।';

  @override
  String get onboarding_featureBillTitle => 'बिल और देय तिथि अनुस्मारक';

  @override
  String get onboarding_featureBillDesc =>
      'क्रेडिट कार्ड स्टेटमेंट और ऋण किश्तों की देय तिथि से पहले सूचना प्राप्त करें।';

  @override
  String get onboarding_featureBudgetTitle => 'बजट ट्रैकिंग अलर्ट';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'अपनी खर्च सीमा के 80% या 100% पर पहुंचने पर अलर्ट प्राप्त करें।';
  }

  @override
  String get onboarding_featureRecurringTitle => 'आवर्ती सदस्यताएं';

  @override
  String get onboarding_featureRecurringDesc =>
      'सदस्यता स्वतः नवीनीकृत होने से पहले सूचित रहें।';

  @override
  String get onboarding_allowNotifications => 'सूचनाओं की अनुमति दें';

  @override
  String get onboarding_maybeLater => 'शायद बाद में';

  @override
  String get categories_subcategories => 'उप-श्रेणियां';

  @override
  String get categories_addSubcategory => 'उप-श्रेणी जोड़ें';

  @override
  String get categories_parentCategory => 'मुख्य श्रेणी';

  @override
  String get categories_noneRoot => 'कोई नहीं (मुख्य श्रेणी)';

  @override
  String get categories_loadDefaults => 'डिफ़ॉल्ट उप-श्रेणियां लोड करें';

  @override
  String categories_defaultsLoaded(String count) {
    return '$count डिफ़ॉल्ट उप-श्रेणियां लोड की गईं';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'डिफ़ॉल्ट उप-श्रेणियां पहले से लोड हैं';

  @override
  String get statistics_byCategory => 'श्रेणी के अनुसार';

  @override
  String get statistics_bySubcategory => 'उप-श्रेणी के अनुसार';

  @override
  String get backup_importFromTrackWallet => 'TrackWallet से आयात करें (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '$count लेनदेन सफलतापूर्वक आयात किए गए!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'TrackWallet से आयात करें (.csv)';

  @override
  String get transfer_categoryLocked => 'ट्रांसफर (डिफ़ॉल्ट और एकमात्र श्रेणी)';

  @override
  String get loans_noLoans => 'अभी तक कोई ऋण ट्रैक नहीं किया गया';

  @override
  String get loans_noLoansSub =>
      'होम लोन, व्यक्तिगत ऋण या किस्तें जोड़ने के लिए + टैप करें';

  @override
  String get certificates_noCertificatesSub =>
      'बैंक प्रमाणपत्र और सावधि जमा ट्रैक करने के लिए + टैप करें';

  @override
  String get common_undo => 'पूर्ववत करें';

  @override
  String get common_close => 'बंद करें';

  @override
  String get common_required => 'आवश्यक';

  @override
  String get common_invalid => 'अमान्य';

  @override
  String get common_none => 'कोई नहीं';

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
    return 'सक्षम ($time)';
  }

  @override
  String get common_disabled => 'अक्षम';

  @override
  String get freq_daily => 'दैनिक';

  @override
  String get freq_yearly => 'वार्षिक';

  @override
  String recurring_transfers(Object count) {
    return 'ट्रांसफर ($count)';
  }

  @override
  String get recurring_transfer => 'ट्रांसफर';

  @override
  String get recurring_transferCaps => 'ट्रांसफर';

  @override
  String get recurring_noRecurringTransfers => 'कोई आवर्ती ट्रांसफर नहीं';

  @override
  String recurring_subtitleCount(String count) {
    return '$count सदस्यताएं और आवर्ती भुगतान';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / सप्ताह';
  }

  @override
  String get recurring_perMonth => '/ माह';

  @override
  String get recurring_fromAccount => 'खाते से';

  @override
  String get recurring_toAccount => 'खाते में';

  @override
  String recurring_targetAmount(String currency) {
    return 'लक्ष्य राशि ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'ऑटो भुगतान समय';

  @override
  String get recurring_autoPayOnDueDate => 'देय तिथि पर ऑटो भुगतान';

  @override
  String get recurring_autoPayEnabledSub => 'देय तिथि पर स्वतः दर्ज हो जाएगा';

  @override
  String get recurring_autoPayDisabledSub =>
      'देय होने पर इस भुगतान को स्वतः दर्ज करें';

  @override
  String get recurring_autoPayTime => 'ऑटो भुगतान का समय';

  @override
  String get recurring_reminderEnabledSub =>
      'देय तिथि पर आपको सूचित किया जाएगा';

  @override
  String get recurring_reminderDisabledSub => 'भुगतान देय होने पर सूचना पाएं';

  @override
  String get recurring_earlyReminderEnabledSub =>
      '2 दिन पहले उसी समय अतिरिक्त अनुस्मारक';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'देय तिथि से 2 दिन पहले भी सूचित करें';

  @override
  String get recurring_addRecurringBtn => 'आवर्ती जोड़ें';

  @override
  String get recurring_paymentDetails => 'भुगतान विवरण';

  @override
  String get recurring_linkedAccount => 'जुड़ा खाता';

  @override
  String get recurring_deletedAccount => 'हटाया गया खाता';

  @override
  String get recurring_frequency => 'आवृत्ति';

  @override
  String get recurring_type => 'प्रकार';

  @override
  String get recurring_startDate => 'आरंभ तिथि';

  @override
  String get recurring_nextDueDate => 'अगली देय तिथि';

  @override
  String get recurring_autoPay => 'ऑटो भुगतान';

  @override
  String get recurring_reminder => 'अनुस्मारक';

  @override
  String get recurring_endDate => 'समाप्ति तिथि';

  @override
  String get recurring_totalValue => 'कुल मूल्य';

  @override
  String get recurring_notes => 'नोट्स';

  @override
  String get recurring_amountVaries => 'परिवर्तनीय';

  @override
  String get recurring_upcomingPayments => 'आगामी भुगतान';

  @override
  String recurring_remainingCount(String count) {
    return '$count शेष';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'सभी किस्तें पूर्ण हुईं';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num / $total';
  }

  @override
  String get recurring_paymentPaid => 'भुगतान पूर्ण';

  @override
  String get recurring_paymentSkipped => 'भुगतान छोड़ा गया';

  @override
  String get presets_transfer => 'ट्रांसफर';

  @override
  String get presets_selectDifferentAccounts =>
      'कृपया अलग-अलग स्रोत और गंतव्य खाते चुनें।';

  @override
  String presets_targetAmountOptional(String currency) {
    return '$currency में लक्ष्य राशि (वैकल्पिक)';
  }

  @override
  String get transactions_transfers => 'ट्रांसफर';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText आइटम चयनित',
      one: '1 आइटम चयनित',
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
      other: '$countText प्रविष्टियां',
      one: '1 प्रविष्टि',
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
  String get transactions_clearSelection => 'चयन साफ़ करें';

  @override
  String get transactions_transferTitle => 'ट्रांसफर लेनदेन';

  @override
  String get transactions_transferBody =>
      'यह लेनदेन खाता ट्रांसफर का हिस्सा है। बैलेंस की शुद्धता के लिए एक भाग को अलग से बदला नहीं जा सकता। क्या आप यह ट्रांसफर हटाना चाहते हैं?';

  @override
  String get transactions_deleteTransfer => 'ट्रांसफर हटाएं';

  @override
  String get transactions_transferDeleted => 'ट्रांसफर हटाया गया';

  @override
  String get transactions_certTitle => 'प्रमाणपत्र लेनदेन';

  @override
  String get transactions_certBody =>
      'यह लेनदेन सावधि जमा / प्रमाणपत्र से जुड़ा है। मूलधन और ब्याज को सही रखने के लिए इसे प्रमाणपत्र स्क्रीन से प्रबंधित करें।';

  @override
  String get transactions_viewCertificate => 'प्रमाणपत्र देखें';

  @override
  String get transactions_openCertificates => 'प्रमाणपत्र खोलें';

  @override
  String get transactions_loanFallback => 'ऋण';

  @override
  String get transactions_loanPayment => 'ऋण भुगतान';

  @override
  String get transactions_goalContribution => 'लक्ष्य योगदान';

  @override
  String get transactions_goalWithdrawal => 'लक्ष्य निकासी';

  @override
  String get calendar_repayment => 'पुनर्भुगतान';

  @override
  String get calendar_transfersDue => 'देय आवर्ती ट्रांसफर';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText खाते',
      one: '1 खाता',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'खाते';

  @override
  String get accounts_tabCards => 'कार्ड';

  @override
  String get accounts_addCardBtn => 'कार्ड जोड़ें';

  @override
  String get accounts_addNewCardBtn => 'नया कार्ड जोड़ें';

  @override
  String get accounts_editCard => 'कार्ड संपादित करें';

  @override
  String get accounts_cardNameHint => 'कार्ड का नाम (जैसे Visa Platinum)';

  @override
  String get accounts_debitCard => 'डेबिट कार्ड';

  @override
  String get accounts_prepaidCard => 'प्रीपेड कार्ड';

  @override
  String get accounts_pinToWidget => 'विजेट पर पिन करें';

  @override
  String get accounts_unpinFromWidget => 'विजेट से हटाएं';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'आप 3 से अधिक खाते पिन नहीं कर सकते';
  }

  @override
  String get accounts_selectLinkedBank =>
      'कृपया इस डेबिट कार्ड के लिए जुड़ा बैंक खाता चुनें।';

  @override
  String get accounts_debitSharesBalance =>
      'डेबिट कार्ड अपने जुड़े बैंक खाते का शेष साझा करते हैं।';

  @override
  String get accounts_linkedBankRequired => 'जुड़ा हुआ बैंक खाता (आवश्यक)';

  @override
  String get accounts_amountCurrentlyOwed => 'वर्तमान बकाया राशि';

  @override
  String get accounts_initialAmountOwed => 'प्रारंभिक बकाया राशि';

  @override
  String get accounts_cardDebtHint =>
      'इस कार्ड पर वर्तमान बकाया राशि दर्ज करें (ऋण के रूप में सहेजा जाएगा)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'अगला बिलिंग चक्र $day तारीख के आसपास बंद होगा';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'स्पॉट मूल्य (${karat}k सोना/ग्राम)';
  }

  @override
  String get accounts_weightTimesPurity => 'वजन × शुद्धता';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'इस खाते में $count सक्रिय आवर्ती भुगतान हैं। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'इस खाते में $count सक्रिय ऋण हैं। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'इस खाते में $count सक्रिय प्रमाणपत्र हैं। कृपया पहले उन्हें भुनाएं या हटाएं।';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'इस खाते में $count अनसुलझे उधार रिकॉर्ड हैं। कृपया पहले उनका निपटान करें।';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'इस खाते का उपयोग $count बचत योगदानों द्वारा किया जाता है। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'इस खाते का उपयोग $count प्रीसेट में किया जाता है। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'यह खाता $count कार्ड से जुड़ा है। कृपया पहले लिंक हटाएं या कार्ड मिटाएं।';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'कृपया एक खाता या कार्ड चुनें।';

  @override
  String get add_transaction_balanced => 'संतुलित';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ऐसे ही $countText लेनदेन पहले से मौजूद हैं:',
      one: 'ऐसा ही एक लेनदेन पहले से मौजूद है:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets बजट · $goals लक्ष्य';
  }

  @override
  String get budget_savingsGoalsCaps => 'बचत लक्ष्य';

  @override
  String budget_percentSaved(String percent) {
    return '$percent बचत हुई';
  }

  @override
  String budget_ofTarget(String amount) {
    return '$amount लक्ष्य का';
  }

  @override
  String get budget_goalsTab => 'लक्ष्य';

  @override
  String get budget_completed => 'पूर्ण';

  @override
  String get savings_newGoal => 'नया बचत लक्ष्य';

  @override
  String get savings_editGoal => 'बचत लक्ष्य संपादित करें';

  @override
  String get certificates_activePrincipal => 'सक्रिय मूलधन';

  @override
  String get certificates_activeCount => 'सक्रिय संख्या';

  @override
  String certificates_linkedBank(String name) {
    return 'जुड़ा हुआ: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'प्रतिफल: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'परिपक्वता: $date';
  }

  @override
  String get certificates_settledCaps => 'निपटान';

  @override
  String get certificates_activeCaps => 'सक्रिय';

  @override
  String get certificates_annualRate => 'वार्षिक दर';

  @override
  String get certificates_periodicYieldLabel => 'आवधिक प्रतिफल';

  @override
  String get certificates_maturedAndSettled => 'परिपक्व और निपटाया गया';

  @override
  String get certificates_payoutOverride => 'भुगतान (कस्टम)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'दिन (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'कोई बैंक खाता उपलब्ध नहीं है। भुगतान पाने के लिए पहले एक बैंक खाता बनाएं।';

  @override
  String get certificates_selectLinkedBank =>
      'कृपया एक जुड़ा हुआ बैंक खाता चुनें।';

  @override
  String get creditCard_noFundingAccounts =>
      'भुगतान के लिए कोई बैंक या नकद खाता उपलब्ध नहीं है।';

  @override
  String get creditCard_processing => 'प्रक्रिया जारी है...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '$amount भुगतान करें';
  }

  @override
  String get insights_loanPaymentsThisMonth => 'इस महीने के ऋण / कर्ज भुगतान';

  @override
  String get insights_spendingForecast => 'खर्च का पूर्वानुमान';

  @override
  String get insights_forecastPrefix => 'इस गति से आप खर्च करेंगे ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' $month के अंत तक — $days दिन शेष।';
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
      'अब तक के खर्च के आधार पर अनुमान, इसमें आगामी आवर्ती बिल शामिल नहीं हैं।';

  @override
  String insights_forecastAccuracy(String days) {
    return 'पहले $days दिनों के आधार पर — महीना बढ़ने पर सटीकता बढ़ती है।';
  }

  @override
  String insights_projAmount(String amount) {
    return 'अनुमान: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' (बजट का $percent)';
  }

  @override
  String get insights_outstanding => 'बकाया';

  @override
  String get insights_monthlyObligation => 'मासिक किस्त';

  @override
  String get loans_principal => 'मूलधन';

  @override
  String get loans_interestRate => 'ब्याज दर';

  @override
  String get loans_duration => 'अवधि';

  @override
  String get loans_transferTo => 'ऋण राशि इसमें स्थानांतरित करें';

  @override
  String get loans_payFrom => 'किस्त भुगतान खाता';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'देय: दिन $day @ $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count सक्रिय';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count वित्तीय उपकरण और प्राथमिकताएं';
  }

  @override
  String get more_totalWealthCaps => 'कुल संपत्ति';

  @override
  String get more_liveNetWorthSub => 'सभी होल्डिंग्स का लाइव शुद्ध मूल्य';

  @override
  String more_assetsAmount(String amount) {
    return 'संपत्ति: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'देनदारियां: $amount';
  }

  @override
  String get netWorth_debtFree => 'कर्ज-मुक्त';

  @override
  String get netWorth_showLess => 'कम दिखाएं';

  @override
  String netWorth_showAll(String count) {
    return 'सभी दिखाएं ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'शून्य देनदारियां दर्ज! बकाया कर्ज ₹0.00 है।';
  }

  @override
  String get netWorth_lentDebts => 'उधार / कर्ज';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'संपत्ति: $assets · खाते: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'नाम आवश्यक है';

  @override
  String get onboarding_popularCurrencies => 'लोकप्रिय मुद्राएं';

  @override
  String get onboarding_debitCardNextStep =>
      'आप अगले चरण में इस बैंक खाते के लिए एक डेबिट कार्ड जोड़ सकते हैं';

  @override
  String get onboarding_addDebitCardTitle => 'डेबिट कार्ड जोड़ें';

  @override
  String get onboarding_addDebitCardDesc =>
      'आसान खर्च ट्रैकिंग के लिए अपने नए बैंक खाते से डेबिट कार्ड लिंक करें।';

  @override
  String get onboarding_cardName => 'कार्ड का नाम';

  @override
  String get onboarding_cardholderName => 'कार्डधारक का नाम';

  @override
  String onboarding_last4Digits(String digits) {
    return 'अंतिम 4 अंक';
  }

  @override
  String get onboarding_cardColor => 'कार्ड का रंग';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'कुल $total दिनों में से बिना खर्च के';
  }

  @override
  String get wrapped_savingsRateLabel => 'बचत दर';

  @override
  String get wrapped_topCategoryLabel => 'शीर्ष श्रेणी';

  @override
  String get wrapped_zeroSpendDaysLabel => 'शून्य-खर्च दिन';

  @override
  String get wrapped_footerTag => '★ निजी और ऑफ़लाइन वित्तीय प्रबंधन ★';

  @override
  String get yearly_tapToExpand => 'विस्तार के लिए टैप करें';

  @override
  String get yearly_noDataBadge => 'कोई डेटा नहीं';

  @override
  String get export_formatHeader => 'निर्यात प्रारूप';

  @override
  String export_pdfPeriod(String range) {
    return 'अवधि: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'मुद्रा: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'निर्मित: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'पृष्ठ $page / $total';
  }

  @override
  String get export_pdfTotalAssets => 'कुल संपत्ति';

  @override
  String get export_pdfTotalLiabilities => 'कुल देनदारियां';

  @override
  String get export_pdfCurrentNetWorth => 'वर्तमान शुद्ध मूल्य';

  @override
  String get export_pdfCategory => 'श्रेणी';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'राशि ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => 'कुल खर्च का %';

  @override
  String get backup_encryptedTitle => 'एन्क्रिप्टेड बैकअप';

  @override
  String get backup_encryptedPrompt =>
      'इस बैकअप फ़ाइल को एन्क्रिप्ट करने के लिए उपयोग किया गया पासवर्ड दर्ज करें:';

  @override
  String get backup_password => 'पासवर्ड';

  @override
  String get backup_confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get backup_decryptContinue => 'डिक्रिप्ट करें और जारी रखें';

  @override
  String get backup_chooseRestoreMode => 'पुनर्स्थापना मोड चुनें';

  @override
  String get backup_chooseRestoreModeDesc =>
      'चुनें कि आप पूरा बैकअप पुनर्स्थापित करना चाहते हैं या केवल विशिष्ट डेटा।';

  @override
  String get backup_selectiveRestore => 'चयनात्मक पुनर्स्थापना';

  @override
  String get backup_selectiveRestoreDesc =>
      'अपना बाकी डेटा हटाए बिना केवल चुनिंदा डेटा पुनर्स्थापित करें।';

  @override
  String get backup_fullRestore => 'पूर्ण पुनर्स्थापना';

  @override
  String get backup_fullRestoreDesc =>
      'सभी वर्तमान डेटा और सेटिंग्स को बैकअप डेटा से पूरी तरह बदल देता है।';

  @override
  String get backup_selectiveBackup => 'चयनात्मक बैकअप';

  @override
  String get backup_selectiveBackupBtn => 'चयनात्मक बैकअप...';

  @override
  String get backup_selectiveBackupDesc =>
      'JSON में निर्यात करने के लिए वित्तीय डेटा चुनें।';

  @override
  String get backup_selectedRestoredSuccess =>
      'चुने गए डेटा सफलतापूर्वक पुनर्स्थापित हो गए!';

  @override
  String get backup_savingsGoals => 'बचत लक्ष्य';

  @override
  String get backup_savingsContributions => 'बचत योगदान';

  @override
  String get backup_encryptionDisabled => 'बैकअप एन्क्रिप्शन अक्षम किया गया';

  @override
  String get backup_encryptionEnabled => 'बैकअप एन्क्रिप्शन सक्षम किया गया';

  @override
  String backup_encryptionFailed(String error) {
    return 'एन्क्रिप्शन विफल: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'ऑटो बैकअप एन्क्रिप्ट करें';

  @override
  String get backup_encryptAutoDesc =>
      'AES-GCM-256 एन्क्रिप्शन से सुरक्षित करें। पासवर्ड भूलने पर बैकअप पुनर्स्थापित नहीं होगा।';

  @override
  String get backup_passwordEmpty => 'पासवर्ड खाली नहीं हो सकता';

  @override
  String get backup_passwordsMismatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get backup_setPassword => 'पासवर्ड सेट करें';

  @override
  String backup_autoCreated(String file) {
    return 'ऑटो बैकअप बन गया: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'ऑटो बैकअप विफल: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'रात लगभग 2:00 बजे चयनित फ़ोल्डर में';
  }

  @override
  String get backup_noFolderSelected => 'कोई फ़ोल्डर चयनित नहीं';

  @override
  String get backup_keepCopies => 'कॉपी रखें:';

  @override
  String get backup_encryptAes => 'बैकअप एन्क्रिप्ट करें (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'विफल: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'अंतिम: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'बैकअप बन रहा है...';

  @override
  String get backup_backUpNow => 'अभी बैकअप लें';

  @override
  String backup_androidIdleNote(String time) {
    return 'लगभग 2:00 AM बजे चलता है। फोन निष्क्रिय होने पर Android देरी कर सकता है।';
  }

  @override
  String get backup_selectAll => 'सभी चुनें';

  @override
  String get backup_deselectAll => 'सभी हटाएं';

  @override
  String get backup_selectiveSaved => 'चयनात्मक बैकअप सहेजा गया!';

  @override
  String backup_exportFailed(String error) {
    return 'निर्यात विफल: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'चयनित ($count) निर्यात करें';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'चयनित ($count) पुनर्स्थापित करें';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'केवल चयनित आइटम पुनर्स्थापित किए जाएंगे। अन्य डेटा सुरक्षित रहेगा।';

  @override
  String backup_countInBackup(String count) {
    return 'बैकअप में $count';
  }

  @override
  String get backup_entityTxSplitsPresets => 'लेनदेन, विभाजन और प्रीसेट';

  @override
  String get backup_entityRecurringHistory => 'आवर्ती भुगतान और इतिहास';

  @override
  String get backup_entityLoansPayments => 'ऋण और भुगतान';

  @override
  String get backup_entityLentContacts => 'उधार लेनदेन और संपर्क';

  @override
  String get backup_entityAssetsValuables => 'संपत्ति और मूल्यवान वस्तुएं';

  @override
  String get backup_entityWishlistGoals => 'विशलिस्ट और बचत लक्ष्य';

  @override
  String get common_perDay => '/ दिन';

  @override
  String common_daysShort(String count) {
    return '$count दिन';
  }

  @override
  String get common_splitCaps => 'विभाजित';

  @override
  String budget_deletedCategory(String name) {
    return '$name हटाया गया';
  }

  @override
  String get loans_paymentDeleted => 'भुगतान हटाया गया';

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
    return '$frequency (दिन $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $date को $amount$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'क्रेडिट कार्ड बिल भुगतान — $name';
  }

  @override
  String get onboarding_defaultBankName => 'मुख्य बैंक';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY सदस्य';

  @override
  String get onboarding_defaultUser => 'उपयोगकर्ता';

  @override
  String get export_excelSheetName => 'लेन-देन';

  @override
  String get export_headerDate => 'तारीख';

  @override
  String get export_headerDescription => 'विवरण';

  @override
  String get export_headerType => 'प्रकार';

  @override
  String get export_headerAmount => 'राशि';

  @override
  String get export_headerCurrency => 'मुद्रा';

  @override
  String get export_headerAccount => 'खाता';

  @override
  String get export_headerCategory => 'श्रेणी';

  @override
  String get export_headerSubcategory => 'उप-श्रेणी';

  @override
  String get export_headerNote => 'नोट';

  @override
  String get cat_food_exp => 'भोजन और डाइनिंग';

  @override
  String get cat_transport => 'परिवहन';

  @override
  String get cat_shopping => 'खरीदारी';

  @override
  String get cat_bills => 'बिल और उपयोगिताएँ';

  @override
  String get cat_health => 'स्वास्थ्य';

  @override
  String get cat_entertainment => 'मनोरंजन';

  @override
  String get cat_education => 'शिक्षा';

  @override
  String get cat_personal => 'व्यक्तिगत देखभाल';

  @override
  String get cat_salary => 'वेतन';

  @override
  String get cat_freelance => 'फ्रीलांस';

  @override
  String get cat_investments => 'निवेश';

  @override
  String get cat_gifts => 'उपहार';

  @override
  String get cat_other_inc => 'अन्य आय';

  @override
  String get cat_other_exp => 'अन्य व्यय';

  @override
  String get cat_sys_transfer => 'स्थानांतरण';

  @override
  String get cat_sys_investment => 'निवेश';

  @override
  String get sub_groceries => 'किराना';

  @override
  String get sub_restaurants => 'रेस्तरां';

  @override
  String get sub_delivery => 'डिलीवरी';

  @override
  String get sub_coffee_tea => 'कॉफी और चाय';

  @override
  String get sub_fuel => 'ईंधन';

  @override
  String get sub_public_transit => 'सार्वजनिक परिवहन';

  @override
  String get sub_taxi_ride => 'टैक्सी और राइड';

  @override
  String get sub_maintenance => 'रखरखाव';

  @override
  String get sub_parking_tolls => 'पार्किंग और टोल';

  @override
  String get sub_clothing => 'कपड़े';

  @override
  String get sub_electronics => 'इलेक्ट्रॉनिक्स';

  @override
  String get sub_home_furniture => 'घर और फर्नीचर';

  @override
  String get sub_gifts => 'उपहार';

  @override
  String get sub_electricity => 'बिजली';

  @override
  String get sub_internet => 'इंटरनेट';

  @override
  String get sub_water => 'पानी';

  @override
  String get sub_phone => 'फ़ोन';

  @override
  String get sub_medicine => 'दवाइयाँ';

  @override
  String get sub_doctor => 'डॉक्टर';

  @override
  String get sub_movies => 'फ़िल्में';

  @override
  String get sub_games => 'गेम्स';

  @override
  String get sub_subscriptions => 'सदस्यताएँ';

  @override
  String get notif_overBudgetTitle => '🚨 बजट से अधिक';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — आपकी $period सीमा से $amount अधिक';
  }

  @override
  String get notif_goalReachedTitle => ' लक्ष्य पूरा हुआ';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'आपने $name के लिए $amount का लक्ष्य पूरा कर लिया है!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 प्रमाणपत्र भुगतान देय';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 आगामी प्रमाणपत्र भुगतान';

  @override
  String notif_certPayoutBody(String name) {
    return '$name का ब्याज भुगतान आज देय है।';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return '$name का ब्याज भुगतान 2 दिनों में देय है।';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 बिल आज देय है';

  @override
  String get notif_creditBillDueSoonTitle => '💳 बिल जल्द देय है';

  @override
  String get notif_dailyReminderTitle => '📝 दैनिक अनुस्मारक';

  @override
  String get notif_dailyReminderBody => 'आज के खर्च दर्ज करना न भूलें।';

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
    return '$emoji देय: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 ऋण किस्त देय';

  @override
  String notif_loanPaymentDueBody(String name) {
    return '$name की किस्त आज देय है।';
  }

  @override
  String get notif_autoBackupFailedTitle => 'ऑटो बैकअप विफल';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy आपका शेड्यूल किया गया बैकअप नहीं बना सका: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return '$amount का स्थानांतरण देय है';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return '$amount की आय देय है';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return '$amount का भुगतान देय है';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'आपका $name बिल आज देय है।';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'आपका $name बिल 2 दिनों में देय है।';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return 'आपने $name को जो $amount उधार दिया था वह आज देय है';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return 'आपने $name से जो $amount उधार लिया था वह आज देय है';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return '$amount का ट्रांसफर 2 दिनों में देय है';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount 2 दिनों में अपेक्षित है';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount 2 दिनों में देय है';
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
  String get version_stateUnknown => 'अभी जाँचा नहीं';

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
  String get correction_title => 'बैलेंस सुधार';

  @override
  String get correction_deposit => 'जमा';

  @override
  String get correction_withdrawal => 'निकासी';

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
  String get version_stateLatest => 'नवीनतम संस्करण';

  @override
  String get version_stateUpdate => 'अपडेट उपलब्ध';

  @override
  String get version_stateOutdated => 'पुराना';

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
