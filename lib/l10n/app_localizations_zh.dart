// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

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
  String get appTitle => '昂贵';

  @override
  String get settings_title => '设置';

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_theme => '主题';

  @override
  String get settings_system => '系统';

  @override
  String get settings_light => '浅色';

  @override
  String get settings_dark => '深色';

  @override
  String get settings_amoledTitle => '纯黑 (AMOLED)';

  @override
  String get settings_amoledSubtitle => '在黑暗模式下强制使用黑色背景';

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
  String get settings_systemDefault => '系统默认';

  @override
  String get settings_dynamicColor => '动态色彩';

  @override
  String get settings_dynamicColorSubtitle => '使用系统壁纸颜色';

  @override
  String get settings_accentColor => '强调色';

  @override
  String get settings_accentColorSubtitle => '为应用程序选择种子颜色';

  @override
  String get settings_appFont => '应用程序字体';

  @override
  String get settings_currency => '货币';

  @override
  String get settings_defaultCurrency => '默认货币';

  @override
  String get settings_preferences => '偏好';

  @override
  String get settings_weekStartsOn => '一周开始于';

  @override
  String get settings_monday => '星期一';

  @override
  String get settings_sunday => '周日';

  @override
  String get settings_hideBalance => '隐藏余额';

  @override
  String get settings_hideBalanceSubtitle => '显示••••• 而不是金额';

  @override
  String get settings_language => '语言';

  @override
  String get settings_profile => '简介';

  @override
  String get settings_displayName => '显示名称';

  @override
  String get settings_notSet => '未设置';

  @override
  String get settings_about => '关于';

  @override
  String get settings_version => '版本';

  @override
  String get settings_privacy => '隐私';

  @override
  String settings_privacySubtitle(String percent) {
    return '所有数据存储在本地 — 100% 离线';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => '查看源代码';

  @override
  String get settings_developer => '开发商';

  @override
  String get settings_developerSubtitle => '发现 Mina Android 的更多项目';

  @override
  String get settings_githubProfile => 'GitHub 简介';

  @override
  String get settings_developerWebsite => '开发者网站';

  @override
  String get settings_close => '关闭';

  @override
  String get settings_yourName => '你的名字';

  @override
  String get settings_cancel => '取消';

  @override
  String get settings_save => '保存';

  @override
  String recurring_expenses(Object count) {
    return '费用 ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return '收入 ($count)';
  }

  @override
  String get recurring_monthly => '每月';

  @override
  String get recurring_weekly => '每周';

  @override
  String get recurring_noRecurringExpenses => '无经常性费用';

  @override
  String get recurring_noRecurringIncome => '没有经常性收入';

  @override
  String get recurring_addExpense => '添加费用';

  @override
  String get recurring_addIncome => '增加收入';

  @override
  String get recurring_tapPlusToAddOne => '点击 + 添加一个';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return '自 $date 起 · 持续中';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '已付 $paid/$total 期';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return '总计：$amount';
  }

  @override
  String get recurring_overdue => '逾期了！';

  @override
  String get recurring_dueToday => '今天到期';

  @override
  String recurring_dueInDays(Object days) {
    return '${days}d 后到期';
  }

  @override
  String get recurring_edit => '编辑';

  @override
  String get recurring_skipBtn => '跳过';

  @override
  String recurring_nextDate(Object date) {
    return '下次：$date';
  }

  @override
  String get recurring_pay => '支付';

  @override
  String get recurring_del => '德尔';

  @override
  String recurring_historyCount(Object count) {
    return '历史 ($count)';
  }

  @override
  String get recurring_paymentHistory => '付款历史';

  @override
  String get recurring_notificationPermissionDenied =>
      '通知权限被拒绝。在“设置”→“应用程序”→“费用”→“通知”中启用它。';

  @override
  String get recurring_remindMeAt => '提醒我';

  @override
  String get recurring_editRecurring => '编辑重复';

  @override
  String get recurring_addRecurring => '添加定期付款';

  @override
  String get recurring_name => '姓名';

  @override
  String get recurring_amountPerPayment => '每次付款金额';

  @override
  String recurring_firstDate(Object date) {
    return '首次：$date';
  }

  @override
  String recurring_lastDate(Object date) {
    return '末次：$date';
  }

  @override
  String get recurring_noLastPaymentOngoing => '没有最后付款（正在进行中）';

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
  String get accounts_refreshExchangeRates => '刷新汇率';

  @override
  String get accounts_noAccounts => '没有账户';

  @override
  String get accounts_tapPlusToAddYourFirst => '点击 + 添加您的第一个帐户';

  @override
  String get accounts_fetchingExchangeRates => '正在获取汇率...';

  @override
  String get accounts_exchangeRatesUnavailable => '汇率不可用（离线）。余额以本国货币显示。';

  @override
  String get accounts_unknown => '未知';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return '费率已更新 $timeStr · 点击 ↺ 刷新';
  }

  @override
  String get accounts_goldCaps => '黄金';

  @override
  String get accounts_balance => '平衡';

  @override
  String get accounts_income => '收入';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => '费用';

  @override
  String get accounts_txs => '发送';

  @override
  String get accounts_value => '价值';

  @override
  String get accounts_karat => '克拉';

  @override
  String accounts_pure(Object percentage) {
    return '纯度 $percentage';
  }

  @override
  String get accounts_weightLabel => '重量';

  @override
  String get accounts_perGram => '每克';

  @override
  String get accounts_bank => '银行';

  @override
  String get accounts_cash => '现金';

  @override
  String get accounts_savings => '储蓄';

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
  String get accounts_creditCard => '信用卡';

  @override
  String get accounts_eWallet => '电子钱包';

  @override
  String get accounts_gold => '黄金';

  @override
  String get accounts_editAccount => '编辑帐户';

  @override
  String get accounts_addAccount => '添加新帐户';

  @override
  String get accounts_accountName => '帐户名称';

  @override
  String get accounts_weightInGrams => '重量（克）';

  @override
  String get accounts_initialBalance => '初始余额';

  @override
  String get accounts_wontCountTowardYourHome => '不会计入您的主屏幕总数';

  @override
  String get accounts_saveChanges => '保存更改';

  @override
  String get accounts_addAccountBtn => '添加帐户';

  @override
  String get accounts_fetchingGoldPrice => '获取黄金价格...';

  @override
  String get accounts_goldPriceUnavailable => '黄金价格不可用 — 检查您的连接';

  @override
  String lended_person_owesYou(Object name) {
    return '$name欠你';
  }

  @override
  String lended_person_youOwe(Object name) {
    return '你欠$name';
  }

  @override
  String get lended_person_allSettledUp => '一切都安排好了';

  @override
  String get lended_person_noRecordsYet => '还没有记录';

  @override
  String get lended_person_tapPlusToLog => '点击 + 记录借出或借入的资金';

  @override
  String get lended_person_name => '姓名';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => '注释（可选）';

  @override
  String get lended_person_lent => '四旬期';

  @override
  String get lended_person_borrowed => '借用';

  @override
  String get lended_person_overdue => '逾期了！';

  @override
  String lended_person_due(Object date) {
    return '到期日 $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return '$time 发送提醒';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      '通知权限被拒绝。在“设置”→“应用程序”→“费用”→“通知”中启用它。';

  @override
  String get lended_person_remindMeAtPrompt => '提醒我';

  @override
  String get lended_person_editRecord => '编辑记录';

  @override
  String get lended_person_addRecord => '添加记录';

  @override
  String get lended_person_amount => '数量';

  @override
  String lended_person_dueColon(Object date) {
    return '到期日：$date';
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
  String get lended_person_noDueDate => '没有截止日期';

  @override
  String get lended_person_setDueFirst => '首先设定截止日期';

  @override
  String get lended_person_notifiedOnDue => '您将在截止日期收到通知';

  @override
  String get lended_person_getNotifiedWhenDue => '到期时收到通知';

  @override
  String get lended_person_thatTimePassed => '今天的时间已经过去了——您很快就会收到通知。';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return '通知于 $date $time 触发。';
  }

  @override
  String get lended_person_saveChangesBtn => '保存更改';

  @override
  String get lended_person_addRecordBtn => '添加记录';

  @override
  String get transactions_searchTransactions => '搜索交易...';

  @override
  String get transactions_all => '全部';

  @override
  String get transactions_income => '收入';

  @override
  String get transactions_expenses => '费用';

  @override
  String get transactions_lent => '四旬期';

  @override
  String get transactions_borrowed => '借用';

  @override
  String get transactions_noTransactions => '没有交易';

  @override
  String get transactions_tapPlusToAddOne => '点击 + 添加一个';

  @override
  String get transactions_today => '今天';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => '昨天';

  @override
  String transactions_lentTo(Object name) {
    return '借给$name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return '借自$name';
  }

  @override
  String get transactions_unknown => '未知';

  @override
  String transactions_due(Object date) {
    return '到期 $date';
  }

  @override
  String get transactions_unsettled => '未定';

  @override
  String get onboarding_restoreFailed => '恢复失败：文件可能已损坏或不是昂贵的备份。';

  @override
  String get onboarding_continue => '继续';

  @override
  String get onboarding_getStarted => '开始使用';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return '您的个人 100% 离线财务追踪器。\n已经有其他设备的备份或之前的安装？';
  }

  @override
  String get onboarding_restoring => '正在恢复...';

  @override
  String get onboarding_chooseBackupFile => '选择备份文件';

  @override
  String get onboarding_letsGetYouSetUp => '让我们帮您设置';

  @override
  String get onboarding_yourName => '你的名字';

  @override
  String get onboarding_accountName => '帐户名称';

  @override
  String get onboarding_bank => '银行';

  @override
  String get onboarding_cash => '现金';

  @override
  String get onboarding_savings => '节省';

  @override
  String get onboarding_credit => '信用';

  @override
  String get onboarding_wallet => '钱包';

  @override
  String get onboarding_startingBalance => '起始余额';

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
  String get backup_replaceDataWarning => '这将用备份替换您当前的所有数据。\n此操作无法撤消。';

  @override
  String get backup_whatsIncluded => '包含什么';

  @override
  String get backup_backupDescription =>
      '每个备份都包含您的所有数据 - 帐户、交易、定期付款及其付款/跳过历史记录、预算、愿望清单项目、借出和借入人员和记录、资产、类别和应用程序设置。';

  @override
  String get backup_saving => '正在保存...';

  @override
  String get backup_saveBackup => '保存备份';

  @override
  String get backup_restoring => '正在恢复...';

  @override
  String get backup_restoreBackupBtn => '恢复备份';

  @override
  String get backup_restoreWarningText => '与任何应用程序版本的备份兼容。缺失的字段将使用安全默认值进行填充。';

  @override
  String get backup_included => '包括';

  @override
  String get backup_accounts => '账户';

  @override
  String get backup_transactions => '交易';

  @override
  String get backup_recurringPayments => '定期付款';

  @override
  String get backup_recurringHistory => '重复出现的历史';

  @override
  String get backup_budgets => '预算';

  @override
  String get backup_wishlist => '愿望清单';

  @override
  String get backup_lentPeople => '借出/借用 — 人';

  @override
  String get backup_lentRecords => '借出/借用 — 记录';

  @override
  String get backup_assets => '资产';

  @override
  String get backup_categories => '类别';

  @override
  String get backup_settings => '设置';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return '备份保存成功：\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return '备份失败：$error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return '（从 v$originalVersion → v$schemaVersion 升级）';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return '数据恢复成功！$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return '恢复失败：$error';
  }

  @override
  String get backup_restoreFailedCorrupted => '恢复失败：文件可能已损坏或不是昂贵的备份。';

  @override
  String get budget_noBudgetsYet => '还没有预算';

  @override
  String get budget_tapToAddBudget => '点击 + 设置每个类别的支出限额';

  @override
  String get budget_budgeted => '预算';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => '剩余可用额度';

  @override
  String get budget_spent => '已用';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => '超过限制';

  @override
  String get budget_unknown => '未知';

  @override
  String get budget_weeklyLabel => '每周';

  @override
  String get budget_monthlyLabel => '每月';

  @override
  String budget_overAmount(Object amount) {
    return '超出 $amount';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '剩余 $amount';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '使用了 $percent';
  }

  @override
  String get budget_editBudget => '编辑预算';

  @override
  String get budget_setBudget => '添加新预算';

  @override
  String get budget_budgetAmount => '预算金额';

  @override
  String budget_previewFor(Object catName) {
    return '“$catName”的预览';
  }

  @override
  String budget_spentAmount(Object amount) {
    return '已支出：$amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return '共 $amount';
  }

  @override
  String get budget_saveChanges => '保存更改';

  @override
  String get budget_budget => '预算';

  @override
  String get budget_rollover => '滚存 (信封预算)';

  @override
  String get budget_rolloverDesc => '将未使用的结余或超支顺延至下一周期';

  @override
  String get budget_rolloverBadge => '滚存';

  @override
  String budget_base(Object amount) {
    return '基础: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return '滚存 ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return '总可用: $amount';
  }

  @override
  String get budget_lastWeek => '上周';

  @override
  String get pacing_dailyBudget => '每日安全消费';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return '安全消费额度：每天 $amount（剩余 $days 天）';
  }

  @override
  String pacing_caution(Object amount) {
    return '消费节奏偏快 — 建议控制在每天 $amount';
  }

  @override
  String get pacing_overPaced => '节奏预警 — 请放缓开支以保持在预算内';

  @override
  String get pacing_budgetExhausted => '预算已达上限 — 无剩余每日额度';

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
  String get pacing_onTrack => '节奏良好';

  @override
  String get pacing_fast => '节奏偏快';

  @override
  String get pacing_alert => '节奏预警';

  @override
  String pacing_daysLeft(Object days) {
    return '剩余 $days 天';
  }

  @override
  String get pacing_setBudgetPrompt => '点击设置预算限额 →';

  @override
  String get pacing_dailyAvgPace => '每日节奏';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / 天';
  }

  @override
  String get calendar_title => '财务日历';

  @override
  String get calendar_subtitle => '每日支出热力图与到期提醒';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count 个零支出日';
  }

  @override
  String get calendar_zeroSpendDayTitle => '零支出日达成！';

  @override
  String get calendar_zeroSpendDayDesc => '非常棒的自律表现，今天没有任何支出。';

  @override
  String get calendar_billsDue => '到期账单与订阅';

  @override
  String get calendar_loansDue => '到期贷款还款';

  @override
  String get calendar_forwardBills => '账单与订阅';

  @override
  String get calendar_forwardLoans => '贷款还款';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => '预计收到的还款';

  @override
  String calendar_dayTransactions(Object count) {
    return '交易明细 ($count)';
  }

  @override
  String get calendar_noActivity => '该日期无交易或待办事项';

  @override
  String get calendar_today => '今天';

  @override
  String calendar_averageDaily(Object amount) {
    return '日均消费：$amount';
  }

  @override
  String get wrapped_title => 'Expensy 年度总结';

  @override
  String wrapped_bannerTitle(Object month) {
    return '您的 $month 月度账单已生成！';
  }

  @override
  String get wrapped_bannerSub => '点击查看您的月度财务回顾';

  @override
  String get wrapped_theBigPicture => '总体概况';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return '以下是您在 $month 的资金流动';
  }

  @override
  String get wrapped_totalInflow => '总收入';

  @override
  String get wrapped_totalOutflow => '总支出';

  @override
  String get wrapped_netSavings => '净结余';

  @override
  String wrapped_savingsRate(Object rate) {
    return '储蓄率: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => '钱花在哪了？';

  @override
  String wrapped_topCategorySub(Object category) {
    return '您的最高支出类别是 $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '占总支出的 $percent';
  }

  @override
  String get wrapped_biggestSplurgeTitle => '最大单笔支出';

  @override
  String get wrapped_biggestSplurgeSub => '本月单笔最高支出';

  @override
  String get wrapped_noSplurge => '无大额支出！本月没有支出记录。';

  @override
  String get wrapped_heroHabitTitle => '优秀习惯';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count 天零支出';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return '您达成了 $count 天零支出记录。财务自律非常出色！';
  }

  @override
  String get wrapped_receiptTitle => '月度账单';

  @override
  String get wrapped_obscureToggle => '隐藏金额以便分享';

  @override
  String get wrapped_showToggle => '显示金额';

  @override
  String get wrapped_replay => '重播回顾';

  @override
  String get insights_other => '其他';

  @override
  String get insights_noDataYet => '还没有数据';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions => '添加一些交易以查看见解';

  @override
  String get insights_thisMonthVsLastMonth => '本月与上个月';

  @override
  String get insights_dailyAverage => '每日平均';

  @override
  String insights_perDayBasedOn(Object days) {
    return '每天 · 基于本月 $days 天';
  }

  @override
  String get insights_incomeVsExpenses => '收入与支出';

  @override
  String insights_incomeAmount(Object amount) {
    return '收入 $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return '支出 $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '本月节省了 $percent';
  }

  @override
  String get insights_topSpendingCategories => '最高支出类别';

  @override
  String insights_percentOfTotal(Object percent) {
    return '占总数的 $percent';
  }

  @override
  String get insights_biggestExpenseThisMonth => '本月最大开支';

  @override
  String get insights_categoryTrends => '类别趋势（与上个月相比）';

  @override
  String get insights_12MonthTrend => '12 个月趋势';

  @override
  String get insights_incomeLabel => '收入';

  @override
  String get insights_expensesLabel => '费用';

  @override
  String get categories_expenseLabel => '费用';

  @override
  String get categories_incomeLabel => '收入';

  @override
  String get categories_editCategory => '编辑类别';

  @override
  String get categories_addCategory => '添加类别';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => '类别名称';

  @override
  String get categories_saveChanges => '保存更改';

  @override
  String get statistics_other => '其他';

  @override
  String get statistics_allAccounts => '所有帐户';

  @override
  String get statistics_income => '收入';

  @override
  String get statistics_expenses => '费用';

  @override
  String get statistics_expense => '费用';

  @override
  String get statistics_net => '净';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return '6 个月概览 · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6 个月概述';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '预算的 $percent';
  }

  @override
  String get add_transaction_editTransaction => '编辑交易';

  @override
  String get add_transaction_addTransaction => '输入交易';

  @override
  String get add_transaction_amount => '金额';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount 将从 $accountName 中扣除';
  }

  @override
  String get add_transaction_accountFallback => '帐户';

  @override
  String get add_transaction_descriptionOptional => '描述（可选）';

  @override
  String get add_transaction_noteOptional => '注意（可选）';

  @override
  String get add_transaction_saveChanges => '保存更改';

  @override
  String get more_statistics => '统计';

  @override
  String get more_statisticsSub => '图表和每月摘要';

  @override
  String get more_insights => '见解';

  @override
  String get more_insightsSub => '趋势、平均值和类别分析';

  @override
  String get more_currencyConverter => '货币转换器';

  @override
  String get more_currencyConverterSub => '货币之间即时转换';

  @override
  String get more_wishlist => '愿望清单';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => '借钱';

  @override
  String more_lentMoneySub(Object count) {
    return '$count 未完成';
  }

  @override
  String get more_assets => '资产';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => '类别';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => '出口交易';

  @override
  String get more_exportTransactionsSub => '另存为 Excel (.xlsx)';

  @override
  String get more_backupRestore => '备份与恢复';

  @override
  String get more_backupRestoreSub => '保存或加载您的数据';

  @override
  String get more_settings => '设置';

  @override
  String get more_settingsSub => '主题、货币和偏好';

  @override
  String get more_sectionTools => '金融工具';

  @override
  String get more_sectionAnalytics => '分析与洞察';

  @override
  String get more_sectionPreferences => '偏好与数据';

  @override
  String home_greeting(Object name) {
    return '嗨，$name 👋';
  }

  @override
  String get home_there => '那里';

  @override
  String get home_income => '收入';

  @override
  String get home_expenses => '费用';

  @override
  String get home_net => '净';

  @override
  String get wishlist_noItems => '没有愿望清单项目';

  @override
  String get wishlist_noItemsSub => '点击 + 添加您要保存的项目';

  @override
  String get wishlist_editItem => '编辑项目';

  @override
  String get wishlist_addWishlistItem => '添加愿望清单项目';

  @override
  String get wishlist_itemName => '商品名称';

  @override
  String get wishlist_targetPrice => '目标价格';

  @override
  String get wishlist_priorityLow => '低';

  @override
  String get wishlist_priorityMedium => '中等';

  @override
  String get wishlist_priorityHigh => '高';

  @override
  String get wishlist_notesOptional => '注释（可选）';

  @override
  String get wishlist_saveChanges => '保存更改';

  @override
  String get wishlist_addItem => '添加项目';

  @override
  String get wishlist_fundThisItem => '为心愿存钱';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '已完成 $percent ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => '目标已达成 — 可以购买啦！';

  @override
  String get wishlist_buyNow => '立即购买';

  @override
  String get wishlist_purchaseTitle => '购买心愿单物品';

  @override
  String get wishlist_purchasePrompt => '是否要记录一笔支出交易并从账户扣除该金额？';

  @override
  String get wishlist_recordAndDeduct => '记账并扣款';

  @override
  String get wishlist_markPurchasedOnly => '仅标记为已购买';

  @override
  String wishlist_itemPurchased(String name) {
    return '已将「$name」标记为已购买！';
  }

  @override
  String get wishlist_viewGoal => '查看储蓄目标';

  @override
  String savings_linkedWishlist(String item) {
    return '已关联心愿单物品: $item';
  }

  @override
  String get lended_theyOweMe => '他们欠我';

  @override
  String get lended_iOweThem => '我欠他们';

  @override
  String get lended_net => '净';

  @override
  String get lended_noOneYet => '还没有人';

  @override
  String get lended_noOneYetSub => '点击 + 添加您借出或借出的人';

  @override
  String get lended_owesYou => '欠你的';

  @override
  String get lended_youOwe => '你欠';

  @override
  String get lended_settledUp => '已安顿';

  @override
  String get lended_noActiveRecords => '没有活动记录';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条未结清记录',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => '编辑人物';

  @override
  String get lended_addPerson => '添加人员';

  @override
  String get lended_name => '姓名';

  @override
  String get lended_notesOptional => '注释（可选）';

  @override
  String get lended_saveChanges => '保存更改';

  @override
  String get assets_totalAssets => '总资产';

  @override
  String get assets_items => '项目';

  @override
  String get assets_noAssetsYet => '还没有资产';

  @override
  String get assets_noAssetsYetSub => '点击 + 添加产品或资产';

  @override
  String get assets_editAsset => '编辑资产';

  @override
  String get assets_addAsset => '添加资产';

  @override
  String get assets_productAssetName => '产品/资产名称';

  @override
  String get assets_value => '价值';

  @override
  String get assets_notesOptional => '注释（可选）';

  @override
  String get assets_saveChanges => '保存更改';

  @override
  String get currency_converter_loadingRates => '正在加载汇率...';

  @override
  String get currency_converter_ratesUnavailable => '汇率不可用。连接到互联网并同步。';

  @override
  String get currency_converter_rateAgeJustNow => '刚才';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return '$minutes 分钟前';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '$hours 小时前';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return '$days 天前';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return '$fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return '转出 ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return '转入 ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded => '汇率未加载 — 金额将按原样转移';

  @override
  String get transfer_amount => '金额';

  @override
  String get transfer_noteOptional => '注意（可选）';

  @override
  String get export_from => '来自';

  @override
  String get export_to => '到';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '范围内共有 $count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return '已保存：$path';
  }

  @override
  String get export_complete => '导出完成';

  @override
  String get export_exporting => '正在导出...';

  @override
  String get export_exportAsExcel => '导出为 Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return '删除“$name”？此操作无法撤消。';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => '按代码或名称搜索...';

  @override
  String get accounts_accounts => '账户';

  @override
  String get accounts_totalBalance => '总余额';

  @override
  String get accounts_excluded => '已排除';

  @override
  String get accounts_goldPriceNotYetLoade => '黄金价格尚未加载。请稍等片刻再试。';

  @override
  String get accounts_accountType => '账户类型';

  @override
  String get accounts_currency => '货币';

  @override
  String get accounts_goldPurityKarat => '黄金纯度 (Karat)';

  @override
  String get accounts_weight => '重量';

  @override
  String get accounts_excludeFromTotalBala => '从总余额中排除';

  @override
  String get accounts_dontLinkToCard => '不与卡关联';

  @override
  String get accounts_dontLinkToCardDesc => '手动管理此账户余额并阻止卡与此账户关联';

  @override
  String get accounts_color => '颜色';

  @override
  String get accounts_liveGoldValue => '实时黄金价值';

  @override
  String get accounts_enterWeightAboveToSe => '在上方输入重量以查看价值';

  @override
  String get add_transaction_expense => '支出';

  @override
  String get add_transaction_income => '收入';

  @override
  String get add_transaction_account => '账户';

  @override
  String get add_transaction_category => '类别';

  @override
  String get assets_assets => '资产';

  @override
  String get backup_restoreBackup => '恢复备份？';

  @override
  String get backup_cancel => '取消';

  @override
  String get backup_replaceData => '替换数据';

  @override
  String get backup_backupRestore => '备份与恢复';

  @override
  String get backup_everythingAlways => '一切，永远';

  @override
  String get backup_createBackup => '创建备份';

  @override
  String get backup_saveAsJson => '另存为 JSON';

  @override
  String get backup_exportsAllAppDataToA => '将所有应用数据导出到便携文件';

  @override
  String get backup_restoreBackup_ => '恢复备份';

  @override
  String get backup_loadFromJson => '从 JSON 加载';

  @override
  String get backup_picksABackupFileAndR => '选择备份文件并恢复';

  @override
  String get backup_thisOverwritesAllCur => '这将覆盖所有当前数据。';

  @override
  String get budget_budgets => '预算';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => '超出预算';

  @override
  String get budget_thisCategoryAlreadyH => '该类别已有预算。点击编辑。';

  @override
  String get budget_period => '周期';

  @override
  String get budget_monthly => '每月';

  @override
  String get budget_weekly => '每周';

  @override
  String get budget_category => '类别';

  @override
  String get categories_categories => '类别';

  @override
  String get categories_expense => '支出';

  @override
  String get categories_income => '收入';

  @override
  String get categories_color => '颜色';

  @override
  String get categories_icon => '图标';

  @override
  String get categories_autoBasedOnName => '自动 (基于名称)';

  @override
  String get categories_expenseCategories => '支出类别';

  @override
  String get categories_incomeCategories => '收入类别';

  @override
  String get currency_converter_currencyConverter => '货币转换器';

  @override
  String get currency_converter_amount => '金额';

  @override
  String get currency_converter_convertedTo => '转换为';

  @override
  String get export_exportTransactions => '导出交易';

  @override
  String get export_dateRange => '日期范围';

  @override
  String get export_formatExcelXlsx => '格式：Excel (.xlsx)';

  @override
  String get export_exportAsPdf => '导出为 PDF 报告';

  @override
  String get export_formatPdf => '格式: PDF 财务报告 (.pdf)';

  @override
  String get export_pdfGenerating => '正在生成 PDF...';

  @override
  String get export_pdfTitle => '财务报告';

  @override
  String get export_pdfSummary => '财务摘要';

  @override
  String get export_pdfInflow => '总收入';

  @override
  String get export_pdfOutflow => '总支出';

  @override
  String get export_pdfNet => '净结余';

  @override
  String get export_pdfSavingsRate => '储蓄率';

  @override
  String get export_pdfCategoryBreakdown => '分类支出明细';

  @override
  String get export_pdfTransactions => '交易流水明细';

  @override
  String get export_pdfNetWorthBreakdown => '资产与负债概览';

  @override
  String get export_pdfShare => '分享报告';

  @override
  String get export_pdfPrint => '打印 / 预览';

  @override
  String get export_pdfGeneratedBy => '由 Expensy 生成 • 私密且离线';

  @override
  String get home_totalBalance => '总余额';

  @override
  String get home_accounts => '账户';

  @override
  String get home_recentTransactions => '近期交易';

  @override
  String get home_noTransactionsYet => '暂无交易';

  @override
  String get home_add => '添加';

  @override
  String get home_goodMorning => '早上好';

  @override
  String get home_goodAfternoon => '下午好';

  @override
  String get home_goodEvening => '晚上好';

  @override
  String get home_transferAction => '转账';

  @override
  String get home_converterAction => '换算';

  @override
  String get home_insightsAction => '洞察';

  @override
  String get home_calendarAction => '日历';

  @override
  String get home_forecastAction => '预测';

  @override
  String get home_manage => '管理';

  @override
  String get home_seeAll => '查看全部';

  @override
  String get home_addAccount => '添加账户';

  @override
  String get home_cards => '卡片';

  @override
  String get home_addCard => '添加卡片';

  @override
  String get home_monthlyOverview => '月度概览';

  @override
  String get home_savingsRate => '储蓄率';

  @override
  String get insights_insights => '洞察';

  @override
  String get lended_person_deletePerson => '删除人员';

  @override
  String get lended_person_editPerson => '编辑人员';

  @override
  String get lended_person_color => '颜色';

  @override
  String get lended_person_saveChanges => '保存更改';

  @override
  String get lended_person_settled => '已结清';

  @override
  String get lended_person_settle => '结清';

  @override
  String get lended_person_setADueDateFirstToEn => '请先设置到期日期以启用提醒。';

  @override
  String get lended_person_iLent => '我借出';

  @override
  String get lended_person_iBorrowed => '我借入';

  @override
  String get lended_person_accountOptional => '账户 (可选)';

  @override
  String get lended_person_dueDateReminder => '到期提醒';

  @override
  String get lended_person_remindMeAt => '提醒我于';

  @override
  String get lended_person_active => '活跃';

  @override
  String get lended_person_settled_ => '已结清';

  @override
  String get lended_lentMoney => '借出的钱';

  @override
  String get lended_overdue => '逾期';

  @override
  String get lended_color => '颜色';

  @override
  String get more_more => '更多';

  @override
  String get onboarding_back => '返回';

  @override
  String get onboarding_welcomeToExpensy => '欢迎使用 Expensy！';

  @override
  String get onboarding_restoreABackup => '恢复备份';

  @override
  String get onboarding_loadAPreviouslySaved => '加载之前保存的 Expensy JSON 文件';

  @override
  String get onboarding_or => '或';

  @override
  String get onboarding_startFresh => '重新开始';

  @override
  String get onboarding_firstWhatShouldWeCal => '首先，我们怎么称呼您？';

  @override
  String get onboarding_defaultCurrency => '默认货币';

  @override
  String get onboarding_thisWillBeUsedAcross => '这将在整个应用中使用。\n您以后可以在设置中更改。';

  @override
  String get onboarding_searchAllCurrencies => '搜索所有货币';

  @override
  String get onboarding_yourFirstAccount => '您的第一个账户';

  @override
  String get onboarding_setUpYourMainAccount => '设置您的主账户以开始跟踪。';

  @override
  String get onboarding_accountType => '账户类型';

  @override
  String get onboarding_currency => '货币';

  @override
  String get onboarding_color => '颜色';

  @override
  String get recurring_recurring => '定期';

  @override
  String get recurring_income => '收入';

  @override
  String recurring_2D(String days) {
    return '−2天';
  }

  @override
  String get recurring_skipNextPayment => '跳过下一次付款？';

  @override
  String get recurring_cancel => '取消';

  @override
  String get recurring_skip => '跳过';

  @override
  String get recurring_noHistoryYet => '暂无历史记录';

  @override
  String get recurring_expense => '支出';

  @override
  String get recurring_income_ => '收入';

  @override
  String get recurring_every => '每 ';

  @override
  String get recurring_days => '天';

  @override
  String get recurring_weeks => '周';

  @override
  String get recurring_months => '月';

  @override
  String get recurring_years => '年';

  @override
  String get recurring_payments => '付款';

  @override
  String get recurring_totalCost => '总费用';

  @override
  String get recurring_account => '账户';

  @override
  String get recurring_category => '类别';

  @override
  String get recurring_paymentReminder => '付款提醒';

  @override
  String get recurring_notificationWillFire => '通知将于下一次到期日在这个时间触发。';

  @override
  String get recurring_remind2DaysBefore => '提前 2 天提醒';

  @override
  String get statistics_statistics => '统计';

  @override
  String get statistics_expensesByCategory => '按类别支出';

  @override
  String get transactions_transactions => '交易';

  @override
  String get transactions_settled => '已结清';

  @override
  String get transfer_transfer => '转账';

  @override
  String get transfer_from => '从';

  @override
  String get transfer_to => '到';

  @override
  String get transfer_enterAnAmountToSeeTh => '输入金额以查看转换';

  @override
  String get wishlist_wishlist => '愿望清单';

  @override
  String get wishlist_priority => '优先级';

  @override
  String get shared_widgets_delete => '删除？';

  @override
  String get shared_widgets_cancel => '取消';

  @override
  String get shared_widgets_delete_ => '删除';

  @override
  String get shared_widgets_none => '无';

  @override
  String get shared_widgets_selectCurrency => '选择货币';

  @override
  String get main_home => '首页';

  @override
  String get main_transactions => '交易';

  @override
  String get main_recurring => '重复';

  @override
  String get main_accounts => '账户';

  @override
  String get main_budgets => '预算';

  @override
  String get main_more => '更多';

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
  String get onboarding_chooseLanguage => '选择语言';

  @override
  String get error_required => '此字段为必填项';

  @override
  String recurring_subscriptions(Object count) {
    return '订阅 ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return '分期付款 ($count)';
  }

  @override
  String get recurring_recurringType => '重复类型';

  @override
  String get recurring_subscription => '订阅';

  @override
  String get recurring_installment => '分期付款';

  @override
  String get recurring_installmentsRequireEndDate => '分期付款必须有最终付款日期。';

  @override
  String get backup_importFromOtherApps => '从其他应用程序导入';

  @override
  String get backup_importDescription => '从支持的应用程序导入数据';

  @override
  String get backup_importFromGreenStash => '从 GreenStash (.json) 导入';

  @override
  String get backup_automaticBackup => '自动备份';

  @override
  String get backup_dailyAutoBackup => '每日自动备份';

  @override
  String backup_runsDailyAt(String time) {
    return '每天在 $time';
  }

  @override
  String backup_lastBackup(String time) {
    return '上次备份：$time';
  }

  @override
  String backup_savingTo(String path) {
    return '保存至：$path';
  }

  @override
  String get backup_changeTime => '更改时间';

  @override
  String get backup_changeFolder => '更改文件夹';

  @override
  String get budget_budgetsAndGoals => '预算和目标';

  @override
  String get onboarding_restoreGreenStash => '从 GreenStash (.json) 恢复';

  @override
  String get savings_goalNotFound => '未找到目标';

  @override
  String get savings_savedSoFar => '到目前为止已保存';

  @override
  String get savings_target => '目标';

  @override
  String savings_targetDate(String date) {
    return '目标日期：$date';
  }

  @override
  String get savings_contribute => '贡献';

  @override
  String get savings_withdraw => '提取';

  @override
  String get savings_noAccounts => '没有可用的帐户。请先添加一个帐户。';

  @override
  String get settings_budgetAlerts => '预算提醒';

  @override
  String get settings_budgetAlertsSub => '达到预算或目标时通知';

  @override
  String get settings_dailyReminder => '每日提醒';

  @override
  String get settings_dailyReminderSub => '每天提醒记录交易';

  @override
  String get settings_reminderTime => '提醒时间';

  @override
  String get settings_hapticFeedback => '触觉反馈';

  @override
  String get settings_hapticFeedbackSub => '互动时振动';

  @override
  String get savings_saveGoal => '保存目标';

  @override
  String get more_loans => '贷款';

  @override
  String more_loansSub(num count) {
    return '活跃贷款';
  }

  @override
  String get loans_title => '贷款';

  @override
  String get loans_addLoan => '添加贷款';

  @override
  String get loans_editLoan => '编辑贷款';

  @override
  String get loans_loanName => '贷款名称';

  @override
  String get loans_amount => '金额';

  @override
  String get loans_startDate => '开始日期';

  @override
  String get loans_endDate => '结束日期';

  @override
  String get loans_interestRateOptional => '利率（可选）';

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
  String get loans_account => '关联账户';

  @override
  String get loans_monthlyPayment => '每月还款';

  @override
  String get loans_totalPayable => '应还总额';

  @override
  String get loans_remaining => '剩余';

  @override
  String get loans_paid => '已还';

  @override
  String get loans_logPayment => '记录还款';

  @override
  String get loans_paymentReminder => '还款提醒';

  @override
  String get loans_reminderDay => '提醒日期';

  @override
  String get loans_notes => '备注';

  @override
  String get loans_saveLoan => '保存贷款';

  @override
  String get loans_deleteLoan => '删除贷款';

  @override
  String get loans_settled => '已结清';

  @override
  String loans_durationMonths(num count) {
    return '个月';
  }

  @override
  String get loans_paymentHistory => '还款记录';

  @override
  String get loans_noPayments => '暂无还款记录';

  @override
  String get loans_outstandingDebt => '未还债务';

  @override
  String get loans_monthlyObligation => '每月应还';

  @override
  String get insights_loans => '贷款';

  @override
  String get backup_loans => '贷款';

  @override
  String get backup_loanPayments => '贷款还款';

  @override
  String get more_yearlyAnalysis => '年度分析';

  @override
  String get more_yearlyAnalysisSub => '逐月现金流预测';

  @override
  String get yearly_title => '年度分析';

  @override
  String get yearly_recurringExp => '定期支出';

  @override
  String get yearly_recurringInc => '定期收入';

  @override
  String get yearly_loans => '贷款还款';

  @override
  String get yearly_borrowed => '借入到期';

  @override
  String get yearly_lentDue => '借出到期';

  @override
  String get yearly_inflow => '流入';

  @override
  String get yearly_outflow => '流出';

  @override
  String get yearly_netFlow => '净流量';

  @override
  String get yearly_totalInflow => '总流入';

  @override
  String get yearly_totalOutflow => '总流出';

  @override
  String get yearly_netCashFlow => '净现金流';

  @override
  String get yearly_noData => '暂无预测活动';

  @override
  String get yearly_noDataSub => '添加定期付款或贷款以查看预测';

  @override
  String get budget_addBudget => '添加预算';

  @override
  String get budget_addGoal => '添加储蓄目标';

  @override
  String get add_transaction_possibleDuplicate => '可能是重复交易';

  @override
  String get add_transaction_goBack => '返回';

  @override
  String get add_transaction_saveAnyway => '仍然保存';

  @override
  String get loans_confirmDeleteLoan => '确定要删除此贷款及其所有还款记录吗？';

  @override
  String get loans_deletePayment => '删除还款';

  @override
  String get loans_confirmDeletePayment => '确定要删除此还款记录吗？';

  @override
  String get split_transactions_title => '拆分分类';

  @override
  String get split_transactions_badge => '拆分';

  @override
  String get split_transactions_addSplit => '添加拆分';

  @override
  String get split_transactions_removeSplit => '删除拆分';

  @override
  String get split_transactions_allocated => '已分配';

  @override
  String get split_transactions_remaining => '剩余';

  @override
  String get split_transactions_fillRemaining => '填满剩余';

  @override
  String get split_transactions_breakdown => '拆分明细';

  @override
  String get split_transactions_mismatchError => '拆分金额必须等于总金额。';

  @override
  String get netWorth_title => '净资产';

  @override
  String get netWorth_subtitle => '跟踪总资产、负债和财富随时间的变化';

  @override
  String get netWorth_current => '当前净资产';

  @override
  String get netWorth_trend => '净资产走势';

  @override
  String get netWorth_totalAssets => '总资产';

  @override
  String get netWorth_totalLiabilities => '总负债';

  @override
  String get netWorth_liquidCash => '现金与银行账户';

  @override
  String get netWorth_goldValuation => '实物黄金';

  @override
  String get netWorth_fixedAssets => '房产与投资';

  @override
  String get netWorth_moneyLent => '借出款项（应收款）';

  @override
  String get netWorth_creditDebt => '信用卡与透支';

  @override
  String get netWorth_loanDebt => '应付贷款';

  @override
  String get netWorth_moneyBorrowed => '借入款项（应付款）';

  @override
  String get netWorth_assetBreakdown => '资产分布';

  @override
  String get netWorth_liabilityBreakdown => '负债分布';

  @override
  String get netWorth_noHistory => '随着记录每日快照，净资产历史将随时间自动建立。';

  @override
  String get netWorth_debtRatio => '负债率';

  @override
  String get netWorth_quickActions => '快捷操作';

  @override
  String get netWorth_history => '快照历史';

  @override
  String get creditCard_utilization => '额度使用率';

  @override
  String get creditCard_availableCredit => '可用额度';

  @override
  String get creditCard_limit => '信用额度';

  @override
  String get creditCard_statementBalance => '账单金额';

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
  String get creditCard_unbilledBalance => '未出账单';

  @override
  String get creditCard_payBill => '偿还信用卡';

  @override
  String get creditCard_allCaughtUp => '已全额还清！暂无待还账单';

  @override
  String get creditCard_payBillTitle => '还款信用卡账单';

  @override
  String get creditCard_payFromAccount => '扣款账户';

  @override
  String get creditCard_paymentAmount => '还款金额';

  @override
  String get creditCard_fullStatement => '账单金额';

  @override
  String get creditCard_fullBalance => '总欠款';

  @override
  String get creditCard_minPayment => '最低还款额';

  @override
  String get creditCard_customAmount => '自定义金额';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '已向 $cardName 还款 $amount';
  }

  @override
  String get creditCard_insufficientFunds => '还款金额超过可用余额';

  @override
  String get creditCard_invalidAmount => '请输入有效的还款金额';

  @override
  String get onboarding_skipForNow => '暂时跳过';

  @override
  String get onboarding_addCard => '添加卡片';

  @override
  String get onboarding_skipCardDesc => '如果您现在不想添加卡片，可以跳过此步骤。';

  @override
  String get onboarding_cardNameLabel => '卡片名称（例如：Visa 白金卡）';

  @override
  String get onboarding_debitCard => '借记卡';

  @override
  String get onboarding_creditLimit => '信用额度';

  @override
  String get onboarding_amountUsed => '已用金额';

  @override
  String get accounts_cardHolderOptional => '持卡人姓名（可选）';

  @override
  String accounts_last4Digits(String digits) {
    return '卡号后4位';
  }

  @override
  String get accounts_expiryDate => '到期日 (MM/YY)';

  @override
  String get accounts_creditLimitOptional => '信用额度（可选）';

  @override
  String get accounts_minPaymentOptional => '最低还款额（可选）';

  @override
  String get accounts_statementDayOptional => '账单日（可选）';

  @override
  String accounts_statementDayExample(String day) {
    return '例如：20';
  }

  @override
  String get accounts_dueDayOptional => '还款日（可选）';

  @override
  String accounts_dueDayExample(String day) {
    return '例如：10';
  }

  @override
  String get accounts_linkedAccountOptional => '关联银行账户（可选）';

  @override
  String get accounts_excludeCardBalance => '从账户总余额中排除卡片余额';

  @override
  String get accounts_excludeCardBalanceDesc => '此卡片的余额不会计入关联的银行账户总额。';

  @override
  String get accounts_cardHolderHeader => '持卡人';

  @override
  String get accounts_expHeader => '到期';

  @override
  String get accounts_notifyOnDueDate => '将在还款日向您发送提醒';

  @override
  String get accounts_notifyWhenDue => '在还款到期时接收提醒';

  @override
  String get accounts_remind2DaysBeforeDesc => '在还款到期前 2 天接收提前提醒';

  @override
  String get accounts_targetSaved => '目标 / 已存';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => '更改分类';

  @override
  String get transactions_deleteSelected => '删除选中项';

  @override
  String get transactions_advancedFilters => '高级筛选';

  @override
  String get transactions_clearAll => '清空全部';

  @override
  String get transactions_amountRange => '金额范围';

  @override
  String get transactions_minAmount => '最小金额';

  @override
  String get transactions_maxAmount => '最大金额';

  @override
  String get transactions_applyFilters => '应用筛选';

  @override
  String get presets_new => '新建';

  @override
  String get presets_presetName => '预设名称（例如：早晨咖啡）';

  @override
  String get presets_defaultAmount => '默认金额';

  @override
  String get savings_goalName => '目标名称';

  @override
  String get savings_goalNameHint => '例如：新车、度假';

  @override
  String get savings_targetAmount => '目标金额';

  @override
  String get savings_targetDateOptional => '目标日期（可选）';

  @override
  String get savings_selectDate => '选择日期';

  @override
  String get savings_amountRequired => '金额不能为空';

  @override
  String get savings_noteOptional => '备注（可选）';

  @override
  String get loans_skipInstallment => '跳过下一次贷款还款？';

  @override
  String get recurring_confirmDelete => '确定要删除此周期性付款吗？';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF 财务报告';

  @override
  String get export_pdfNoTransactions => '在所选日期范围内未记录任何交易。';

  @override
  String get savings_saved => '已存';

  @override
  String get export_pdfDate => '日期';

  @override
  String get export_pdfDescription => '描述';

  @override
  String get accounts_noCardsYet => '无卡片';

  @override
  String get accounts_tapToAddCard => '点击 + 添加第一张卡片';

  @override
  String get savings_noGoalsYet => '暂无储蓄目标';

  @override
  String get savings_tapToAddGoal => '点击 + 设定新目标';

  @override
  String get netWorth_recordSnapshot => '记录快照';

  @override
  String get netWorth_snapshotRecorded => '快照已记录';

  @override
  String get savings_noContributionsYet => '暂无存入记录';

  @override
  String get creditCard_closesStatementBillingCycle => '结清当期对账单计费周期';

  @override
  String get creditCard_clearsTotalDebt => '全额还清卡片所有欠款';

  @override
  String get creditCard_requiredMinPayment => '最低还款额';

  @override
  String get creditCard_specifyCustomAmount => '指定自定义还款金额';

  @override
  String common_itemDeleted(String name) {
    return '已删除 \"$name\"';
  }

  @override
  String get common_accountDeleted => '账户已删除';

  @override
  String get common_cardDeleted => '卡片已删除';

  @override
  String get common_transactionDeleted => '交易已删除';

  @override
  String get common_recordDeleted => '记录已删除';

  @override
  String get common_paymentDeleted => '付款已删除';

  @override
  String get loans_skippedInstallment => '已跳过本期贷款分期';

  @override
  String loans_loggedPayment(String amount) {
    return '已记录 $amount 的还款';
  }

  @override
  String get loans_notificationsPermissionRequired => '需要通知权限';

  @override
  String get creditCard_selectFundingAccount => '请选择扣款账户';

  @override
  String get presets_presetUpdated => '预设已更新';

  @override
  String get presets_presetAdded => '预设已添加';

  @override
  String get presets_presetDeleted => '预设已删除';

  @override
  String transactions_deletedCount(int count, String countText) {
    return '已删除 $countText 个项目';
  }

  @override
  String get split_atLeastTwoCategories => '拆分至少需要 2 个类别。';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return '每个拆分项必须有类别且金额大于 0。';
  }

  @override
  String get presets_addQuickPresets => '添加一键快捷预设';

  @override
  String get presets_quickPresetsDesc => '一键记录日常咖啡、通勤或用餐';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '已记录 $title ($amount)';
  }

  @override
  String get presets_createPreset => '创建预设';

  @override
  String get presets_editQuickPreset => '编辑快捷预设';

  @override
  String get presets_newQuickPreset => '新建快捷预设';

  @override
  String get savings_addContribution => '存入资金';

  @override
  String get savings_withdrawFromGoal => '从目标取出';

  @override
  String get savings_contribution => '存入';

  @override
  String get savings_withdrawal => '取款';

  @override
  String get savings_unknownAccount => '未知账户';

  @override
  String get savings_fromAccount => '转出账户';

  @override
  String get savings_toAccount => '转入账户';

  @override
  String get presets_quickLog => '快捷记录';

  @override
  String accounts_dueOnDay(String day) {
    return '到期日：$day号';
  }

  @override
  String get accounts_cannotDeleteAccount => '无法删除账户';

  @override
  String get common_ok => '确定';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => '定期存款与大额存单';

  @override
  String get certificates_addCertificate => '添加存单';

  @override
  String get certificates_editCertificate => '编辑存单';

  @override
  String get certificates_noCertificates => '暂无存单';

  @override
  String get certificates_noCertificatesDesc => '跟踪您的高收益定期存单、利息收益及自动付息。';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => '进行中';

  @override
  String get certificates_matured => '已到期';

  @override
  String get certificates_amount => '本金金额';

  @override
  String get certificates_collectionType => '付息方式';

  @override
  String get certificates_collectedSoFar => '已收利息';

  @override
  String get certificates_expectedTotal => '预计总收益';

  @override
  String get certificates_startDate => '起息日';

  @override
  String get certificates_endDate => '到期日';

  @override
  String get certificates_redeem => '支取 / 赎回存单';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return '确定要提前赎回 \"$name\" 吗？本金 $amount 将原路退回至您的银行账户。';
  }

  @override
  String get certificates_redeemedSuccess => '存单已赎回，本金已成功退回。';

  @override
  String get certificates_name => '存单名称';

  @override
  String get certificates_interestRate => '年化利率 (%)';

  @override
  String get certificates_linkedBankAccount => '关联银行账户';

  @override
  String get certificates_periodicYield => '每期利息收益';

  @override
  String get certificates_paymentReminder => '利息派发提醒通知';

  @override
  String get certificates_reminderTime => '提醒时间';

  @override
  String get certificates_reminder2DaysBefore => '提前2天提醒';

  @override
  String get certificates_deleteCertificate => '删除存单';

  @override
  String get certificates_confirmDeleteCertificate =>
      '确定要删除此存单吗？所有关联的本金与利息交易都将被清除，资金将退回您的账户。';

  @override
  String get certificates_deleted => '存单已删除';

  @override
  String get onboarding_stayOnTopOfFinances => '随时掌控您的财务';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      '开启准时提醒，不再错过账单还款、还款日或预算超支提醒。';

  @override
  String get onboarding_featureBillTitle => '账单与还款日提醒';

  @override
  String get onboarding_featureBillDesc => '在信用卡账单日与贷款还款日前收到贴心提醒。';

  @override
  String get onboarding_featureBudgetTitle => '预算监控提醒';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return '当类别支出达到预算的80%或100%时即刻收到预警通知。';
  }

  @override
  String get onboarding_featureRecurringTitle => '周期性订阅';

  @override
  String get onboarding_featureRecurringDesc => '在定期账单和会员服务自动续费前提前知晓。';

  @override
  String get onboarding_allowNotifications => '允许通知';

  @override
  String get onboarding_maybeLater => '稍后再说';

  @override
  String get categories_subcategories => '子分类';

  @override
  String get categories_addSubcategory => '添加子分类';

  @override
  String get categories_parentCategory => '父级分类';

  @override
  String get categories_noneRoot => '无（顶级分类）';

  @override
  String get categories_loadDefaults => '加载默认子分类';

  @override
  String categories_defaultsLoaded(String count) {
    return '已加载 $count 个默认子分类';
  }

  @override
  String get categories_defaultsAlreadyLoaded => '默认子分类已加载';

  @override
  String get statistics_byCategory => '按分类';

  @override
  String get statistics_bySubcategory => '按子分类';

  @override
  String get backup_importFromTrackWallet => '从 TrackWallet 导入 (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '成功导入 $count 笔交易！';
  }

  @override
  String get onboarding_restoreTrackWallet => '从 TrackWallet 导入 (.csv)';

  @override
  String get transfer_categoryLocked => '转账（唯一默认分类）';

  @override
  String get loans_noLoans => '暂无贷款记录';

  @override
  String get loans_noLoansSub => '点击 + 记录房贷、个人贷款或分期付款';

  @override
  String get certificates_noCertificatesSub => '点击 + 追踪定期存款和存单';

  @override
  String get common_undo => '撤销';

  @override
  String get common_close => '关闭';

  @override
  String get common_required => '必填';

  @override
  String get common_invalid => '无效';

  @override
  String get common_none => '无';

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
    return '已启用 ($time)';
  }

  @override
  String get common_disabled => '已禁用';

  @override
  String get freq_daily => '每日';

  @override
  String get freq_yearly => '每年';

  @override
  String recurring_transfers(Object count) {
    return '转账 ($count)';
  }

  @override
  String get recurring_transfer => '转账';

  @override
  String get recurring_transferCaps => '转账';

  @override
  String get recurring_noRecurringTransfers => '暂无定期转账';

  @override
  String recurring_subtitleCount(String count) {
    return '$count 项订阅与定期收支';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / 周';
  }

  @override
  String get recurring_perMonth => '/ 月';

  @override
  String get recurring_fromAccount => '转出账户';

  @override
  String get recurring_toAccount => '转入账户';

  @override
  String recurring_targetAmount(String currency) {
    return '目标金额 ($currency)';
  }

  @override
  String get recurring_autoPayAt => '自动支付时间';

  @override
  String get recurring_autoPayOnDueDate => '到期自动入账';

  @override
  String get recurring_autoPayEnabledSub => '到期时自动记账';

  @override
  String get recurring_autoPayDisabledSub => '到期时自动记录此笔收支';

  @override
  String get recurring_autoPayTime => '自动入账时间';

  @override
  String get recurring_reminderEnabledSub => '将在到期当天提醒您';

  @override
  String get recurring_reminderDisabledSub => '在付款到期时接收提醒';

  @override
  String get recurring_earlyReminderEnabledSub => '提前 2 天在同一时间发送额外提醒';

  @override
  String get recurring_earlyReminderDisabledSub => '在到期前 2 天也发送提醒';

  @override
  String get recurring_addRecurringBtn => '添加定期项目';

  @override
  String get recurring_paymentDetails => '付款详情';

  @override
  String get recurring_linkedAccount => '关联账户';

  @override
  String get recurring_deletedAccount => '已删除的账户';

  @override
  String get recurring_frequency => '频率';

  @override
  String get recurring_type => '类型';

  @override
  String get recurring_startDate => '开始日期';

  @override
  String get recurring_nextDueDate => '下次到期日';

  @override
  String get recurring_autoPay => '自动支付';

  @override
  String get recurring_reminder => '提醒';

  @override
  String get recurring_endDate => '结束日期';

  @override
  String get recurring_totalValue => '总价值';

  @override
  String get recurring_notes => '备注';

  @override
  String get recurring_amountVaries => '不定额';

  @override
  String get recurring_upcomingPayments => '待付期次';

  @override
  String recurring_remainingCount(String count) {
    return '剩余 $count 期';
  }

  @override
  String get recurring_allInstallmentsCompleted => '全部分期已完成';

  @override
  String recurring_installmentOf(String num, String total) {
    return '第 $num/$total 期';
  }

  @override
  String get recurring_paymentPaid => '已付款';

  @override
  String get recurring_paymentSkipped => '已跳过';

  @override
  String get presets_transfer => '转账';

  @override
  String get presets_selectDifferentAccounts => '请选择不同的转出和转入账户。';

  @override
  String presets_targetAmountOptional(String currency) {
    return '$currency 目标金额（可选）';
  }

  @override
  String get transactions_transfers => '转账';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $countText 项',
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
      other: '$countText 笔记录',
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
  String get transactions_clearSelection => '取消选择';

  @override
  String get transactions_transferTitle => '转账交易';

  @override
  String get transactions_transferBody =>
      '此交易属于账户互转，为保持余额一致，不支持单独修改单边记录。是否删除整笔转账？';

  @override
  String get transactions_deleteTransfer => '删除转账';

  @override
  String get transactions_transferDeleted => '转账已删除';

  @override
  String get transactions_certTitle => '存单交易';

  @override
  String get transactions_certBody => '此交易关联了定期存款/存单。为保持本金和收益账目同步，请前往存单页面进行管理。';

  @override
  String get transactions_viewCertificate => '查看存单';

  @override
  String get transactions_openCertificates => '打开存单';

  @override
  String get transactions_loanFallback => '贷款';

  @override
  String get transactions_loanPayment => '贷款还款';

  @override
  String get transactions_goalContribution => '目标存入';

  @override
  String get transactions_goalWithdrawal => '目标取出';

  @override
  String get calendar_repayment => '还款';

  @override
  String get calendar_transfersDue => '待执行的定期转账';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText 个账户',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => '账户';

  @override
  String get accounts_tabCards => '银行卡';

  @override
  String get accounts_addCardBtn => '添加银行卡';

  @override
  String get accounts_addNewCardBtn => '添加新银行卡';

  @override
  String get accounts_editCard => '编辑银行卡';

  @override
  String get accounts_cardNameHint => '卡片名称（如 Visa 白金卡）';

  @override
  String get accounts_debitCard => '借记卡';

  @override
  String get accounts_prepaidCard => '预付卡';

  @override
  String get accounts_pinToWidget => '固定到小组件';

  @override
  String get accounts_unpinFromWidget => '从小组件取消固定';

  @override
  String accounts_maxPinnedWarning(String count) {
    return '最多只能固定 3 个账户';
  }

  @override
  String get accounts_selectLinkedBank => '请为此借记卡选择关联的银行账户。';

  @override
  String get accounts_debitSharesBalance => '借记卡与其关联的银行账户共享余额。';

  @override
  String get accounts_linkedBankRequired => '关联银行账户（必填）';

  @override
  String get accounts_amountCurrentlyOwed => '当前待还金额';

  @override
  String get accounts_initialAmountOwed => '初始待还金额';

  @override
  String get accounts_cardDebtHint => '输入此卡当前欠款金额（将记录为负债）';

  @override
  String accounts_nextCycleCloses(String day) {
    return '下个账单周期约在每月 $day 日结算';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return '现货金价（${karat}K黄金/克）';
  }

  @override
  String get accounts_weightTimesPurity => '重量 × 纯度';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return '此账户有 $count 个活跃的定期收支，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return '此账户有 $count 个活跃贷款，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return '此账户有 $count 份未结存单，请先赎回或删除。';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return '此账户有 $count 条未结清借贷记录，请先结清。';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return '此账户被 $count 笔储蓄供款引用，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return '此账户被 $count 个快捷预设使用，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return '此账户关联了 $count 张银行卡，请先取消关联或删除。';
  }

  @override
  String get add_transaction_selectAccountOrCard => '请选择账户或银行卡。';

  @override
  String get add_transaction_balanced => '已平衡';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已存在 $countText 笔相似交易：',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets 个预算 · $goals 个目标';
  }

  @override
  String get budget_savingsGoalsCaps => '储蓄目标';

  @override
  String budget_percentSaved(String percent) {
    return '已存 $percent';
  }

  @override
  String budget_ofTarget(String amount) {
    return '目标 $amount';
  }

  @override
  String get budget_goalsTab => '目标';

  @override
  String get budget_completed => '已完成';

  @override
  String get savings_newGoal => '新建储蓄目标';

  @override
  String get savings_editGoal => '编辑储蓄目标';

  @override
  String get certificates_activePrincipal => '在投本金';

  @override
  String get certificates_activeCount => '持有数量';

  @override
  String certificates_linkedBank(String name) {
    return '关联账户：$name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return '收益：$amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return '到期日：$date';
  }

  @override
  String get certificates_settledCaps => '已结清';

  @override
  String get certificates_activeCaps => '持有中';

  @override
  String get certificates_annualRate => '年利率';

  @override
  String get certificates_periodicYieldLabel => '每期收益';

  @override
  String get certificates_maturedAndSettled => '已到期并结清';

  @override
  String get certificates_payoutOverride => '收益（手动覆盖）';

  @override
  String certificates_dayRange(String from, String to) {
    return '日期（1-31日）';
  }

  @override
  String get certificates_noBankAccounts => '没有可用的银行账户，请先创建一个银行账户以接收收益。';

  @override
  String get certificates_selectLinkedBank => '请选择关联的银行账户。';

  @override
  String get creditCard_noFundingAccounts => '没有可用于还款的银行或现金账户。';

  @override
  String get creditCard_processing => '处理中...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '还款 $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth => '本月贷款/债务还款';

  @override
  String get insights_spendingForecast => '支出预测';

  @override
  String get insights_forecastPrefix => '按此速度，您还将支出 ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return '，至$month月底（剩余 $days 天）。';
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
  String get insights_forecastDisclaimer => '基于当前已发生的支出估算，不含未到期的定期账单。';

  @override
  String insights_forecastAccuracy(String days) {
    return '基于本月前 $days 天数据 — 越到月末越准确。';
  }

  @override
  String insights_projAmount(String amount) {
    return '预计：$amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return '（占预算的 $percent）';
  }

  @override
  String get insights_outstanding => '待还本息';

  @override
  String get insights_monthlyObligation => '每月还款';

  @override
  String get loans_principal => '贷款本金';

  @override
  String get loans_interestRate => '利率';

  @override
  String get loans_duration => '期限';

  @override
  String get loans_transferTo => '放款入账账户';

  @override
  String get loans_payFrom => '还款扣款账户';

  @override
  String loans_dueDayTime(String day, String time) {
    return '到期：每月 $day 日 $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count 个活跃';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count 项实用工具与偏好设置';
  }

  @override
  String get more_totalWealthCaps => '总资产净值';

  @override
  String get more_liveNetWorthSub => '汇总所有账户与资产的实时净资产';

  @override
  String more_assetsAmount(String amount) {
    return '资产：$amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return '负债：$amount';
  }

  @override
  String get netWorth_debtFree => '无负债';

  @override
  String get netWorth_showLess => '收起';

  @override
  String netWorth_showAll(String count) {
    return '查看全部 ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return '暂无负债记录！当前总欠款为 0.00。';
  }

  @override
  String get netWorth_lentDebts => '借出 / 借款';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return '资产：$assets · 账户：$accounts';
  }

  @override
  String get onboarding_nameRequired => '请输入名称';

  @override
  String get onboarding_popularCurrencies => '常用货币';

  @override
  String get onboarding_debitCardNextStep => '您可以在下一步为此银行账户添加一张借记卡';

  @override
  String get onboarding_addDebitCardTitle => '添加借记卡';

  @override
  String get onboarding_addDebitCardDesc => '将借记卡关联到您的新银行账户，轻松记录日常消费。';

  @override
  String get onboarding_cardName => '卡片名称';

  @override
  String get onboarding_cardholderName => '持卡人姓名';

  @override
  String onboarding_last4Digits(String digits) {
    return '卡号后四位';
  }

  @override
  String get onboarding_cardColor => '卡片颜色';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return '共 $total 天中零消费天数';
  }

  @override
  String get wrapped_savingsRateLabel => '储蓄率';

  @override
  String get wrapped_topCategoryLabel => '最高支出分类';

  @override
  String get wrapped_zeroSpendDaysLabel => '零消费日';

  @override
  String get wrapped_footerTag => '★ 私密离线 · 财务尽在掌握 ★';

  @override
  String get yearly_tapToExpand => '点击展开';

  @override
  String get yearly_noDataBadge => '暂无数据';

  @override
  String get export_formatHeader => '导出格式';

  @override
  String export_pdfPeriod(String range) {
    return '周期：$range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return '货币：$currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return '生成日期：$date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return '第 $page 页，共 $total 页';
  }

  @override
  String get export_pdfTotalAssets => '总资产';

  @override
  String get export_pdfTotalLiabilities => '总负债';

  @override
  String get export_pdfCurrentNetWorth => '当前净资产';

  @override
  String get export_pdfCategory => '分类';

  @override
  String export_pdfAmountHeader(String currency) {
    return '金额 ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '占总支出比例';

  @override
  String get backup_encryptedTitle => '加密备份';

  @override
  String get backup_encryptedPrompt => '请输入加密此备份文件所用的密码：';

  @override
  String get backup_password => '密码';

  @override
  String get backup_confirmPassword => '确认密码';

  @override
  String get backup_decryptContinue => '解密并继续';

  @override
  String get backup_chooseRestoreMode => '选择恢复模式';

  @override
  String get backup_chooseRestoreModeDesc => '选择恢复全部备份数据，还是仅恢复指定的财务数据。';

  @override
  String get backup_selectiveRestore => '选择性恢复';

  @override
  String get backup_selectiveRestoreDesc => '仅恢复所选数据项，保留您现有的其他账户和设置不变。';

  @override
  String get backup_fullRestore => '完整恢复';

  @override
  String get backup_fullRestoreDesc => '用备份文件完全替换当前所有数据库表与设置。';

  @override
  String get backup_selectiveBackup => '选择性备份';

  @override
  String get backup_selectiveBackupBtn => '选择性备份...';

  @override
  String get backup_selectiveBackupDesc => '选择要导出为 JSON 文件的财务数据类别。';

  @override
  String get backup_selectedRestoredSuccess => '所选数据恢复成功！';

  @override
  String get backup_savingsGoals => '储蓄目标';

  @override
  String get backup_savingsContributions => '储蓄供款';

  @override
  String get backup_encryptionDisabled => '备份加密已禁用';

  @override
  String get backup_encryptionEnabled => '备份加密已启用';

  @override
  String backup_encryptionFailed(String error) {
    return '启用加密失败：$error';
  }

  @override
  String get backup_encryptAutoTitle => '加密自动备份';

  @override
  String get backup_encryptAutoDesc => '使用 AES-GCM-256 加密自动备份。若忘记密码，备份将无法恢复。';

  @override
  String get backup_passwordEmpty => '密码不能为空';

  @override
  String get backup_passwordsMismatch => '两次输入的密码不一致';

  @override
  String get backup_setPassword => '设置密码';

  @override
  String backup_autoCreated(String file) {
    return '自动备份已创建：$file';
  }

  @override
  String backup_autoFailed(String error) {
    return '自动备份失败：$error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return '每晚约凌晨 2:00 备份至所选文件夹';
  }

  @override
  String get backup_noFolderSelected => '未选择文件夹';

  @override
  String get backup_keepCopies => '保留备份数：';

  @override
  String get backup_encryptAes => '加密备份 (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return '失败：$error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return '上次：$date ($kb KB)';
  }

  @override
  String get backup_backingUp => '正在备份...';

  @override
  String get backup_backUpNow => '立即备份';

  @override
  String backup_androidIdleNote(String time) {
    return '约于凌晨 2:00 运行。设备休眠时 Android 可能会延迟执行。';
  }

  @override
  String get backup_selectAll => '全选';

  @override
  String get backup_deselectAll => '取消全选';

  @override
  String get backup_selectiveSaved => '选择性备份已保存！';

  @override
  String backup_exportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String backup_exportSelected(String count) {
    return '导出已选 ($count) 项';
  }

  @override
  String backup_restoreSelected(String count) {
    return '恢复已选 ($count) 项';
  }

  @override
  String get backup_selectiveRestoreNote => '仅恢复选定项目，其余账户、交易与设置保持不变。';

  @override
  String backup_countInBackup(String count) {
    return '备份中含 $count 条';
  }

  @override
  String get backup_entityTxSplitsPresets => '交易、拆分与快捷预设';

  @override
  String get backup_entityRecurringHistory => '定期收支与历史记录';

  @override
  String get backup_entityLoansPayments => '贷款与还款记录';

  @override
  String get backup_entityLentContacts => '借贷记录与联系人';

  @override
  String get backup_entityAssetsValuables => '资产与贵重物品';

  @override
  String get backup_entityWishlistGoals => '愿望清单与储蓄目标';

  @override
  String get common_perDay => '/ 天';

  @override
  String common_daysShort(String count) {
    return '$count天';
  }

  @override
  String get common_splitCaps => '拆分';

  @override
  String budget_deletedCategory(String name) {
    return '已删除 $name';
  }

  @override
  String get loans_paymentDeleted => '已删除付款';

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
    return '$frequency (第$day天)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $date $amount$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return '信用卡账单还款 — $name';
  }

  @override
  String get onboarding_defaultBankName => '主银行卡';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY 会员';

  @override
  String get onboarding_defaultUser => '用户';

  @override
  String get export_excelSheetName => '交易记录';

  @override
  String get export_headerDate => '日期';

  @override
  String get export_headerDescription => '描述';

  @override
  String get export_headerType => '类型';

  @override
  String get export_headerAmount => '金额';

  @override
  String get export_headerCurrency => '货币';

  @override
  String get export_headerAccount => '账户';

  @override
  String get export_headerCategory => '类别';

  @override
  String get export_headerSubcategory => '子类别';

  @override
  String get export_headerNote => '备注';

  @override
  String get cat_food_exp => '餐饮美食';

  @override
  String get cat_transport => '交通出行';

  @override
  String get cat_shopping => '购物消费';

  @override
  String get cat_bills => '账单水电';

  @override
  String get cat_health => '医疗健康';

  @override
  String get cat_entertainment => '休闲娱乐';

  @override
  String get cat_education => '教育学习';

  @override
  String get cat_personal => '个人护理';

  @override
  String get cat_salary => '工资收入';

  @override
  String get cat_freelance => '自由职业';

  @override
  String get cat_investments => '投资收益';

  @override
  String get cat_gifts => '礼金礼品';

  @override
  String get cat_other_inc => '其他收入';

  @override
  String get cat_other_exp => '其他支出';

  @override
  String get cat_sys_transfer => '转账';

  @override
  String get cat_sys_investment => '理财投资';

  @override
  String get sub_groceries => '生鲜杂货';

  @override
  String get sub_restaurants => '餐厅堂食';

  @override
  String get sub_delivery => '外卖配送';

  @override
  String get sub_coffee_tea => '咖啡茶饮';

  @override
  String get sub_fuel => '燃油充电';

  @override
  String get sub_public_transit => '公共交通';

  @override
  String get sub_taxi_ride => '打车出行';

  @override
  String get sub_maintenance => '车辆保养';

  @override
  String get sub_parking_tolls => '停车过路费';

  @override
  String get sub_clothing => '服饰鞋包';

  @override
  String get sub_electronics => '数码电子';

  @override
  String get sub_home_furniture => '家居家具';

  @override
  String get sub_gifts => '礼品礼物';

  @override
  String get sub_electricity => '电费';

  @override
  String get sub_internet => '宽带网络';

  @override
  String get sub_water => '水费';

  @override
  String get sub_phone => '话费通讯';

  @override
  String get sub_medicine => '药品';

  @override
  String get sub_doctor => '诊疗挂号';

  @override
  String get sub_movies => '电影';

  @override
  String get sub_games => '游戏';

  @override
  String get sub_subscriptions => '会员订阅';

  @override
  String get notif_overBudgetTitle => '🚨 超出预算';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — 超出您的$period限额 $amount';
  }

  @override
  String get notif_goalReachedTitle => ' 目标已达成';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return '您已达成「$name」的目标 $amount！';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 存单收益到期';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 即将到期的存单收益';

  @override
  String notif_certPayoutBody(String name) {
    return '$name 的利息收益今日到期。';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return '$name 的利息收益将于 2 天后到期。';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 账单今日到期';

  @override
  String get notif_creditBillDueSoonTitle => '💳 账单即将到期';

  @override
  String get notif_dailyReminderTitle => '📝 每日记账提醒';

  @override
  String get notif_dailyReminderBody => '别忘了记录今天的消费。';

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
    return '$emoji 到期: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 贷款还款到期';

  @override
  String notif_loanPaymentDueBody(String name) {
    return '$name 的分期付款今日到期。';
  }

  @override
  String get notif_autoBackupFailedTitle => '自动备份失败';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy 无法创建计划备份: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return '有 $amount 转账到期';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return '有 $amount 收入到期';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return '有 $amount 付款到期';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return '您的 $name 账单今日到期。';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return '您的 $name 账单将在 2 天后到期。';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '您借给 $name 的 $amount 今日到期';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '您向 $name 借入的 $amount 今日到期';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return '$amount 转账将在 2 天后到期';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '预计 2 天后收入 $amount';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount 将在 2 天后到期';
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
  String get version_stateUnknown => '尚未检查';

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
  String get correction_title => '余额更正';

  @override
  String get correction_deposit => '存入';

  @override
  String get correction_withdrawal => '取出';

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
  String get version_stateLatest => '最新版本';

  @override
  String get version_stateUpdate => '有可用更新';

  @override
  String get version_stateOutdated => '已过期';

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
