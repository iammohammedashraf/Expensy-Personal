// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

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
  String get appTitle => 'Дорогой';

  @override
  String get settings_title => 'Настройки';

  @override
  String get settings_appearance => 'Внешний вид';

  @override
  String get settings_theme => 'Тема';

  @override
  String get settings_system => 'Система';

  @override
  String get settings_light => 'Светлая';

  @override
  String get settings_dark => 'Темная';

  @override
  String get settings_amoledTitle => 'Чистый черный (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'Включает черный фон в темном режиме';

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
  String get settings_systemDefault => 'Системный по умолчанию';

  @override
  String get settings_dynamicColor => 'Динамический цвет';

  @override
  String get settings_dynamicColorSubtitle =>
      'Использовать системные цвета обоев';

  @override
  String get settings_accentColor => 'Акцентный цвет';

  @override
  String get settings_accentColorSubtitle =>
      'Выберите исходный цвет для приложения';

  @override
  String get settings_appFont => 'Шрифт приложения';

  @override
  String get settings_currency => 'Валюта';

  @override
  String get settings_defaultCurrency => 'Валюта по умолчанию';

  @override
  String get settings_preferences => 'Предпочтения';

  @override
  String get settings_weekStartsOn => 'Неделя начинается';

  @override
  String get settings_monday => 'Понедельник';

  @override
  String get settings_sunday => 'Воскресенье';

  @override
  String get settings_hideBalance => 'Скрыть баланс';

  @override
  String get settings_hideBalanceSubtitle => 'Показывать ••••• вместо сумм';

  @override
  String get settings_language => 'Язык';

  @override
  String get settings_profile => 'Профиль';

  @override
  String get settings_displayName => 'Отображаемое имя';

  @override
  String get settings_notSet => 'Не установлено';

  @override
  String get settings_about => 'О приложении';

  @override
  String get settings_version => 'Версия';

  @override
  String get settings_privacy => 'Конфиденциальность';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Все данные хранятся локально — 100 % в автономном режиме';
  }

  @override
  String get settings_github => 'Гитхаб';

  @override
  String get settings_githubSubtitle => 'Просмотреть исходный код';

  @override
  String get settings_developer => 'Разработчик';

  @override
  String get settings_developerSubtitle =>
      'Узнайте больше о проектах Mina Android';

  @override
  String get settings_githubProfile => 'Профиль GitHub';

  @override
  String get settings_developerWebsite => 'Веб-сайт разработчика';

  @override
  String get settings_close => 'Закрыть';

  @override
  String get settings_yourName => 'Ваше имя';

  @override
  String get settings_cancel => 'Отменить';

  @override
  String get settings_save => 'Сохранить';

  @override
  String recurring_expenses(Object count) {
    return 'Расходы ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Доход ($count)';
  }

  @override
  String get recurring_monthly => 'Ежемесячно';

  @override
  String get recurring_weekly => 'Еженедельно';

  @override
  String get recurring_noRecurringExpenses => 'Никаких периодических расходов';

  @override
  String get recurring_noRecurringIncome => 'Нет постоянного дохода';

  @override
  String get recurring_addExpense => 'Добавить расходы';

  @override
  String get recurring_addIncome => 'Добавить доход';

  @override
  String get recurring_tapPlusToAddOne => 'Нажмите +, чтобы добавить';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'С $date · Продолжается';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid из $total оплачено';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Итого: $amount';
  }

  @override
  String get recurring_overdue => 'Просрочено!';

  @override
  String get recurring_dueToday => 'Срок оплаты сегодня';

  @override
  String recurring_dueInDays(Object days) {
    return 'Через $days д.';
  }

  @override
  String get recurring_edit => 'Редактировать';

  @override
  String get recurring_skipBtn => 'Пропустить';

  @override
  String recurring_nextDate(Object date) {
    return 'След.: $date';
  }

  @override
  String get recurring_pay => 'Платить';

  @override
  String get recurring_del => 'Дель';

  @override
  String recurring_historyCount(Object count) {
    return 'История ($count)';
  }

  @override
  String get recurring_paymentHistory => 'История платежей';

  @override
  String get recurring_notificationPermissionDenied =>
      'Разрешение на уведомление отклонено. Включите его в «Настройки» → «Приложения» → «Дорогие» → «Уведомления».';

  @override
  String get recurring_remindMeAt => 'Напомните мне';

  @override
  String get recurring_editRecurring => 'Редактировать Повторяющиеся';

  @override
  String get recurring_addRecurring => 'Добавить регулярный платеж';

  @override
  String get recurring_name => 'Имя';

  @override
  String get recurring_amountPerPayment => 'Сумма платежа';

  @override
  String recurring_firstDate(Object date) {
    return 'Первая: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Последний: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing =>
      'Без последнего платежа (текущий)';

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
  String get accounts_refreshExchangeRates => 'Обновить курсы валют';

  @override
  String get accounts_noAccounts => 'Нет аккаунтов';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Нажмите +, чтобы добавить свою первую учетную запись';

  @override
  String get accounts_fetchingExchangeRates => 'Получение курсов валют…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Курсы валют недоступны (оффлайн). Балансы показаны в национальной валюте.';

  @override
  String get accounts_unknown => 'Неизвестно';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Цены обновлены $timeStr · Нажмите ↺, чтобы обновить';
  }

  @override
  String get accounts_goldCaps => 'ЗОЛОТО';

  @override
  String get accounts_balance => 'Баланс';

  @override
  String get accounts_income => 'Доход';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Расход';

  @override
  String get accounts_txs => 'Передача';

  @override
  String get accounts_value => 'Значение';

  @override
  String get accounts_karat => 'Карат';

  @override
  String accounts_pure(Object percentage) {
    return 'Чистота $percentage';
  }

  @override
  String get accounts_weightLabel => 'Вес';

  @override
  String get accounts_perGram => 'За грамм';

  @override
  String get accounts_bank => 'Банк';

  @override
  String get accounts_cash => 'Наличные';

  @override
  String get accounts_savings => 'Экономия';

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
  String get accounts_creditCard => 'Кредитная карта';

  @override
  String get accounts_eWallet => 'Электронный кошелек';

  @override
  String get accounts_gold => 'Золото';

  @override
  String get accounts_editAccount => 'Редактировать учетную запись';

  @override
  String get accounts_addAccount => 'Добавить новую учетную запись';

  @override
  String get accounts_accountName => 'Имя учетной записи';

  @override
  String get accounts_weightInGrams => 'Вес в граммах';

  @override
  String get accounts_initialBalance => 'Начальный баланс';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Не будет учитываться при подсчете общего количества данных на главном экране';

  @override
  String get accounts_saveChanges => 'Сохранить изменения';

  @override
  String get accounts_addAccountBtn => 'Добавить учетную запись';

  @override
  String get accounts_fetchingGoldPrice => 'Получение цены на золото…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Цена на золото недоступна — проверьте подключение';

  @override
  String lended_person_owesYou(Object name) {
    return '$name должен вам';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Вы должны $name';
  }

  @override
  String get lended_person_allSettledUp => 'Все улажено';

  @override
  String get lended_person_noRecordsYet => 'Пока нет записей';

  @override
  String get lended_person_tapPlusToLog =>
      'Нажмите +, чтобы зарегистрировать деньги, одолженные или взятые в долг';

  @override
  String get lended_person_name => 'Имя';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Примечания (необязательно)';

  @override
  String get lended_person_lent => 'Великий пост';

  @override
  String get lended_person_borrowed => 'Заимствованный';

  @override
  String get lended_person_overdue => 'Просрочено!';

  @override
  String lended_person_due(Object date) {
    return 'Срок $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Напоминание в $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Разрешение на уведомление отклонено. Включите его в «Настройки» → «Приложения» → «Дорогие» → «Уведомления».';

  @override
  String get lended_person_remindMeAtPrompt => 'Напомните мне';

  @override
  String get lended_person_editRecord => 'Редактировать запись';

  @override
  String get lended_person_addRecord => 'Добавить запись';

  @override
  String get lended_person_amount => 'Количество';

  @override
  String lended_person_dueColon(Object date) {
    return 'Срок: $date';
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
  String get lended_person_noDueDate => 'Нет срока сдачи';

  @override
  String get lended_person_setDueFirst => 'Сначала установите дату сдачи';

  @override
  String get lended_person_notifiedOnDue => 'Вы будете уведомлены о дате сдачи';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Получите уведомление, когда это наступит';

  @override
  String get lended_person_thatTimePassed =>
      'Сегодняшнее время уже прошло — вскоре вы получите уведомление.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'Уведомление сработает $date в $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Сохранить изменения';

  @override
  String get lended_person_addRecordBtn => 'Добавить запись';

  @override
  String get transactions_searchTransactions => 'Поиск транзакций...';

  @override
  String get transactions_all => 'Все';

  @override
  String get transactions_income => 'Доход';

  @override
  String get transactions_expenses => 'Расходы';

  @override
  String get transactions_lent => 'Великий пост';

  @override
  String get transactions_borrowed => 'Заимствованный';

  @override
  String get transactions_noTransactions => 'Нет транзакций';

  @override
  String get transactions_tapPlusToAddOne => 'Нажмите +, чтобы добавить';

  @override
  String get transactions_today => 'Сегодня';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Вчера';

  @override
  String transactions_lentTo(Object name) {
    return 'Одолжено $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Занято у $name';
  }

  @override
  String get transactions_unknown => 'Неизвестно';

  @override
  String transactions_due(Object date) {
    return 'Срок $date';
  }

  @override
  String get transactions_unsettled => 'Неустроенный';

  @override
  String get onboarding_restoreFailed =>
      'Восстановление не удалось: возможно, файл поврежден или не является дорогой резервной копией.';

  @override
  String get onboarding_continue => 'Продолжить';

  @override
  String get onboarding_getStarted => 'Начать';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Ваш личный 100% офлайн-трекер финансов.\nУ вас уже есть резервная копия с другого устройства или предыдущей установки?';
  }

  @override
  String get onboarding_restoring => 'Восстановление...';

  @override
  String get onboarding_chooseBackupFile => 'Выберите файл резервной копии';

  @override
  String get onboarding_letsGetYouSetUp => 'Давайте настроим';

  @override
  String get onboarding_yourName => 'Ваше имя';

  @override
  String get onboarding_accountName => 'Имя учетной записи';

  @override
  String get onboarding_bank => 'Банк';

  @override
  String get onboarding_cash => 'Наличные';

  @override
  String get onboarding_savings => 'Экономия';

  @override
  String get onboarding_credit => 'Кредит';

  @override
  String get onboarding_wallet => 'Кошелек';

  @override
  String get onboarding_startingBalance => 'Стартовый баланс';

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
      'Это заменит ВСЕ ваши текущие данные резервной копией.\nЭто невозможно отменить.';

  @override
  String get backup_whatsIncluded => 'Что включено';

  @override
  String get backup_backupDescription =>
      'Каждая резервная копия включает в себя все ваши данные — счета, транзакции, повторяющиеся платежи и историю их платежей/пропусков, бюджеты, элементы списка желаний, людей и записи, одолженных и взятых взаймы, активы, категории и настройки приложения.';

  @override
  String get backup_saving => 'Сохранение...';

  @override
  String get backup_saveBackup => 'Сохранить резервную копию';

  @override
  String get backup_restoring => 'Восстановление...';

  @override
  String get backup_restoreBackupBtn => 'Восстановить резервную копию';

  @override
  String get backup_restoreWarningText =>
      'Совместимо с резервными копиями из любой версии приложения. Отсутствующие поля заполняются безопасными значениями по умолчанию.';

  @override
  String get backup_included => 'включено';

  @override
  String get backup_accounts => 'Счета';

  @override
  String get backup_transactions => 'Транзакции';

  @override
  String get backup_recurringPayments => 'Регулярные платежи';

  @override
  String get backup_recurringHistory => 'Повторяющаяся история';

  @override
  String get backup_budgets => 'Бюджеты';

  @override
  String get backup_wishlist => 'Список желаний';

  @override
  String get backup_lentPeople => 'Одолженное/заимствованное — Люди';

  @override
  String get backup_lentRecords => 'Одолженные/заимствованные — записи';

  @override
  String get backup_assets => 'Активы';

  @override
  String get backup_categories => 'Категории';

  @override
  String get backup_settings => 'Настройки';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Резервная копия успешно сохранена:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Ошибка резервного копирования: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return '(обновлено с v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Данные успешно восстановлены!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Ошибка восстановления: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Восстановление не удалось: возможно, файл поврежден или не является дорогой резервной копией.';

  @override
  String get budget_noBudgetsYet => 'Бюджетов пока нет';

  @override
  String get budget_tapToAddBudget =>
      'Нажмите +, чтобы установить лимит расходов для каждой категории';

  @override
  String get budget_budgeted => 'В бюджете';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Остаток на расходы';

  @override
  String get budget_spent => 'Потрачено';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Превышение лимита';

  @override
  String get budget_unknown => 'Неизвестно';

  @override
  String get budget_weeklyLabel => 'Еженедельно';

  @override
  String get budget_monthlyLabel => 'Ежемесячно';

  @override
  String budget_overAmount(Object amount) {
    return 'Превышение $amount';
  }

  @override
  String budget_leftAmount(Object amount) {
    return 'Осталось $amount';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent использовано';
  }

  @override
  String get budget_editBudget => 'Изменить бюджет';

  @override
  String get budget_setBudget => 'Добавить новый бюджет';

  @override
  String get budget_budgetAmount => 'Сумма бюджета';

  @override
  String budget_previewFor(Object catName) {
    return 'Предварительный просмотр \\\"$catName\\\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Потрачено: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'из $amount';
  }

  @override
  String get budget_saveChanges => 'Сохранить изменения';

  @override
  String get budget_budget => 'Бюджет';

  @override
  String get budget_rollover => 'Перенос остатка (Конверты)';

  @override
  String get budget_rolloverDesc =>
      'Переносить неизрасходованный остаток или перерасход на следующий период';

  @override
  String get budget_rolloverBadge => 'Перенос';

  @override
  String budget_base(Object amount) {
    return 'Базовый: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Перенос ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Всего доступно: $amount';
  }

  @override
  String get budget_lastWeek => 'Прошлая неделя';

  @override
  String get pacing_dailyBudget => 'Безопасный расход';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Безопасный расход: $amount/день (осталось $days дн.)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Быстрый темп — ограничьте до $amount/день';
  }

  @override
  String get pacing_overPaced =>
      'Предупреждение о темпе — снизьте траты, чтобы уложиться в бюджет';

  @override
  String get pacing_budgetExhausted =>
      'Бюджет исчерпан — дневной лимит отсутствует';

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
  String get pacing_onTrack => 'По графику';

  @override
  String get pacing_fast => 'Быстрый темп';

  @override
  String get pacing_alert => 'Контроль темпа';

  @override
  String pacing_daysLeft(Object days) {
    return 'Осталось $days дн.';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Нажмите, чтобы установить лимит бюджета →';

  @override
  String get pacing_dailyAvgPace => 'Дневной темп';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / день';
  }

  @override
  String get calendar_title => 'Финансовый календарь';

  @override
  String get calendar_subtitle => 'Тепловая карта расходов и сроки платежей';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count дней без трат';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'День без расходов!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Отличная финансовая дисциплина: сегодня расходов нет.';

  @override
  String get calendar_billsDue => 'Предстоящие счета и подписки';

  @override
  String get calendar_loansDue => 'Сроки платежей по кредитам';

  @override
  String get calendar_forwardBills => 'Счета и подписки';

  @override
  String get calendar_forwardLoans => 'Платежи по кредитам';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Ожидаемые возвраты долгов';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Транзакции ($count)';
  }

  @override
  String get calendar_noActivity => 'В этот день операций и платежей не было';

  @override
  String get calendar_today => 'Сегодня';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Среднесуточно: $amount';
  }

  @override
  String get wrapped_title => 'Итоги Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Ваш итог за $month готов!';
  }

  @override
  String get wrapped_bannerSub =>
      'Нажмите, чтобы увидеть вашу финансовую историю';

  @override
  String get wrapped_theBigPicture => 'Общая картина';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Вот как двигались ваши деньги в $month';
  }

  @override
  String get wrapped_totalInflow => 'Всего доходов';

  @override
  String get wrapped_totalOutflow => 'Всего расходов';

  @override
  String get wrapped_netSavings => 'Чистые сбережения';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Норма сбережений: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Куда ушли деньги?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Главной категорией расходов была $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent от общих расходов';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Крупнейшая трата';

  @override
  String get wrapped_biggestSplurgeSub => 'Ваш самый крупный расход за месяц';

  @override
  String get wrapped_noSplurge =>
      'Без лишних трат! В этом месяце не было расходов.';

  @override
  String get wrapped_heroHabitTitle => 'Геройская привычка';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count дней без трат';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Вы провели $count дней с нулевыми тратами. Отличная финансовая дисциплина!';
  }

  @override
  String get wrapped_receiptTitle => 'Месячная выписка';

  @override
  String get wrapped_obscureToggle => 'Скрыть суммы для отправки';

  @override
  String get wrapped_showToggle => 'Показать суммы';

  @override
  String get wrapped_replay => 'Повторить историю';

  @override
  String get insights_other => 'Другое';

  @override
  String get insights_noDataYet => 'Данных пока нет';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Добавьте несколько транзакций, чтобы увидеть статистику';

  @override
  String get insights_thisMonthVsLastMonth =>
      'В этом месяце и в прошлом месяце';

  @override
  String get insights_dailyAverage => 'Среднее дневное значение';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'в день · исходя из $days дней в этом месяце';
  }

  @override
  String get insights_incomeVsExpenses => 'Доходы и расходы';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Доходы $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Расходы $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent сэкономлено в этом месяце';
  }

  @override
  String get insights_topSpendingCategories =>
      'Категории с наибольшими расходами';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent % от общего числа';
  }

  @override
  String get insights_biggestExpenseThisMonth =>
      'Самый большой расход в этом месяце';

  @override
  String get insights_categoryTrends =>
      'Тенденции категорий (по сравнению с прошлым месяцем)';

  @override
  String get insights_12MonthTrend => '12-месячный тренд';

  @override
  String get insights_incomeLabel => 'Доход';

  @override
  String get insights_expensesLabel => 'Расходы';

  @override
  String get categories_expenseLabel => 'Расход';

  @override
  String get categories_incomeLabel => 'Доход';

  @override
  String get categories_editCategory => 'Редактировать категорию';

  @override
  String get categories_addCategory => 'Добавить категорию';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Название категории';

  @override
  String get categories_saveChanges => 'Сохранить изменения';

  @override
  String get statistics_other => 'Другое';

  @override
  String get statistics_allAccounts => 'Все аккаунты';

  @override
  String get statistics_income => 'Доход';

  @override
  String get statistics_expenses => 'Расходы';

  @override
  String get statistics_expense => 'Расход';

  @override
  String get statistics_net => 'Чистая';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'Обзор за 6 месяцев · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Обзор за 6 месяцев';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent бюджета';
  }

  @override
  String get add_transaction_editTransaction => 'Редактировать транзакцию';

  @override
  String get add_transaction_addTransaction => 'Введите транзакцию';

  @override
  String get add_transaction_amount => 'Сумма';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount будет списано со счёта $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'счет';

  @override
  String get add_transaction_descriptionOptional => 'Описание (необязательно)';

  @override
  String get add_transaction_noteOptional => 'Примечание (необязательно)';

  @override
  String get add_transaction_saveChanges => 'Сохранить изменения';

  @override
  String get more_statistics => 'Статистика';

  @override
  String get more_statisticsSub => 'Графики и ежемесячные сводки';

  @override
  String get more_insights => 'Аналитика';

  @override
  String get more_insightsSub =>
      'Тенденции, средние значения и анализ категорий';

  @override
  String get more_currencyConverter => 'Конвертер валют';

  @override
  String get more_currencyConverterSub =>
      'Конвертируйте между валютами мгновенно';

  @override
  String get more_wishlist => 'Список желаний';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов',
      one: '1 пункт',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Деньги в долг';

  @override
  String more_lentMoneySub(Object count) {
    return '$count в выдаче';
  }

  @override
  String get more_assets => 'Активы';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активов',
      one: '1 актив',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Категории';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категорий',
      one: '1 категория',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Экспортные операции';

  @override
  String get more_exportTransactionsSub => 'Сохранить как Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Резервное копирование и восстановление';

  @override
  String get more_backupRestoreSub => 'Сохраните или загрузите данные';

  @override
  String get more_settings => 'Настройки';

  @override
  String get more_settingsSub => 'Тема, валюта и настройки';

  @override
  String get more_sectionTools => 'Финансовые инструменты';

  @override
  String get more_sectionAnalytics => 'Аналитика и отчеты';

  @override
  String get more_sectionPreferences => 'Настройки и данные';

  @override
  String home_greeting(Object name) {
    return 'Привет, $name 👋';
  }

  @override
  String get home_there => 'там';

  @override
  String get home_income => 'Доход';

  @override
  String get home_expenses => 'Расходы';

  @override
  String get home_net => 'Чистая';

  @override
  String get wishlist_noItems => 'Нет элементов в списке желаний';

  @override
  String get wishlist_noItemsSub =>
      'Нажмите +, чтобы добавить элементы, которые вы сохраняете';

  @override
  String get wishlist_editItem => 'Редактировать элемент';

  @override
  String get wishlist_addWishlistItem => 'Добавить элемент в список желаний';

  @override
  String get wishlist_itemName => 'Название предмета';

  @override
  String get wishlist_targetPrice => 'Целевая цена';

  @override
  String get wishlist_priorityLow => 'Низкий';

  @override
  String get wishlist_priorityMedium => 'Средний';

  @override
  String get wishlist_priorityHigh => 'Высокий';

  @override
  String get wishlist_notesOptional => 'Примечания (необязательно)';

  @override
  String get wishlist_saveChanges => 'Сохранить изменения';

  @override
  String get wishlist_addItem => 'Добавить элемент';

  @override
  String get wishlist_fundThisItem => 'Копить на товар';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent накоплено ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Цель достигнута — готово к покупке!';

  @override
  String get wishlist_buyNow => 'Купить сейчас';

  @override
  String get wishlist_purchaseTitle => 'Купить товар из вишлиста';

  @override
  String get wishlist_purchasePrompt =>
      'Хотите записать расход и списать сумму со счета?';

  @override
  String get wishlist_recordAndDeduct => 'Записать и списать';

  @override
  String get wishlist_markPurchasedOnly => 'Только отметить как купленное';

  @override
  String wishlist_itemPurchased(String name) {
    return '«$name» отмечено как купленное!';
  }

  @override
  String get wishlist_viewGoal => 'Открыть цель накопления';

  @override
  String savings_linkedWishlist(String item) {
    return 'Связано с вишлистом: $item';
  }

  @override
  String get lended_theyOweMe => 'Они мне должны';

  @override
  String get lended_iOweThem => 'Я им должен';

  @override
  String get lended_net => 'Чистая';

  @override
  String get lended_noOneYet => 'Еще никто';

  @override
  String get lended_noOneYetSub =>
      'Нажмите +, чтобы добавить человека, которому вы даете кредит или берете у него';

  @override
  String get lended_owesYou => 'Должен тебе';

  @override
  String get lended_youOwe => 'Вы обязаны';

  @override
  String get lended_settledUp => 'Урегулировано';

  @override
  String get lended_noActiveRecords => 'Нет активных записей';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активных записей',
      one: '1 активная запись',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Редактировать человека';

  @override
  String get lended_addPerson => 'Добавить человека';

  @override
  String get lended_name => 'Имя';

  @override
  String get lended_notesOptional => 'Примечания (необязательно)';

  @override
  String get lended_saveChanges => 'Сохранить изменения';

  @override
  String get assets_totalAssets => 'Итого активы';

  @override
  String get assets_items => 'Предметы';

  @override
  String get assets_noAssetsYet => 'Активов пока нет';

  @override
  String get assets_noAssetsYetSub =>
      'Нажмите +, чтобы добавить продукт или актив.';

  @override
  String get assets_editAsset => 'Редактировать актив';

  @override
  String get assets_addAsset => 'Добавить актив';

  @override
  String get assets_productAssetName => 'Название продукта/актива';

  @override
  String get assets_value => 'Значение';

  @override
  String get assets_notesOptional => 'Примечания (необязательно)';

  @override
  String get assets_saveChanges => 'Сохранить изменения';

  @override
  String get currency_converter_loadingRates => 'Загрузка курсов валют…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Курсы валют недоступны. Подключитесь к Интернету и синхронизируйте.';

  @override
  String get currency_converter_rateAgeJustNow => 'Только что';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return '$minutes мин назад';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '$hours ч назад';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return '$daysд назад';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Распространенные конверсии из $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'Откуда ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'Куда ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Курсы валют не загружены — сумма будет переведена как есть';

  @override
  String get transfer_amount => 'Сумма';

  @override
  String get transfer_noteOptional => 'Примечание (необязательно)';

  @override
  String get export_from => 'Из';

  @override
  String get export_to => 'К';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операций за период',
      one: '1 операция за период',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Сохранено: $path';
  }

  @override
  String get export_complete => 'Экспорт завершен';

  @override
  String get export_exporting => 'Экспорт...';

  @override
  String get export_exportAsExcel => 'Экспортировать в Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'Удалить \\\"$name\\\"? Это невозможно отменить.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Поиск по коду или названию...';

  @override
  String get accounts_accounts => 'Счета';

  @override
  String get accounts_totalBalance => 'Общий баланс';

  @override
  String get accounts_excluded => 'Исключено';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Цена на золото еще не загружена. Подождите и попробуйте снова.';

  @override
  String get accounts_accountType => 'Тип счета';

  @override
  String get accounts_currency => 'Валюта';

  @override
  String get accounts_goldPurityKarat => 'Проба золота (Карат)';

  @override
  String get accounts_weight => 'Вес';

  @override
  String get accounts_excludeFromTotalBala => 'Исключить из общего баланса';

  @override
  String get accounts_dontLinkToCard => 'Не связывать с картой';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Управлять балансом вручную и запретить привязку карт';

  @override
  String get accounts_color => 'Цвет';

  @override
  String get accounts_liveGoldValue => 'Текущая стоимость золота';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Введите вес выше, чтобы увидеть стоимость';

  @override
  String get add_transaction_expense => 'Расход';

  @override
  String get add_transaction_income => 'Доход';

  @override
  String get add_transaction_account => 'Счет';

  @override
  String get add_transaction_category => 'Категория';

  @override
  String get assets_assets => 'Активы';

  @override
  String get backup_restoreBackup => 'Восстановить резервную копию?';

  @override
  String get backup_cancel => 'Отмена';

  @override
  String get backup_replaceData => 'Заменить данные';

  @override
  String get backup_backupRestore => 'Резервное копирование и восстановление';

  @override
  String get backup_everythingAlways => 'Всё, всегда';

  @override
  String get backup_createBackup => 'Создать резервную копию';

  @override
  String get backup_saveAsJson => 'Сохранить как JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Экспортирует все данные приложения в переносимый файл';

  @override
  String get backup_restoreBackup_ => 'Восстановить резервную копию';

  @override
  String get backup_loadFromJson => 'Загрузить из JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Выбирает файл резервной копии и восстанавливает его';

  @override
  String get backup_thisOverwritesAllCur =>
      'Это перезапишет ВСЕ текущие данные.';

  @override
  String get budget_budgets => 'Бюджеты';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Превышен бюджет';

  @override
  String get budget_thisCategoryAlreadyH =>
      'В этой категории уже есть бюджет. Нажмите для редактирования.';

  @override
  String get budget_period => 'Период';

  @override
  String get budget_monthly => 'Ежемесячно';

  @override
  String get budget_weekly => 'Еженедельно';

  @override
  String get budget_category => 'Категория';

  @override
  String get categories_categories => 'Категории';

  @override
  String get categories_expense => 'Расход';

  @override
  String get categories_income => 'Доход';

  @override
  String get categories_color => 'Цвет';

  @override
  String get categories_icon => 'Иконка';

  @override
  String get categories_autoBasedOnName => 'Авто (на основе названия)';

  @override
  String get categories_expenseCategories => 'Категории расходов';

  @override
  String get categories_incomeCategories => 'Категории доходов';

  @override
  String get currency_converter_currencyConverter => 'Конвертер валют';

  @override
  String get currency_converter_amount => 'Сумма';

  @override
  String get currency_converter_convertedTo => 'Конвертировано в';

  @override
  String get export_exportTransactions => 'Экспорт транзакций';

  @override
  String get export_dateRange => 'Диапазон дат';

  @override
  String get export_formatExcelXlsx => 'Формат: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Экспорт в отчет PDF';

  @override
  String get export_formatPdf => 'Формат: Финансовый отчет PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Создание PDF...';

  @override
  String get export_pdfTitle => 'Финансовый отчет';

  @override
  String get export_pdfSummary => 'Общая сводка';

  @override
  String get export_pdfInflow => 'Всего доходов';

  @override
  String get export_pdfOutflow => 'Всего расходов';

  @override
  String get export_pdfNet => 'Чистые сбережения';

  @override
  String get export_pdfSavingsRate => 'Норма сбережений';

  @override
  String get export_pdfCategoryBreakdown => 'Распределение по категориям';

  @override
  String get export_pdfTransactions => 'Детализированные операции';

  @override
  String get export_pdfNetWorthBreakdown => 'Активы и обязательства';

  @override
  String get export_pdfShare => 'Поделиться отчетом';

  @override
  String get export_pdfPrint => 'Печать / Предпросмотр';

  @override
  String get export_pdfGeneratedBy =>
      'Создано в Expensy • Конфиденциально и офлайн';

  @override
  String get home_totalBalance => 'Общий баланс';

  @override
  String get home_accounts => 'Счета';

  @override
  String get home_recentTransactions => 'Последние транзакции';

  @override
  String get home_noTransactionsYet => 'Транзакций пока нет';

  @override
  String get home_add => 'Добавить';

  @override
  String get home_goodMorning => 'Доброе утро';

  @override
  String get home_goodAfternoon => 'Добрый день';

  @override
  String get home_goodEvening => 'Добрый вечер';

  @override
  String get home_transferAction => 'Перевод';

  @override
  String get home_converterAction => 'Конвертер';

  @override
  String get home_insightsAction => 'Аналитика';

  @override
  String get home_calendarAction => 'Календарь';

  @override
  String get home_forecastAction => 'Прогноз';

  @override
  String get home_manage => 'Управление';

  @override
  String get home_seeAll => 'Все';

  @override
  String get home_addAccount => 'Добавить счет';

  @override
  String get home_cards => 'Карты';

  @override
  String get home_addCard => 'Добавить карту';

  @override
  String get home_monthlyOverview => 'Ежемесячный обзор';

  @override
  String get home_savingsRate => 'Норма сбережений';

  @override
  String get insights_insights => 'Аналитика';

  @override
  String get lended_person_deletePerson => 'Удалить человека';

  @override
  String get lended_person_editPerson => 'Редактировать человека';

  @override
  String get lended_person_color => 'Цвет';

  @override
  String get lended_person_saveChanges => 'Сохранить изменения';

  @override
  String get lended_person_settled => 'УРЕГУЛИРОВАНО';

  @override
  String get lended_person_settle => 'Урегулировать';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Сначала установите дату погашения для включения напоминаний.';

  @override
  String get lended_person_iLent => 'Я одолжил';

  @override
  String get lended_person_iBorrowed => 'Я занял';

  @override
  String get lended_person_accountOptional => 'Счет (необязательно)';

  @override
  String get lended_person_dueDateReminder => 'Напоминание о сроке';

  @override
  String get lended_person_remindMeAt => 'Напомнить в';

  @override
  String get lended_person_active => 'Активен';

  @override
  String get lended_person_settled_ => 'Урегулировано';

  @override
  String get lended_lentMoney => 'Одолженные деньги';

  @override
  String get lended_overdue => 'ПРОСРОЧЕНО';

  @override
  String get lended_color => 'Цвет';

  @override
  String get more_more => 'Ещё';

  @override
  String get onboarding_back => 'Назад';

  @override
  String get onboarding_welcomeToExpensy => 'Добро пожаловать в Expensy!';

  @override
  String get onboarding_restoreABackup => 'Восстановить резервную копию';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Загрузить ранее сохраненный JSON файл Expensy';

  @override
  String get onboarding_or => 'или';

  @override
  String get onboarding_startFresh => 'Начать заново';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Сначала скажите, как к вам обращаться?';

  @override
  String get onboarding_defaultCurrency => 'Валюта по умолчанию';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Это будет использоваться во всем приложении.\nВы сможете изменить это позже в настройках.';

  @override
  String get onboarding_searchAllCurrencies => 'Поиск всех валют';

  @override
  String get onboarding_yourFirstAccount => 'Ваш первый счет';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Настройте ваш основной счет для начала отслеживания.';

  @override
  String get onboarding_accountType => 'Тип счета';

  @override
  String get onboarding_currency => 'Валюта';

  @override
  String get onboarding_color => 'Цвет';

  @override
  String get recurring_recurring => 'Регулярно';

  @override
  String get recurring_income => 'ДОХОД';

  @override
  String recurring_2D(String days) {
    return '−2д';
  }

  @override
  String get recurring_skipNextPayment => 'Пропустить следующий платеж?';

  @override
  String get recurring_cancel => 'Отмена';

  @override
  String get recurring_skip => 'Пропустить';

  @override
  String get recurring_noHistoryYet => 'Истории пока нет';

  @override
  String get recurring_expense => 'Расход';

  @override
  String get recurring_income_ => 'Доход';

  @override
  String get recurring_every => 'Каждые ';

  @override
  String get recurring_days => 'Дни';

  @override
  String get recurring_weeks => 'Недели';

  @override
  String get recurring_months => 'Месяцы';

  @override
  String get recurring_years => 'Годы';

  @override
  String get recurring_payments => 'Платежи';

  @override
  String get recurring_totalCost => 'Общая стоимость';

  @override
  String get recurring_account => 'Счет';

  @override
  String get recurring_category => 'Категория';

  @override
  String get recurring_paymentReminder => 'Напоминание о платеже';

  @override
  String get recurring_notificationWillFire =>
      'Уведомление сработает в следующую дату погашения в это время.';

  @override
  String get recurring_remind2DaysBefore => 'Напомнить за 2 дня';

  @override
  String get statistics_statistics => 'Статистика';

  @override
  String get statistics_expensesByCategory => 'Расходы по категориям';

  @override
  String get transactions_transactions => 'Транзакции';

  @override
  String get transactions_settled => 'Урегулировано';

  @override
  String get transfer_transfer => 'Перевод';

  @override
  String get transfer_from => 'ОТКУДА';

  @override
  String get transfer_to => 'КУДА';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Введите сумму, чтобы увидеть конвертацию';

  @override
  String get wishlist_wishlist => 'Список желаний';

  @override
  String get wishlist_priority => 'Приоритет';

  @override
  String get shared_widgets_delete => 'Удалить?';

  @override
  String get shared_widgets_cancel => 'Отмена';

  @override
  String get shared_widgets_delete_ => 'Удалить';

  @override
  String get shared_widgets_none => 'Нет';

  @override
  String get shared_widgets_selectCurrency => 'Выбрать валюту';

  @override
  String get main_home => 'Главная';

  @override
  String get main_transactions => 'Транзакции';

  @override
  String get main_recurring => 'Повторяющийся';

  @override
  String get main_accounts => 'Счета';

  @override
  String get main_budgets => 'Бюджеты';

  @override
  String get main_more => 'Подробнее';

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
  String get onboarding_chooseLanguage => 'Выберите язык';

  @override
  String get error_required => 'Это поле обязательно для заполнения';

  @override
  String recurring_subscriptions(Object count) {
    return 'Подписки ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Рассрочка ($count)';
  }

  @override
  String get recurring_recurringType => 'Повторяющийся тип';

  @override
  String get recurring_subscription => 'Подписка';

  @override
  String get recurring_installment => 'Рассрочка';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Рассрочка должна иметь окончательную дату платежа.';

  @override
  String get backup_importFromOtherApps => 'Импорт из других приложений';

  @override
  String get backup_importDescription =>
      'Импортируйте данные из поддерживаемых приложений';

  @override
  String get backup_importFromGreenStash => 'Импорт из GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Автоматическое резервное копирование';

  @override
  String get backup_dailyAutoBackup =>
      'Ежедневное автоматическое резервное копирование';

  @override
  String backup_runsDailyAt(String time) {
    return 'Ежедневно в $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Последняя копия: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Сохранение в: $path';
  }

  @override
  String get backup_changeTime => 'Изменить время';

  @override
  String get backup_changeFolder => 'Изменить папку';

  @override
  String get budget_budgetsAndGoals => 'Бюджеты и цели';

  @override
  String get onboarding_restoreGreenStash =>
      'Восстановление из GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Цель не найдена';

  @override
  String get savings_savedSoFar => 'Пока сохранено';

  @override
  String get savings_target => 'Цель';

  @override
  String savings_targetDate(String date) {
    return 'Целевая дата: $date';
  }

  @override
  String get savings_contribute => 'Внести свой вклад';

  @override
  String get savings_withdraw => 'Вывести';

  @override
  String get savings_noAccounts =>
      'Нет доступных аккаунтов. Пожалуйста, сначала добавьте учетную запись.';

  @override
  String get settings_budgetAlerts => 'Оповещения о бюджете';

  @override
  String get settings_budgetAlertsSub =>
      'Уведомлять о достижении бюджета или цели';

  @override
  String get settings_dailyReminder => 'Ежедневное напоминание';

  @override
  String get settings_dailyReminderSub =>
      'Напоминайте о ежедневной регистрации транзакций';

  @override
  String get settings_reminderTime => 'Время напоминания';

  @override
  String get settings_hapticFeedback => 'Тактильная обратная связь';

  @override
  String get settings_hapticFeedbackSub => 'Вибрация при взаимодействии';

  @override
  String get savings_saveGoal => 'Сохранить цель';

  @override
  String get more_loans => 'Займы и кредиты';

  @override
  String more_loansSub(num count) {
    return 'Активные кредиты';
  }

  @override
  String get loans_title => 'Займы и кредиты';

  @override
  String get loans_addLoan => 'Добавить кредит';

  @override
  String get loans_editLoan => 'Редактировать кредит';

  @override
  String get loans_loanName => 'Название кредита';

  @override
  String get loans_amount => 'Сумма';

  @override
  String get loans_startDate => 'Дата начала';

  @override
  String get loans_endDate => 'Дата окончания';

  @override
  String get loans_interestRateOptional => 'Процентная ставка (опционально)';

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
  String get loans_account => 'Связанный счет';

  @override
  String get loans_monthlyPayment => 'Ежемесячный платеж';

  @override
  String get loans_totalPayable => 'Всего к выплате';

  @override
  String get loans_remaining => 'Осталось';

  @override
  String get loans_paid => 'Выплачено';

  @override
  String get loans_logPayment => 'Внести платеж';

  @override
  String get loans_paymentReminder => 'Напоминание о платеже';

  @override
  String get loans_reminderDay => 'День напоминания';

  @override
  String get loans_notes => 'Заметки';

  @override
  String get loans_saveLoan => 'Сохранить кредит';

  @override
  String get loans_deleteLoan => 'Удалить кредит';

  @override
  String get loans_settled => 'Погашено';

  @override
  String loans_durationMonths(num count) {
    return 'Месяцев';
  }

  @override
  String get loans_paymentHistory => 'История платежей';

  @override
  String get loans_noPayments => 'Платежей пока нет';

  @override
  String get loans_outstandingDebt => 'Остаток долга';

  @override
  String get loans_monthlyObligation => 'Ежемесячный платеж';

  @override
  String get insights_loans => 'Кредиты';

  @override
  String get backup_loans => 'Кредиты';

  @override
  String get backup_loanPayments => 'Платежи по кредитам';

  @override
  String get more_yearlyAnalysis => 'Годовой анализ';

  @override
  String get more_yearlyAnalysisSub => 'Прогноз денежного потока по месяцах';

  @override
  String get yearly_title => 'Годовой анализ';

  @override
  String get yearly_recurringExp => 'Регулярные расходы';

  @override
  String get yearly_recurringInc => 'Регулярные доходы';

  @override
  String get yearly_loans => 'Платежи по кредитам';

  @override
  String get yearly_borrowed => 'Срок возврата долгов';

  @override
  String get yearly_lentDue => 'Ожидаемый возврат долгов';

  @override
  String get yearly_inflow => 'Доходы';

  @override
  String get yearly_outflow => 'Расходы';

  @override
  String get yearly_netFlow => 'Чистый поток';

  @override
  String get yearly_totalInflow => 'Всего доходов';

  @override
  String get yearly_totalOutflow => 'Всего расходов';

  @override
  String get yearly_netCashFlow => 'Чистый денежный поток';

  @override
  String get yearly_noData => 'Нет запланированных операций';

  @override
  String get yearly_noDataSub =>
      'Добавьте регулярные платежи или кредиты для просмотра прогноза';

  @override
  String get budget_addBudget => 'Добавить бюджет';

  @override
  String get budget_addGoal => 'Добавить финансовую цель';

  @override
  String get add_transaction_possibleDuplicate => 'Возможный дубликат';

  @override
  String get add_transaction_goBack => 'Назад';

  @override
  String get add_transaction_saveAnyway => 'Все равно сохранить';

  @override
  String get loans_confirmDeleteLoan =>
      'Вы уверены, что хотите удалить этот кредит и все платежи по нему?';

  @override
  String get loans_deletePayment => 'Удалить платеж';

  @override
  String get loans_confirmDeletePayment =>
      'Вы уверены, что хотите удалить эту запись о платеже?';

  @override
  String get split_transactions_title => 'Разделить категории';

  @override
  String get split_transactions_badge => 'Разделено';

  @override
  String get split_transactions_addSplit => 'Добавить часть';

  @override
  String get split_transactions_removeSplit => 'Удалить часть';

  @override
  String get split_transactions_allocated => 'Распределено';

  @override
  String get split_transactions_remaining => 'Остаток';

  @override
  String get split_transactions_fillRemaining => 'Заполнить остаток';

  @override
  String get split_transactions_breakdown => 'Детали разделения';

  @override
  String get split_transactions_mismatchError =>
      'Сумма частей должна быть равна общей сумме.';

  @override
  String get netWorth_title => 'Чистый капитал';

  @override
  String get netWorth_subtitle =>
      'Отслеживайте активы, обязательства и капитал со временем';

  @override
  String get netWorth_current => 'Текущий чистый капитал';

  @override
  String get netWorth_trend => 'Динамика чистого капитала';

  @override
  String get netWorth_totalAssets => 'Всего активов';

  @override
  String get netWorth_totalLiabilities => 'Всего обязательств';

  @override
  String get netWorth_liquidCash => 'Наличные и банковские счета';

  @override
  String get netWorth_goldValuation => 'Физическое золото';

  @override
  String get netWorth_fixedAssets => 'Имущество и инвестиции';

  @override
  String get netWorth_moneyLent => 'Одолженные деньги (Дебиторка)';

  @override
  String get netWorth_creditDebt => 'Кредитные карты и овердрафт';

  @override
  String get netWorth_loanDebt => 'Кредиты к выплате';

  @override
  String get netWorth_moneyBorrowed => 'Взятые в долг деньги (Кредиторка)';

  @override
  String get netWorth_assetBreakdown => 'Структура активов';

  @override
  String get netWorth_liabilityBreakdown => 'Структура обязательств';

  @override
  String get netWorth_noHistory =>
      'История капитала будет накапливаться автоматически по мере сохранения ежедневных снимков.';

  @override
  String get netWorth_debtRatio => 'Коэффициент долга';

  @override
  String get netWorth_quickActions => 'Быстрые действия';

  @override
  String get netWorth_history => 'История снимков';

  @override
  String get creditCard_utilization => 'Использование кредита';

  @override
  String get creditCard_availableCredit => 'Доступно';

  @override
  String get creditCard_limit => 'Лимит';

  @override
  String get creditCard_statementBalance => 'Сумма к оплате по выписке';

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
  String get creditCard_unbilledBalance => 'Не выставлено';

  @override
  String get creditCard_payBill => 'Оплатить долг по карте';

  @override
  String get creditCard_allCaughtUp =>
      'Все оплачено! Задолженность отсутствует';

  @override
  String get creditCard_payBillTitle => 'Оплата задолженности по карте';

  @override
  String get creditCard_payFromAccount => 'Счет списания';

  @override
  String get creditCard_paymentAmount => 'Сумма платежа';

  @override
  String get creditCard_fullStatement => 'Сумма по выписке';

  @override
  String get creditCard_fullBalance => 'Общий долг';

  @override
  String get creditCard_minPayment => 'Минимальный платеж';

  @override
  String get creditCard_customAmount => 'Другая сумма';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Оплачено $amount по карте $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'Сумма превышает доступный остаток';

  @override
  String get creditCard_invalidAmount => 'Пожалуйста, введите корректную сумму';

  @override
  String get onboarding_skipForNow => 'Пропустить сейчас';

  @override
  String get onboarding_addCard => 'Добавить карту';

  @override
  String get onboarding_skipCardDesc =>
      'Вы можете пропустить этот шаг, если не хотите добавлять карту прямо сейчас.';

  @override
  String get onboarding_cardNameLabel =>
      'Название карты (напр., Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Дебетовая карта';

  @override
  String get onboarding_creditLimit => 'Кредитный лимит';

  @override
  String get onboarding_amountUsed => 'Использовано';

  @override
  String get accounts_cardHolderOptional =>
      'Имя держателя карты (необязательно)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Последние 4 цифры';
  }

  @override
  String get accounts_expiryDate => 'Срок действия (ММ/ГГ)';

  @override
  String get accounts_creditLimitOptional => 'Кредитный лимит (необязательно)';

  @override
  String get accounts_minPaymentOptional =>
      'Минимальный платеж (необязательно)';

  @override
  String get accounts_statementDayOptional => 'День выписки (необязательно)';

  @override
  String accounts_statementDayExample(String day) {
    return 'напр. 20';
  }

  @override
  String get accounts_dueDayOptional => 'День платежа (необязательно)';

  @override
  String accounts_dueDayExample(String day) {
    return 'напр. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Связанный банковский счет (необязательно)';

  @override
  String get accounts_excludeCardBalance =>
      'Исключить баланс карты из баланса счета';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'Баланс этой карты не будет прибавляться к связанному банковскому счету.';

  @override
  String get accounts_cardHolderHeader => 'ДЕРЖАТЕЛЬ КАРТЫ';

  @override
  String get accounts_expHeader => 'ДЕЙСТВИТЕЛЬНА ДО';

  @override
  String get accounts_notifyOnDueDate =>
      'Вы получите напоминание в день платежа';

  @override
  String get accounts_notifyWhenDue => 'Получать напоминания о сроках оплаты';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Получить предварительное напоминание за 2 дня до срока оплаты';

  @override
  String get accounts_targetSaved => 'Цель / Накоплено';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано: $count',
      one: 'Выбран 1',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Изменить категорию';

  @override
  String get transactions_deleteSelected => 'Удалить выбранные';

  @override
  String get transactions_advancedFilters => 'Расширенные фильтры';

  @override
  String get transactions_clearAll => 'Сбросить все';

  @override
  String get transactions_amountRange => 'Диапазон суммы';

  @override
  String get transactions_minAmount => 'Мин. сумма';

  @override
  String get transactions_maxAmount => 'Макс. сумма';

  @override
  String get transactions_applyFilters => 'Применить фильтры';

  @override
  String get presets_new => 'Новый';

  @override
  String get presets_presetName => 'Название шаблона (напр., Утренний кофе)';

  @override
  String get presets_defaultAmount => 'Сумма по умолчанию';

  @override
  String get savings_goalName => 'Название цели';

  @override
  String get savings_goalNameHint => 'напр., Новая машина, Отпуск';

  @override
  String get savings_targetAmount => 'Целевая сумма';

  @override
  String get savings_targetDateOptional => 'Целевая дата (необязательно)';

  @override
  String get savings_selectDate => 'Выбрать дату';

  @override
  String get savings_amountRequired => 'Необходимо указать сумму';

  @override
  String get savings_noteOptional => 'Заметка (необязательно)';

  @override
  String get loans_skipInstallment => 'Пропустить следующий платеж по кредиту?';

  @override
  String get recurring_confirmDelete =>
      'Вы уверены, что хотите удалить этот регулярный платеж?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Отчет PDF';

  @override
  String get export_pdfNoTransactions =>
      'За указанный период операций не обнаружено.';

  @override
  String get savings_saved => 'Сэкономлено';

  @override
  String get export_pdfDate => 'Дата';

  @override
  String get export_pdfDescription => 'Описание';

  @override
  String get accounts_noCardsYet => 'Нет карт';

  @override
  String get accounts_tapToAddCard => 'Нажмите +, чтобы добавить первую карту';

  @override
  String get savings_noGoalsYet => 'Нет целей накопления';

  @override
  String get savings_tapToAddGoal => 'Нажмите +, чтобы установить новую цель';

  @override
  String get netWorth_recordSnapshot => 'Записать снимок';

  @override
  String get netWorth_snapshotRecorded => 'Снимок записан';

  @override
  String get savings_noContributionsYet => 'Взносов пока нет';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Закрывает текущий расчетный период выписки';

  @override
  String get creditCard_clearsTotalDebt =>
      'Полностью погашает общую задолженность по карте';

  @override
  String get creditCard_requiredMinPayment => 'Обязательный минимальный платеж';

  @override
  String get creditCard_specifyCustomAmount =>
      'Укажите произвольную сумму платежа';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" удалено';
  }

  @override
  String get common_accountDeleted => 'Счет удален';

  @override
  String get common_cardDeleted => 'Карта удалена';

  @override
  String get common_transactionDeleted => 'Транзакция удалена';

  @override
  String get common_recordDeleted => 'Запись удалена';

  @override
  String get common_paymentDeleted => 'Платеж удален';

  @override
  String get loans_skippedInstallment => 'Взнос по кредиту пропущен';

  @override
  String loans_loggedPayment(String amount) {
    return 'Зафиксирован платеж на сумму $amount';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Требуется разрешение на уведомления';

  @override
  String get creditCard_selectFundingAccount =>
      'Пожалуйста, выберите счет списания';

  @override
  String get presets_presetUpdated => 'Шаблон обновлен';

  @override
  String get presets_presetAdded => 'Шаблон добавлен';

  @override
  String get presets_presetDeleted => 'Шаблон удален';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $countText элементов',
      many: 'Удалено $countText элементов',
      few: 'Удалено $countText элемента',
      one: 'Удален 1 элемент',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Для разделения требуется не менее 2 категорий.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Каждая позиция разделения должна иметь категорию и сумму > 0.';
  }

  @override
  String get presets_addQuickPresets => 'Добавить быстрые шаблоны в 1 касание';

  @override
  String get presets_quickPresetsDesc =>
      'Записывайте частые траты (кофе, транспорт, обед) одним касанием';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Записано: $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Создать шаблон';

  @override
  String get presets_editQuickPreset => 'Редактировать быстрый шаблон';

  @override
  String get presets_newQuickPreset => 'Новый быстрый шаблон';

  @override
  String get savings_addContribution => 'Добавить взнос';

  @override
  String get savings_withdrawFromGoal => 'Вывести из цели';

  @override
  String get savings_contribution => 'Взнос';

  @override
  String get savings_withdrawal => 'Снятие';

  @override
  String get savings_unknownAccount => 'Неизвестный счет';

  @override
  String get savings_fromAccount => 'Со счета';

  @override
  String get savings_toAccount => 'На счет';

  @override
  String get presets_quickLog => 'Быстрая запись';

  @override
  String accounts_dueOnDay(String day) {
    return 'Срок: $day-го числа';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Невозможно удалить счет';

  @override
  String get common_ok => 'ОК';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Срочные вклады и сертификаты';

  @override
  String get certificates_addCertificate => 'Добавить сертификат';

  @override
  String get certificates_editCertificate => 'Редактировать сертификат';

  @override
  String get certificates_noCertificates => 'Сертификатов пока нет';

  @override
  String get certificates_noCertificatesDesc =>
      'Отслеживайте доходные вклады, сертификаты и выплаты процентов.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Активен';

  @override
  String get certificates_matured => 'Завершен';

  @override
  String get certificates_amount => 'Сумма вклада';

  @override
  String get certificates_collectionType => 'Выплата процентов';

  @override
  String get certificates_collectedSoFar => 'Получено на данный момент';

  @override
  String get certificates_expectedTotal => 'Ожидаемый общий доход';

  @override
  String get certificates_startDate => 'Дата начала';

  @override
  String get certificates_endDate => 'Дата погашения';

  @override
  String get certificates_redeem => 'Погасить сертификат';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Вы уверены, что хотите погасить \"$name\"? Сумма вклада $amount будет возвращена на банковский счет.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Сертификат успешно погашен, сумма возвращена на счет.';

  @override
  String get certificates_name => 'Название сертификата';

  @override
  String get certificates_interestRate => 'Годовая процентная ставка (%)';

  @override
  String get certificates_linkedBankAccount => 'Связанный банковский счет';

  @override
  String get certificates_periodicYield => 'Периодический процентный доход';

  @override
  String get certificates_paymentReminder => 'Напоминание о выплате процентов';

  @override
  String get certificates_reminderTime => 'Время напоминания';

  @override
  String get certificates_reminder2DaysBefore => 'Напоминание за 2 дня';

  @override
  String get certificates_deleteCertificate => 'Удалить сертификат';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Вы уверены, что хотите удалить этот сертификат? Все связанные операции будут удалены, а средства возвращены на ваш счет.';

  @override
  String get certificates_deleted => 'Сертификат удален';

  @override
  String get onboarding_stayOnTopOfFinances => 'Контролируйте свои финансы';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Включите своевременные напоминания, чтобы не пропустить платежи, просроченные счета или лимиты бюджета.';

  @override
  String get onboarding_featureBillTitle =>
      'Напоминания о счетах и датах платежей';

  @override
  String get onboarding_featureBillDesc =>
      'Получайте оповещения перед датами выписок по кредитным картам и взносами по кредитам.';

  @override
  String get onboarding_featureBudgetTitle => 'Оповещения по бюджету';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Получайте предупреждения при достижении 80% или 100% лимита расходов по категории.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Регулярные подписки';

  @override
  String get onboarding_featureRecurringDesc =>
      'Будьте в курсе до автоматического продления регулярных счетов и подписок.';

  @override
  String get onboarding_allowNotifications => 'Разрешить уведомления';

  @override
  String get onboarding_maybeLater => 'Возможно позже';

  @override
  String get categories_subcategories => 'Подкатегории';

  @override
  String get categories_addSubcategory => 'Добавить подкатегорию';

  @override
  String get categories_parentCategory => 'Родительская категория';

  @override
  String get categories_noneRoot => 'Нет (Основная категория)';

  @override
  String get categories_loadDefaults => 'Загрузить стандартные подкатегории';

  @override
  String categories_defaultsLoaded(String count) {
    return 'Загружено $count стандартных подкатегорий';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Стандартные подкатегории уже загружены';

  @override
  String get statistics_byCategory => 'По категориям';

  @override
  String get statistics_bySubcategory => 'По подкатегориям';

  @override
  String get backup_importFromTrackWallet => 'Импорт из TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return 'Успешно импортировано операций: $count!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'Импорт из TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked => 'Перевод (Категория по умолчанию)';

  @override
  String get loans_noLoans => 'Кредитов пока нет';

  @override
  String get loans_noLoansSub =>
      'Нажмите +, чтобы добавить ипотеку, кредит или рассрочку';

  @override
  String get certificates_noCertificatesSub =>
      'Нажмите +, чтобы добавить вклады и сертификаты';

  @override
  String get common_undo => 'Отменить';

  @override
  String get common_close => 'Закрыть';

  @override
  String get common_required => 'Обязательно';

  @override
  String get common_invalid => 'Неверно';

  @override
  String get common_none => 'Нет';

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
    return 'Вкл ($time)';
  }

  @override
  String get common_disabled => 'Выкл';

  @override
  String get freq_daily => 'Ежедневно';

  @override
  String get freq_yearly => 'Ежегодно';

  @override
  String recurring_transfers(Object count) {
    return 'Переводы ($count)';
  }

  @override
  String get recurring_transfer => 'Перевод';

  @override
  String get recurring_transferCaps => 'ПЕРЕВОД';

  @override
  String get recurring_noRecurringTransfers => 'Нет регулярных переводов';

  @override
  String recurring_subtitleCount(String count) {
    return '$count подписок и регулярных платежей';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / нед.';
  }

  @override
  String get recurring_perMonth => '/ мес.';

  @override
  String get recurring_fromAccount => 'Со счёта';

  @override
  String get recurring_toAccount => 'На счёт';

  @override
  String recurring_targetAmount(String currency) {
    return 'Целевая сумма ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Автоплатёж в';

  @override
  String get recurring_autoPayOnDueDate => 'Автооплата в дату платежа';

  @override
  String get recurring_autoPayEnabledSub =>
      'Будет автоматически проведено в срок';

  @override
  String get recurring_autoPayDisabledSub =>
      'Автоматически проводить платёж при наступлении срока';

  @override
  String get recurring_autoPayTime => 'Время автооплаты';

  @override
  String get recurring_reminderEnabledSub =>
      'Вы получите уведомление в день платежа';

  @override
  String get recurring_reminderDisabledSub =>
      'Получать напоминание о сроке платежа';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Дополнительное напоминание за 2 дня в то же время';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Напоминать также за 2 дня до срока';

  @override
  String get recurring_addRecurringBtn => 'Добавить платёж';

  @override
  String get recurring_paymentDetails => 'Детали платежа';

  @override
  String get recurring_linkedAccount => 'Привязанный счёт';

  @override
  String get recurring_deletedAccount => 'Удалённый счёт';

  @override
  String get recurring_frequency => 'Периодичность';

  @override
  String get recurring_type => 'Тип';

  @override
  String get recurring_startDate => 'Дата начала';

  @override
  String get recurring_nextDueDate => 'Следующий платёж';

  @override
  String get recurring_autoPay => 'Автооплата';

  @override
  String get recurring_reminder => 'Напоминание';

  @override
  String get recurring_endDate => 'Дата окончания';

  @override
  String get recurring_totalValue => 'Общая сумма';

  @override
  String get recurring_notes => 'Заметки';

  @override
  String get recurring_amountVaries => 'Переменная';

  @override
  String get recurring_upcomingPayments => 'Предстоящие платежи';

  @override
  String recurring_remainingCount(String count) {
    return 'Осталось: $count';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'Все платежи завершены';

  @override
  String recurring_installmentOf(String num, String total) {
    return '№$num из $total';
  }

  @override
  String get recurring_paymentPaid => 'Платёж выполнен';

  @override
  String get recurring_paymentSkipped => 'Платёж пропущен';

  @override
  String get presets_transfer => 'Перевод';

  @override
  String get presets_selectDifferentAccounts =>
      'Выберите разные счета списания и зачисления.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Сумма в $currency (Необязательно)';
  }

  @override
  String get transactions_transfers => 'Переводы';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано элементов: $countText',
      one: 'Выбран 1 элемент',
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
      other: '$countText записей',
      one: '1 запись',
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
  String get transactions_clearSelection => 'Снять выделение';

  @override
  String get transactions_transferTitle => 'Операция перевода';

  @override
  String get transactions_transferBody =>
      'Эта операция является частью перевода между счетами и не редактируется по отдельности. Удалить весь перевод?';

  @override
  String get transactions_deleteTransfer => 'Удалить перевод';

  @override
  String get transactions_transferDeleted => 'Перевод удалён';

  @override
  String get transactions_certTitle => 'Операция по сертификату';

  @override
  String get transactions_certBody =>
      'Эта операция связана со вкладом / сертификатом. Управляйте ею в разделе «Сертификаты» для точности балансов.';

  @override
  String get transactions_viewCertificate => 'Открыть сертификат';

  @override
  String get transactions_openCertificates => 'Перейти к сертификатам';

  @override
  String get transactions_loanFallback => 'Кредит';

  @override
  String get transactions_loanPayment => 'Платёж по кредиту';

  @override
  String get transactions_goalContribution => 'Пополнение цели';

  @override
  String get transactions_goalWithdrawal => 'Снятие с цели';

  @override
  String get calendar_repayment => 'Возврат';

  @override
  String get calendar_transfersDue => 'Ожидаемые регулярные переводы';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText счетов',
      one: '1 счёт',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Счета';

  @override
  String get accounts_tabCards => 'Карты';

  @override
  String get accounts_addCardBtn => 'Добавить карту';

  @override
  String get accounts_addNewCardBtn => 'Добавить новую карту';

  @override
  String get accounts_editCard => 'Редактировать карту';

  @override
  String get accounts_cardNameHint => 'Название карты (напр. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Дебетовая карта';

  @override
  String get accounts_prepaidCard => 'Предоплаченная карта';

  @override
  String get accounts_pinToWidget => 'Закрепить в виджете';

  @override
  String get accounts_unpinFromWidget => 'Открепить от виджета';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'Нельзя закрепить больше 3 счетов';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Выберите привязанный банковский счёт для этой карты.';

  @override
  String get accounts_debitSharesBalance =>
      'Дебетовые карты используют баланс привязанного счёта.';

  @override
  String get accounts_linkedBankRequired => 'Привязанный счёт (Обязательно)';

  @override
  String get accounts_amountCurrentlyOwed => 'Текущая задолженность';

  @override
  String get accounts_initialAmountOwed => 'Начальная задолженность';

  @override
  String get accounts_cardDebtHint =>
      'Введите текущий долг по карте (сохранится как задолженность)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Следующая выписка закрывается около $day числа';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Спотовая цена ($karatк золото/г)';
  }

  @override
  String get accounts_weightTimesPurity => 'Вес × проба';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'На счёте $count активных регулярных платежей. Сначала перенесите или удалите их.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'К счёту привязано $count активных кредитов. Сначала перенесите или удалите их.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'К счёту привязано $count активных сертификатов. Сначала погасите или удалите их.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'На счёте $count непогашенных долгов. Сначала закройте их.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'Счёт используется в $count взносах в цели. Сначала измените или удалите их.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'Счёт используется в $count шаблонах операций. Сначала измените или удалите их.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'К счёту привязано $count карт. Сначала отвяжите или удалите их.';
  }

  @override
  String get add_transaction_selectAccountOrCard => 'Выберите счёт или карту.';

  @override
  String get add_transaction_balanced => 'Сбалансировано';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уже найдено похожих операций: $countText:',
      one: 'Похожая операция уже существует:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets бюджетов · $goals целей';
  }

  @override
  String get budget_savingsGoalsCaps => 'ЦЕЛИ НАКОПЛЕНИЙ';

  @override
  String budget_percentSaved(String percent) {
    return 'Накоплено $percent';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'из $amount';
  }

  @override
  String get budget_goalsTab => 'Цели';

  @override
  String get budget_completed => 'Выполнено';

  @override
  String get savings_newGoal => 'Новая цель накопления';

  @override
  String get savings_editGoal => 'Редактировать цель';

  @override
  String get certificates_activePrincipal => 'Активный капитал';

  @override
  String get certificates_activeCount => 'Активные';

  @override
  String certificates_linkedBank(String name) {
    return 'Привязан: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Доход: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Погашение: $date';
  }

  @override
  String get certificates_settledCaps => 'ПОГАШЕН';

  @override
  String get certificates_activeCaps => 'АКТИВЕН';

  @override
  String get certificates_annualRate => 'Годовая ставка';

  @override
  String get certificates_periodicYieldLabel => 'Периодический доход';

  @override
  String get certificates_maturedAndSettled => 'Погашен и закрыт';

  @override
  String get certificates_payoutOverride => 'Выплата (вручную)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'День (1–31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'Нет банковских счетов. Создайте счёт для получения выплат.';

  @override
  String get certificates_selectLinkedBank =>
      'Выберите привязанный банковский счёт.';

  @override
  String get creditCard_noFundingAccounts =>
      'Нет счетов для оплаты счёта по карте.';

  @override
  String get creditCard_processing => 'Обработка...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Оплатить $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Выплаты по кредитам в этом месяце';

  @override
  String get insights_spendingForecast => 'Прогноз расходов';

  @override
  String get insights_forecastPrefix =>
      'При таком темпе к концу месяца расходы составят ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' за $month — осталось $days дн.';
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
      'Прогноз по текущим тратам без учёта будущих регулярных платежей.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'На основе первых $days дн. — точность растёт в течение месяца.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Прогноз: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent от бюджета)';
  }

  @override
  String get insights_outstanding => 'Остаток долга';

  @override
  String get insights_monthlyObligation => 'Ежемесячный платёж';

  @override
  String get loans_principal => 'Основной долг';

  @override
  String get loans_interestRate => 'Процентная ставка';

  @override
  String get loans_duration => 'Срок';

  @override
  String get loans_transferTo => 'Зачислить сумму кредита на';

  @override
  String get loans_payFrom => 'Списывать платежи с';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Платёж: $day числа в $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count активных';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count финансовых инструментов и настроек';
  }

  @override
  String get more_totalWealthCaps => 'ОБЩЕЕ СОСТОЯНИЕ';

  @override
  String get more_liveNetWorthSub => 'Совокупный чистый капитал по всем счетам';

  @override
  String more_assetsAmount(String amount) {
    return 'Активы: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Обязательства: $amount';
  }

  @override
  String get netWorth_debtFree => 'Без долгов';

  @override
  String get netWorth_showLess => 'Свернуть';

  @override
  String netWorth_showAll(String count) {
    return 'Показать все ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Обязательств нет! Текущий долг равен 0,00.';
  }

  @override
  String get netWorth_lentDebts => 'Долги и займы';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Активы: $assets · Счета: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Укажите имя';

  @override
  String get onboarding_popularCurrencies => 'Популярные валюты';

  @override
  String get onboarding_debitCardNextStep =>
      'Вы сможете добавить дебетовую карту к этому счёту на следующем шаге';

  @override
  String get onboarding_addDebitCardTitle => 'Добавить дебетовую карту';

  @override
  String get onboarding_addDebitCardDesc =>
      'Привяжите дебетовую карту к новому счёту для удобного учёта расходов.';

  @override
  String get onboarding_cardName => 'Название карты';

  @override
  String get onboarding_cardholderName => 'Владелец карты';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Последние 4 цифры';
  }

  @override
  String get onboarding_cardColor => 'Цвет карты';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'из $total дн. без трат';
  }

  @override
  String get wrapped_savingsRateLabel => 'Норма сбережений';

  @override
  String get wrapped_topCategoryLabel => 'Топ-категория';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Дни без трат';

  @override
  String get wrapped_footerTag => '★ Приватный и офлайн-контроль финансов ★';

  @override
  String get yearly_tapToExpand => 'Нажмите, чтобы раскрыть';

  @override
  String get yearly_noDataBadge => 'Нет данных';

  @override
  String get export_formatHeader => 'ФОРМАТ ЭКСПОРТА';

  @override
  String export_pdfPeriod(String range) {
    return 'Период: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Валюта: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Создано: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Стр. $page из $total';
  }

  @override
  String get export_pdfTotalAssets => 'Всего активов';

  @override
  String get export_pdfTotalLiabilities => 'Всего обязательств';

  @override
  String get export_pdfCurrentNetWorth => 'Текущий капитал';

  @override
  String get export_pdfCategory => 'Категория';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Сумма ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% от общих трат';

  @override
  String get backup_encryptedTitle => 'Зашифрованная копия';

  @override
  String get backup_encryptedPrompt =>
      'Введите пароль, которым зашифрован этот файл:';

  @override
  String get backup_password => 'Пароль';

  @override
  String get backup_confirmPassword => 'Подтвердите пароль';

  @override
  String get backup_decryptContinue => 'Расшифровать и продолжить';

  @override
  String get backup_chooseRestoreMode => 'Выберите режим восстановления';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Выберите полное восстановление или только отдельные разделы.';

  @override
  String get backup_selectiveRestore => 'Выборочное восстановление';

  @override
  String get backup_selectiveRestoreDesc =>
      'Восстановите выбранные данные без удаления остальной базы.';

  @override
  String get backup_fullRestore => 'Полное восстановление';

  @override
  String get backup_fullRestoreDesc =>
      'Полностью заменяет текущую базу данных и настройки из копии.';

  @override
  String get backup_selectiveBackup => 'Выборочная копия';

  @override
  String get backup_selectiveBackupBtn => 'Выборочная копия...';

  @override
  String get backup_selectiveBackupDesc =>
      'Выберите разделы данных для экспорта в JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Выбранные данные успешно восстановлены!';

  @override
  String get backup_savingsGoals => 'Цели накоплений';

  @override
  String get backup_savingsContributions => 'Взносы в цели';

  @override
  String get backup_encryptionDisabled => 'Шифрование копий отключено';

  @override
  String get backup_encryptionEnabled => 'Шифрование копий включено';

  @override
  String backup_encryptionFailed(String error) {
    return 'Ошибка шифрования: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Шифровать автокопии';

  @override
  String get backup_encryptAutoDesc =>
      'Защита автокопий AES-GCM-256. При утере пароля восстановление невозможно.';

  @override
  String get backup_passwordEmpty => 'Пароль не может быть пустым';

  @override
  String get backup_passwordsMismatch => 'Пароли не совпадают';

  @override
  String get backup_setPassword => 'Задать пароль';

  @override
  String backup_autoCreated(String file) {
    return 'Автокопия создана: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Ошибка автокопии: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Каждую ночь около 2:00 в выбранную папку';
  }

  @override
  String get backup_noFolderSelected => 'Папка не выбрана';

  @override
  String get backup_keepCopies => 'Хранить копий:';

  @override
  String get backup_encryptAes => 'Шифровать (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Последний: $date ($kb КБ)';
  }

  @override
  String get backup_backingUp => 'Создание копии...';

  @override
  String get backup_backUpNow => 'Создать сейчас';

  @override
  String backup_androidIdleNote(String time) {
    return 'Запускается около 2:00. Android может отложить задачу в режиме сна.';
  }

  @override
  String get backup_selectAll => 'Выбрать все';

  @override
  String get backup_deselectAll => 'Снять все';

  @override
  String get backup_selectiveSaved => 'Выборочная копия сохранена!';

  @override
  String backup_exportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Экспортировать ($count)';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Восстановить ($count)';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Будут восстановлены только выбранные разделы. Остальные данные не изменятся.';

  @override
  String backup_countInBackup(String count) {
    return '$count в копии';
  }

  @override
  String get backup_entityTxSplitsPresets => 'Операции, сплиты и шаблоны';

  @override
  String get backup_entityRecurringHistory => 'Регулярные платежи и история';

  @override
  String get backup_entityLoansPayments => 'Кредиты и платежи';

  @override
  String get backup_entityLentContacts => 'Долги и контакты';

  @override
  String get backup_entityAssetsValuables => 'Активы и имущество';

  @override
  String get backup_entityWishlistGoals => 'Список желаний и цели';

  @override
  String get common_perDay => '/ день';

  @override
  String common_daysShort(String count) {
    return '$count д';
  }

  @override
  String get common_splitCaps => 'РАЗД.';

  @override
  String budget_deletedCategory(String name) {
    return 'Удалено: $name';
  }

  @override
  String get loans_paymentDeleted => 'Платёж удалён';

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
    return '$frequency (День $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount ($date)$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Оплата кредитной карты — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Основной банк';

  @override
  String get onboarding_defaultCardholder => 'УЧАСТНИК EXPENSY';

  @override
  String get onboarding_defaultUser => 'Пользователь';

  @override
  String get export_excelSheetName => 'Транзакции';

  @override
  String get export_headerDate => 'Дата';

  @override
  String get export_headerDescription => 'Описание';

  @override
  String get export_headerType => 'Тип';

  @override
  String get export_headerAmount => 'Сумма';

  @override
  String get export_headerCurrency => 'Валюта';

  @override
  String get export_headerAccount => 'Счёт';

  @override
  String get export_headerCategory => 'Категория';

  @override
  String get export_headerSubcategory => 'Подкатегория';

  @override
  String get export_headerNote => 'Заметка';

  @override
  String get cat_food_exp => 'Еда и кафе';

  @override
  String get cat_transport => 'Транспорт';

  @override
  String get cat_shopping => 'Покупки';

  @override
  String get cat_bills => 'Счета и ЖКХ';

  @override
  String get cat_health => 'Здоровье';

  @override
  String get cat_entertainment => 'Развлечения';

  @override
  String get cat_education => 'Образование';

  @override
  String get cat_personal => 'Уход за собой';

  @override
  String get cat_salary => 'Зарплата';

  @override
  String get cat_freelance => 'Фриланс';

  @override
  String get cat_investments => 'Инвестиции';

  @override
  String get cat_gifts => 'Подарки';

  @override
  String get cat_other_inc => 'Прочие доходы';

  @override
  String get cat_other_exp => 'Прочие расходы';

  @override
  String get cat_sys_transfer => 'Перевод';

  @override
  String get cat_sys_investment => 'Инвестиция';

  @override
  String get sub_groceries => 'Продукты';

  @override
  String get sub_restaurants => 'Рестораны';

  @override
  String get sub_delivery => 'Доставка';

  @override
  String get sub_coffee_tea => 'Кофе и чай';

  @override
  String get sub_fuel => 'Топливо';

  @override
  String get sub_public_transit => 'Общественный транспорт';

  @override
  String get sub_taxi_ride => 'Такси';

  @override
  String get sub_maintenance => 'Обслуживание';

  @override
  String get sub_parking_tolls => 'Парковка и сборы';

  @override
  String get sub_clothing => 'Одежда';

  @override
  String get sub_electronics => 'Электроника';

  @override
  String get sub_home_furniture => 'Дом и мебель';

  @override
  String get sub_gifts => 'Подарки';

  @override
  String get sub_electricity => 'Электричество';

  @override
  String get sub_internet => 'Интернет';

  @override
  String get sub_water => 'Вода';

  @override
  String get sub_phone => 'Телефон';

  @override
  String get sub_medicine => 'Лекарства';

  @override
  String get sub_doctor => 'Врач';

  @override
  String get sub_movies => 'Кино';

  @override
  String get sub_games => 'Игры';

  @override
  String get sub_subscriptions => 'Подписки';

  @override
  String get notif_overBudgetTitle => '🚨 Превышение бюджета';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — превышение лимита ($period) на $amount';
  }

  @override
  String get notif_goalReachedTitle => ' Цель достигнута';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Вы достигли цели $amount для «$name»!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Выплата по сертификату';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Скорая выплата по сертификату';

  @override
  String notif_certPayoutBody(String name) {
    return 'Выплата процентов по «$name» сегодня.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Выплата процентов по «$name» через 2 дня.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Счёт к оплате сегодня';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Скоро оплата счёта';

  @override
  String get notif_dailyReminderTitle => '📝 Ежедневное напоминание';

  @override
  String get notif_dailyReminderBody =>
      'Не забудьте записать сегодняшние расходы.';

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
    return '$emoji Срок: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Платёж по кредиту';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'Платёж по кредиту «$name» сегодня.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Ошибка автокопирования';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy не удалось создать резервную копию: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Ожидается перевод $amount';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Ожидается доход $amount';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Ожидается платёж $amount';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Счёт $name должен быть оплачен сегодня.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Счёт $name должен быть оплачен через 2 дня.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount, которые вы одолжили $name, подлежат возврату сегодня';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount, которые вы заняли у $name, подлежат возврату сегодня';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Перевод $amount через 2 дня';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return 'Поступление $amount ожидается через 2 дня';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return 'Платёж $amount через 2 дня';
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
  String get version_stateUnknown => 'Ещё не проверено';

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
  String get correction_title => 'Корректировка баланса';

  @override
  String get correction_deposit => 'Пополнение';

  @override
  String get correction_withdrawal => 'Снятие';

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
  String get version_stateLatest => 'Последняя версия';

  @override
  String get version_stateUpdate => 'Доступно обновление';

  @override
  String get version_stateOutdated => 'Устарела';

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
