// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get home_cardBalancesCaption => 'أرصدة الكروت';

  @override
  String get home_liabilitiesCaption => 'الالتزامات';

  @override
  String get home_personalDebtsLoans => 'ديون شخصية وقروض';

  @override
  String creditCard_dayCount(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days يومًا',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String creditCard_overdueDays(String days) {
    return 'متأخر ($days)';
  }

  @override
  String get accountDetail_addExpense => 'أضف مصروف';

  @override
  String get accountDetail_addIncome => 'أضف دخل';

  @override
  String home_netWithGoals(String assets, String saved) {
    return 'أصول $assets زائد $saved في أهداف الادخار';
  }

  @override
  String home_netComposition(
      String assets, String saved, String debtLabel, String debts) {
    return 'أصول $assets زائد $saved في أهداف الادخار، ناقص $debts $debtLabel';
  }

  @override
  String get appTitle => 'قرش';

  @override
  String get settings_title => 'الإعدادات';

  @override
  String get settings_appearance => 'المظهر';

  @override
  String get settings_theme => 'السمة';

  @override
  String get settings_system => 'النظام';

  @override
  String get settings_light => 'فاتح';

  @override
  String get settings_dark => 'داكن';

  @override
  String get settings_amoledTitle => 'أسود نقي (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'فرض خلفيات سوداء في الوضع الداكن';

  @override
  String get settings_digits => 'الأرقام';

  @override
  String get settings_digitsSub =>
      'الأرقام العربية تتبع لغة التطبيق. شغّل ده عشان يكتب 123 في كل مكان.';

  @override
  String get settings_digitsAuto => 'لغة التطبيق';

  @override
  String get settings_digitsLatin => '123 لاتينية';

  @override
  String get settings_systemDefault => 'الافتراضي للنظام';

  @override
  String get settings_dynamicColor => 'اللون الديناميكي';

  @override
  String get settings_dynamicColorSubtitle => 'استخدام ألوان خلفية النظام';

  @override
  String get settings_accentColor => 'لون التمييز';

  @override
  String get settings_accentColorSubtitle => 'اختر اللون الأساسي للتطبيق';

  @override
  String get settings_appFont => 'خط التطبيق';

  @override
  String get settings_currency => 'العملة';

  @override
  String get settings_defaultCurrency => 'العملة الافتراضية';

  @override
  String get settings_preferences => 'التفضيلات';

  @override
  String get settings_weekStartsOn => 'يبدأ الأسبوع في';

  @override
  String get settings_monday => 'الاثنين';

  @override
  String get settings_sunday => 'الأحد';

  @override
  String get settings_hideBalance => 'إخفاء الرصيد';

  @override
  String get settings_hideBalanceSubtitle => 'إظهار ••••• بدلاً من المبالغ';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_profile => 'الملف الشخصي';

  @override
  String get settings_displayName => 'اسم العرض';

  @override
  String get settings_notSet => 'لم يتم التعيين';

  @override
  String get settings_about => 'حول';

  @override
  String get settings_version => 'الإصدار';

  @override
  String get settings_privacy => 'الخصوصية';

  @override
  String settings_privacySubtitle(String percent) {
    return 'يتم تخزين جميع البيانات محليًا — $percent٪ بدون إنترنت';
  }

  @override
  String get settings_github => 'جيثب';

  @override
  String get settings_githubSubtitle => 'عرض الكود المصدري';

  @override
  String get settings_developer => 'المطور';

  @override
  String get settings_developerSubtitle =>
      'اكتشف المزيد من المشاريع بواسطة Mina Android';

  @override
  String get settings_githubProfile => 'ملف GitHub';

  @override
  String get settings_developerWebsite => 'موقع المطور';

  @override
  String get settings_close => 'إغلاق';

  @override
  String get settings_yourName => 'اسمك';

  @override
  String get settings_cancel => 'إلغاء';

  @override
  String get settings_save => 'حفظ';

  @override
  String recurring_expenses(Object count) {
    return 'المصروفات ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'الدخل ($count)';
  }

  @override
  String get recurring_monthly => 'شهرياً';

  @override
  String get recurring_weekly => 'أسبوعياً';

  @override
  String get recurring_noRecurringExpenses => 'لا توجد مصروفات متكررة';

  @override
  String get recurring_noRecurringIncome => 'لا يوجد دخل متكرر';

  @override
  String get recurring_addExpense => 'إضافة مصروف';

  @override
  String get recurring_addIncome => 'إضافة دخل';

  @override
  String get recurring_tapPlusToAddOne => 'انقر على + لإضافة واحد';

  @override
  String recurring_nextDue(Object date) {
    return 'الجاي $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'من $date · مستمر';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return 'تَمَّ سداد $paid/$total';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'الإجمالي: $amount';
  }

  @override
  String get recurring_overdue => 'متأخر!';

  @override
  String get recurring_dueToday => 'مستحق اليوم';

  @override
  String recurring_dueInDays(Object days) {
    return 'مستحق خلال $days أيام';
  }

  @override
  String get recurring_edit => 'تعديل';

  @override
  String get recurring_skipBtn => 'تخطي';

  @override
  String recurring_nextDate(Object date) {
    return 'التالي: $date';
  }

  @override
  String get recurring_pay => 'دفع';

  @override
  String get recurring_del => 'حذف';

  @override
  String recurring_historyCount(Object count) {
    return 'السجل ($count)';
  }

  @override
  String get recurring_paymentHistory => 'سجل الدفعات';

  @override
  String get recurring_notificationPermissionDenied =>
      'تم رفض إذن الإشعارات. قم بتمكينه في الإعدادات → التطبيقات → قرش → الإشعارات.';

  @override
  String get recurring_remindMeAt => 'ذكرني في';

  @override
  String get recurring_editRecurring => 'تعديل المتكرر';

  @override
  String get recurring_addRecurring => 'إضافة دفعة متكررة';

  @override
  String get recurring_name => 'الاسم';

  @override
  String get recurring_amountPerPayment => 'المبلغ لكل دفعة';

  @override
  String recurring_firstDate(Object date) {
    return 'الأول: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'الأخير: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'لا توجد دفعة أخيرة (مستمر)';

  @override
  String get accountsOverview_title => 'الحسابات';

  @override
  String get accountsOverview_subtitle => 'اللي تقدر تصرفه، واللي محتجز';

  @override
  String get accountsOverview_owned => 'المملوك';

  @override
  String accountsOverview_cardsNotCounted(String amount) {
    return 'الكروت مش جوّه الرقم ده - عليها $amount';
  }

  @override
  String accountsOverview_counted(String counted, String total) {
    return '$counted من $total محسوب';
  }

  @override
  String get accountsOverview_spendableNow => 'متاح الآن';

  @override
  String get accountsOverview_setAside => 'مُدّخر';

  @override
  String get accountsOverview_leftOut => 'مستبعد';

  @override
  String get accountsOverview_notCounted => 'غير محسوب';

  @override
  String accountsOverview_leftOutLine(String name, String amount) {
    return '$name مستبعد · $amount';
  }

  @override
  String accountsOverview_leftOutMore(
      String name, String count, String amount) {
    return '$name و$count غيرهم مستبعدون · $amount';
  }

  @override
  String get accountsOverview_include => 'احسب الحساب تاني';

  @override
  String get accountsOverview_exclude => 'استبعد الحساب من الإجمالي';

  @override
  String get accounts_setAside => 'مُدّخر';

  @override
  String get accounts_setAsideHint => 'منفصل عن اللي تقدر تصرفه، ويفضل ملكك';

  @override
  String get accounts_refreshExchangeRates => 'تحديث أسعار الصرف';

  @override
  String get accounts_noAccounts => 'لا توجد حسابات';

  @override
  String get accounts_tapPlusToAddYourFirst => 'انقر على + لإضافة حسابك الأول';

  @override
  String get accounts_fetchingExchangeRates => 'جاري جلب أسعار الصرف...';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'أسعار الصرف غير متوفرة (غير متصل). تُعرض الأرصدة بالعملة المحلية.';

  @override
  String get accounts_unknown => 'غير معروف';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'تم تحديث الأسعار $timeStr · انقر ↺ للتحديث';
  }

  @override
  String get accounts_goldCaps => 'ذهب';

  @override
  String get accounts_balance => 'الرصيد';

  @override
  String get accounts_income => 'الدخل';

  @override
  String get accounts_movedThisMonth => 'الحركة الشهر ده';

  @override
  String get accounts_noMovementThisMonth => 'مفيش حركة على الحساب ده الشهر ده';

  @override
  String get accounts_expense => 'المصروفات';

  @override
  String get accounts_txs => 'المعاملات';

  @override
  String get accounts_value => 'القيمة';

  @override
  String get accounts_karat => 'عيار';

  @override
  String accounts_pure(Object percentage) {
    return 'نقي بنسبة $percentage';
  }

  @override
  String get accounts_weightLabel => 'الوزن';

  @override
  String get accounts_perGram => 'لكل جرام';

  @override
  String get accounts_bank => 'بنك';

  @override
  String get accounts_cash => 'نقدي';

  @override
  String get accounts_savings => 'مدخرات';

  @override
  String get accounts_paylater => 'بطاقة دفع آجل';

  @override
  String get card_kindCredit => 'ائتمان';

  @override
  String get card_kindDebit => 'خصم مباشر';

  @override
  String get card_kindPrepaid => 'مسبقة الدفع';

  @override
  String get card_kindPaylater => 'دفع مؤجل';

  @override
  String get accounts_walletPhoneOptional => 'رقم هاتف المحفظة (اختياري)';

  @override
  String get accounts_savingsTargetOptional => 'هدف التوفير (اختياري)';

  @override
  String get accounts_savingsYieldOptional => 'العائد السنوي (اختياري)';

  @override
  String get accounts_savingsLockUntilOptional => 'مقفل حتى (اختياري)';

  @override
  String accounts_savingsLockedUntil(String date) {
    return 'مقفل حتى $date';
  }

  @override
  String get accounts_currentlyOwedOptional =>
      'المبلغ المستحق حالياً (اختياري)';

  @override
  String get accounts_creditCard => 'بطاقة ائتمان';

  @override
  String get accounts_eWallet => 'محفظة إلكترونية';

  @override
  String get accounts_gold => 'ذهب';

  @override
  String get accounts_editAccount => 'تعديل الحساب';

  @override
  String get accounts_addAccount => 'إضافة حساب جديد';

  @override
  String get accounts_accountName => 'اسم الحساب';

  @override
  String get accounts_weightInGrams => 'الوزن بالجرام';

  @override
  String get accounts_initialBalance => 'الرصيد الافتتاحي';

  @override
  String get accounts_wontCountTowardYourHome =>
      'لن يُحسب ضمن إجمالي الشاشة الرئيسية';

  @override
  String get accounts_saveChanges => 'حفظ التغييرات';

  @override
  String get accounts_addAccountBtn => 'إضافة حساب';

  @override
  String get accounts_fetchingGoldPrice => 'جاري جلب سعر الذهب...';

  @override
  String get accounts_goldPriceUnavailable =>
      'سعر الذهب غير متوفر — تحقق من اتصالك';

  @override
  String lended_person_owesYou(Object name) {
    return '$name مدين لك';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'أنت مدين لـ $name';
  }

  @override
  String get lended_person_allSettledUp => 'سُددت بالكامل';

  @override
  String get lended_person_noRecordsYet => 'لا توجد سجلات بعد';

  @override
  String get lended_person_tapPlusToLog =>
      'انقر على + لتسجيل الأموال التي أقرضتها أو اقترضتها';

  @override
  String get lended_person_name => 'الاسم';

  @override
  String get lended_person_folderOptional => 'مجلد (اختياري، مثل: بيت العائلة)';

  @override
  String get lended_person_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get lended_person_lent => 'أقرضت';

  @override
  String get lended_person_borrowed => 'اقترضت';

  @override
  String get lended_person_overdue => 'متأخر!';

  @override
  String lended_person_due(Object date) {
    return 'مستحق في $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'تذكير في $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'تم رفض إذن الإشعارات. قم بتمكينه في الإعدادات → التطبيقات → قرش → الإشعارات.';

  @override
  String get lended_person_remindMeAtPrompt => 'ذكرني في';

  @override
  String get lended_person_editRecord => 'تعديل السجل';

  @override
  String get lended_person_addRecord => 'إضافة سجل';

  @override
  String get lended_person_amount => 'المبلغ';

  @override
  String lended_person_dueColon(Object date) {
    return 'الاستحقاق: $date';
  }

  @override
  String lended_person_dateColon(Object date) {
    return 'التاريخ: $date';
  }

  @override
  String get lended_settle_title => 'تسوية كاملة؟';

  @override
  String lended_settle_remaining(Object amount) {
    return 'المتبقي: $amount';
  }

  @override
  String lended_settle_impact(Object account, Object before, Object after) {
    return '$account: من $before إلى $after';
  }

  @override
  String get lended_settle_impactNone =>
      'لا يوجد حساب مرتبط، لن تتغير أي أرصدة.';

  @override
  String get lended_settle_status => 'سيتم وضع هذا السجل كمسوّى.';

  @override
  String get lended_settle_full => 'تسوية كاملة';

  @override
  String get lended_settle_partial => 'دفعة جزئية';

  @override
  String get lended_person_noDueDate => 'لا يوجد تاريخ استحقاق';

  @override
  String get lended_person_setDueFirst => 'قم بتعيين تاريخ استحقاق أولاً';

  @override
  String get lended_person_notifiedOnDue => 'سيتم إعلامك في تاريخ الاستحقاق';

  @override
  String get lended_person_getNotifiedWhenDue => 'احصل على إشعار عند الاستحقاق';

  @override
  String get lended_person_thatTimePassed =>
      'لقد مر هذا الوقت اليوم — سيتم إعلامك قريبًا بدلاً من ذلك.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'يتم إطلاق الإشعار في $date الساعة $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'حفظ التغييرات';

  @override
  String get lended_person_addRecordBtn => 'إضافة سجل';

  @override
  String get transactions_searchTransactions => 'البحث في المعاملات...';

  @override
  String get transactions_all => 'الكل';

  @override
  String get transactions_income => 'الدخل';

  @override
  String get transactions_expenses => 'المصروفات';

  @override
  String get transactions_lent => 'قرض';

  @override
  String get transactions_borrowed => 'اقترضت';

  @override
  String get transactions_noTransactions => 'مفيش معاملات';

  @override
  String get transactions_tapPlusToAddOne => 'دوس على + تضيف واحدة';

  @override
  String get transactions_today => 'اليوم';

  @override
  String get transactions_dayNet => 'صافي';

  @override
  String get transactions_yesterday => 'أمس';

  @override
  String transactions_lentTo(Object name) {
    return 'قرض لـ$name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'اقترضت من $name';
  }

  @override
  String get transactions_unknown => 'غير معروف';

  @override
  String transactions_due(Object date) {
    return 'مستحق في $date';
  }

  @override
  String get transactions_unsettled => 'غير مُسَوّى';

  @override
  String get onboarding_restoreFailed =>
      'فشلت الاستعادة: قد يكون الملف تالفًا أو ليس نسخة احتياطية من قرش.';

  @override
  String get onboarding_continue => 'متابعة';

  @override
  String get onboarding_getStarted => 'البدء';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'متتبع أموالك الشخصي وبدون إنترنت بنسبة $percent٪.\nهل لديك بالفعل نسخة احتياطية من جهاز آخر أو تثبيت سابق؟';
  }

  @override
  String get onboarding_restoring => 'جاري الاستعادة...';

  @override
  String get onboarding_chooseBackupFile => 'اختيار ملف النسخ الاحتياطي';

  @override
  String get onboarding_letsGetYouSetUp => 'لنقم بإعداد حسابك';

  @override
  String get onboarding_yourName => 'اسمك';

  @override
  String get onboarding_accountName => 'اسم الحساب';

  @override
  String get onboarding_bank => 'بنك';

  @override
  String get onboarding_cash => 'نقدي';

  @override
  String get onboarding_savings => 'مدخرات';

  @override
  String get onboarding_credit => 'ائتمان';

  @override
  String get onboarding_wallet => 'محفظة';

  @override
  String get onboarding_startingBalance => 'الرصيد الافتتاحي';

  @override
  String categories_moveRowsTo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه $count معاملة هنا. تروح فين؟',
      many: 'فيه $count معاملة هنا. تروح فين؟',
      few: 'فيه $count معاملات هنا. يروحوا فين؟',
      one: 'فيه معاملة واحدة هنا. تروح فين؟',
    );
    return '$_temp0';
  }

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_move => 'انقل واحذف';

  @override
  String get categories_systemCannotDelete =>
      'دي من فئات التطبيق الأساسية ومينفعش تتحذف';

  @override
  String get picker_next => 'التالي';

  @override
  String get backup_integrityTitle => 'سلامة البيانات';

  @override
  String get backup_integritySub =>
      'افحص السجلات اللي بتشاور على حاجة مش موجودة';

  @override
  String get backup_integrityClean => 'مفيش أي سجل بيشاور على حاجة مش موجودة.';

  @override
  String backup_integrityFound(Object count) {
    return '$count رابط بيشاور على سجل مش موجود';
  }

  @override
  String get backup_replaceDataWarning =>
      'سيؤدي هذا إلى استبدال كافة بياناتك الحالية بالنسخة الاحتياطية.\nلا يمكن التراجع عن هذا الإجراء.';

  @override
  String get backup_whatsIncluded => 'ما الذي يتضمنه';

  @override
  String get backup_backupDescription =>
      'تتضمن كل نسخة احتياطية جميع بياناتك — الحسابات، المعاملات، الدفعات المتكررة وسجل الدفع/التخطي الخاص بها، الميزانيات، عناصر قائمة الرغبات، الأشخاص والسجلات الخاصة بالإقراض والاقتراض، الأصول، الفئات، وإعدادات التطبيق.';

  @override
  String get backup_saving => 'جاري الحفظ...';

  @override
  String get backup_saveBackup => 'حفظ نسخة احتياطية';

  @override
  String get backup_restoring => 'جاري الاستعادة...';

  @override
  String get backup_restoreBackupBtn => 'استعادة نسخة احتياطية';

  @override
  String get backup_restoreWarningText =>
      'متوافق مع النسخ الاحتياطية من أي إصدار للتطبيق. يتم ملء الحقول المفقودة بالقيم الافتراضية الآمنة.';

  @override
  String get backup_included => 'مشمول';

  @override
  String get backup_accounts => 'الحسابات';

  @override
  String get backup_transactions => 'المعاملات';

  @override
  String get backup_recurringPayments => 'الدفعات المتكررة';

  @override
  String get backup_recurringHistory => 'سجل التكرار';

  @override
  String get backup_budgets => 'الميزانيات';

  @override
  String get backup_wishlist => 'قائمة الرغبات';

  @override
  String get backup_lentPeople => 'الأشخاص — الإقراض/الاقتراض';

  @override
  String get backup_lentRecords => 'السجلات — الإقراض/الاقتراض';

  @override
  String get backup_assets => 'الأصول';

  @override
  String get backup_categories => 'الفئات';

  @override
  String get backup_settings => 'الإعدادات';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'تم حفظ النسخة الاحتياطية بنجاح:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'فشل النسخ الاحتياطي: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (تم الترقية من v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'تمت استعادة البيانات بنجاح!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'فشلت الاستعادة: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'فشلت الاستعادة: قد يكون الملف تالفًا أو ليس نسخة احتياطية من قرش.';

  @override
  String get budget_noBudgetsYet => 'لا توجد ميزانيات بعد';

  @override
  String get budget_tapToAddBudget => 'انقر على + لتعيين حد للإنفاق لكل فئة';

  @override
  String get budget_budgeted => 'الميزانية المحددة';

  @override
  String get budget_budgetedPerMonth => 'الميزانية المحددة في الشهر';

  @override
  String get budget_leftToSpend => 'متبقي للإنفاق';

  @override
  String get budget_spent => 'ما تم إنفاقه';

  @override
  String get budget_spentThisMonth => 'ما تم إنفاقه هذا الشهر';

  @override
  String get budget_overLimit => 'تجاوز الحد';

  @override
  String get budget_unknown => 'غير معروف';

  @override
  String get budget_weeklyLabel => 'أسبوعياً';

  @override
  String get budget_monthlyLabel => 'شهرياً';

  @override
  String budget_overAmount(Object amount) {
    return 'تجاوز بـ $amount';
  }

  @override
  String budget_leftAmount(Object amount) {
    return 'متبقي $amount';
  }

  @override
  String budget_percentUsed(Object percent) {
    return 'تم استخدام $percent';
  }

  @override
  String get budget_editBudget => 'تعديل الميزانية';

  @override
  String get budget_setBudget => 'إضافة ميزانية جديدة';

  @override
  String get budget_budgetAmount => 'مبلغ الميزانية';

  @override
  String budget_previewFor(Object catName) {
    return 'معاينة لـ \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'المنفق: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'من $amount';
  }

  @override
  String get budget_saveChanges => 'حفظ التغييرات';

  @override
  String get budget_budget => 'الميزانية';

  @override
  String get budget_rollover => 'ترحيل الفائض (المظاريف)';

  @override
  String get budget_rolloverDesc =>
      'ترحيل الفائض أو العجز غير المستخدم إلى الفترة التالية';

  @override
  String get budget_rolloverBadge => 'ترحيل';

  @override
  String budget_base(Object amount) {
    return 'الأساس: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'ترحيل ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'الإجمالي المتاح: $amount';
  }

  @override
  String get budget_lastWeek => 'الأسبوع الماضي';

  @override
  String get pacing_dailyBudget => 'ميزانية اليوم';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'الصرف الآمن: $amount/يوم (متبقي $days أيام)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'صرف متسارع — اضبط الصرف إلى $amount/يوم';
  }

  @override
  String get pacing_overPaced =>
      'تنبيه سرعة الصرف — خفف الصرف للبقاء ضمن الميزانية';

  @override
  String get pacing_budgetExhausted =>
      'استُنفدت الميزانية — لا يوجد مخصص يومي متبقٍ';

  @override
  String get netWorth_gam3yaCommitment => 'مستحق على الجمعيات';

  @override
  String get goals_noPlan =>
      'مفيش تاريخ ولا مبلغ شهري، فالتوقعات مش حاسبة الهدف دا';

  @override
  String pacing_afterCommitted(Object amount, Object date) {
    return 'بعد $amount مستحقة قبل $date';
  }

  @override
  String get pacing_onTrack => 'ضمن المعدل';

  @override
  String get pacing_fast => 'صرف متسارع';

  @override
  String get pacing_alert => 'تنبيه الصرف';

  @override
  String pacing_daysLeft(Object days) {
    return 'متبقي $days أيام';
  }

  @override
  String get pacing_setBudgetPrompt => 'انقر لتعيين حدود الميزانية ←';

  @override
  String get pacing_dailyAvgPace => 'المعدل اليومي';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / يوم';
  }

  @override
  String get calendar_title => 'التقويم المالي';

  @override
  String get calendar_subtitle => 'خريطة المصروفات اليومية ومواعيد الاستحقاق';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count أيام بدون إنفاق';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'يوم بلا إنفاق!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'أحسنت! انضباط مالي رائع بدون أي مصروفات اليوم.';

  @override
  String get calendar_billsDue => 'الفواتير والاشتراكات المستحقة';

  @override
  String get calendar_loansDue => 'أقساط القروض المستحقة';

  @override
  String get calendar_forwardBills => 'الفواتير والاشتراكات';

  @override
  String get calendar_forwardLoans => 'أقساط القروض';

  @override
  String get calendar_forwardCards => 'كشوف البطاقات';

  @override
  String get calendar_lendedDue => 'المستحقات المتوقع استردادها';

  @override
  String calendar_dayTransactions(Object count) {
    return 'المعاملات ($count)';
  }

  @override
  String get calendar_noActivity =>
      'لا توجد معاملات أو التزامات في هذا التاريخ';

  @override
  String get calendar_today => 'اليوم';

  @override
  String calendar_averageDaily(Object amount) {
    return 'المتوسط اليومي: $amount';
  }

  @override
  String get wrapped_title => 'ملخص إكسبنسي';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'ملخصك لشهر $month جاهز!';
  }

  @override
  String get wrapped_bannerSub => 'انقر لاستكشاف قصتك المالية الشهرية';

  @override
  String get wrapped_theBigPicture => 'الصورة الكبرى';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'إليك حركة أموالك في $month';
  }

  @override
  String get wrapped_totalInflow => 'إجمالي الدخل';

  @override
  String get wrapped_totalOutflow => 'إجمالي المصروفات';

  @override
  String get wrapped_netSavings => 'صافي المدخرات';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'معدل الادخار: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'أين ذهبت أموالك؟';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'أكبر فئة إنفاق كانت $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent من إجمالي إنفاقك';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'أكبر عملية شراء';

  @override
  String get wrapped_biggestSplurgeSub => 'أكبر مصروف فردي قمت به هذا الشهر';

  @override
  String get wrapped_noSplurge =>
      'لا يوجد إنفاق! لم تسجل أي مصروفات هذا الشهر.';

  @override
  String get wrapped_heroHabitTitle => 'عادتك البطولية';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count أيام بدون إنفاق';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'حققت $count يوماً بدون أي مصروفات. انضباط مالي استثنائي!';
  }

  @override
  String get wrapped_receiptTitle => 'البيان الشهري';

  @override
  String get wrapped_obscureToggle => 'إخفاء المبالغ للمشاركة';

  @override
  String get wrapped_showToggle => 'إظهار المبالغ';

  @override
  String get wrapped_replay => 'إعادة عرض القصة';

  @override
  String get insights_other => 'أخرى';

  @override
  String get insights_noDataYet => 'لا توجد بيانات بعد';

  @override
  String get compare_nothingToCompare => 'لا شيء للمقارنة';

  @override
  String get insights_addSomeTransactions => 'أضف بعض المعاملات لرؤية الرؤى';

  @override
  String get insights_thisMonthVsLastMonth => 'هذا الشهر مقابل الشهر الماضي';

  @override
  String get insights_dailyAverage => 'المتوسط اليومي';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'يوميًا · استنادًا إلى $days يومًا في هذه الفترة';
  }

  @override
  String get insights_incomeVsExpenses => 'الدخل مقابل المصروفات';

  @override
  String insights_incomeAmount(Object amount) {
    return 'الدخل $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'المصروفات $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return 'تم توفير $percent هذا الشهر';
  }

  @override
  String get insights_topSpendingCategories => 'أعلى فئات الإنفاق';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent من الإجمالي';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'أكبر مصروف في الفترة';

  @override
  String get insights_categoryTrends => 'اتجاهات الفئات (مقابل الشهر الماضي)';

  @override
  String get insights_12MonthTrend => 'اتجاه الـ ١٢ شهرًا';

  @override
  String get insights_incomeLabel => 'الدخل';

  @override
  String get insights_expensesLabel => 'المصروفات';

  @override
  String get categories_expenseLabel => 'المصروفات';

  @override
  String get categories_incomeLabel => 'الدخل';

  @override
  String get categories_editCategory => 'تعديل الفئة';

  @override
  String get categories_addCategory => 'إضافة فئة';

  @override
  String get categories_nameArabic => 'الاسم بالعربي (اختياري)';

  @override
  String get categories_nameArabicHint => 'بيظهر لما التطبيق بالعربي';

  @override
  String get categories_categoryName => 'اسم الفئة';

  @override
  String get categories_saveChanges => 'حفظ التغييرات';

  @override
  String get statistics_other => 'أخرى';

  @override
  String get statistics_allAccounts => 'جميع الحسابات';

  @override
  String get statistics_income => 'الدخل';

  @override
  String get statistics_expenses => 'المصروفات';

  @override
  String get statistics_expense => 'المصروفات';

  @override
  String get statistics_net => 'الصافي';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'نظرة عامة على ٦ أشهر · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'نظرة عامة على ٦ أشهر';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent من الميزانية';
  }

  @override
  String get add_transaction_editTransaction => 'تعديل المعاملة';

  @override
  String get add_transaction_addTransaction => 'إدخال معاملة';

  @override
  String get add_transaction_amount => 'المبلغ';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ سيتم خصم $amount من $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'الحساب';

  @override
  String get add_transaction_descriptionOptional => 'الوصف (اختياري)';

  @override
  String get add_transaction_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get add_transaction_saveChanges => 'حفظ التغييرات';

  @override
  String get more_statistics => 'الإحصائيات';

  @override
  String get more_statisticsSub => 'المخططات والملخص الشهري';

  @override
  String get more_insights => 'الرؤى';

  @override
  String get more_insightsSub => 'الاتجاهات والمتوسطات وتحليل الفئات';

  @override
  String get more_currencyConverter => 'محول العملات';

  @override
  String get more_currencyConverterSub => 'التحويل بين العملات على الفور';

  @override
  String get more_wishlist => 'قائمة الرغبات';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'الأموال المقرضة';

  @override
  String more_lentMoneySub(Object count) {
    return '$count معلقة';
  }

  @override
  String get more_assets => 'الأصول';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصول',
      one: 'أصل واحد',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'الفئات';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText فئة',
      many: '$countText فئة',
      few: '$countText فئات',
      two: 'فئتان',
      one: 'فئة واحدة',
      zero: 'لا فئات',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'الديون';

  @override
  String get more_hubInstalments => 'الأقساط';

  @override
  String get more_exportTransactions => 'تصدير المعاملات';

  @override
  String get more_exportTransactionsSub => 'حفظ كـ Excel (.xlsx)';

  @override
  String get more_backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get more_backupRestoreSub => 'حفظ أو تحميل بياناتك';

  @override
  String get more_settings => 'الإعدادات';

  @override
  String get more_settingsSub => 'السمة والعملة والتفضيلات';

  @override
  String get more_sectionTools => 'الأدوات المالية';

  @override
  String get more_sectionAnalytics => 'التحليلات والرؤى';

  @override
  String get more_sectionPreferences => 'التفضيلات والبيانات';

  @override
  String home_greeting(Object name) {
    return 'مرحباً، $name 👋';
  }

  @override
  String get home_there => 'بك';

  @override
  String get home_income => 'الدخل';

  @override
  String get home_expenses => 'المصروفات';

  @override
  String get home_net => 'الصافي';

  @override
  String get wishlist_noItems => 'لا توجد عناصر في قائمة الرغبات';

  @override
  String get wishlist_noItemsSub => 'انقر على + لإضافة عناصر تدخر من أجلها';

  @override
  String get wishlist_editItem => 'تعديل العنصر';

  @override
  String get wishlist_addWishlistItem => 'إضافة عنصر لقائمة الرغبات';

  @override
  String get wishlist_itemName => 'اسم العنصر';

  @override
  String get wishlist_targetPrice => 'السعر المستهدف';

  @override
  String get wishlist_priorityLow => 'منخفضة';

  @override
  String get wishlist_priorityMedium => 'متوسطة';

  @override
  String get wishlist_priorityHigh => 'عالية';

  @override
  String get wishlist_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get wishlist_saveChanges => 'حفظ التغييرات';

  @override
  String get wishlist_addItem => 'إضافة عنصر';

  @override
  String get wishlist_fundThisItem => 'تمويل العنصر';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return 'تم تمويل $percent ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'تم تحقيق الهدف — جاهز للشراء!';

  @override
  String get wishlist_buyNow => 'شراء الآن';

  @override
  String get wishlist_purchaseTitle => 'شراء عنصر من قائمة الرغبات';

  @override
  String get wishlist_purchasePrompt =>
      'هل تريد تسجيل معاملة مصروف وخصم المبلغ من أحد الحسابات؟';

  @override
  String get wishlist_recordAndDeduct => 'تسجيل وخصم';

  @override
  String get wishlist_markPurchasedOnly => 'تحديد كمشترى فقط';

  @override
  String wishlist_itemPurchased(String name) {
    return 'تم تحديد \"$name\" كمشترى!';
  }

  @override
  String get wishlist_viewGoal => 'عرض هدف الادخار';

  @override
  String savings_linkedWishlist(String item) {
    return 'مرتبط بقائمة الرغبات: $item';
  }

  @override
  String get lended_theyOweMe => 'هم مدينون لي';

  @override
  String get lended_iOweThem => 'أنا مدين لهم';

  @override
  String get lended_net => 'الصافي';

  @override
  String get lended_noOneYet => 'لا أحد بعد';

  @override
  String get lended_noOneYetSub => 'انقر على + لإضافة شخص تقرضه أو تقترض منه';

  @override
  String get lended_owesYou => 'مدين لك';

  @override
  String get lended_youOwe => 'أنت مدين';

  @override
  String get lended_settledUp => 'سُددت';

  @override
  String get lended_noActiveRecords => 'لا توجد سجلات نشطة';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سجل نشط',
      many: '$countText سجلًا نشطًا',
      few: '$countText سجلات نشطة',
      two: 'سجلان نشطان',
      one: 'سجل نشط واحد',
      zero: 'لا سجلات نشطة',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'تعديل الشخص';

  @override
  String get lended_addPerson => 'إضافة شخص';

  @override
  String get lended_name => 'الاسم';

  @override
  String get lended_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get lended_saveChanges => 'حفظ التغييرات';

  @override
  String get assets_totalAssets => 'إجمالي الأصول';

  @override
  String get assets_items => 'العناصر';

  @override
  String get assets_noAssetsYet => 'لا توجد أصول بعد';

  @override
  String get assets_noAssetsYetSub => 'انقر على + لإضافة منتج أو أصل';

  @override
  String get assets_editAsset => 'تعديل الأصل';

  @override
  String get assets_addAsset => 'إضافة أصل';

  @override
  String get assets_productAssetName => 'اسم المنتج / الأصل';

  @override
  String get assets_value => 'القيمة';

  @override
  String get assets_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get assets_saveChanges => 'حفظ التغييرات';

  @override
  String get currency_converter_loadingRates => 'جاري تحميل أسعار الصرف...';

  @override
  String get currency_converter_ratesUnavailable =>
      'أسعار الصرف غير متوفرة. اتصل بالإنترنت للمزامنة.';

  @override
  String get currency_converter_rateAgeJustNow => 'الآن';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return 'منذ $hours ساعة';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'منذ $days يوم';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'التحويلات الشائعة من $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'من ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'إلى ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'لم يتم تحميل أسعار الصرف — سيتم تحويل المبلغ كما هو';

  @override
  String get transfer_amount => 'المبلغ';

  @override
  String get transfer_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get export_from => 'من';

  @override
  String get export_to => 'إلى';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText معاملات في النطاق',
      one: 'معاملة واحدة في النطاق',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'تم الحفظ: $path';
  }

  @override
  String get export_complete => 'اكتمل التصدير';

  @override
  String get export_exporting => 'جاري التصدير...';

  @override
  String get export_exportAsExcel => 'تصدير كـ Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'هل تريد حذف \"$name\"؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get picker_search => 'دوّر';

  @override
  String get shared_widgets_searchByCode => 'البحث بالرمز أو الاسم...';

  @override
  String get accounts_accounts => 'الحسابات';

  @override
  String get accounts_totalBalance => 'إجمالي الرصيد';

  @override
  String get accounts_excluded => 'مستبعد';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'لم يتم تحميل سعر الذهب بعد. انتظر لحظة وحاول مرة أخرى.';

  @override
  String get accounts_accountType => 'نوع الحساب';

  @override
  String get accounts_currency => 'العملة';

  @override
  String get accounts_goldPurityKarat => 'نقاء الذهب (عيار)';

  @override
  String get accounts_weight => 'الوزن';

  @override
  String get accounts_excludeFromTotalBala => 'استبعاد من إجمالي الرصيد';

  @override
  String get accounts_dontLinkToCard => 'عدم الربط ببطاقة';

  @override
  String get accounts_dontLinkToCardDesc =>
      'إدارة رصيد هذا الحساب يدويًا ومنع البطاقات من الارتباط به';

  @override
  String get accounts_color => 'اللون';

  @override
  String get accounts_liveGoldValue => 'قيمة الذهب المباشرة';

  @override
  String get accounts_enterWeightAboveToSe => 'أدخل الوزن أعلاه لمعرفة القيمة';

  @override
  String get add_transaction_expense => 'مصروف';

  @override
  String get add_transaction_income => 'دخل';

  @override
  String get add_transaction_account => 'الحساب';

  @override
  String get add_transaction_category => 'الفئة';

  @override
  String get assets_assets => 'الأصول';

  @override
  String get backup_restoreBackup => 'استعادة النسخة الاحتياطية؟';

  @override
  String get backup_cancel => 'إلغاء';

  @override
  String get backup_replaceData => 'استبدال البيانات';

  @override
  String get backup_backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backup_everythingAlways => 'كل شيء، دائمًا';

  @override
  String get backup_createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get backup_saveAsJson => 'حفظ كملف JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'يصدر كل بيانات التطبيق إلى ملف محمول';

  @override
  String get backup_restoreBackup_ => 'استعادة النسخة الاحتياطية';

  @override
  String get backup_loadFromJson => 'تحميل من JSON';

  @override
  String get backup_picksABackupFileAndR => 'يختار ملف نسخة احتياطية ويستعيده';

  @override
  String get backup_thisOverwritesAllCur =>
      'هذا سيكتب فوق جميع البيانات الحالية.';

  @override
  String get budget_budgets => 'الميزانيات';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'تجاوز الميزانية';

  @override
  String get budget_thisCategoryAlreadyH =>
      'هذه الفئة لديها ميزانية بالفعل. اضغط للتعديل.';

  @override
  String get budget_period => 'الفترة';

  @override
  String get budget_monthly => 'شهريًا';

  @override
  String get budget_weekly => 'أسبوعيًا';

  @override
  String get budget_category => 'الفئة';

  @override
  String get categories_categories => 'الفئات';

  @override
  String get categories_expense => 'مصروف';

  @override
  String get categories_income => 'دخل';

  @override
  String get categories_color => 'اللون';

  @override
  String get categories_icon => 'الأيقونة';

  @override
  String get categories_autoBasedOnName => 'تلقائي (بناءً على الاسم)';

  @override
  String get categories_expenseCategories => 'فئات المصروفات';

  @override
  String get categories_incomeCategories => 'فئات الدخل';

  @override
  String get currency_converter_currencyConverter => 'محول العملات';

  @override
  String get currency_converter_amount => 'المبلغ';

  @override
  String get currency_converter_convertedTo => 'تم التحويل إلى';

  @override
  String get export_exportTransactions => 'تصدير المعاملات';

  @override
  String get export_dateRange => 'نطاق التاريخ';

  @override
  String get export_formatExcelXlsx => 'التنسيق: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'تصدير كتقرير PDF';

  @override
  String get export_formatPdf => 'الصيغة: تقرير مالي PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'جارٍ إنشاء ملف PDF...';

  @override
  String get export_pdfTitle => 'التقرير المالي';

  @override
  String get export_pdfSummary => 'الملخص التنفيذي';

  @override
  String get export_pdfInflow => 'إجمالي الدخل';

  @override
  String get export_pdfOutflow => 'إجمالي المصروفات';

  @override
  String get export_pdfNet => 'صافي المدخرات';

  @override
  String get export_pdfSavingsRate => 'معدل الادخار';

  @override
  String get export_pdfCategoryBreakdown => 'تفصيل الفئات';

  @override
  String get export_pdfTransactions => 'المعاملات المفصلة';

  @override
  String get export_pdfNetWorthBreakdown => 'الأصول والالتزامات';

  @override
  String get export_pdfShare => 'مشاركة التقرير';

  @override
  String get export_pdfPrint => 'طباعة / معاينة';

  @override
  String get export_pdfGeneratedBy =>
      'تم الإنشاء بواسطة إكسبنسي • خاص وبدون إنترنت';

  @override
  String get home_totalBalance => 'إجمالي الرصيد';

  @override
  String get home_accounts => 'الحسابات';

  @override
  String get home_recentTransactions => 'أحدث المعاملات';

  @override
  String get home_noTransactionsYet => 'لا توجد معاملات بعد';

  @override
  String get home_add => 'إضافة';

  @override
  String get home_goodMorning => 'صباح الخير';

  @override
  String get home_goodAfternoon => 'مساء الخير';

  @override
  String get home_goodEvening => 'مساء الخير';

  @override
  String get home_transferAction => 'تحويل';

  @override
  String get home_converterAction => 'محول';

  @override
  String get home_insightsAction => 'تحليلات';

  @override
  String get home_calendarAction => 'التقويم';

  @override
  String get home_forecastAction => 'التوقعات';

  @override
  String get home_manage => 'إدارة';

  @override
  String get home_seeAll => 'عرض الكل';

  @override
  String get home_addAccount => 'إضافة حساب';

  @override
  String get home_cards => 'البطاقات';

  @override
  String get home_addCard => 'إضافة بطاقة';

  @override
  String get home_monthlyOverview => 'نظرة شهرية عامة';

  @override
  String get home_savingsRate => 'معدل الادخار';

  @override
  String get insights_insights => 'الرؤى';

  @override
  String get lended_person_deletePerson => 'حذف الشخص';

  @override
  String get lended_person_editPerson => 'تعديل الشخص';

  @override
  String get lended_person_color => 'اللون';

  @override
  String get lended_person_saveChanges => 'حفظ التغييرات';

  @override
  String get lended_person_settled => 'تمت التسوية';

  @override
  String get lended_person_settle => 'تسوية';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'حدد تاريخ استحقاق أولاً لتفعيل التذكيرات.';

  @override
  String get lended_person_iLent => 'أنا أقرضت';

  @override
  String get lended_person_iBorrowed => 'أنا اقترضت';

  @override
  String get lended_person_accountOptional => 'الحساب (اختياري)';

  @override
  String get lended_person_dueDateReminder => 'تذكير تاريخ الاستحقاق';

  @override
  String get lended_person_remindMeAt => 'ذكرني في';

  @override
  String get lended_person_active => 'نشط';

  @override
  String get lended_person_settled_ => 'تمت التسوية';

  @override
  String get lended_lentMoney => 'المال المقرض';

  @override
  String get lended_overdue => 'متأخر';

  @override
  String get lended_color => 'اللون';

  @override
  String get more_more => 'المزيد';

  @override
  String get onboarding_back => 'رجوع';

  @override
  String get onboarding_welcomeToExpensy => 'مرحبًا بك في قرش!';

  @override
  String get onboarding_restoreABackup => 'استعادة نسخة احتياطية';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'تحميل ملف JSON محفوظ مسبقًا لـ قرش';

  @override
  String get onboarding_or => 'أو';

  @override
  String get onboarding_startFresh => 'ابدأ من جديد';

  @override
  String get onboarding_firstWhatShouldWeCal => 'أولاً، ماذا يجب أن نسميك؟';

  @override
  String get onboarding_defaultCurrency => 'العملة الافتراضية';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'سيتم استخدام هذا في جميع أنحاء التطبيق.\nيمكنك تغييره لاحقًا في الإعدادات.';

  @override
  String get onboarding_searchAllCurrencies => 'البحث في جميع العملات';

  @override
  String get onboarding_yourFirstAccount => 'حسابك الأول';

  @override
  String get onboarding_setUpYourMainAccount =>
      'قم بإعداد حسابك الرئيسي لبدء التتبع.';

  @override
  String get onboarding_accountType => 'نوع الحساب';

  @override
  String get onboarding_currency => 'العملة';

  @override
  String get onboarding_color => 'اللون';

  @override
  String get recurring_recurring => 'متكرر';

  @override
  String get recurring_income => 'دخل';

  @override
  String recurring_2D(String days) {
    return '−$daysي';
  }

  @override
  String get recurring_skipNextPayment => 'تخطي الدفعة القادمة؟';

  @override
  String get recurring_cancel => 'إلغاء';

  @override
  String get recurring_skip => 'تخطي';

  @override
  String get recurring_noHistoryYet => 'لا يوجد سجل بعد';

  @override
  String get recurring_expense => 'مصروف';

  @override
  String get recurring_income_ => 'دخل';

  @override
  String get recurring_every => 'كل ';

  @override
  String get recurring_days => 'أيام';

  @override
  String get recurring_weeks => 'أسابيع';

  @override
  String get recurring_months => 'أشهر';

  @override
  String get recurring_years => 'سنوات';

  @override
  String get recurring_payments => 'دفعات';

  @override
  String get recurring_totalCost => 'التكلفة الإجمالية';

  @override
  String get recurring_account => 'الحساب';

  @override
  String get recurring_category => 'الفئة';

  @override
  String get recurring_paymentReminder => 'تذكير بالدفع';

  @override
  String get recurring_notificationWillFire =>
      'سيتم إطلاق الإشعار في تاريخ الاستحقاق القادم في هذا الوقت.';

  @override
  String get recurring_remind2DaysBefore => 'ذكرني قبل يومين';

  @override
  String get statistics_statistics => 'الإحصائيات';

  @override
  String get statistics_expensesByCategory => 'المصروفات حسب الفئة';

  @override
  String get transactions_transactions => 'المعاملات';

  @override
  String get transactions_settled => 'تمت التسوية';

  @override
  String get transfer_transfer => 'تحويل';

  @override
  String get transfer_from => 'من';

  @override
  String get transfer_to => 'إلى';

  @override
  String get transfer_enterAnAmountToSeeTh => 'أدخل مبلغًا لرؤية التحويل';

  @override
  String get wishlist_wishlist => 'قائمة الرغبات';

  @override
  String get wishlist_priority => 'الأولوية';

  @override
  String get shared_widgets_delete => 'حذف؟';

  @override
  String get shared_widgets_cancel => 'إلغاء';

  @override
  String get shared_widgets_delete_ => 'حذف';

  @override
  String get shared_widgets_none => 'لا شيء';

  @override
  String get shared_widgets_selectCurrency => 'اختر العملة';

  @override
  String get main_home => 'الرئيسية';

  @override
  String get main_transactions => 'المعاملات';

  @override
  String get main_recurring => 'المتكررة';

  @override
  String get main_accounts => 'الحسابات';

  @override
  String get main_budgets => 'الميزانيات';

  @override
  String get main_more => 'المزيد';

  @override
  String get nav_debts => 'الديون';

  @override
  String get nav_customizeTabs => 'تخصيص التبويبات';

  @override
  String get nav_customizeTabsSubtitle =>
      'أعد ترتيب التبويبات وثبّت الوحدات الأكثر استخداماً.';

  @override
  String get nav_tabShown => 'ظاهر';

  @override
  String get nav_tabHidden => 'مخفي';

  @override
  String get nav_resetTabs => 'إعادة الضبط الافتراضي';

  @override
  String get home_customizeSections => 'تخصيص الرئيسية';

  @override
  String get home_customizeSectionsSubtitle =>
      'أعد ترتيب أقسام الصفحة الرئيسية أو أخفِ ما لا تستخدمه.';

  @override
  String get homeSection_quickActions => 'إجراءات سريعة';

  @override
  String get homeSection_cashFlow => 'التدفق النقدي الشهري';

  @override
  String get homeSection_safeToSpend => 'المتاح للإنفاق';

  @override
  String get homeSection_cards => 'البطاقات';

  @override
  String get homeSection_presets => 'إضافات جاهزة';

  @override
  String get homeSection_recentTx => 'المعاملات الأخيرة';

  @override
  String get onboarding_chooseLanguage => 'اختر اللغة';

  @override
  String get error_required => 'هذا الحقل مطلوب';

  @override
  String recurring_subscriptions(Object count) {
    return 'الاشتراكات ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'الأقساط ($count)';
  }

  @override
  String get recurring_recurringType => 'نوع التكرار';

  @override
  String get recurring_subscription => 'اشتراك';

  @override
  String get recurring_installment => 'قسط';

  @override
  String get recurring_installmentsRequireEndDate =>
      'يجب أن تحتوي الأقساط على تاريخ دفع نهائي.';

  @override
  String get backup_importFromOtherApps => 'استيراد من تطبيقات أخرى';

  @override
  String get backup_importDescription =>
      'استيراد البيانات من التطبيقات المدعومة';

  @override
  String get backup_importFromGreenStash => 'استيراد من GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'النسخ الاحتياطي التلقائي';

  @override
  String get backup_dailyAutoBackup => 'النسخ الاحتياطي التلقائي اليومي';

  @override
  String backup_runsDailyAt(String time) {
    return 'يعمل يومياً الساعة $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'آخر نسخة احتياطية: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'الحفظ في: $path';
  }

  @override
  String get backup_changeTime => 'تغيير الوقت';

  @override
  String get backup_changeFolder => 'تغيير المجلد';

  @override
  String get budget_budgetsAndGoals => 'الميزانيات والأهداف';

  @override
  String get onboarding_restoreGreenStash => 'استعادة من GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'لم يتم العثور على الهدف';

  @override
  String get savings_savedSoFar => 'تم الحفظ حتى الآن';

  @override
  String get savings_target => 'هدف';

  @override
  String savings_targetDate(String date) {
    return 'التاريخ المستهدف: $date';
  }

  @override
  String get savings_contribute => 'ساهم';

  @override
  String get savings_withdraw => 'انسحاب';

  @override
  String get savings_noAccounts =>
      'لا توجد حسابات متاحة. الرجاء إضافة حساب أولا.';

  @override
  String get settings_budgetAlerts => 'تنبيهات الميزانية';

  @override
  String get settings_budgetAlertsSub =>
      'إعلام عند الوصول إلى الميزانية أو الهدف';

  @override
  String get settings_dailyReminder => 'التذكير اليومي';

  @override
  String get settings_dailyReminderSub => 'تذكير بتسجيل المعاملات يوميا';

  @override
  String get settings_reminderTime => 'وقت التذكير';

  @override
  String get settings_hapticFeedback => 'ردود الفعل اللمسية';

  @override
  String get settings_hapticFeedbackSub => 'اهتزاز عند التفاعلات';

  @override
  String get savings_saveGoal => 'حفظ الهدف';

  @override
  String get more_loans => 'القروض';

  @override
  String more_loansSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قروض نشطة',
      one: 'قرض نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'القروض';

  @override
  String get loans_addLoan => 'إضافة قرض';

  @override
  String get loans_editLoan => 'تعديل القرض';

  @override
  String get loans_loanName => 'اسم القرض';

  @override
  String get loans_amount => 'المبلغ';

  @override
  String get loans_startDate => 'تاريخ البدء';

  @override
  String get loans_endDate => 'تاريخ الانتهاء';

  @override
  String get loans_interestRateOptional => 'نسبة الفائدة (اختياري)';

  @override
  String get loans_interestModePercent => 'نسبة مئوية';

  @override
  String get loans_interestModeFixed => 'مبلغ ثابت';

  @override
  String get loans_interestFixedOptional => 'إجمالي مبلغ الفائدة (اختياري)';

  @override
  String get loans_interestTiming => 'توقيت الفائدة';

  @override
  String get loans_interestTimingAmortized => 'موزعة على الأقساط';

  @override
  String get loans_interestTimingUpfront => 'مقدماً (القسط الأول)';

  @override
  String get loans_interestTimingDeferred => 'مؤجلة (القسط الأخير)';

  @override
  String get loans_firstPayment => 'القسط الأول';

  @override
  String get loans_lastPayment => 'القسط الأخير';

  @override
  String get loans_account => 'الحساب المرتبط';

  @override
  String get loans_monthlyPayment => 'القسط الشهري';

  @override
  String get loans_totalPayable => 'إجمالي المستحق';

  @override
  String get loans_remaining => 'المتبقي';

  @override
  String get loans_paid => 'المدفوع';

  @override
  String get loans_logPayment => 'تسجيل دفعة';

  @override
  String get loans_paymentReminder => 'تذكير الدفع';

  @override
  String get loans_reminderDay => 'يوم التذكير';

  @override
  String get loans_notes => 'ملاحظات';

  @override
  String get loans_saveLoan => 'حفظ القرض';

  @override
  String get loans_deleteLoan => 'حذف القرض';

  @override
  String get loans_settled => 'تم تسديده';

  @override
  String loans_durationMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
      zero: 'لا أشهر',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'سجل الدفعات';

  @override
  String get loans_noPayments => 'لم يتم تسجيل أي دفعات بعد';

  @override
  String get loans_outstandingDebt => 'الديون المستحقة';

  @override
  String get loans_monthlyObligation => 'الالتزام الشهري';

  @override
  String get insights_loans => 'القروض';

  @override
  String get backup_loans => 'القروض';

  @override
  String get backup_loanPayments => 'دفعات القروض';

  @override
  String get more_yearlyAnalysis => 'التحليل السنوي';

  @override
  String get more_yearlyAnalysisSub => 'توقعات التدفق النقدي شهرياً';

  @override
  String get yearly_title => 'التحليل السنوي';

  @override
  String get yearly_recurringExp => 'المصروفات المتكررة';

  @override
  String get yearly_recurringInc => 'الدخل المتكرر';

  @override
  String get yearly_loans => 'أقساط القروض';

  @override
  String get yearly_borrowed => 'ديون مستحقة';

  @override
  String get yearly_lentDue => 'أموال مستردة';

  @override
  String get yearly_inflow => 'التدفقات الداخلة';

  @override
  String get yearly_outflow => 'التدفقات الخارجة';

  @override
  String get yearly_netFlow => 'صافي التدفق';

  @override
  String get yearly_totalInflow => 'إجمالي الداخل';

  @override
  String get yearly_totalOutflow => 'إجمالي الخارج';

  @override
  String get yearly_netCashFlow => 'صافي التدفق النقدي';

  @override
  String get yearly_noData => 'لا يوجد نشاط متوقع حتى الآن';

  @override
  String get yearly_noDataSub =>
      'أضف مدفوعات متكررة أو قروض أو أموالاً مسبقة بتاريخ استحقاق لرؤية التوقعات';

  @override
  String get budget_addBudget => 'إضافة ميزانية';

  @override
  String get budget_addGoal => 'إضافة هدف إدّخار';

  @override
  String get add_transaction_possibleDuplicate => 'معاملة مكررة محتملة';

  @override
  String get add_transaction_goBack => 'رجوع';

  @override
  String get add_transaction_saveAnyway => 'حفظ على أي حال';

  @override
  String get loans_confirmDeleteLoan =>
      'هل أنت متأكد من حذف هذا القرض وجميع دفعاته؟';

  @override
  String get loans_deletePayment => 'حذف الدفعة';

  @override
  String get loans_confirmDeletePayment =>
      'هل أنت متأكد من حذف سجل هذه الدفعة؟';

  @override
  String get split_transactions_title => 'تقسيم الفئات';

  @override
  String get split_transactions_badge => 'مقسمة';

  @override
  String get split_transactions_addSplit => 'إضافة تقسيم';

  @override
  String get split_transactions_removeSplit => 'حذف التقسيم';

  @override
  String get split_transactions_allocated => 'المخصص';

  @override
  String get split_transactions_remaining => 'المتبقي';

  @override
  String get split_transactions_fillRemaining => 'تعبئة المتبقي';

  @override
  String get split_transactions_breakdown => 'تفاصيل التقسيم';

  @override
  String get split_transactions_mismatchError =>
      'يجب أن يتطابق مجموع المبالغ المقسمة مع المبلغ الإجمالي.';

  @override
  String get netWorth_title => 'صافي الثروة';

  @override
  String get netWorth_subtitle =>
      'تتبع إجمالي الأصول والالتزامات والثروة عبر الوقت';

  @override
  String get netWorth_current => 'صافي الثروة الحالي';

  @override
  String get netWorth_trend => 'مخطط صافي الثروة';

  @override
  String get netWorth_totalAssets => 'إجمالي الأصول';

  @override
  String get netWorth_totalLiabilities => 'إجمالي الالتزامات';

  @override
  String get netWorth_liquidCash => 'النقد والحسابات البنكية';

  @override
  String get netWorth_goldValuation => 'الذهب الفعلي';

  @override
  String get netWorth_fixedAssets => 'الممتلكات والاستثمارات';

  @override
  String get netWorth_moneyLent => 'أموال مُقرضة (مستحقات)';

  @override
  String get netWorth_creditDebt => 'بطاقات الائتمان والسحب على المكشوف';

  @override
  String get netWorth_loanDebt => 'قروض مستحقة الدفع';

  @override
  String get netWorth_moneyBorrowed => 'أموال مقترضة (ديون)';

  @override
  String get netWorth_assetBreakdown => 'تفصيل الأصول';

  @override
  String get netWorth_liabilityBreakdown => 'تفصيل الالتزامات';

  @override
  String get netWorth_noHistory =>
      'سيتم بناء سجل صافي الثروة تلقائيًا بمرور الوقت مع تسجيل اللقطات اليومية.';

  @override
  String get netWorth_debtRatio => 'نسبة الديون';

  @override
  String get netWorth_quickActions => 'إجراءات سريعة';

  @override
  String get netWorth_history => 'سجل اللقطات';

  @override
  String get creditCard_utilization => 'نسبة استخدام الائتمان';

  @override
  String get creditCard_availableCredit => 'المتاح من الحد';

  @override
  String get creditCard_limit => 'الحد الائتماني';

  @override
  String get creditCard_statementBalance => 'رصيد كشف الحساب';

  @override
  String get creditCard_stillToBeBilled => 'المتبقي بالأقساط';

  @override
  String get creditCard_stillToBeBilledShort => 'المتبقي بالأقساط';

  @override
  String get creditCard_availableAfterInstalments => 'المتاح';

  @override
  String get creditCard_nothingDueNow => 'لا يوجد مستحق الآن';

  @override
  String creditCard_nextDueOn(Object amount, Object date) {
    return 'التالي $amount في $date';
  }

  @override
  String get creditCard_unbilledBalance => 'غير مفوتر';

  @override
  String get creditCard_payBill => 'سداد فاتورة البطاقة';

  @override
  String get creditCard_allCaughtUp =>
      'تم السداد بالكامل! لا توجد مبالغ مستحقة';

  @override
  String get creditCard_payBillTitle => 'سداد فاتورة بطاقة الائتمان';

  @override
  String get creditCard_payFromAccount => 'السداد من حساب';

  @override
  String get creditCard_paymentAmount => 'مبلغ السداد';

  @override
  String get creditCard_fullStatement => 'رصيد كشف الحساب';

  @override
  String get creditCard_fullBalance => 'إجمالي الرصيد';

  @override
  String get creditCard_minPayment => 'الحد الأدنى للدفع';

  @override
  String get creditCard_customAmount => 'مبلغ مخصص';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'تم دفع $amount لـ $cardName';
  }

  @override
  String get creditCard_insufficientFunds => 'المبلغ يتجاوز الرصيد المتاح';

  @override
  String get creditCard_invalidAmount => 'يرجى إدخال مبلغ سداد صحيح';

  @override
  String get onboarding_skipForNow => 'التخطي الآن';

  @override
  String get onboarding_addCard => 'إضافة بطاقة';

  @override
  String get onboarding_skipCardDesc =>
      'يمكنك تخطي هذا إذا كنت لا ترغب في إضافة بطاقة الآن.';

  @override
  String get onboarding_cardNameLabel => 'اسم البطاقة (مثال: فيزا بلاتينيوم)';

  @override
  String get onboarding_debitCard => 'بطاقة خصم مباشر';

  @override
  String get onboarding_creditLimit => 'الحد الائتماني';

  @override
  String get onboarding_amountUsed => 'المبلغ المستخدم';

  @override
  String get accounts_cardHolderOptional => 'اسم حامل البطاقة (اختياري)';

  @override
  String accounts_last4Digits(String digits) {
    return 'آخر $digits';
  }

  @override
  String get accounts_expiryDate => 'تاريخ الانتهاء (شهر/سنة)';

  @override
  String get accounts_creditLimitOptional => 'الحد الائتماني';

  @override
  String get accounts_minPaymentOptional => 'الحد الأدنى للدفع';

  @override
  String get accounts_statementDayOptional => 'يوم كشف الحساب';

  @override
  String accounts_statementDayExample(String day) {
    return 'مثال: $day';
  }

  @override
  String get accounts_dueDayOptional => 'يوم الاستحقاق';

  @override
  String accounts_dueDayExample(String day) {
    return 'مثال: $day';
  }

  @override
  String get accounts_linkedAccountOptional => 'الحساب البنكي المرتبط';

  @override
  String get accounts_excludeCardBalance =>
      'استبعاد رصيد البطاقة من رصيد الحساب';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'لن تتم إضافة رصيد هذه البطاقة إلى حسابها البنكي المرتبط.';

  @override
  String get accounts_cardHolderHeader => 'حامل البطاقة';

  @override
  String get accounts_expHeader => 'الانتهاء';

  @override
  String get accounts_notifyOnDueDate => 'سيتم إشعارك في تاريخ الاستحقاق';

  @override
  String get accounts_notifyWhenDue => 'تلقي إشعار عند استحقاق الدفع';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'تلقي تنبيه مسبق قبل يومين من تاريخ الاستحقاق';

  @override
  String get accounts_targetSaved => 'المستهدف / المدخر';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $countText',
      one: 'تم تحديد $countText',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'تغيير الفئة';

  @override
  String get transactions_deleteSelected => 'حذف المحدد';

  @override
  String get transactions_advancedFilters => 'تصفية متقدمة';

  @override
  String get transactions_clearAll => 'مسح الكل';

  @override
  String get transactions_amountRange => 'نطاق المبلغ';

  @override
  String get transactions_minAmount => 'الحد الأدنى';

  @override
  String get transactions_maxAmount => 'الحد الأقصى';

  @override
  String get transactions_applyFilters => 'تطبيق التصفية';

  @override
  String get presets_new => 'جديد';

  @override
  String get presets_presetName => 'اسم النموذج (مثال: قهوة الصبح)';

  @override
  String get presets_defaultAmount => 'المبلغ الافتراضي';

  @override
  String get savings_goalName => 'اسم الهدف';

  @override
  String get savings_goalNameHint => 'مثال: سيارة جديدة، إجازة';

  @override
  String get savings_targetAmount => 'المبلغ المستهدف';

  @override
  String get savings_targetDateOptional => 'تاريخ الهدف (اختياري)';

  @override
  String get savings_selectDate => 'اختر التاريخ';

  @override
  String get savings_amountRequired => 'المبلغ مطلوب';

  @override
  String get savings_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get loans_skipInstallment => 'تخطي قسط القرض القادم؟';

  @override
  String get recurring_confirmDelete =>
      'هل أنت متأكد من حذف هذه المعاملة المتكررة؟';

  @override
  String get export_formatExcelOption => 'إكسل (.xlsx)';

  @override
  String get export_formatPdfOption => 'تقرير PDF';

  @override
  String get export_pdfNoTransactions =>
      'لا توجد معاملات مسجلة ضمن هذا النطاق الزمني.';

  @override
  String get savings_saved => 'المدخر';

  @override
  String get export_pdfDate => 'التاريخ';

  @override
  String get export_pdfDescription => 'الوصف';

  @override
  String get accounts_noCardsYet => 'لا توجد بطاقات';

  @override
  String get accounts_tapToAddCard => 'اضغط على + لإضافة بطاقتك الأولى';

  @override
  String get savings_noGoalsYet => 'لا توجد أهداف ادخار';

  @override
  String get savings_tapToAddGoal => 'اضغط على + لإنشاء هدف جديد';

  @override
  String get netWorth_recordSnapshot => 'تسجيل لقطة';

  @override
  String get netWorth_snapshotRecorded => 'تم تسجيل اللقطة';

  @override
  String get savings_noContributionsYet => 'لا توجد مساهمات حتى الآن';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'إغلاق دورة الفوترة الحالية للكشف';

  @override
  String get creditCard_clearsTotalDebt =>
      'سداد إجمالي مديونية البطاقة بالكامل';

  @override
  String get creditCard_requiredMinPayment => 'الحد الأدنى المطلوب للسداد';

  @override
  String get creditCard_specifyCustomAmount => 'تحديد مبلغ سداد مخصص';

  @override
  String common_itemDeleted(String name) {
    return 'تم حذف \"$name\"';
  }

  @override
  String get common_accountDeleted => 'تم حذف الحساب';

  @override
  String get common_cardDeleted => 'تم حذف البطاقة';

  @override
  String get common_transactionDeleted => 'تم حذف المعاملة';

  @override
  String get common_recordDeleted => 'تم حذف السجل';

  @override
  String get common_paymentDeleted => 'تم حذف الدفعة';

  @override
  String get loans_skippedInstallment => 'تم تخطي قسط القرض';

  @override
  String loans_loggedPayment(String amount) {
    return 'تم تسجيل دفعة بقيمة $amount';
  }

  @override
  String get loans_notificationsPermissionRequired => 'إذن الإشعارات مطلوب';

  @override
  String get creditCard_selectFundingAccount => 'يرجى تحديد حساب التمويل';

  @override
  String get presets_presetUpdated => 'تم تحديث النموذج';

  @override
  String get presets_presetAdded => 'تمت إضافة النموذج';

  @override
  String get presets_presetDeleted => 'تم حذف النموذج';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حذف $countText عنصر',
      many: 'تم حذف $countText عنصراً',
      few: 'تم حذف $countText عناصر',
      two: 'تم حذف عنصرين',
      one: 'تم حذف عنصر واحد',
      zero: 'لم يتم حذف عناصر',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'يلزم فئتان على الأقل لتقسيم المعاملة.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'يجب أن يحتوي كل بند مقسم على فئة ومبلغ أكبر من $zero.';
  }

  @override
  String get presets_addQuickPresets => 'إضافة نماذج سريعة بضغطة واحدة';

  @override
  String get presets_quickPresetsDesc =>
      'سجّل قهوتك أو مواصلاتك أو وجباتك المتكررة بضغطة واحدة';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'تم تسجيل $title ($amount)';
  }

  @override
  String get presets_createPreset => 'إنشاء نموذج';

  @override
  String get presets_editQuickPreset => 'تعديل النموذج';

  @override
  String get presets_newQuickPreset => 'نموذج جديد';

  @override
  String get savings_addContribution => 'إضافة مساهمة';

  @override
  String get savings_withdrawFromGoal => 'سحب من الهدف';

  @override
  String get savings_contribution => 'مساهمة';

  @override
  String get savings_withdrawal => 'سحب';

  @override
  String get savings_unknownAccount => 'حساب غير معروف';

  @override
  String get savings_fromAccount => 'من حساب';

  @override
  String get savings_toAccount => 'إلى حساب';

  @override
  String get presets_quickLog => 'النماذج الجاهزة';

  @override
  String accounts_dueOnDay(String day) {
    return 'الاستحقاق يوم $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'لا يمكن حذف الحساب';

  @override
  String get common_ok => 'موافق';

  @override
  String get payment_noTransactionTitle => 'من غير حركة';

  @override
  String get payment_noTransactionBody =>
      'الدين أو القرض أو الخطة بس هما اللي بيتحدّثوا. مفيش حركة بتتعمل ومفيش رصيد حساب بيتغيّر. استخدمها لما الفلوس تتحرك برّه التطبيق أو تكون محسوبة قبل كده.';

  @override
  String get certificates_title => 'الودائع لأجل والشهادات';

  @override
  String get certificates_addCertificate => 'إضافة شهادة';

  @override
  String get certificates_editCertificate => 'تعديل الشهادة';

  @override
  String get certificates_noCertificates => 'لا توجد شهادات حتى الآن';

  @override
  String get certificates_noCertificatesDesc =>
      'تتبع الشهادات والودائع ذات العائد المرتفع والأرباح التلقائية.';

  @override
  String get certificates_details => 'التفاصيل';

  @override
  String get certificates_perAnnum => 'سنوياً';

  @override
  String get certificates_active => 'نشطة';

  @override
  String get certificates_matured => 'مستحقة';

  @override
  String get certificates_amount => 'المبلغ الأصلي';

  @override
  String get certificates_collectionType => 'دورية صرف الفائدة';

  @override
  String get certificates_collectedSoFar => 'المحصل حتى الآن';

  @override
  String get certificates_expectedTotal => 'إجمالي العائد المتوقع';

  @override
  String get certificates_startDate => 'تاريخ البدء';

  @override
  String get certificates_endDate => 'تاريخ الاستحقاق';

  @override
  String get certificates_redeem => 'استرداد الشهادة';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'هل أنت متأكد من استرداد \"$name\"؟ سيتم استرجاع أصل المبلغ بقيمة $amount إلى حسابك البنكي.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'تم استرداد الشهادة وإرجاع أصل المبلغ بنجاح.';

  @override
  String get certificates_name => 'اسم الشهادة';

  @override
  String get certificates_interestRate => 'معدل الفائدة السنوي (%)';

  @override
  String get certificates_linkedBankAccount => 'الحساب البنكي المرتبط';

  @override
  String get certificates_periodicYield => 'عائد الفائدة الدوري';

  @override
  String get certificates_paymentReminder => 'إشعار تذكير بالأرباح';

  @override
  String get certificates_reminderTime => 'وقت التذكير';

  @override
  String get certificates_reminder2DaysBefore => 'تذكير قبلها بيومين';

  @override
  String get certificates_deleteCertificate => 'حذف الشهادة';

  @override
  String get certificates_confirmDeleteCertificate =>
      'هل أنت متأكد من حذف هذه الشهادة؟ سيتم حذف جميع معاملات الإيداع والأرباح المرتبطة بها واسترجاع المبلغ إلى حسابك.';

  @override
  String get certificates_deleted => 'تم حذف الشهادة';

  @override
  String get onboarding_stayOnTopOfFinances => 'ابقَ مطلعاً على أموالك';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'فعّل التنبيهات حتى لا يفوتك أي موعد سداد أو فاتورة أو تجاوز للميزانية.';

  @override
  String get onboarding_featureBillTitle =>
      'تذكيرات الفواتير وتواريخ الاستحقاق';

  @override
  String get onboarding_featureBillDesc =>
      'احصل على تنبيهات قبل تواريخ كشوفات بطاقات الائتمان وأقساط القروض.';

  @override
  String get onboarding_featureBudgetTitle => 'تنبيهات تتبع الميزانية';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'تلقَّ تنبيهات عند الوصول إلى $low٪ أو $high٪ من حد الإنفاق للفئة.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'الاشتراكات المتكررة';

  @override
  String get onboarding_featureRecurringDesc =>
      'ابقَ على علم قبل تجديد الفواتير والاشتراكات المتكررة تلقائياً.';

  @override
  String get onboarding_allowNotifications => 'السماح بالإشعارات';

  @override
  String get onboarding_maybeLater => 'ربما لاحقاً';

  @override
  String get categories_subcategories => 'الفئات الفرعية';

  @override
  String get categories_addSubcategory => 'إضافة فئة فرعية';

  @override
  String get categories_parentCategory => 'الفئة الرئيسية';

  @override
  String get categories_noneRoot => 'بدون (فئة رئيسية)';

  @override
  String get categories_loadDefaults => 'تحميل الفئات الفرعية الافتراضية';

  @override
  String categories_defaultsLoaded(String count) {
    return 'تم تحميل $count فئة فرعية افتراضية';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'الفئات الفرعية الافتراضية محملة بالفعل';

  @override
  String get statistics_byCategory => 'حسب الفئة';

  @override
  String get statistics_bySubcategory => 'حسب الفئة الفرعية';

  @override
  String get backup_importFromTrackWallet => 'الاستيراد من TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return 'تم استيراد $count معاملة بنجاح!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'الاستيراد من TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'تحويل بين الحسابات - فئة مغلقة تُطبّق تلقائيًا على كل تحويل';

  @override
  String get loans_noLoans => 'لا توجد قروض مسجلة بعد';

  @override
  String get loans_noLoansSub =>
      'اضغط على + لتتبع القروض العقارية أو الشخصية أو الأقساط';

  @override
  String get certificates_noCertificatesSub =>
      'اضغط على + لتتبع الشهادات البنكية والودائع الثابتة';

  @override
  String get common_undo => 'تراجع';

  @override
  String get common_close => 'إغلاق';

  @override
  String get common_required => 'مطلوب';

  @override
  String get common_invalid => 'غير صالح';

  @override
  String get common_none => 'لا شيء';

  @override
  String get common_on => 'مفعّل';

  @override
  String get upcoming_sectionTitle => 'قادم';

  @override
  String get chip_split => 'مقسم';

  @override
  String coming_moreCount(String count) {
    return '$count أخرى';
  }

  @override
  String get coming_soonTitle => 'قريب';

  @override
  String coming_soonLine(String count) {
    return '$count قريب';
  }

  @override
  String get coming_title => 'قادم';

  @override
  String coming_line(String count) {
    return '$count قادم';
  }

  @override
  String get upcoming_pay => 'ادفع';

  @override
  String get upcoming_edit => 'تعديل';

  @override
  String get upcoming_deposit => 'استلم';

  @override
  String get acct_groupCash => 'كاش';

  @override
  String get acct_groupBanks => 'بنوك';

  @override
  String get acct_groupSavings => 'مدخرات';

  @override
  String get acct_groupWallets => 'محافظ';

  @override
  String get acct_groupCards => 'كروت';

  @override
  String get acct_groupPaylater => 'تقسيط';

  @override
  String get acct_groupGold => 'ذهب';

  @override
  String bill_peopleCount(Object count) {
    return '$count أشخاص';
  }

  @override
  String common_enabledAt(String time) {
    return 'مفعل ($time)';
  }

  @override
  String get common_disabled => 'معطل';

  @override
  String get freq_daily => 'يومي';

  @override
  String get freq_yearly => 'سنوي';

  @override
  String recurring_transfers(Object count) {
    return 'التحويلات ($count)';
  }

  @override
  String get recurring_transfer => 'تحويل';

  @override
  String get recurring_transferCaps => 'تحويل';

  @override
  String get recurring_noRecurringTransfers => 'لا توجد تحويلات متكررة';

  @override
  String recurring_subtitleCount(String count) {
    return '$count اشتراكات ودفعات متكررة';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / أسبوع';
  }

  @override
  String get recurring_perMonth => '/ شهر';

  @override
  String get recurring_fromAccount => 'من حساب';

  @override
  String get recurring_toAccount => 'إلى حساب';

  @override
  String recurring_targetAmount(String currency) {
    return 'المبلغ المستلم ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'الدفع التلقائي في';

  @override
  String get recurring_autoPayOnDueDate => 'دفع تلقائي في تاريخ الاستحقاق';

  @override
  String get recurring_autoPayEnabledSub =>
      'يتم التسجيل تلقائياً في تاريخ الاستحقاق';

  @override
  String get recurring_autoPayDisabledSub =>
      'سجل هذه الدفعة تلقائياً عند الاستحقاق';

  @override
  String get recurring_autoPayTime => 'وقت الدفع التلقائي';

  @override
  String get recurring_reminderEnabledSub => 'سيتم إشعارك في تاريخ الاستحقاق';

  @override
  String get recurring_reminderDisabledSub =>
      'احصل على إشعار عند استحقاق الدفعة';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'تذكير إضافي قبل يومين في نفس الوقت';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'احصل أيضاً على إشعار قبل يومين من الاستحقاق';

  @override
  String get recurring_addRecurringBtn => 'إضافة متكرر';

  @override
  String get recurring_paymentDetails => 'تفاصيل الدفعة';

  @override
  String get recurring_linkedAccount => 'الحساب المرتبط';

  @override
  String get recurring_deletedAccount => 'حساب محذوف';

  @override
  String get recurring_frequency => 'التكرار';

  @override
  String get recurring_type => 'النوع';

  @override
  String get recurring_startDate => 'تاريخ البدء';

  @override
  String get recurring_nextDueDate => 'الاستحقاق القادم';

  @override
  String get recurring_autoPay => 'الدفع التلقائي';

  @override
  String get recurring_reminder => 'التذكير';

  @override
  String get recurring_endDate => 'تاريخ الانتهاء';

  @override
  String get recurring_totalValue => 'القيمة الإجمالية';

  @override
  String get recurring_notes => 'ملاحظات';

  @override
  String get recurring_amountVaries => 'متغيّر';

  @override
  String get recurring_upcomingPayments => 'الدفعات القادمة';

  @override
  String recurring_remainingCount(String count) {
    return 'متبقي $count';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'تم إكمال جميع الأقساط';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num من $total';
  }

  @override
  String get recurring_paymentPaid => 'تم الدفع';

  @override
  String get recurring_paymentSkipped => 'تم التخطي';

  @override
  String get presets_transfer => 'تحويل';

  @override
  String get presets_selectDifferentAccounts =>
      'يرجى اختيار حسابين مختلفين للمصدر والوجهة.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'المبلغ المستلم بـ $currency (اختياري)';
  }

  @override
  String get transactions_transfers => 'التحويلات';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $countText عناصر',
      one: 'تم تحديد عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get transactions_dateRangeAny => 'أي فترة';

  @override
  String get transactions_dateRange => 'الفترة';

  @override
  String get transactions_dateRangeClear => 'مسح الفترة';

  @override
  String transactions_entriesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سجلات',
      one: 'سجل واحد',
    );
    return '$_temp0';
  }

  @override
  String transactions_dayEntries(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سجل',
      many: '$countText سجلاً',
      few: '$countText سجلات',
      two: 'سجلين',
      one: 'سجل واحد',
      zero: 'مفيش سجلات',
    );
    return '$_temp0';
  }

  @override
  String get transactions_splitBadge => 'مقسّم';

  @override
  String transactions_splitParts(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText جزء',
      many: '$countText جزءاً',
      few: '$countText أجزاء',
      two: 'جزءين',
      one: 'جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String get transactions_repeatsBadge => 'متكرر';

  @override
  String transactions_feeTag(String amount) {
    return 'رسوم $amount';
  }

  @override
  String transactions_transferRoute(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get transactions_loanReceived => 'قرض استلمته';

  @override
  String get transactions_certificateTag => 'شهادة';

  @override
  String get transactions_debtsSection => 'ديون وسلف';

  @override
  String get transactions_moreFilters => 'فلاتر تانية';

  @override
  String get transactions_instalmentsFilter => 'الأقساط';

  @override
  String get transactions_clearSelection => 'مسح التحديد';

  @override
  String get transactions_transferTitle => 'عملية تحويل';

  @override
  String get transactions_transferBody =>
      'هذه المعاملة جزء من تحويل بين الحسابات. لا يمكن تعديل أحد الطرفين منفرداً للحفاظ على دقة الأرصدة. هل تريد حذف هذا التحويل؟';

  @override
  String get transactions_deleteTransfer => 'حذف التحويل';

  @override
  String get transactions_transferDeleted => 'تم حذف التحويل';

  @override
  String get transactions_certTitle => 'معاملة شهادة ادخار';

  @override
  String get transactions_certBody =>
      'هذه المعاملة مرتبطة بشهادة ادخار أو وديعة. لإبقاء السجلات متزامنة، قم بإدارتها من شاشة الشهادات.';

  @override
  String get transactions_viewCertificate => 'عرض الشهادة';

  @override
  String get transactions_openCertificates => 'فتح الشهادات';

  @override
  String get transactions_loanFallback => 'قرض';

  @override
  String get transactions_loanPayment => 'قسط قرض';

  @override
  String get transactions_goalContribution => 'إيداع في هدف';

  @override
  String get transactions_goalWithdrawal => 'سحب من هدف';

  @override
  String get calendar_repayment => 'سداد';

  @override
  String get calendar_transfersDue => 'التحويلات المتكررة المستحقة';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText حسابات',
      one: 'حساب واحد',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'الحسابات';

  @override
  String get accounts_tabCards => 'البطاقات';

  @override
  String get accounts_addCardBtn => 'إضافة بطاقة';

  @override
  String get accounts_addNewCardBtn => 'إضافة بطاقة جديدة';

  @override
  String get accounts_editCard => 'تعديل البطاقة';

  @override
  String get accounts_cardNameHint => 'اسم البطاقة (مثال: فيزا بلاتينيوم)';

  @override
  String get accounts_debitCard => 'بطاقة خصم مباشر';

  @override
  String get accounts_prepaidCard => 'بطاقة مسبقة الدفع';

  @override
  String get accounts_pinToWidget => 'تثبيت في الأداة';

  @override
  String get accounts_unpinFromWidget => 'إلغاء التثبيت';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'لا يمكنك تثبيت أكثر من $count حسابات';
  }

  @override
  String get accounts_selectLinkedBank =>
      'يرجى اختيار الحساب البنكي المرتبط لبطاقة الخصم هذه.';

  @override
  String get accounts_debitSharesBalance =>
      'بطاقات الخصم تشارك الرصيد مع الحساب البنكي المرتبط بها.';

  @override
  String get accounts_linkedBankRequired => 'الحساب البنكي المرتبط (مطلوب)';

  @override
  String get accounts_amountCurrentlyOwed => 'المبلغ المستحق حالياً';

  @override
  String get accounts_initialAmountOwed => 'المبلغ المستحق المبدئي';

  @override
  String get accounts_cardDebtHint => 'يُحفظ كدين على هذه البطاقة';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'تغلق الدورة القادمة حول يوم $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'السعر الفوري ($karat عيار/جم)';
  }

  @override
  String get accounts_weightTimesPurity => 'الوزن × العيار';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'يحتوي الحساب على $count مدفوعات متكررة نشطة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'يحتوي الحساب على $count قروض نشطة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'يحتوي الحساب على $count شهادات نشطة. يرجى استردادها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'يحتوي الحساب على $count سجلات ديون غير مسواة. يرجى تسويتها أولاً.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'الحساب مرتبط بـ $count مساهمات ادخار. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'الحساب مستخدم في $count قوالب سريعة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'الحساب مرتبط بـ $count بطاقات. يرجى إلغاء ربطها أو حذفها أولاً.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'يرجى اختيار حساب أو بطاقة.';

  @override
  String get add_transaction_balanced => 'متوازن';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'توجد $countText معاملات مشابهة بالفعل:',
      one: 'توجد معاملة مشابهة بالفعل:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets ميزانيات · $goals أهداف';
  }

  @override
  String get budget_savingsGoalsCaps => 'أهداف الادخار';

  @override
  String budget_percentSaved(String percent) {
    return 'تم ادخار $percent';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'من هدف $amount';
  }

  @override
  String get budget_goalsTab => 'الأهداف';

  @override
  String get budget_completed => 'مكتمل';

  @override
  String get savings_newGoal => 'هدف ادخار جديد';

  @override
  String get savings_editGoal => 'تعديل هدف الادخار';

  @override
  String get certificates_activePrincipal => 'رأس المال النشط';

  @override
  String get certificates_activeCount => 'الشهادات النشطة';

  @override
  String certificates_linkedBank(String name) {
    return 'مرتبط بـ: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'العائد: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'تاريخ الاستحقاق: $date';
  }

  @override
  String get certificates_settledCaps => 'مسواة';

  @override
  String get certificates_activeCaps => 'نشطة';

  @override
  String get certificates_annualRate => 'العائد السنوي';

  @override
  String get certificates_periodicYieldLabel => 'العائد الدوري';

  @override
  String get certificates_maturedAndSettled => 'تم استحقاق الشهادة وتسويتها';

  @override
  String get certificates_payoutOverride => 'العائد (تعديل يدوي)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'اليوم ($from-$to)';
  }

  @override
  String get certificates_noBankAccounts =>
      'لا توجد حسابات بنكية متاحة. يرجى إنشاء حساب بنكي لاستلام العوائد.';

  @override
  String get certificates_selectLinkedBank => 'يرجى اختيار حساب بنكي مرتبط.';

  @override
  String get creditCard_noFundingAccounts =>
      'لا توجد حسابات بنكية أو نقدية متاحة للسداد.';

  @override
  String get creditCard_processing => 'جاري المعالجة...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'سداد $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth => 'مدفوعات القروض في الفترة';

  @override
  String get insights_spendingForecast => 'توقعات الإنفاق';

  @override
  String get insights_forecastPrefix => 'بهذا المعدل، ستنفق ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' بحلول نهاية $month — متبقي $days يوم.';
  }

  @override
  String insights_periodVsPrevious(String current, String previous) {
    return '$current مقابل $previous';
  }

  @override
  String insights_forecastSuffixPeriod(String days) {
    return ' بحلول نهاية هذه الفترة — متبقي $days يوم.';
  }

  @override
  String get insights_forecastDisclaimer =>
      'التوقع مبني على الإنفاق الحالي، ولا يشمل الفواتير المتكررة القادمة.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'بناءً على أول $days أيام — تتحسن الدقة مع تقدم الفترة.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'المتوقع: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent من الميزانية)';
  }

  @override
  String get insights_outstanding => 'المتبقي';

  @override
  String get insights_monthlyObligation => 'الالتزام الشهري';

  @override
  String get loans_principal => 'أصل القرض';

  @override
  String get loans_interestRate => 'معدل الفائدة';

  @override
  String get loans_duration => 'المدة';

  @override
  String get loans_transferTo => 'تحويل مبلغ القرض إلى';

  @override
  String get loans_payFrom => 'دفع الأقساط من';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'الاستحقاق: يوم $day الساعة $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count نشط';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count أدوات مالية وتفضيلات';
  }

  @override
  String get more_totalWealthCaps => 'إجمالي الثروة';

  @override
  String get more_liveNetWorthSub => 'صافي الثروة المباشر عبر جميع الأصول';

  @override
  String more_assetsAmount(String amount) {
    return 'الأصول: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'الالتزامات: $amount';
  }

  @override
  String get netWorth_debtFree => 'خالٍ من الديون';

  @override
  String get netWorth_showLess => 'عرض أقل';

  @override
  String netWorth_showAll(String count) {
    return 'عرض الكل ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'لا توجد التزامات مسجلة! إجمالي الديون $zero.';
  }

  @override
  String get netWorth_lentDebts => 'الديون';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'الأصول: $assets · الحسابات: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'الاسم مطلوب';

  @override
  String get onboarding_popularCurrencies => 'العملات الشائعة';

  @override
  String get onboarding_debitCardNextStep =>
      'يمكنك إضافة بطاقة خصم مباشر لهذا الحساب في الخطوة التالية';

  @override
  String get onboarding_addDebitCardTitle => 'إضافة بطاقة خصم مباشر';

  @override
  String get onboarding_addDebitCardDesc =>
      'اربط بطاقة خصم مباشر بحسابك البنكي الجديد لتتبع المصروفات بسهولة.';

  @override
  String get onboarding_cardName => 'اسم البطاقة';

  @override
  String get onboarding_cardholderName => 'اسم حامل البطاقة';

  @override
  String onboarding_last4Digits(String digits) {
    return 'آخر $digits أرقام';
  }

  @override
  String get onboarding_cardColor => 'لون البطاقة';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'من أصل $total يوم بدون إنفاق';
  }

  @override
  String get wrapped_savingsRateLabel => 'معدل الادخار';

  @override
  String get wrapped_topCategoryLabel => 'أعلى فئة';

  @override
  String get wrapped_zeroSpendDaysLabel => 'أيام بلا إنفاق';

  @override
  String get wrapped_footerTag => '★ إدارة مالية خاصة ودون اتصال ★';

  @override
  String get yearly_tapToExpand => 'اضغط للتوسيع';

  @override
  String get yearly_noDataBadge => 'لا توجد بيانات';

  @override
  String get export_formatHeader => 'صيغة التصدير';

  @override
  String export_pdfPeriod(String range) {
    return 'الفترة: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'العملة: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'تاريخ الإنشاء: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'صفحة $page من $total';
  }

  @override
  String get export_pdfTotalAssets => 'إجمالي الأصول';

  @override
  String get export_pdfTotalLiabilities => 'إجمالي الالتزامات';

  @override
  String get export_pdfCurrentNetWorth => 'صافي الثروة الحالي';

  @override
  String get export_pdfCategory => 'الفئة';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% من إجمالي المصروفات';

  @override
  String get backup_encryptedTitle => 'نسخة احتياطية مشفرة';

  @override
  String get backup_encryptedPrompt =>
      'أدخل كلمة المرور المستخدمة لتشفير ملف النسخة الاحتياطية:';

  @override
  String get backup_password => 'كلمة المرور';

  @override
  String get backup_confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get backup_decryptContinue => 'فك التشفير والمتابعة';

  @override
  String get backup_chooseRestoreMode => 'اختر وضع الاستعادة';

  @override
  String get backup_chooseRestoreModeDesc =>
      'اختر ما إذا كنت تريد استعادة النسخة الاحتياطية بالكامل أو بيانات مالية محددة فقط.';

  @override
  String get backup_selectiveRestore => 'استعادة انتقائية';

  @override
  String get backup_selectiveRestoreDesc =>
      'اختر عناصر محددة دون مسح بياناتك أو إعداداتك الأخرى.';

  @override
  String get backup_fullRestore => 'استعادة كاملة';

  @override
  String get backup_fullRestoreDesc =>
      'يستبدل جميع جداول قاعدة البيانات والإعدادات الحالية بالكامل.';

  @override
  String get backup_selectiveBackup => 'نسخ احتياطي انتقائي';

  @override
  String get backup_selectiveBackupBtn => 'نسخ احتياطي انتقائي...';

  @override
  String get backup_selectiveBackupDesc =>
      'اختر البيانات المالية التي تريد تصديرها إلى ملف JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'تمت استعادة البيانات المحددة بنجاح!';

  @override
  String get backup_savingsGoals => 'أهداف الادخار';

  @override
  String get backup_savingsContributions => 'مساهمات الادخار';

  @override
  String get backup_encryptionDisabled => 'تم تعطيل تشفير النسخ الاحتياطي';

  @override
  String get backup_encryptionEnabled => 'تم تفعيل تشفير النسخ الاحتياطي';

  @override
  String backup_encryptionFailed(String error) {
    return 'فشل تفعيل التشفير: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'تشفير النسخ التلقائي';

  @override
  String get backup_encryptAutoDesc =>
      'احمِ نسخك الاحتياطية التلقائية بتشفير AES-GCM-256. إذا نسيت كلمة المرور، لا يمكن استعادة النسخ.';

  @override
  String get backup_passwordEmpty => 'لا يمكن أن تكون كلمة المرور فارغة';

  @override
  String get backup_passwordsMismatch => 'كلمات المرور غير متطابقة';

  @override
  String get backup_setPassword => 'تعيين كلمة المرور';

  @override
  String backup_autoCreated(String file) {
    return 'تم إنشاء نسخة تلقائية: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'فشل النسخ التلقائي: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'ليلياً حوالي $time صباحاً إلى المجلد المختار';
  }

  @override
  String get backup_noFolderSelected => 'لم يتم اختيار مجلد';

  @override
  String get backup_keepCopies => 'الاحتفاظ بنسخ:';

  @override
  String get backup_encryptAes => 'تشفير النسخة (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'فشل: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'آخر نسخة: $date ($kb ك.ب)';
  }

  @override
  String get backup_backingUp => 'جاري النسخ...';

  @override
  String get backup_backUpNow => 'نسخ احتياطي الآن';

  @override
  String backup_androidIdleNote(String time) {
    return 'يعمل حوالي $time صباحاً. قد يؤخره النظام أثناء خمول الهاتف.';
  }

  @override
  String get backup_selectAll => 'تحديد الكل';

  @override
  String get backup_deselectAll => 'إلغاء تحديد الكل';

  @override
  String get backup_selectiveSaved => 'تم حفظ النسخة الانتقائية بنجاح!';

  @override
  String backup_exportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'تصدير المحدد ($count)';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'استعادة المحدد ($count)';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'سيتم استعادة العناصر المحددة فقط. ستبقى حساباتك ومعاملاتك وإعداداتك الأخرى دون تغيير.';

  @override
  String backup_countInBackup(String count) {
    return '$count في النسخة';
  }

  @override
  String get backup_entityTxSplitsPresets => 'المعاملات والتقسيمات والقوالب';

  @override
  String get backup_entityRecurringHistory => 'المدفوعات المتكررة والسجل';

  @override
  String get backup_entityLoansPayments => 'القروض والمدفوعات';

  @override
  String get backup_entityLentContacts => 'الديون وجهات الاتصال';

  @override
  String get backup_entityAssetsValuables => 'الأصول والممتلكات';

  @override
  String get backup_entityWishlistGoals => 'قائمة الأمنيات وأهداف الادخار';

  @override
  String get common_perDay => '/ يوم';

  @override
  String common_daysShort(String count) {
    return '$count يوم';
  }

  @override
  String get common_splitCaps => 'مقسم';

  @override
  String budget_deletedCategory(String name) {
    return 'تم حذف $name';
  }

  @override
  String get loans_paymentDeleted => 'تم حذف الدفعة';

  @override
  String get loans_editPayment => 'تعديل الدفعة';

  @override
  String get loans_paymentUpdated => 'تم تحديث الدفعة';

  @override
  String get loans_confirmPaymentTitle => 'تسجيل هذه الدفعة؟';

  @override
  String get loans_confirmEditPaymentTitle => 'حفظ هذه التعديلات؟';

  @override
  String loans_confirmPaymentCharge(String amount, String account) {
    return 'سيُخصَم $amount من $account.';
  }

  @override
  String get loans_confirmPaymentNoCharge => 'لن يُخصَم أي مبلغ من أي حساب.';

  @override
  String loans_confirmPaymentRemaining(String amount) {
    return 'المتبقي على هذا القرض بعد الدفع: $amount.';
  }

  @override
  String certificates_collectionDayLabel(String frequency, String day) {
    return '$frequency (يوم $day من الشهر)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount في $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'سداد فاتورة البطاقة الائتمانية — $name';
  }

  @override
  String get onboarding_defaultBankName => 'البنك الرئيسي';

  @override
  String get onboarding_defaultCardholder => 'عضو قرش';

  @override
  String get onboarding_defaultUser => 'المستخدم';

  @override
  String get export_excelSheetName => 'المعاملات';

  @override
  String get export_headerDate => 'التاريخ';

  @override
  String get export_headerDescription => 'الوصف';

  @override
  String get export_headerType => 'النوع';

  @override
  String get export_headerAmount => 'المبلغ';

  @override
  String get export_headerCurrency => 'العملة';

  @override
  String get export_headerAccount => 'الحساب';

  @override
  String get export_headerCategory => 'الفئة';

  @override
  String get export_headerSubcategory => 'الفئة الفرعية';

  @override
  String get export_headerNote => 'ملاحظة';

  @override
  String get cat_food_exp => 'الطعام والمطاعم';

  @override
  String get cat_transport => 'المواصلات';

  @override
  String get cat_shopping => 'التسوق';

  @override
  String get cat_bills => 'الفواتير والخدمات';

  @override
  String get cat_health => 'الصحة';

  @override
  String get cat_entertainment => 'الترفيه';

  @override
  String get cat_education => 'التعليم';

  @override
  String get cat_personal => 'العناية الشخصية';

  @override
  String get cat_salary => 'الراتب';

  @override
  String get cat_freelance => 'العمل الحر';

  @override
  String get cat_investments => 'الاستثمارات';

  @override
  String get cat_gifts => 'الهدايا';

  @override
  String get cat_other_inc => 'دخل آخر';

  @override
  String get cat_other_exp => 'مصروفات أخرى';

  @override
  String get cat_sys_transfer => 'تحويل';

  @override
  String get cat_sys_investment => 'استثمار';

  @override
  String get sub_groceries => 'البقالة';

  @override
  String get sub_restaurants => 'المطاعم';

  @override
  String get sub_delivery => 'التوصيل';

  @override
  String get sub_coffee_tea => 'القهوة والشاي';

  @override
  String get sub_fuel => 'الوقود';

  @override
  String get sub_public_transit => 'المواصلات العامة';

  @override
  String get sub_taxi_ride => 'التاكسي والرحلات';

  @override
  String get sub_maintenance => 'الصيانة';

  @override
  String get sub_parking_tolls => 'المواقف والرسوم';

  @override
  String get sub_clothing => 'الملابس';

  @override
  String get sub_electronics => 'الإلكترونيات';

  @override
  String get sub_home_furniture => 'المنزل والأثاث';

  @override
  String get sub_gifts => 'الهدايا';

  @override
  String get sub_electricity => 'الكهرباء';

  @override
  String get sub_internet => 'الإنترنت';

  @override
  String get sub_water => 'المياه';

  @override
  String get sub_phone => 'الهاتف';

  @override
  String get sub_medicine => 'الأدوية';

  @override
  String get sub_doctor => 'الطبيب';

  @override
  String get sub_movies => 'الأفلام';

  @override
  String get sub_games => 'الألعاب';

  @override
  String get sub_subscriptions => 'الاشتراكات';

  @override
  String get notif_overBudgetTitle => '🚨 تجاوز الميزانية';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — تجاوزت حد $period بمقدار $amount';
  }

  @override
  String get notif_goalReachedTitle => ' تم تحقيق الهدف';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'لقد حققت هدفك البالغ $amount لـ $name!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 استحقاق عائد شهادة';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 عائد شهادة قادم';

  @override
  String notif_certPayoutBody(String name) {
    return 'عائد الفائدة لـ $name مستحق اليوم.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'عائد الفائدة لـ $name مستحق خلال يومين.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 الفاتورة مستحقة اليوم';

  @override
  String get notif_creditBillDueSoonTitle => '💳 الفاتورة مستحقة قريباً';

  @override
  String get notif_dailyReminderTitle => '📝 تذكير يومي';

  @override
  String get notif_dailyReminderBody => 'لا تنسَ تسجيل مصروفات اليوم.';

  @override
  String notif_updateReadyTitle(String version) {
    return 'تحديث قرش $version جاهز';
  }

  @override
  String get notif_updateReadyBody => 'اضغط لعرض الجديد والتحديث.';

  @override
  String get notif_updateChannelName => 'تحديثات التطبيق';

  @override
  String get notif_updateChannelDescription =>
      'إشعار عند نشر إصدار أحدث من قرش.';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji مستحق: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 قسط قرض مستحق';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'قسط $name مستحق اليوم.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'فشل النسخ الاحتياطي التلقائي';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'تعذر على قرش إنشاء النسخة الاحتياطية المجدولة: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'تحويل بمبلغ $amount مستحق';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'دخل بمبلغ $amount مستحق';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'دفعة بمبلغ $amount مستحقة';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'فاتورة $name مستحقة اليوم.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'فاتورة $name مستحقة خلال يومين.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return 'مبلغ $amount الذي أقرضته لـ $name مستحق اليوم';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return 'مبلغ $amount الذي اقترضته من $name مستحق اليوم';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'تحويل بقيمة $amount مستحق خلال يومين';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return 'دخل بقيمة $amount متوقع خلال يومين';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return 'دفعة بقيمة $amount مستحقة خلال يومين';
  }

  @override
  String get outlook_title => 'التوقعات';

  @override
  String get outlook_availableNow => 'المتاح الآن';

  @override
  String get outlook_safeToSpend => 'الآمن للإنفاق هذا الشهر';

  @override
  String get outlook_reserve => 'حد الاحتياطي';

  @override
  String get outlook_editReserve => 'اضغط للتعديل';

  @override
  String get outlook_closing => 'الرصيد المتوقع';

  @override
  String get outlook_income => 'الداخل';

  @override
  String get outlook_bills => 'الالتزامات';

  @override
  String get outlook_variable => 'المتغير';

  @override
  String get outlook_opening => 'رصيد البداية';

  @override
  String get outlook_nothingScheduled => 'لا توجد مدفوعات مجدولة هذا الشهر.';

  @override
  String get outlook_variableEstimate => 'تقدير الإنفاق المتغير';

  @override
  String get outlook_netChange => 'صافي التغيير';

  @override
  String get outlook_estimateNote =>
      'التقديرات مبنية على آخر ثلاثة شهور من إنفاقك بعد استبعاد الفواتير المجدولة. البنود المجدولة تأتي من المدفوعات المتكررة والأقساط والقروض وكشوف البطاقات.';

  @override
  String get outlook_reserveTitle => 'حد الاحتياطي النقدي';

  @override
  String get outlook_reserveBody =>
      'مبلغ لا تريد المساس به، ويُستبعد من الآمن للإنفاق.';

  @override
  String get outlook_save => 'حفظ';

  @override
  String get outlook_subtitle => 'خطة التدفق النقدي لثلاثة شهور';

  @override
  String get outlook_safeToSpendNow => 'آمن للإنفاق';

  @override
  String get outlook_committed => 'محجوز';

  @override
  String outlook_committedOf(String committed, String available) {
    return '$committed من $available محجوز بالفعل';
  }

  @override
  String outlook_untilPayday(String date, String days) {
    return 'حتى الراتب في $date، باقي $days يوم';
  }

  @override
  String get outlook_untilMonthEnd => 'حتى آخر الشهر';

  @override
  String get outlook_nextPayday => 'الراتب القادم';

  @override
  String get outlook_noPayday =>
      'أضف دخلًا متكررًا (الراتب) لتحسب الخطة حتى يوم الراتب';

  @override
  String outlook_inDays(String days) {
    return 'بعد $days يوم';
  }

  @override
  String get outlook_whatIf => 'ماذا لو';

  @override
  String get outlook_spend => 'أصرف';

  @override
  String get outlook_receive => 'أستلم';

  @override
  String get outlook_whatIfHint => 'اكتب مبلغًا لترى أثره على أموالك الحرة.';

  @override
  String outlook_afterThat(String amount) {
    return 'بعد ذلك: $amount حر';
  }

  @override
  String get outlook_keepsReserve => 'احتياطيك يبقى كما هو.';

  @override
  String outlook_dipsReserve(String amount) {
    return 'هذا يدخل في احتياطيك بمقدار $amount.';
  }

  @override
  String get outlook_upcoming => 'القادم';

  @override
  String outlook_next45(String days) {
    return 'خلال $days يومًا';
  }

  @override
  String outlook_nothingUpcoming(String days) {
    return 'لا شيء مجدول خلال $days يومًا القادمة.';
  }

  @override
  String get outlook_projection => 'نظرة أبعد';

  @override
  String get outlook_projectionSub =>
      'ثلاثة أشهر من الفواتير المجدولة مقابل مصروفك';

  @override
  String outlook_shortfall(String amount) {
    return 'ناقص $amount قبل الراتب. قلّل التزامًا أو اخفض الاحتياطي.';
  }

  @override
  String get outlook_kindIncome => 'دخل';

  @override
  String get outlook_kindBill => 'فاتورة';

  @override
  String get outlook_kindInstallment => 'قسط';

  @override
  String get outlook_kindLoan => 'سلفة';

  @override
  String get outlook_kindCard => 'بطاقة';

  @override
  String get outlook_kindSavings => 'توفير';

  @override
  String outlook_committedBeforePayday(
      Object amount, Object available, Object date) {
    return '$amount من $available اللي في إيدك محجوزين قبل يوم القبض $date.';
  }

  @override
  String get outlook_leftOutAll =>
      'مفيش جمعية محسوبة في التوقعات: مفيش شهر دور متسجل لأي واحدة منهم.';

  @override
  String outlook_assumesNoPayout(String names) {
    return 'الخطة مفترضة إن مفيش مبلغ جاي من $names: فات ميعاد الدور ومفيش مبلغ متسجل.';
  }

  @override
  String outlook_leftOutNoTurn(Object names) {
    return 'مش داخلين في الخطة: $names. مفيش شهر دور متسجل للجمعية لسه.';
  }

  @override
  String outlook_dueInHorizon(String amount, String months) {
    return '$amount مستحق على الـ $months شهر الجايين';
  }

  @override
  String outlook_horizonMonths(String months) {
    return 'الـ$months شهر الجايين';
  }

  @override
  String outlook_shortBy(String amount) {
    return 'ناقص $amount';
  }

  @override
  String outlook_shortBody(String date, String balance, String reserve) {
    return 'رصيدك المتوقع يوصل $balance يوم $date، وده أقل من الاحتياطي $reserve.';
  }

  @override
  String get outlook_whatBreaksIt => 'اللي بيكسر الخطة';

  @override
  String outlook_lowPoint(String amount, String date) {
    return 'أقل نقطة: $amount يوم $date';
  }

  @override
  String get outlook_total => 'الإجمالي';

  @override
  String gam3ya_payoutNoTurn(String amount) {
    return 'مبلغ القبض $amount، الدور مش متسجل';
  }

  @override
  String get gam3ya_turnRow => 'دورك';

  @override
  String get gam3ya_turnNotSet => 'مش متسجل لسه';

  @override
  String gam3ya_turnValue(String month, String date) {
    return 'الشهر $month · $date';
  }

  @override
  String gam3ya_turnDerived(String date) {
    return 'من الاستلام يوم $date';
  }

  @override
  String get gam3ya_turnUnsetHint => 'مش محسوب في التوقعات';

  @override
  String gam3ya_payoutAmount(Object amount) {
    return 'مبلغ القبض $amount';
  }

  @override
  String gam3ya_overdueLine(int count, String countText, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText متأخر · أقدمها $date',
      many: '$countText متأخرًا · أقدمها $date',
      few: '$countText متأخرة · أقدمها $date',
      two: '$countText متأخران · أقدمها $date',
      one: '$countText متأخر · أقدمها $date',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_potReceived => 'استلمت المبلغ';

  @override
  String get gam3ya_title => 'الجمعيات';

  @override
  String get gam3ya_subtitle => 'جمعيات الادخار الدوارة';

  @override
  String get gam3ya_empty =>
      'لا توجد جمعيات بعد. أضف الجمعية التي تشترك فيها وستظهر أقساطها في خطتك.';

  @override
  String get gam3ya_add => 'جمعية جديدة';

  @override
  String get gam3ya_edit => 'تعديل الجمعية';

  @override
  String get gam3ya_name => 'الاسم';

  @override
  String get gam3ya_monthly => 'المبلغ الشهري';

  @override
  String get gam3ya_months => 'عدد الشهور';

  @override
  String get gam3ya_start => 'أول شهر';

  @override
  String get gam3ya_paid => 'شهور مدفوعة';

  @override
  String get gam3ya_turn => 'دورك (الشهر)';

  @override
  String get gam3ya_turnHint =>
      'الشهر الذي تستلم فيه المبلغ، محسوبًا من أول شهر.';

  @override
  String get gam3ya_remaining => 'الباقي';

  @override
  String get gam3ya_payout => 'المبلغ المستلم';

  @override
  String gam3ya_dueSoon(String date) {
    return 'القسط القادم $date';
  }

  @override
  String get gam3ya_finished => 'تم دفع كل الأقساط';

  @override
  String get gam3ya_payoutReadyToLog => 'المبلغ مستحق';

  @override
  String gam3ya_payoutReady(String amount, String date) {
    return 'مبلغك $amount مستحق منذ $date.';
  }

  @override
  String get gam3ya_payoutReceived => 'تم استلام المبلغ.';

  @override
  String get gam3ya_markReceived => 'تم الاستلام';

  @override
  String gam3ya_ofPaid(String paid, String total) {
    return '$paid من $total شهرًا مدفوعة';
  }

  @override
  String get gam3ya_delete => 'حذف';

  @override
  String get gam3ya_deleteBody =>
      'حذف هذه الجمعية؟ ستتوقف أقساطها عن الظهور في خطتك.';

  @override
  String get gam3ya_cancel => 'إلغاء';

  @override
  String get gam3ya_save => 'حفظ';

  @override
  String get savings_monthlyTargetOptional => 'هدف التوفير الشهري';

  @override
  String get savings_monthlyTargetHint =>
      'اختياري. يُستخدم في خطة التدفق النقدي بدل توزيع المتبقي على تاريخ الهدف.';

  @override
  String get gam3ya_noAccount => 'لا يوجد حساب مرتبط';

  @override
  String gam3ya_payoutLine(String amount, String date) {
    return 'المبلغ $amount في $date';
  }

  @override
  String get gam3ya_periods => 'المساهمات';

  @override
  String get gam3ya_periodPaidBaseline => 'مدفوع (قبل التتبع)';

  @override
  String gam3ya_periodPaidOn(String date) {
    return 'مدفوع في $date';
  }

  @override
  String get gam3ya_markPaid => 'تسجيل الدفع';

  @override
  String get gam3ya_unpay => 'إزالة الدفعة';

  @override
  String get gam3ya_unpayConfirm =>
      'إزالة هذه الدفعة؟ سيتم حذف المعاملة المرتبطة واستعادة رصيد الحساب.';

  @override
  String get gam3ya_chooseAccount => 'الدفع من حساب';

  @override
  String get gam3ya_members => 'الأعضاء';

  @override
  String get gam3ya_adminFeeShort => 'رسوم إدارية';

  @override
  String get gam3ya_adminFee => 'إجمالي الرسوم';

  @override
  String get gam3ya_frequency => 'تكرار المساهمة';

  @override
  String get gam3ya_freqMonthly => 'شهري';

  @override
  String get gam3ya_freqBiweekly => 'كل أسبوعين';

  @override
  String get gam3ya_freqWeekly => 'أسبوعي';

  @override
  String get gam3ya_autoPay => 'دفع تلقائي من الحساب المرتبط';

  @override
  String get gam3ya_autoPayNeedsAccount => 'اربط حسابًا لتفعيل الدفع التلقائي.';

  @override
  String get gam3ya_reminder => 'تذكير بالدفع';

  @override
  String get gam3ya_linkedAccount => 'الحساب المرتبط';

  @override
  String get card_instalments => 'خطط التقسيط';

  @override
  String get card_instalmentsAddCard => 'إضافة بطاقة ائتمان';

  @override
  String get card_instalmentEveryN => 'كل (شهور)';

  @override
  String get card_instalmentInterestPct => 'فائدة / رسوم إدارية (اختياري)';

  @override
  String get card_instalmentDownPayment => 'دفعة مقدمة (اختياري)';

  @override
  String card_instalmentDownPaymentDesc(String name) {
    return '$name (دفعة مقدمة)';
  }

  @override
  String card_instalmentTotalCost(String amount) {
    return 'التكلفة الإجمالية $amount';
  }

  @override
  String get cardDetail_reconcile => 'مطابقة الرصيد';

  @override
  String get cardDetail_reconcileMatches => 'مطابق لمعاملاته';

  @override
  String cardDetail_reconcileStored(Object amount) {
    return 'المخزون $amount';
  }

  @override
  String cardDetail_reconcileComputed(Object amount) {
    return 'والمعاملات تقول $amount';
  }

  @override
  String cardDetail_reconcileBodyStored(Object amount) {
    return 'الرصيد المخزون: $amount';
  }

  @override
  String cardDetail_reconcileBodyFrom(Object count) {
    return 'من $count معاملة';
  }

  @override
  String cardDetail_reconcileBodyChange(Object amount) {
    return 'الفرق: $amount';
  }

  @override
  String get cardDetail_reconcileNote =>
      'رصيد البطاقة فقط هو الذي يتغير. لا تُضاف معاملة ولا تُحذف. ولو أدخلت رصيداً افتتاحياً عند إنشاء البطاقة فسيُحذف أيضاً.';

  @override
  String cardDetail_reconcileWillSet(Object amount) {
    return 'المطابقة هتخلّي الرصيد $amount وتسجّل الفرق.';
  }

  @override
  String get cardDetail_reconcileApply => 'تطبيق';

  @override
  String get cardDetail_linkedAccount => 'الحساب المرتبط';

  @override
  String get cardDetail_expiry => 'تاريخ الانتهاء';

  @override
  String get cardDetail_statementDate => 'تاريخ كشف الحساب';

  @override
  String cardDetail_nextStatement(Object date) {
    return 'الكشف القادم $date';
  }

  @override
  String get cardDetail_dueDate => 'تاريخ الاستحقاق';

  @override
  String get cardDetail_recentTransactions => 'أحدث المعاملات';

  @override
  String get cardDetail_noTransactions =>
      'لا توجد معاملات على هذه البطاقة بعد.';

  @override
  String get card_instalmentsNone => 'لا توجد خطط تقسيط على هذه البطاقة بعد.';

  @override
  String get card_instalmentNew => 'شراء بالتقسيط';

  @override
  String card_instalmentLeft(String remaining, String total) {
    return 'باقي $remaining من $total أقساط';
  }

  @override
  String card_instalmentMonthly(String amount) {
    return '$amount / شهر';
  }

  @override
  String get card_instalmentTotal => 'المبلغ الإجمالي';

  @override
  String get card_instalmentMonths => 'عدد الشهور';

  @override
  String card_instalmentFirst(String date) {
    return 'أول قسط $date';
  }

  @override
  String get card_instalmentStatementCycle => 'الخصم يوم إصدار الكشف';

  @override
  String card_instalmentStatementCycleSub(String day) {
    return 'يُسجَّل كل قسط يوم $day من الشهر، وهو يوم إصدار كشف هذه البطاقة.';
  }

  @override
  String get card_instalmentCategory => 'التصنيف';

  @override
  String card_instalmentPerMonth(String amount) {
    return '$amount شهريًا';
  }

  @override
  String get card_instalmentSave => 'إنشاء الخطة';

  @override
  String get card_instalmentHint =>
      'كل قسط شهري يُسجَّل مصروفًا على هذه البطاقة عند حلول موعده.';

  @override
  String get card_instalmentDesc => 'ما الذي اشتريته؟';

  @override
  String get card_instalmentsNoCards =>
      'أضف بطاقة ائتمان أولًا، وبعدها يمكن تخطيط الأقساط من هنا.';

  @override
  String get netWorth_gam3yaSavings => 'مدخرات الجمعية';

  @override
  String get lended_payment_record => 'تسجيل سداد';

  @override
  String get lended_payment_amount => 'المبلغ';

  @override
  String get lended_payment_date => 'التاريخ';

  @override
  String get lended_payment_note => 'ملاحظة (اختياري)';

  @override
  String get lended_payment_saved => 'تم تسجيل السداد';

  @override
  String lended_paidOf(Object paid, Object total) {
    return 'سُدّد $paid من $total';
  }

  @override
  String get add_transaction_hideKeypad => 'إخفاء لوحة الأرقام';

  @override
  String get add_transaction_transferFeeOptional => 'رسوم التحويل (اختياري)';

  @override
  String get add_transaction_feeChargedTo => 'تُخصم الرسوم من';

  @override
  String get add_transaction_feeOtherAccount => 'حساب آخر';

  @override
  String get cat_sys_transfer_fee => 'رسوم تحويل';

  @override
  String get add_transaction_repeatThis => 'تكرار هذه المعاملة';

  @override
  String add_transaction_repeatCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText دفعة إجمالاً',
      many: '$countText دفعة إجمالاً',
      few: '$countText دفعات إجمالاً',
      two: 'دفعتان إجمالاً',
      one: 'دفعة واحدة إجمالاً',
      zero: 'لا مدفوعات',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeDate => 'تغيير التاريخ';

  @override
  String transactions_dateChangedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم نقل $countText عنصر للتاريخ الجديد',
      many: 'تم نقل $countText عنصراً للتاريخ الجديد',
      few: 'تم نقل $countText عناصر للتاريخ الجديد',
      two: 'تم نقل عنصرين للتاريخ الجديد',
      one: 'تم نقل عنصر واحد للتاريخ الجديد',
      zero: 'لم يتم نقل عناصر',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_selectCategory => 'اختر الفئة';

  @override
  String get add_transaction_selectSubcategory => 'اختر الفئة الفرعية';

  @override
  String get add_transaction_subDefault => 'عادي';

  @override
  String get add_transaction_subUpcoming => 'قادم';

  @override
  String get add_transaction_subRepetitive => 'متكرر';

  @override
  String get add_transaction_upcomingHint =>
      'سيُجدول في التاريخ المحدد. لا يُسجَّل شيء الآن.';

  @override
  String get add_transaction_splitAccounts => 'تقسيم على الحسابات';

  @override
  String get add_transaction_splitAccountsAdd => 'إضافة حساب';

  @override
  String get add_transaction_extraFeeOptional => 'رسوم إضافية (اختياري)';

  @override
  String get add_transaction_feePaidFrom => 'الرسوم تُدفع من';

  @override
  String get add_transaction_sameAccount => 'نفس الحساب';

  @override
  String get add_transaction_otherAccount => 'حساب آخر';

  @override
  String get add_transaction_time => 'الوقت';

  @override
  String get add_transaction_accountSplitNeedTwo => 'اختر حسابين على الأقل';

  @override
  String get add_transaction_accountSplitUnique =>
      'لا يمكن استخدام الحساب نفسه مرتين';

  @override
  String get more_sectionMoney => 'الأموال';

  @override
  String more_accountsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText حسابات',
      one: 'حساب واحد',
    );
    return '$_temp0';
  }

  @override
  String get more_cards => 'البطاقات';

  @override
  String more_cardsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText بطاقات',
      one: 'بطاقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String more_circlesSub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText جمعية',
      many: '$countText جمعية',
      few: '$countText جمعيات',
      two: 'جمعيتين',
      one: 'جمعية واحدة',
    );
    return '$_temp0';
  }

  @override
  String more_plansSub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText خطة',
      many: '$countText خطة',
      few: '$countText خطط',
      two: 'خطتين',
      one: 'خطة واحدة',
    );
    return '$_temp0';
  }

  @override
  String more_recurringSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText دفعات',
      one: 'دفعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get period_selectPeriod => 'اختر الفترة';

  @override
  String get period_allTime => 'كل الوقت';

  @override
  String get period_cycle => 'دورة';

  @override
  String get period_pastDays => 'الأيام الماضية';

  @override
  String get period_dateRange => 'نطاق التاريخ';

  @override
  String get period_beginning => 'البداية';

  @override
  String get period_from => 'من';

  @override
  String get period_to => 'إلى';

  @override
  String get period_clear => 'مسح';

  @override
  String get period_apply => 'تطبيق';

  @override
  String period_pastNDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $countText أيام',
      one: 'آخر يوم',
    );
    return '$_temp0';
  }

  @override
  String get period_today => 'اليوم';

  @override
  String get period_every => 'كل';

  @override
  String get home_netWorth => 'صافي الثروة';

  @override
  String home_transactionsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText معاملة',
      few: '$countText معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get home_debtsLoans => 'الديون والقروض';

  @override
  String get card_noEndDate => 'بدون تاريخ انتهاء';

  @override
  String get home_owedToYou => 'ناس عليهم لك';

  @override
  String get home_youOwe => 'إنت عليك لناس';

  @override
  String home_activeCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText نشطة',
      one: 'واحدة نشطة',
    );
    return '$_temp0';
  }

  @override
  String home_circlesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText جمعيات',
      one: 'جمعية واحدة',
    );
    return '$_temp0';
  }

  @override
  String home_cardsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText بطاقات',
      one: 'بطاقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get home_perMonth => 'شهرياً';

  @override
  String get insights_byAccount => 'حسب الحساب';

  @override
  String get transactions_bulkEdit => 'تعديل';

  @override
  String get bulkEdit_chooseField => 'غيّر شيئًا واحدًا لكل المحددة';

  @override
  String get bulkEdit_date => 'التاريخ';

  @override
  String get bulkEdit_category => 'الفئة';

  @override
  String get bulkEdit_amount => 'المبلغ';

  @override
  String get bulkEdit_account => 'الحساب';

  @override
  String get bulkEdit_title => 'العنوان';

  @override
  String get bulkEdit_note => 'الملاحظة';

  @override
  String bulkEdit_appliesTo(String applied, String total) {
    return 'ينطبق على $applied من $total محددة';
  }

  @override
  String bulkEdit_updatedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديث $countText معاملة',
      few: 'تم تحديث $countText معاملات',
      two: 'تم تحديث معاملتين',
      one: 'تم تحديث معاملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get bulkEdit_noEligible =>
      'لا يمكن تغيير هذا في أي من المعاملات المحددة';

  @override
  String get bulkEdit_tapToChoose => 'اضغط للاختيار';

  @override
  String get bulkEdit_pickFields =>
      'شغّل الحقول التي تريد تغييرها، والباقي يبقى كما هو.';

  @override
  String get bulkEdit_dateTime => 'التاريخ والوقت';

  @override
  String get bulkEdit_keepDate => 'الاحتفاظ بتاريخ كل معاملة';

  @override
  String get bulkEdit_keepTime => 'الاحتفاظ بوقت كل معاملة';

  @override
  String get bulkEdit_timeHint =>
      'لو تركت الوقت فارغًا، كل معاملة تحتفظ بوقتها.';

  @override
  String bulkEdit_nOfM(String applied, String total) {
    return '$applied من $total';
  }

  @override
  String bulkEdit_changesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText تغيير',
      few: '$countText تغييرات',
      two: 'تغييران',
      one: 'تغيير واحد',
    );
    return '$_temp0';
  }

  @override
  String get bulkEdit_nothingSelected => 'شغّل حقلًا لتغييره';

  @override
  String get bulkEdit_mixed => 'مختلف';

  @override
  String get bulkEdit_none => 'لا شيء';

  @override
  String get bulkEdit_reasonTransferCategory => 'التحويل ملهوش فئة';

  @override
  String get bulkEdit_reasonTransferMoney =>
      'التحويل بينقل مبلغ واحد بين حسابين';

  @override
  String get bulkEdit_reasonSplitCategory => 'المعاملة المقسمة بتحتفظ بفئاتها';

  @override
  String get bulkEdit_reasonSplitMoney =>
      'المعاملة المقسمة بتحتفظ بمبلغها وحسابها';

  @override
  String get bulkEdit_transferAmount => 'مبلغ التحويل';

  @override
  String get bulkEdit_feeAmount => 'الرسوم';

  @override
  String get bulkEdit_feeAccount => 'حساب الرسوم';

  @override
  String get bulkEdit_feeAmountHint =>
      'الرسوم تبقى على التحويل. هذا يغيّر قيمتها فقط.';

  @override
  String get bulkEdit_reasonNoFee => 'هذا التحويل لم تُخصم عليه رسوم';

  @override
  String get bulkEdit_noteClears => 'اتركها فارغة لمسح الملاحظة';

  @override
  String get bulkEdit_titleEmpty => 'العنوان لا يكون فارغًا';

  @override
  String get accountDetail_transactions => 'الحركات المالية';

  @override
  String get accountDetail_linkedCards => 'البطاقات المرتبطة';

  @override
  String get accountDetail_linkedAccount => 'الحساب المرتبط';

  @override
  String get accountDetail_empty => 'لا توجد حركات في هذه الفترة';

  @override
  String get accounts_linkedCard => 'بطاقة مرتبطة';

  @override
  String get accounts_linkedCardSub =>
      'أضف بطاقة خصم مباشر أو ائتمان مرتبطة بهذا البنك';

  @override
  String get payConfirm_payTitle => 'تأكيد الدفع';

  @override
  String get payConfirm_amount => 'المبلغ';

  @override
  String get payConfirm_amountReceived => 'المبلغ المستلم';

  @override
  String get payConfirm_confirmDeposit => 'تأكيد الإيداع';

  @override
  String get payConfirm_skipTitle => 'تأكيد التخطي';

  @override
  String get payConfirm_date => 'التاريخ';

  @override
  String get payConfirm_time => 'الوقت';

  @override
  String get payConfirm_skipNote =>
      'الدفعة المتخطاة تحرّك الجدول ولا تُحسب كمدفوعة.';

  @override
  String get payEdit_title => 'تعديل الدفعة';

  @override
  String get payEdit_status => 'الحالة';

  @override
  String get payEdit_save => 'حفظ';

  @override
  String get payEdit_delete => 'حذف وإعادتها إلى القادمة';

  @override
  String get payEdit_alsoRemoveExpense => 'حذف المصروف المسجّل لها أيضاً';

  @override
  String get payEdit_deleted => 'تمت الإعادة إلى القادمة';

  @override
  String get payEdit_paidAmount => 'المبلغ';

  @override
  String get debts_borrowed => 'مقترض';

  @override
  String get debts_lent => 'مُقرَض';

  @override
  String get gam3ya_logPaymentTitle => 'تسجيل دفعة';

  @override
  String get gam3ya_logPayoutTitle => 'تسجيل القبض';

  @override
  String get gam3ya_editPeriodTitle => 'تعديل القسط';

  @override
  String get gam3ya_skip => 'تخطي';

  @override
  String get gam3ya_skipped => 'تم التخطي';

  @override
  String get gam3ya_amount => 'المبلغ';

  @override
  String get gam3ya_account => 'الحساب';

  @override
  String get gam3ya_payoutTo => 'استلام في';

  @override
  String get gam3ya_note => 'ملاحظة';

  @override
  String get gam3ya_markAsPaid => 'تحديد كمدفوع';

  @override
  String gam3ya_periodSkipped(String date) {
    return 'تم التخطي $date';
  }

  @override
  String get gam3ya_perMonthActive => 'في الشهر';

  @override
  String get gam3ya_totalAmount => 'المبلغ الإجمالي';

  @override
  String get gam3ya_endDate => 'تاريخ الانتهاء';

  @override
  String get add_transaction_deposit => 'إيداع (ليس دخلاً)';

  @override
  String get add_transaction_withdraw => 'سحب (ليس إنفاقاً)';

  @override
  String get picker_balancePrefix => 'الرصيد';

  @override
  String get gam3ya_editPayoutTitle => 'تعديل سجل القبض';

  @override
  String get gam3ya_markUnreceived => 'إلغاء القبض';

  @override
  String get accountDetail_net => 'الصافي';

  @override
  String get accountDetail_netThisPeriod => 'صافي الفترة';

  @override
  String get accountDetail_beforeThat => 'الفترة اللي قبلها';

  @override
  String get accountDetail_dayMovement => 'حركة';

  @override
  String get accountDetail_transfers => 'التحويلات';

  @override
  String get accountDetail_linkedItems => 'الجمعيات والقروض والمتكرر المرتبطة';

  @override
  String get accountDetail_filterAll => 'الكل';

  @override
  String get accountDetail_filterDw => 'إيداعات وسحوبات';

  @override
  String get accountDetail_search => 'ابحث في المعاملات';

  @override
  String get lended_payment_repay => 'سداد دين';

  @override
  String get lended_payment_receive => 'استلام دفعة';

  @override
  String get lended_payment_flipToLent =>
      'المبلغ الزائد سيتحول إلى مبلغ أقرضته';

  @override
  String get lended_payment_flipToBorrowed =>
      'المبلغ الزائد سيتحول إلى مبلغ اقترضته';

  @override
  String get netWorth_gam3yaPendingNote =>
      'بانتظار القبض، غير محسوب في صافي الثروة';

  @override
  String get analysis_title => 'التحليل';

  @override
  String get analysis_subtitle => 'هذا الشهر وسنة والملخص';

  @override
  String get analysis_tabMonth => 'هذا الشهر';

  @override
  String get analysis_tabTrends => 'الاتجاهات';

  @override
  String get analysis_tabYear => 'سنة بسنة';

  @override
  String get analysis_tabWrapped => 'الملخص';

  @override
  String get analysis_savingsRate => 'نسبة التوفير';

  @override
  String get analysis_empty => 'لا يوجد ما نحلله بعد';

  @override
  String get analysis_emptySub =>
      'سجّل معاملة واحدة وستمتلئ هذه الشاشة تلقائياً';

  @override
  String insights_percentKept(String percent) {
    return '$percent من الدخل تم توفيره';
  }

  @override
  String gam3ya_headerSub(int circles, String circlesText) {
    String _temp0 = intl.Intl.pluralLogic(
      circles,
      locale: localeName,
      other: '$circlesText جمعية',
      many: '$circlesText جمعية',
      few: '$circlesText جمعيات',
      two: 'جمعيتان',
      one: 'جمعية واحدة',
      zero: 'لا جمعيات',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_filterAll => 'الكل';

  @override
  String get gam3ya_filterDue => 'عليّ';

  @override
  String get gam3ya_filterPaid => 'مكتمل';

  @override
  String get gam3ya_noneInView => 'لا يوجد شيء في هذا العرض';

  @override
  String gam3ya_nextDueLine(String date, String amount) {
    return 'القسط القادم $date · $amount';
  }

  @override
  String gam3ya_payoutOn(String date) {
    return 'تُقبض في $date';
  }

  @override
  String card_instalmentsHeaderSub(String plans, String amount) {
    return '$plans خطة · $amount هذا الشهر';
  }

  @override
  String gam3ya_monthsLeft(String count) {
    return 'متبقي $count شهر';
  }

  @override
  String gam3ya_monthsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText شهر',
      many: '$countText شهرًا',
      few: '$countText أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String get gam3ya_fullyPaid => 'مدفوعة بالكامل';

  @override
  String get card_instalmentNewShort => 'خطة جديدة';

  @override
  String accounts_headerSub(String accounts, String cards) {
    return '$accounts · $cards';
  }

  @override
  String get accounts_totalBalanceSub =>
      'الكاش والبنك ناقص أرصدة الكروت، بدون الحسابات اللي استبعدتها من الإجمالي';

  @override
  String accounts_cardsCountedHere(String amount) {
    return 'محسوب جوّاه: $amount على الكروت';
  }

  @override
  String accounts_countLabel(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText حسابات',
      one: 'حساب واحد',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardCountLabel(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText كروت',
      one: 'كارت واحد',
    );
    return '$_temp0';
  }

  @override
  String get accounts_cardsOwedLabel => 'عليك';

  @override
  String get accounts_cardsAvailableLabel => 'المتاح من الحد';

  @override
  String accounts_cardsCounted(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText كارت',
      many: '$countText كارت',
      few: '$countText كروت',
      two: 'كارتان',
      one: 'كارت واحد',
      zero: 'لا كروت',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardsExcluded(num count, Object countText, Object names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText كارت، $names مش محسوبين',
      many: '$countText كارت، $names مش محسوبين',
      few: '$countText كروت، $names مش محسوبين',
      two: 'كارتان، $names مش محسوبين',
      one: 'كارت واحد، $names مش محسوب',
      zero: 'لا كروت',
    );
    return '$_temp0';
  }

  @override
  String accounts_cardDueLine(String day, String amount) {
    return 'الاستحقاق يوم $day · $amount';
  }

  @override
  String get accounts_dueDayLabel => 'يوم الاستحقاق';

  @override
  String accounts_cardsBalanceCounted(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText كارت، رصيدها',
      many: '$countText كارت، رصيدها',
      few: '$countText كروت، رصيدها',
      two: 'كارتان، رصيدهما',
      one: 'كارت واحد، رصيده',
      zero: 'لا كروت',
    );
    return '$_temp0';
  }

  @override
  String get accounts_cardsBalanceOne => 'كارت واحد، رصيده';

  @override
  String accounts_cardsBalanceExcluded(Object count, Object names) {
    return '$count كروت، $names مش محسوبين';
  }

  @override
  String get update_markTooltip => 'فيه نسخة أحدث';

  @override
  String get update_markLabel => 'تحديث';

  @override
  String get update_title => 'تحديث قرش';

  @override
  String update_titleVersion(Object version) {
    return 'قرش $version';
  }

  @override
  String update_runningVersion(Object version) {
    return 'انت على $version';
  }

  @override
  String get update_now => 'تحديث';

  @override
  String get update_wait => 'استنى';

  @override
  String get update_downloadingShort => 'جاري التنزيل';

  @override
  String update_downloading(Object percent) {
    return 'بيتنزل $percent%';
  }

  @override
  String get update_ready => 'نزل. فاضل تأكيد أندرويد نفسه.';

  @override
  String get update_systemStep =>
      'التنزيل بيحصل جوه التطبيق. وأندرويد بيعرض تأكيده هو قبل أي تثبيت.';

  @override
  String get update_permission =>
      'أندرويد عايز إذن واحد الأول: اسمح بالتثبيت من قرش في الشاشة اللي هتفتح. دي مرة واحدة، وهي بتاعة أندرويد مش التطبيق.';

  @override
  String get update_openSettings => 'افتح الإعداد';

  @override
  String update_failed(Object reason) {
    return 'التنزيل مكملش: $reason. ومفيش حاجة اتثبتت.';
  }

  @override
  String get update_retry => 'حاول تاني';

  @override
  String get update_differentApp =>
      'التحديث ده لتطبيق تاني. مفيش حاجة اتثبتت: النسخة اللي على الإصدار شايلة معرّف حزمة مختلف، فلو اتثبتت هتحط نسخة تانية من التطبيق جنب دي بدل ما تحدّثها. ثبّتها بإيدك من صفحة الإصدار لو ده اللي انت عايزه.';

  @override
  String get update_refused =>
      'أندرويد رفض الحزمة. ده بيحصل لما النسخة الجديدة تكون موقعة بمفتاح مختلف عن المثبتة، والتطبيق مش قادر يلتف حولها: ثبّتها بإيدك مرة واحدة من الملف اللي التطبيق نزّله.';

  @override
  String get version_stateUnknown => 'لسه متشيكش';

  @override
  String get version_copied => 'الإصدار اتنسخ';

  @override
  String get version_sheetTitle => 'الإصدار';

  @override
  String get version_sheetName => 'الاسم';

  @override
  String get version_sheetBuild => 'البناء';

  @override
  String version_sheetBehind(String count) {
    return 'ورا بـ $count إصدار';
  }

  @override
  String get version_sheetCouldNotCheck => 'معرفتش أوصل لآخر إصدار';

  @override
  String version_sheetLastSeen(String build) {
    return 'آخر رد: بناء $build';
  }

  @override
  String get update_checking => 'بيشوف فيه نسخة أحدث';

  @override
  String get correction_title => 'تصحيح رصيد';

  @override
  String get correction_deposit => 'إيداع';

  @override
  String get correction_withdrawal => 'سحب';

  @override
  String get cashew_reviewTitle => 'مراجعة الاستيراد';

  @override
  String get cashew_reviewBanner =>
      'لا يُحفظ شيء قبل الضغط على زر الاستيراد. راجع كل سطر وعدّل ما تريد.';

  @override
  String get cashew_accountsTitle => 'الحسابات';

  @override
  String get cashew_newAccount => 'حساب جديد';

  @override
  String get cashew_existingAccount => 'موجود';

  @override
  String get cashew_all => 'الكل';

  @override
  String get cashew_needsYou => 'يحتاج قرارك';

  @override
  String get cashew_matched => 'مطابق';

  @override
  String get cashew_chooseCategory => 'اختر تصنيفًا';

  @override
  String cashew_leftToDecide(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سطر بلا تصنيف',
      many: '$countText سطرًا بلا تصنيف',
      few: '$countText أسطر بلا تصنيف',
      two: 'سطرين بلا تصنيف',
      one: 'سطر واحد بلا تصنيف',
      zero: 'لا سطور بلا تصنيف',
    );
    return '$_temp0';
  }

  @override
  String cashew_importButton(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استيراد $countText معاملة',
      many: 'استيراد $countText معاملة',
      few: 'استيراد $countText معاملات',
      two: 'استيراد معاملتين',
      one: 'استيراد معاملة واحدة',
      zero: 'استيراد',
    );
    return '$_temp0';
  }

  @override
  String cashew_importedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count معاملة',
      many: 'تم استيراد $count معاملة',
      few: 'تم استيراد $count معاملات',
      two: 'تم استيراد معاملتين',
      one: 'تم استيراد معاملة واحدة',
      zero: 'لم يُستورد شيء',
    );
    return '$_temp0';
  }

  @override
  String get cashew_rateNote =>
      'بعض السطور بعملة أخرى. ستُحوَّل بسعر الصرف الحالي، وهو ما يفعله التطبيق دائمًا؛ السعر التاريخي غير متاح.';

  @override
  String get cashew_transfer => 'تحويل';

  @override
  String get cashew_skip => 'استبعاد';

  @override
  String get cashew_restore => 'إرجاع';

  @override
  String get cashewImport_fileEmpty => 'هذا الملف فارغ.';

  @override
  String get cashewImport_notACashewFile =>
      'هذا الملف ليس تصديرًا من كاشيو. اختر الملف الذي يكتبه كاشيو من الاستيراد والتصدير.';

  @override
  String get cashewImport_missingTable =>
      'ملف بيانات كاشيو هذا ينقصه جدول يحتاجه الاستيراد. صدّره من كاشيو مرة أخرى.';

  @override
  String get cashewImport_cannotOpen =>
      'تعذّر فتح الملف من مكانه. صدّره مرة أخرى واختره من التنزيلات.';

  @override
  String get cashewImport_wrongFileType =>
      'اختر الملف الذي يصدّره كاشيو: ملف البيانات (‎.sql) أو ملف الـCSV (‎.csv).';

  @override
  String get cashew_skipped => 'مستبعد';

  @override
  String cashew_notPaid(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سطر غير مدفوع لم يُستورد',
      many: '$countText سطرًا غير مدفوع لم يُستورد',
      few: '$countText أسطر غير مدفوعة لم تُستورد',
      two: 'سطران غير مدفوعين لم يُستوردا',
      one: 'سطر واحد غير مدفوع لم يُستورد',
      zero: 'لا أسطر غير مدفوعة',
    );
    return '$_temp0';
  }

  @override
  String get cashew_selected => 'محدد';

  @override
  String get cashew_selectAll => 'تحديد الكل';

  @override
  String get cashew_clear => 'إلغاء التحديد';

  @override
  String get cashew_edit => 'تعديل';

  @override
  String get cashew_confirm => 'تأكيد المقترح';

  @override
  String cashew_suggestions(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText مقترح لم تؤكدها',
      many: '$countText مقترحًا لم تؤكدها',
      few: '$countText مقترحات لم تؤكدها',
      two: 'مقترحان لم تؤكدهما',
      one: 'مقترح واحد لم تؤكده',
      zero: 'لا مقترحات غير مؤكدة',
    );
    return '$_temp0';
  }

  @override
  String get cashew_bulkTitle => 'تعديل المحدد';

  @override
  String get cashew_fieldCategory => 'التصنيف';

  @override
  String get cashew_fieldAccount => 'الحساب';

  @override
  String get cashew_fieldDirection => 'النوع';

  @override
  String get cashew_expense => 'مصروف';

  @override
  String get cashew_income => 'دخل';

  @override
  String get cashew_fieldDate => 'التاريخ';

  @override
  String get cashew_fieldTime => 'الوقت';

  @override
  String get cashew_fieldAmount => 'المبلغ';

  @override
  String get cashew_fieldDescription => 'الوصف';

  @override
  String get cashew_fieldNote => 'ملاحظة';

  @override
  String get cashew_fieldCurrency => 'العملة';

  @override
  String get cashew_apply => 'تطبيق';

  @override
  String get cashew_keep => 'بدون تغيير';

  @override
  String get version_stateLatest => 'آخر نسخة';

  @override
  String get version_stateUpdate => 'فيه تحديث';

  @override
  String get version_stateOutdated => 'قديمة';

  @override
  String get accounts_cardsOwed => 'أرصدة الكروت';

  @override
  String get accounts_cardsOwedSub =>
      'اللي عليك في الكروت، بدون الكروت اللي استبعدتها من الإجمالي';

  @override
  String get accounts_owedLabel => 'المستحق';

  @override
  String get calendar_noSpendPill => 'بدون صرف';

  @override
  String get settings_trash => 'المهملات';

  @override
  String get settings_trashEmptySub => 'العناصر المحذوفة بتستنى هنا';

  @override
  String settings_trashCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get settings_whatsNew => 'الجديد';

  @override
  String get settings_whatsNewSub => 'اللي اتغير في النسخة دي';

  @override
  String get settings_changelog => 'سجل التغييرات';

  @override
  String settings_changelogSub(Object count) {
    return 'كل النسخ، الأحدث الأول ($count)';
  }

  @override
  String get settings_activityLog => 'سجل النشاط';

  @override
  String settings_activityLogSub(String hours) {
    return 'كل اللي اتغير في آخر $hours ساعة';
  }

  @override
  String get activity_title => 'سجل النشاط';

  @override
  String activity_window(String hours) {
    return 'آخر $hours ساعة';
  }

  @override
  String activity_empty(String hours) {
    return 'مفيش حاجة اتغيرت في آخر $hours ساعة.';
  }

  @override
  String get activity_added => 'إضافة';

  @override
  String get activity_edited => 'تعديل';

  @override
  String get activity_deleted => 'حذف';

  @override
  String get activity_restored => 'استرجاع';

  @override
  String get activity_imported => 'استيراد';

  @override
  String get activity_backupRestored => 'استرجاع نسخة';

  @override
  String get activity_trashEmptied => 'تفريغ السلة';

  @override
  String get activity_openTrash => 'في السلة';

  @override
  String get activity_gone => 'الحاجة دي مش موجودة خلاص';

  @override
  String recurring_restOfMonth(Object month) {
    return 'بقية $month';
  }

  @override
  String recurring_perYear(String amount) {
    return '$amount / سنة';
  }

  @override
  String get recurring_pauseBtn => 'إيقاف مؤقت';

  @override
  String get recurring_resumeBtn => 'استئناف';

  @override
  String get recurring_pausedBadge => 'متوقف مؤقتًا';

  @override
  String get recurring_changeDate => 'تغيير التاريخ القادم';

  @override
  String get recurring_selectBtn => 'تحديد';

  @override
  String recurring_paySelected(String count) {
    return 'دفع $count';
  }

  @override
  String recurring_skipSelected(String count) {
    return 'تخطي $count';
  }

  @override
  String get recurring_pausedNotice =>
      'السلسلة المتوقفة مؤقتًا مش بتتحسب في المستحق لحد ما تستأنفها';

  @override
  String more_budgetsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText ميزانيات',
      one: 'ميزانية واحدة',
    );
    return '$_temp0';
  }

  @override
  String more_goalsSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText أهداف',
      one: 'هدف واحد',
    );
    return '$_temp0';
  }

  @override
  String home_netChanged(String amount) {
    return '$amount في الفترة دي';
  }

  @override
  String home_netChangedToday(String amount) {
    return '$amount النهارده';
  }

  @override
  String home_netChangedSince(String amount, String date) {
    return '$amount من $date';
  }

  @override
  String home_netChangedAllTime(String amount) {
    return '$amount من الأول';
  }

  @override
  String get home_netUnchangedAllTime => 'مفيش تغيير في صافي الثروة من الأول';

  @override
  String get home_netUnchanged => 'مفيش تغيير في صافي الثروة في الفترة دي';

  @override
  String get home_netUnchangedToday => 'مفيش تغيير في صافي الثروة النهارده';

  @override
  String home_netUnchangedSince(String date) {
    return 'مفيش تغيير في صافي الثروة من $date';
  }

  @override
  String home_netAfterDebts(String assets, String debtLabel, String amount) {
    return 'أصول $assets ناقص $amount $debtLabel';
  }

  @override
  String get balanceChanges_title => 'تغييرات الرصيد';

  @override
  String get balanceChanges_handEditsTitle => 'تعديلات يدوية';

  @override
  String get balanceChanges_notSpending => 'مش مصروف';

  @override
  String get balanceChanges_sourceEdit => 'تعديل يدوي';

  @override
  String get balanceChanges_sourceReconcile => 'تسوية مع الحركات';

  @override
  String get balanceChanges_sourceGold => 'إعادة تقييم الذهب';

  @override
  String balanceChanges_range(String from, String to) {
    return '$from → $to';
  }

  @override
  String card_reconcileRecorded(String amount, String count) {
    return 'التعديلات اليدوية المسجلة: $amount ($count)';
  }

  @override
  String get backup_balanceChanges => 'تغييرات الرصيد';

  @override
  String get entry_pill_split => 'تقسيم';

  @override
  String get entry_pill_splitAccounts => 'تقسيم الحساب';

  @override
  String get entry_pill_upcoming => 'قادم';

  @override
  String get entry_pill_repeat => 'متكرر';

  @override
  String get entry_review => 'الملخص';

  @override
  String get entry_reviewFlags => 'خيارات';

  @override
  String get add_transaction_date => 'التاريخ';

  @override
  String get entry_row_extraFee => 'رسوم إضافية';

  @override
  String get entry_row_description => 'الوصف';

  @override
  String get entry_row_note => 'ملاحظة';

  @override
  String get transactions_whatKind => 'نوع الحركة';

  @override
  String get transactions_anyCategory => 'أي تصنيف';

  @override
  String get transactions_where => 'جاية من فين';

  @override
  String get transactions_anyDebt => 'الكل';

  @override
  String get transactions_reset => 'إعادة ضبط';

  @override
  String transactions_filtersOn(Object count) {
    return '$count شغال';
  }

  @override
  String get transactions_showResults => 'اعرض النتائج';

  @override
  String get transactions_noFilters => 'مفيش فلاتر شغالة';

  @override
  String get theming_title => 'الألوان';

  @override
  String get theming_page => 'أرضية الشاشة';

  @override
  String get theming_panels => 'الكروت واللوحات';

  @override
  String get theming_sheets => 'النوافذ';

  @override
  String get theming_header => 'الهيدر';

  @override
  String get theming_preview => 'معاينة';

  @override
  String get theming_blend => 'الدمج';

  @override
  String get theming_fade => 'التلاشي';

  @override
  String get theming_subtitle => 'كل شاشة وكل لوحة بلونك';

  @override
  String get theming_reset => 'رجوع لألوان التطبيق';

  @override
  String get theming_screens => 'كل شاشة';

  @override
  String get theming_screen_home => 'الرئيسية';

  @override
  String get theming_screen_transactions => 'المعاملات';

  @override
  String get theming_screen_accounts => 'الحسابات';

  @override
  String get theming_screen_add => 'إضافة معاملة';

  @override
  String get theming_screen_certificates => 'الشهادات';

  @override
  String get theming_screen_gam3ya => 'الجمعية';

  @override
  String get theming_screen_more => 'المزيد';

  @override
  String get theming_screen_settings => 'الإعدادات';

  @override
  String get bill_pill => 'تقاسم فاتورة';

  @override
  String get bill_whoWasWith => 'مين كان معاك في الفاتورة';

  @override
  String get bill_hint =>
      'نصيبهم مبيتحسبش على تكلفتك. اللي اتدفع بيدخل حساب، واللي لسه عليهم بيبقى دين عليهم.';

  @override
  String get bill_addPerson => 'ضيف حد';

  @override
  String get bill_name => 'الاسم';

  @override
  String get bill_amount => 'المبلغ';

  @override
  String get bill_paid => 'دفعها';

  @override
  String get bill_owed => 'عليه ليك';

  @override
  String get bill_loan => 'عليك له';

  @override
  String get bill_paidInto => 'اتدفعت في';

  @override
  String get bill_chooseAccount => 'اختار حساب';

  @override
  String get bill_yourShare => 'نصيبك';

  @override
  String get bill_remove => 'امسح';

  @override
  String get bill_shares => 'مين كان في الفاتورة';

  @override
  String get detail_edit => 'تعديل';

  @override
  String get detail_duplicate => 'انسخ';

  @override
  String get detail_account => 'الحساب';

  @override
  String get detail_category => 'الفئة';

  @override
  String get detail_date => 'التاريخ';

  @override
  String get detail_fee => 'الرسوم';

  @override
  String get detail_note => 'ملاحظة';

  @override
  String get picker_splitCategories => 'قسّم على أكتر من فئة';

  @override
  String get picker_splitAccounts => 'قسّم على أكثر من حساب';

  @override
  String get picker_leftToAllocate => 'الباقي للتقسيم';

  @override
  String get picker_backToPick => 'اختيار واحد بدل التقسيم';

  @override
  String get picker_applySplit => 'قسّم';

  @override
  String get picker_modeMultiple => 'متعدد';

  @override
  String get picker_modeSingle => 'واحد';

  @override
  String get picker_leftShort => 'الباقي للتقسيم';

  @override
  String get picker_voidWarning =>
      'لو اخترت واحدة بس، التقسيم اللي عملته هيتلغي';

  @override
  String get picker_amount => 'المبلغ';

  @override
  String get picker_subcategories => 'الفئات الفرعية';

  @override
  String get picker_dateTimeTitle => 'التاريخ والوقت';

  @override
  String get picker_timeOfDay => 'الوقت';

  @override
  String get picker_am => 'ص';

  @override
  String get picker_periodAm => 'صباحاً';

  @override
  String get picker_periodPm => 'مساءً';

  @override
  String get picker_pm => 'م';

  @override
  String get picker_done => 'تم';

  @override
  String get split_summaryPrefix => 'مقسوم';

  @override
  String get card_instalmentsThisMonth => 'هذا الشهر، وفيه أقساط مستحقة';

  @override
  String get card_instalmentsNextMonthPaid =>
      'الشهر القادم، وقد سُدِّد هذا الشهر';

  @override
  String get card_instalmentsPastMonth => 'شهر سابق';

  @override
  String get card_instalmentsUpcomingMonth => 'شهر قادم';

  @override
  String card_instalmentsDueInMonth(String month) {
    return 'المستحق في $month';
  }

  @override
  String card_instalmentsNoneInMonth(String month) {
    return 'لا أقساط مستحقة في $month.';
  }

  @override
  String get debt_due => 'مستحق';

  @override
  String get debt_payment => 'دفعة';

  @override
  String get debt_movedMoney => 'حرّك رصيدًا';

  @override
  String get debt_noTransaction => 'بدون حركة';

  @override
  String debt_allWith(String name) {
    return 'كل الديون مع $name';
  }

  @override
  String get card_instalmentsDueLabel => 'المستحق هذا الشهر';

  @override
  String card_instalmentsPlansCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText خطة',
      many: '$countText خطة',
      few: '$countText خطط',
      two: 'خطتان',
      one: 'خطة واحدة',
      zero: 'لا خطط',
    );
    return '$_temp0';
  }

  @override
  String card_instalmentsRemainingOf(
      Object amount, num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText خطة',
      many: '$countText خطة',
      few: '$countText خطط',
      two: 'خطتين',
      one: 'خطة واحدة',
    );
    return 'فاضل $amount على $_temp0';
  }

  @override
  String card_instalmentsSetAsideMonths(String amount, String months) {
    return 'خصص $amount كل شهر على مدى $months أشهر';
  }

  @override
  String card_instalmentsSetAsideOneMonth(String amount) {
    return 'خصص $amount قبل الشهر القادم';
  }

  @override
  String card_instalmentsSetAsideTwoMonths(String amount) {
    return 'خصص $amount كل شهر على مدى شهرين';
  }

  @override
  String card_instalmentsSetAsideManyMonths(String amount, String months) {
    return 'خصص $amount كل شهر على مدى $months شهرًا';
  }

  @override
  String get card_instalmentsSetAsideDueNow => 'المتبقي كله مستحق هذا الشهر';

  @override
  String card_instalmentsRemainingLine(
      String remaining, String total, String month) {
    return 'فاضل $remaining من $total · آخر قسط $month';
  }

  @override
  String get calendar_forwardDue => 'المستحق في الثلاثين يومًا القادمة';

  @override
  String get payment_groupCashBank => 'نقد وبنك';

  @override
  String get payment_groupEwallets => 'محافظ إلكترونية';

  @override
  String get payment_groupSavings => 'مدخرات';

  @override
  String get payment_groupCardsPaylater => 'بطاقات ودفع آجل';

  @override
  String get position_empty =>
      'لسه مفيش بيانات. أول ما تسجل معاملة أو حساب، المركز بيبدأ يتحسب.';

  @override
  String get position_safeToSpend => 'تقدر تصرف';

  @override
  String position_nowLines(Object available, Object committed, Object days) {
    return 'متاح $available · محجوز $committed · قبل نهاية المهلة $days يوم';
  }

  @override
  String position_shortfall(Object amount) {
    return 'ناقص $amount قبل نهاية الخطة';
  }

  @override
  String get position_netWorth => 'صافي الثروة';

  @override
  String get position_reserve => 'الاحتياطي';

  @override
  String position_due30(Object amount, Object days) {
    return '$amount مستحق في $days يوم';
  }

  @override
  String position_due30Sub(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText التزام',
      many: '$countText التزام',
      few: '$countText التزامات',
      two: 'التزامين',
      one: 'التزام واحد',
    );
    return '$_temp0';
  }

  @override
  String get position_partBills => 'الفواتير';

  @override
  String get position_partInstalments => 'الأقساط';

  @override
  String get position_partLoans => 'القروض';

  @override
  String get position_partOwed => 'اللي عليك للناس';

  @override
  String get position_partSavings => 'الادخار والجمعيات';

  @override
  String get position_spent => 'المصروف';

  @override
  String get position_transfers => 'تحويلات';

  @override
  String get position_income => 'الدخل';

  @override
  String get position_biggestExpense => 'أكبر مصروف';

  @override
  String get position_fullAnalysis => 'التحليل الكامل';

  @override
  String get position_available => 'المتاح';

  @override
  String get position_committed => 'المحجوز';

  @override
  String position_until(Object date) {
    return 'قبل $date';
  }

  @override
  String get position_lowest => 'أقل نقطة';

  @override
  String position_assumedNoPayout(Object name) {
    return '$name: الجمعية مش محسوب إنها بتدفع';
  }

  @override
  String position_leftOutNoTurn(Object name) {
    return '$name: مفيش شهر دور، فاتستبعدت';
  }

  @override
  String get position_cash => 'الكاش';

  @override
  String get position_gold => 'الدهب';

  @override
  String get position_assets => 'الأصول';

  @override
  String get position_certificates => 'الشهادات';

  @override
  String get position_lent => 'فلوس ليك عند الناس';

  @override
  String get position_overdrawnAccounts => 'حسابات مكشوفة';

  @override
  String get position_cards => 'البطاقات';

  @override
  String get position_loans => 'القروض';

  @override
  String get position_instalments => 'الأقساط';

  @override
  String get position_circles => 'الجمعيات';

  @override
  String get position_savingsGoals => 'مدخرات الأهداف';

  @override
  String get position_totalAssets => 'إجمالي الأصول';

  @override
  String get position_borrowed => 'فلوس عليك لناس';

  @override
  String get position_totalLiabilities => 'إجمالي الالتزامات';

  @override
  String get position_circlesNotCounted =>
      'الجمعيات (مش محسوبة في صافي الثروة)';

  @override
  String get position_addAsset => 'إضافة أصل';

  @override
  String position_itemsCount(num count, Object countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText بند',
      many: '$countText بند',
      few: '$countText بنود',
      two: 'بندين',
      one: 'بند واحد',
    );
    return '$_temp0';
  }

  @override
  String get position_variable => 'المتوقع للمعيشة';

  @override
  String get position_nothingThatDay => 'مفيش حاجة اليوم ده';

  @override
  String get position_tab => 'المركز';

  @override
  String get position_title => 'المركز المالي';

  @override
  String get position_subtitle => 'اللي في إيدك، واللي جاي، واللي فات';

  @override
  String get position_bandNow => 'الآن';

  @override
  String get position_bandNext => 'الجاي';

  @override
  String get position_bandPast => 'اللي فات';

  @override
  String get backup_importFromCashew => 'استيراد من كاشيو (‎.sql أو ‎.csv)';

  @override
  String get settings_sectionDisplay => 'العرض';

  @override
  String get settings_sectionTransactions => 'المعاملات';

  @override
  String get settings_sectionData => 'البيانات والنسخ الاحتياطي';

  @override
  String get settings_sectionSecurity => 'الأمان';

  @override
  String get settings_reminders => 'التنبيهات';

  @override
  String get settings_remindersCards => 'البطاقات';

  @override
  String get settings_remindersCardsSub => 'تذكير قبل ميعاد سداد البطاقة';

  @override
  String get settings_remindersLoans => 'القروض';

  @override
  String get settings_remindersLoansSub => 'تذكير قبل قسط القرض';

  @override
  String get settings_remindersCertificates => 'الشهادات';

  @override
  String get settings_remindersCertificatesSub => 'تذكير عند استحقاق العائد';

  @override
  String get settings_remindersRecurring => 'الدفعات المتكررة';

  @override
  String get settings_remindersRecurringSub =>
      'تذكير عند استحقاق أي دفعة متكررة';

  @override
  String get settings_remindersLended => 'الفلوس اللي ليك وعليك';

  @override
  String get settings_remindersLendedSub => 'تذكير عند استحقاق السداد';

  @override
  String get settings_reminderLead => 'التذكير قبلها';

  @override
  String settings_reminderLeadDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبلها بـ $countText أيام',
      one: 'قبلها بيوم',
    );
    return '$_temp0';
  }

  @override
  String get settings_testNotification => 'إشعار تجريبي';

  @override
  String get settings_testNotificationSub =>
      'يتأكد إن الإشعارات شغالة على الموبايل';

  @override
  String get settings_testNotificationSent => 'اتبعت إشعار دلوقتي';

  @override
  String get settings_testNotificationBlocked =>
      'الإشعارات مقفولة من إعدادات الموبايل';

  @override
  String get settings_dataCounts => 'بياناتك';

  @override
  String settings_dataCountsLine(String tx, String accounts, String cats) {
    return '$tx معاملة · $accounts حساب · $cats فئة';
  }

  @override
  String get settings_suggestCategory => 'اقتراح الفئة من الملاحظة';

  @override
  String get settings_suggestCategorySub => 'من سجلك أنت، على الجهاز';

  @override
  String get settings_appLock => 'قفل التطبيق';

  @override
  String get settings_appLockSub => 'رقم سري عند فتح التطبيق';

  @override
  String get settings_appLockDelay => 'يقفل بعد';

  @override
  String settings_appLockDelayMinutes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText دقائق',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get settings_pinSet => 'تعيين رقم سري';

  @override
  String get settings_pinChange => 'تغيير الرقم السري';

  @override
  String get settings_pinTitle => 'الرقم السري';

  @override
  String get settings_pinConfirm => 'أكد الرقم السري';

  @override
  String get settings_pinWrong => 'الرقم السري غلط';

  @override
  String get settings_textSize => 'حجم الخط';

  @override
  String get settings_textSizeSub => 'حجم الأرقام والكلام في التطبيق';

  @override
  String get settings_textSizePreview => '١٢,٣٤٥.٦٧ ج.م';

  @override
  String get settings_defaultPeriod => 'الفترة الافتراضية';

  @override
  String get settings_defaultPeriodSub => 'الفترة اللي التطبيق يفتح عليها';

  @override
  String settings_ratesUpdated(String when) {
    return 'الأسعار محدّثة $when';
  }

  @override
  String get settings_ratesRefresh => 'تحديث الأسعار';

  @override
  String get settings_ratesNever => 'لسه ما اتحدّثتش';

  @override
  String get settings_backupState => 'النسخ التلقائي';

  @override
  String get settings_backupStateOff => 'مقفول';

  @override
  String settings_backupStateOn(String when) {
    return 'شغال · آخر نسخة $when';
  }

  @override
  String get settings_ageToday => 'النهارده';

  @override
  String get settings_ageYesterday => 'امبارح';

  @override
  String settings_ageDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText أيام',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String get settings_backupStaleNudge => 'نبّهني لو النسخة بقالها';

  @override
  String get settings_trashRetention => 'مدة الاحتفاظ في السلة';

  @override
  String settings_trashRetentionDays(String count) {
    return '$count يوم';
  }

  @override
  String get settings_keepFor => 'الاحتفاظ';

  @override
  String get settings_trashAuto => 'مسح العناصر القديمة تلقائياً';

  @override
  String get settings_trashAutoSub =>
      'العناصر الأقدم من المدة اللي تحت بتتمسح نهائياً';

  @override
  String get cashew_alreadyImportedTitle => 'هذا الملف سبق استيراده';

  @override
  String cashew_alreadyImportedBody(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كتب $countText سطرًا.',
      one: 'كتب سطرًا واحدًا.',
    );
    return '$_temp0';
  }

  @override
  String cashew_batchEditedRows(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText سطرًا منها عدّلتها بعد الاستيراد.',
      one: 'سطر واحد منها عدّلته بعد الاستيراد.',
    );
    return '$_temp0';
  }

  @override
  String get cashew_batchFoundTitle =>
      'سطور من هذا الملف موجودة في سجلك بالفعل';

  @override
  String get cashew_batchFoundBody =>
      'اعتمدها لتُسجَّل كاستيراد واحد، أو استبدلها بهذا الاستيراد. لا يتغيّر شيء قبل أن تختار.';

  @override
  String get cashew_batchIdentical => 'مطابقة';

  @override
  String get cashew_batchOtherCategory => 'مسجّلة تحت تصنيف آخر';

  @override
  String get cashew_batchOtherAmount => 'بمبلغ مختلف';

  @override
  String get cashew_adopt => 'اعتماد هذه السطور';

  @override
  String get cashew_replace => 'استبدالها بهذا الاستيراد';

  @override
  String get cashew_cancel => 'إلغاء';

  @override
  String cashew_adopted(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اعتُمدت $countText سطرًا.',
      one: 'اعتُمد سطر واحد.',
    );
    return '$_temp0';
  }

  @override
  String get cashew_batchesTitle => 'الاستيرادات المحفوظة';

  @override
  String get cashew_batchesUnnamed => 'استيراد من كاشيو';

  @override
  String get cashew_batchRemove => 'حذف هذا الاستيراد';

  @override
  String get cashew_batchRemoveBody =>
      'تُحذف السطور التي كتبها هذا الاستيراد وتُعكس أرصدتها. أما السطور التي عدّلتها بعده فتبقى.';

  @override
  String cashew_batchRemoved(Object kept, Object removed) {
    return 'حُذف $removed، وبقي $kept سطرًا عدّلته.';
  }

  @override
  String get whatsNew_title => 'ما الجديد';

  @override
  String get whatsNew_silence => 'لا تُظهر مرة أخرى';

  @override
  String get whatsNew_done => 'تم';

  @override
  String get whatsNew_tour => 'جولة سريعة (اختياري)';

  @override
  String get whatsNew_skip => 'تخطي';

  @override
  String get whatsNew_next => 'التالي';

  @override
  String get whatsNew_finish => 'إنهاء';

  @override
  String get whatsNew_earlier => 'نسخ سابقة';

  @override
  String get whatsNew_moreInChangelog =>
      'النسخ الأقدم في الإعدادات › سجل التغييرات';

  @override
  String get whatsNew_signature => 'صنعه محمد أشرف';

  @override
  String get whatsNew_basedOn =>
      'مبني على Expensy من Mina Android، رخصة GPL-3.0';

  @override
  String get whatsNew_tourStep1Title => 'فقاعات الحسابات';

  @override
  String get whatsNew_tourStep1Body =>
      'كل فقاعة حساب. الأكبر يعني حصة أكبر من الإجمالي، والنسبة مكتوبة عليها. اضغط على واحدة لتفتحها.';

  @override
  String get whatsNew_tourStep2Title => 'الديون والسلف';

  @override
  String get whatsNew_tourStep2Body =>
      'مكان واحد بتبويبات: الكل، لي، عليّ، القروض. ضع الأشخاص في مجلدات مثل بيت العائلة.';

  @override
  String get whatsNew_tourOpenDebts => 'افتح الديون والسلف';

  @override
  String get whatsNew_tourStep3Title => 'البطاقات';

  @override
  String get whatsNew_tourStep3Body =>
      'افتح بطاقة لترى كشفها وتاريخ استحقاقها، والأقساط حسب الشهر، ومطابقة الرصيد إذا اختلف.';

  @override
  String get whatsNew_tourOpenAccounts => 'افتح الحسابات';

  @override
  String get whatsNew_tourStep4Title => 'الفلاتر';

  @override
  String get whatsNew_tourStep4Body =>
      'في حركة الفلوس، زر الفلتر فيه شرائح الحسابات والديون بنقاط ملوّنة، وحد أدنى وأقصى، وقسم تعديلات منفصل.';

  @override
  String get whatsNew_tourOpenTransactions => 'افتح حركة الفلوس';

  @override
  String get whatsNew_tourStep5Title => 'ارجع في أي وقت';

  @override
  String get whatsNew_tourStep5Body =>
      'من الإعدادات > عن التطبيق > ما الجديد تفتح هذه البطاقة مرة أخرى، والإعدادات > سجل التغييرات فيه كل النسخ.';

  @override
  String whatsNew_stepOf(String step, String total) {
    return 'خطوة $step من $total';
  }

  @override
  String whatsNew_changes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText تغيير',
      many: '$countText تغيير',
      few: '$countText تغييرات',
      two: 'تغييرين',
      one: 'تغيير واحد',
    );
    return '$_temp0';
  }

  @override
  String get whatsNew_kindAdded => 'مضاف';

  @override
  String get whatsNew_kindChanged => 'متغير';

  @override
  String get whatsNew_kindFixed => 'مصلح';

  @override
  String get whatsNew_kindRemoved => 'محذوف';

  @override
  String get lock_title => 'قرش مقفول';

  @override
  String get lock_subtitle => 'اكتب الأربع أرقام';

  @override
  String get lock_wrong => 'الرقم مش صح';

  @override
  String get lock_setTitle => 'اختار رقم سري';

  @override
  String get lock_setSubtitle => 'أربع أرقام، هيتسألوا في كل مرة التطبيق يفتح';

  @override
  String get lock_confirmTitle => 'كرر الرقم السري';

  @override
  String get lock_confirmSubtitle => 'اكتب نفس الأربع أرقام تاني';

  @override
  String get lock_mismatch => 'الرقمين مش زي بعض';

  @override
  String get settings_appLockChange => 'تغيير الرقم السري';

  @override
  String get settings_appLockRecovery =>
      'الرقم السري مفيش طريقة ترجعه. القفل مش بيتكتب في النسخة الاحتياطية، فإعادة التثبيت واسترجاع نسخة بيرجع التطبيق مفتوح.';

  @override
  String get settings_textSizeSmall => 'صغير';

  @override
  String get settings_textSizeNormal => 'عادي';

  @override
  String get settings_textSizeLarge => 'كبير';

  @override
  String get settings_periodAsLeft => 'زي ما سبتها';

  @override
  String get settings_periodThisMonth => 'الشهر ده';

  @override
  String settings_periodLast30(String count) {
    return 'آخر $count يوم';
  }

  @override
  String get settings_periodAll => 'كل الوقت';

  @override
  String get presets_title => 'النماذج الجاهزة';

  @override
  String presets_count(String count) {
    return '$count نموذج';
  }

  @override
  String get presets_filterAll => 'الكل';

  @override
  String get presets_duplicate => 'نسخة';

  @override
  String get presets_deleteTitle => 'تحذف النموذج ده؟';

  @override
  String presets_deleteBody(String title) {
    return '«$title» هيتشال. تقدر ترجعه فورًا بعدها.';
  }

  @override
  String get presets_emptyWhat =>
      'النموذج الجاهز بيحفظ معاملة بتعملها كتير، فتبقى ضغطة واحدة بدل فورم.';

  @override
  String get presets_seeAll => 'شوف الكل';

  @override
  String get common_delete => 'حذف';

  @override
  String get presets_starterCoffee => 'قهوة';

  @override
  String get presets_starterTransport => 'مواصلات';

  @override
  String get presets_starterGroceries => 'سوبر ماركت';

  @override
  String get presets_starterInternet => 'إنترنت';

  @override
  String get presets_amountFixed => 'مبلغ ثابت';

  @override
  String get presets_amountAsk => 'اسأل كل مرة';

  @override
  String get presets_note => 'ملاحظة (اختياري)';

  @override
  String get presets_saveAsTemplate => 'حفظ كنموذج';

  @override
  String get bank_title => 'رسائل البنك';

  @override
  String get bank_settingsTitle => 'رسائل البنك';

  @override
  String get bank_settingsSubtitle =>
      'اقرأ رسائل البنك عن البطاقة، وراجع ما فهمه التطبيق منها';

  @override
  String get bank_introTitle => 'التطبيق يقرأ ما أرسله البنك إليك';

  @override
  String get bank_introBody =>
      'كل رسالة من مرسل تضيفه أدناه تُحفظ كما وصلت تمامًا، ويُقرأ منها المبلغ والعملة ونوع العملية (خصم أم سداد) وآخر أربعة أرقام في البطاقة والتاجر والتاريخ. ولا يُضاف شيء إلى حساباتك قبل أن تقبل الرسالة في شاشة المراجعة.';

  @override
  String get bank_introLimit =>
      'لا يرى التطبيق إلا الرسائل التي تصل إلى هذا الهاتف، ومن المرسلين الذين تسمّيهم هنا فقط. والرسالة التي تصل والهاتف مغلق، أو التي لم يرسلها البنك أصلًا، لا يمكن قراءتها.';

  @override
  String get bank_permissionTitle => 'قراءة الرسائل';

  @override
  String get bank_permissionOn =>
      'التطبيق مسموح له بقراءة الرسائل، ولا يقرأ إلا من المرسلين المذكورين أدناه.';

  @override
  String get bank_permissionOff =>
      'لا يستطيع التطبيق قراءة الرسائل بعد. سيسألك أندرويد مرة واحدة، ولا يحفظ التطبيق شيئًا قبل موافقتك.';

  @override
  String get bank_permissionGranted => 'مسموح';

  @override
  String get bank_allow => 'السماح بقراءة الرسائل';

  @override
  String get bank_sendersTitle => 'رسائل مَن هي رسائل البنك';

  @override
  String get bank_sendersSub =>
      'أضف المعرّف الذي يوقّع به البنك رسائله، مثل CIB، أو الرقم الذي يرسل منه. والمطابقة تتجاهل المسافات والشرطات ومقدمة الدولة.';

  @override
  String get bank_senderHint => 'CIB أو رقم';

  @override
  String get bank_addSender => 'إضافة مرسل';

  @override
  String get bank_noSenders =>
      'لم يُضف مرسل بعد. ويبقى القارئ متوقفًا حتى تضيف واحدًا.';

  @override
  String get bank_scanNow => 'اقرأ الرسائل الآن';

  @override
  String get bank_scanning => 'جارٍ القراءة…';

  @override
  String get bank_scanNothingNew => 'لا توجد رسالة جديدة من هؤلاء المرسلين.';

  @override
  String get bank_reviewTitle => 'المراجعة';

  @override
  String get bank_reviewShowDecided => 'إظهار الرسائل المبتوت فيها';

  @override
  String bank_reviewPending(int count) {
    return 'رسائل في انتظار قرارك: $count';
  }

  @override
  String get bank_reviewNonePending => 'لا شيء في انتظار قرار';

  @override
  String get bank_reviewRule =>
      'القبول يكتب المعاملة التي تصفها الرسالة. والرفض لا يكتب شيئًا، ويُبقي الرسالة خارج القراءة التالية.';

  @override
  String get bank_reviewEmpty =>
      'لا توجد رسالة في الانتظار. اقرأ الرسائل من الشاشة السابقة.';

  @override
  String get bank_reviewEmptyAll => 'لم تُقرأ أي رسالة بعد.';

  @override
  String bank_reviewWithCount(int count) {
    return 'راجع الرسائل ($count)';
  }

  @override
  String get bank_reviewAll => 'افتح شاشة المراجعة';

  @override
  String get bank_accept => 'قبول';

  @override
  String get bank_reject => 'رفض';

  @override
  String get bank_stateAccepted => 'مقبولة';

  @override
  String get bank_stateRejected => 'مرفوضة';

  @override
  String get bank_factAmount => 'المبلغ';

  @override
  String get bank_factCard => 'البطاقة';

  @override
  String get bank_factMerchant => 'التاجر';

  @override
  String get bank_factDate => 'التاريخ';

  @override
  String get bank_factMinimum => 'الحد الأدنى';

  @override
  String get bank_factDue => 'تاريخ السداد';

  @override
  String get bank_notUnderstood =>
      'لم يُفهم من هذه الرسالة ما يكفي لكتابة معاملة. ويمكن قبولها أو رفضها رغم ذلك.';

  @override
  String get bank_kindCharge => 'خصم على البطاقة';

  @override
  String get bank_kindPayment => 'سداد إلى البطاقة';

  @override
  String get bank_kindStatement => 'كشف حساب';

  @override
  String get bank_kindUnknown => 'رسالة غير معروفة';

  @override
  String get bank_decidedRejected => 'رُفضت. ولم يُكتب شيء.';

  @override
  String get bank_decidedEntry => 'قُبلت. وأُضيفت المعاملة إلى البطاقة.';

  @override
  String get bank_decidedAlready =>
      'قُبلت. هذا المبلغ مسجّل بالفعل في ذلك اليوم، فلم يُضف شيء.';

  @override
  String get bank_decidedNeedsAccount =>
      'البطاقة التي تذكرها الرسالة غير موجودة في التطبيق. ولم يُكتب شيء.';

  @override
  String get bank_decidedNothing => 'قُبلت. وهذه الرسالة لا تضيف معاملة.';

  @override
  String get bank_statementSourceBank => 'من البنك';

  @override
  String get bank_statementSourceTyped => 'مكتوب بيدك';

  @override
  String get bank_statementSourceCalculated => 'محسوب';

  @override
  String get bank_kindTransfer => 'تحويل بين حساباتك';

  @override
  String get bank_factFrom => 'من';

  @override
  String get bank_factTo => 'إلى';

  @override
  String get bank_factFee => 'الرسوم';

  @override
  String get bank_transferUnclear =>
      'هذه الرسالة تُقرأ كتحويل، لكن أحد الطرفين ليس حسابًا في التطبيق. ولا يُكتب شيء قبل أن تختار الحساب.';

  @override
  String get bank_edit => 'تعديل';

  @override
  String get bank_decidedTransfer => 'قُبلت. وكُتب التحويل، ورسومه داخله.';

  @override
  String get bank_decidedNeedsDestination =>
      'لم يُكتب شيء: هذه الرسالة تُقرأ كتحويل، فيجب اختيار الحسابين أولًا.';

  @override
  String get bank_editTitle => 'تعديل المعاملة';

  @override
  String get bank_editAmount => 'المبلغ';

  @override
  String get bank_editDescription => 'الوصف';

  @override
  String get bank_editAccount => 'الحساب';

  @override
  String get bank_editTransfer => 'هذا تحويل';

  @override
  String get bank_editTransferSub =>
      'مال ينتقل بين حسابين لك، لا دفعة إلى شخص آخر.';

  @override
  String get bank_editToAccount => 'الحساب المستقبِل';

  @override
  String get bank_editFee => 'الرسوم';

  @override
  String get bank_editFeeSub => 'تبقى داخل التحويل، ولا تصير صفًا مستقلًا.';

  @override
  String get bank_editCategory => 'التصنيف';

  @override
  String get bank_editDate => 'التاريخ';

  @override
  String get bank_editSave => 'حفظ';

  @override
  String get bank_editNotePending =>
      'تبقى الرسالة في المراجعة بهذه القيم حتى تقبلها.';

  @override
  String get bank_editNoteAccepted =>
      'الحفظ يعيد كتابة المعاملة التي كتبتها هذه الرسالة. والمعاملة القديمة تذهب إلى المهملات، فيمكن استرجاعها.';

  @override
  String get bank_labSwitch => 'قارئ رسائل البنك';

  @override
  String get bank_labSwitchSub =>
      'اقرأ رسائل البنك وراجع ما فهمه التطبيق قبل أن يُكتب شيء';

  @override
  String get bank_pairExact => 'تحويل واحد، من رسالتيه';

  @override
  String get bank_pairProbable => 'تحويل على الأرجح، مع رسوم';

  @override
  String get bank_pairConfirm => 'هذا تحويل واحد';

  @override
  String get bank_decidedNeedsCategory =>
      'لم يُكتب شيء: هذا الخصم يحتاج تصنيفًا أولًا.';

  @override
  String get bank_mapTitle => 'الحساب الذي يخص كل مرسل';

  @override
  String get bank_mapSub =>
      'يُستعمل حين لا تحمل الرسالة آخر أربعة أرقام في البطاقة. والرسالة التي لا يمكن تحديد حسابها تبقى في المراجعة.';

  @override
  String get bank_mapNone => 'غير محدد';

  @override
  String get bank_gapTitle => 'الفارق الزمني للتحويل';

  @override
  String get bank_gapSub =>
      'مال يخرج من حساب ويصل إلى حساب آخر بالمبلغ نفسه داخل هذا الفارق يُعدّ تحويلًا واحدًا.';

  @override
  String get bank_scanWindowTitle => 'إلى أي مدى تعود القراءة الأولى';

  @override
  String get bank_scanWindowSub =>
      'القراءة الأولى قائمة تحتاج إلى مراجعة، فلا تبدأ من أول التاريخ.';

  @override
  String bank_months(String count) {
    return '$count شهرًا';
  }

  @override
  String bank_minutes(String count) {
    return '$count دقيقة';
  }

  @override
  String bank_hours(String count) {
    return '$count ساعة';
  }

  @override
  String get bank_clearTitle => 'حذف الرسائل التي حسمتها';

  @override
  String get bank_clearSub =>
      'يحذف الرسائل التي حسمتها، المقبولة أو المرفوضة. أما المعاملات التي كتبتها فتبقى.';

  @override
  String bank_cleared(String count) {
    return 'حُذفت $count رسالة.';
  }

  @override
  String get bank_unitMonthOne => 'شهر';

  @override
  String get bank_unitMonthFew => 'أشهر';

  @override
  String get bank_unitMonthMany => 'شهرًا';

  @override
  String get bank_unitHourOne => 'ساعة';

  @override
  String get bank_unitHourFew => 'ساعات';

  @override
  String get bank_unitHourMany => 'ساعة';

  @override
  String get bank_unitMinuteOne => 'دقيقة';

  @override
  String get bank_unitMinuteFew => 'دقائق';

  @override
  String get bank_unitMinuteMany => 'دقيقة';

  @override
  String get bank_unitMessageOne => 'رسالة';

  @override
  String get bank_unitMessageFew => 'رسائل';

  @override
  String get bank_unitMessageMany => 'رسالة';

  @override
  String get bank_reviewPendingPrefix => 'في انتظار قرارك:';

  @override
  String get bank_unitMonthTwo => 'شهران';

  @override
  String get bank_unitHourTwo => 'ساعتان';

  @override
  String get bank_unitMinuteTwo => 'دقيقتان';

  @override
  String get bank_unitMessageTwo => 'رسالتان';

  @override
  String get bank_decidedStatementMessage =>
      'قُبلت. ولم يُكتب شيء: كشف حسابك يصلك على بريدك الإلكتروني، فالمبلغ على البطاقة هو ما تكتبه بنفسك.';

  @override
  String get bank_statementByEmail =>
      'هذه رسالة كشف حساب. والكشف يصلك على بريدك الإلكتروني، فمبلغ البطاقة هو ما تكتبه بنفسك، والقبول لا يكتب شيئًا.';

  @override
  String get bank_statementEntryTitle => 'مبلغ الكشف';

  @override
  String get bank_statementEntryIntro =>
      'يصلك كشف الحساب على بريدك الإلكتروني. اكتب المبلغ هنا مع الكشف الذي يخصه، وتعرضه صفحة البطاقة ما دام هذا الكشف هو المفتوح، ثم تعود إلى حسابها الخاص بعد انتهاء الدورة.';

  @override
  String get bank_statementEntryAmount => 'مبلغ الكشف';

  @override
  String get bank_statementEntryDate => 'تاريخ الكشف';

  @override
  String get bank_statementEntrySave => 'حفظ';

  @override
  String get bank_statementEntryClear => 'إزالته واستخدام المبلغ المحسوب';

  @override
  String bank_statementEntryCalculated(String amount) {
    return 'مبلغ التطبيق المحسوب الآن: $amount';
  }

  @override
  String get bank_statementEditHint => 'اضغط لكتابة مبلغ الكشف';
}
