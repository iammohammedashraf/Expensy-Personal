// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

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
  String get appTitle => 'Caro';

  @override
  String get settings_title => 'Configurações';

  @override
  String get settings_appearance => 'Aparência';

  @override
  String get settings_theme => 'Tema';

  @override
  String get settings_system => 'Sistema';

  @override
  String get settings_light => 'Claro';

  @override
  String get settings_dark => 'Escuro';

  @override
  String get settings_amoledTitle => 'Preto Puro (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'Força fundos pretos no modo escuro';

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
  String get settings_systemDefault => 'Padrão do Sistema';

  @override
  String get settings_dynamicColor => 'Cor Dinâmica';

  @override
  String get settings_dynamicColorSubtitle =>
      'Use cores de papel de parede do sistema';

  @override
  String get settings_accentColor => 'Cor de destaque';

  @override
  String get settings_accentColorSubtitle =>
      'Escolha uma cor de semente para o aplicativo';

  @override
  String get settings_appFont => 'Fonte do aplicativo';

  @override
  String get settings_currency => 'Moeda';

  @override
  String get settings_defaultCurrency => 'Moeda padrão';

  @override
  String get settings_preferences => 'Preferências';

  @override
  String get settings_weekStartsOn => 'A semana começa';

  @override
  String get settings_monday => 'Segunda-feira';

  @override
  String get settings_sunday => 'Domingo';

  @override
  String get settings_hideBalance => 'Ocultar saldo';

  @override
  String get settings_hideBalanceSubtitle => 'Mostrar ••••• em vez de valores';

  @override
  String get settings_language => 'Idioma';

  @override
  String get settings_profile => 'Perfil';

  @override
  String get settings_displayName => 'Nome de exibição';

  @override
  String get settings_notSet => 'Não definido';

  @override
  String get settings_about => 'Sobre';

  @override
  String get settings_version => 'Versão';

  @override
  String get settings_privacy => 'Privacidade';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Todos os dados armazenados localmente — 100% offline';
  }

  @override
  String get settings_github => 'Github';

  @override
  String get settings_githubSubtitle => 'Ver código-fonte';

  @override
  String get settings_developer => 'Desenvolvedor';

  @override
  String get settings_developerSubtitle =>
      'Conheça mais projetos da Mina Android';

  @override
  String get settings_githubProfile => 'Perfil GitHub';

  @override
  String get settings_developerWebsite => 'Site do desenvolvedor';

  @override
  String get settings_close => 'Fechar';

  @override
  String get settings_yourName => 'Seu nome';

  @override
  String get settings_cancel => 'Cancelar';

  @override
  String get settings_save => 'Salvar';

  @override
  String recurring_expenses(Object count) {
    return 'Despesas ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Receitas ($count)';
  }

  @override
  String get recurring_monthly => 'Mensalmente';

  @override
  String get recurring_weekly => 'Semanal';

  @override
  String get recurring_noRecurringExpenses => 'Sem despesas recorrentes';

  @override
  String get recurring_noRecurringIncome => 'Sem receitas recorrentes';

  @override
  String get recurring_addExpense => 'Adicionar Despesa';

  @override
  String get recurring_addIncome => 'Adicionar Renda';

  @override
  String get recurring_tapPlusToAddOne => 'Toque em + para adicionar um';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'A partir de $date · Contínuo';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total pagos';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Total: $amount';
  }

  @override
  String get recurring_overdue => 'Atrasado!';

  @override
  String get recurring_dueToday => 'Vencimento hoje';

  @override
  String recurring_dueInDays(Object days) {
    return 'Vencimento em ${days}d';
  }

  @override
  String get recurring_edit => 'Editar';

  @override
  String get recurring_skipBtn => 'Pular';

  @override
  String recurring_nextDate(Object date) {
    return 'Próxima: $date';
  }

  @override
  String get recurring_pay => 'Pagar';

  @override
  String get recurring_del => 'Excl.';

  @override
  String recurring_historyCount(Object count) {
    return 'Histórico ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Histórico de pagamentos';

  @override
  String get recurring_notificationPermissionDenied =>
      'Permissão de notificação negada. Ative-o em Configurações → Aplicativos → Expensy → Notificações.';

  @override
  String get recurring_remindMeAt => 'Lembre-me em';

  @override
  String get recurring_editRecurring => 'Editar recorrente';

  @override
  String get recurring_addRecurring => 'Adicionar um pagamento recorrente';

  @override
  String get recurring_name => 'Nome';

  @override
  String get recurring_amountPerPayment => 'Montante por pagamento';

  @override
  String recurring_firstDate(Object date) {
    return 'Primeira: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Última: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing =>
      'Nenhum último pagamento (em andamento)';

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
  String get accounts_refreshExchangeRates => 'Atualizar taxas de câmbio';

  @override
  String get accounts_noAccounts => 'Nenhuma conta';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Toque em + para adicionar sua primeira conta';

  @override
  String get accounts_fetchingExchangeRates => 'Buscando taxas de câmbio…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Taxas de câmbio indisponíveis (offline). Saldos apresentados em moeda nativa.';

  @override
  String get accounts_unknown => 'Desconhecido';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Tarifas atualizadas $timeStr · Toque em ↺ para atualizar';
  }

  @override
  String get accounts_goldCaps => 'OURO';

  @override
  String get accounts_balance => 'Equilíbrio';

  @override
  String get accounts_income => 'Renda';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Despesa';

  @override
  String get accounts_txs => 'Tx';

  @override
  String get accounts_value => 'Valor';

  @override
  String get accounts_karat => 'Quilate';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage puro';
  }

  @override
  String get accounts_weightLabel => 'Peso';

  @override
  String get accounts_perGram => 'Por grama';

  @override
  String get accounts_bank => 'Banco';

  @override
  String get accounts_cash => 'Dinheiro';

  @override
  String get accounts_savings => 'Poupança';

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
  String get accounts_creditCard => 'Cartão de Crédito';

  @override
  String get accounts_eWallet => 'Carteira Eletrônica';

  @override
  String get accounts_gold => 'Ouro';

  @override
  String get accounts_editAccount => 'Editar conta';

  @override
  String get accounts_addAccount => 'Adicionar nova conta';

  @override
  String get accounts_accountName => 'Nome da conta';

  @override
  String get accounts_weightInGrams => 'Peso em gramas';

  @override
  String get accounts_initialBalance => 'Saldo Inicial';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Não contará para o total da tela inicial';

  @override
  String get accounts_saveChanges => 'Salvar alterações';

  @override
  String get accounts_addAccountBtn => 'Adicionar conta';

  @override
  String get accounts_fetchingGoldPrice => 'Buscando o preço do ouro…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Preço do ouro indisponível — verifique sua conexão';

  @override
  String lended_person_owesYou(Object name) {
    return '$name deve a você';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Você deve a $name';
  }

  @override
  String get lended_person_allSettledUp => 'Tudo resolvido';

  @override
  String get lended_person_noRecordsYet => 'Ainda não há registros';

  @override
  String get lended_person_tapPlusToLog =>
      'Toque em + para registrar dinheiro emprestado ou emprestado';

  @override
  String get lended_person_name => 'Nome';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Notas (opcional)';

  @override
  String get lended_person_lent => 'Quaresma';

  @override
  String get lended_person_borrowed => 'Emprestado';

  @override
  String get lended_person_overdue => 'Atrasado!';

  @override
  String lended_person_due(Object date) {
    return 'Vence $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Lembrete às $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Permissão de notificação negada. Ative-o em Configurações → Aplicativos → Expensy → Notificações.';

  @override
  String get lended_person_remindMeAtPrompt => 'Lembre-me em';

  @override
  String get lended_person_editRecord => 'Editar registro';

  @override
  String get lended_person_addRecord => 'Adicionar registro';

  @override
  String get lended_person_amount => 'Quantia';

  @override
  String lended_person_dueColon(Object date) {
    return 'Vence: $date';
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
  String get lended_person_noDueDate => 'Sem data de vencimento';

  @override
  String get lended_person_setDueFirst =>
      'Defina uma data de vencimento primeiro';

  @override
  String get lended_person_notifiedOnDue =>
      'Você será notificado na data de vencimento';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Seja notificado quando isso acontecer';

  @override
  String get lended_person_thatTimePassed =>
      'Esse horário de hoje já passou. Em vez disso, você será notificado em breve.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'A notificação é disparada em $date às $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Salvar alterações';

  @override
  String get lended_person_addRecordBtn => 'Adicionar registro';

  @override
  String get transactions_searchTransactions => 'Pesquisar transações...';

  @override
  String get transactions_all => 'Todos';

  @override
  String get transactions_income => 'Renda';

  @override
  String get transactions_expenses => 'Despesas';

  @override
  String get transactions_lent => 'Quaresma';

  @override
  String get transactions_borrowed => 'Emprestado';

  @override
  String get transactions_noTransactions => 'Nenhuma transação';

  @override
  String get transactions_tapPlusToAddOne => 'Toque em + para adicionar um';

  @override
  String get transactions_today => 'Hoje';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Ontem';

  @override
  String transactions_lentTo(Object name) {
    return 'Emprestado para $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Emprestado de $name';
  }

  @override
  String get transactions_unknown => 'Desconhecido';

  @override
  String transactions_due(Object date) {
    return 'Vence $date';
  }

  @override
  String get transactions_unsettled => 'Inquieto';

  @override
  String get onboarding_restoreFailed =>
      'Falha na restauração: o arquivo pode estar corrompido ou não ser um backup Expensy.';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_getStarted => 'Comece';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Seu rastreador financeiro pessoal 100% offline.\nJá possui um backup de outro dispositivo ou uma instalação anterior?';
  }

  @override
  String get onboarding_restoring => 'Restaurando...';

  @override
  String get onboarding_chooseBackupFile => 'Escolha o arquivo de backup';

  @override
  String get onboarding_letsGetYouSetUp => 'Vamos preparar você';

  @override
  String get onboarding_yourName => 'Seu nome';

  @override
  String get onboarding_accountName => 'Nome da conta';

  @override
  String get onboarding_bank => 'Banco';

  @override
  String get onboarding_cash => 'Dinheiro';

  @override
  String get onboarding_savings => 'Poupança';

  @override
  String get onboarding_credit => 'Crédito';

  @override
  String get onboarding_wallet => 'Carteira';

  @override
  String get onboarding_startingBalance => 'Saldo Inicial';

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
      'Isso substituirá TODOS os seus dados atuais pelo backup.\nIsto não pode ser desfeito.';

  @override
  String get backup_whatsIncluded => 'O que está incluído';

  @override
  String get backup_backupDescription =>
      'Cada backup inclui todos os seus dados – contas, transações, pagamentos recorrentes e seu histórico de pagamento/pular, orçamentos, itens da lista de desejos, pessoas e registros emprestados e emprestados, ativos, categorias e configurações de aplicativos.';

  @override
  String get backup_saving => 'Salvando...';

  @override
  String get backup_saveBackup => 'Salvar backup';

  @override
  String get backup_restoring => 'Restaurando...';

  @override
  String get backup_restoreBackupBtn => 'Restaurar Backup';

  @override
  String get backup_restoreWarningText =>
      'Compatível com backups de qualquer versão do aplicativo. Os campos ausentes são preenchidos com padrões seguros.';

  @override
  String get backup_included => 'incluído';

  @override
  String get backup_accounts => 'Contas';

  @override
  String get backup_transactions => 'Transações';

  @override
  String get backup_recurringPayments => 'Pagamentos recorrentes';

  @override
  String get backup_recurringHistory => 'Histórico recorrente';

  @override
  String get backup_budgets => 'Orçamentos';

  @override
  String get backup_wishlist => 'Lista de desejos';

  @override
  String get backup_lentPeople => 'Quaresma/Empréstimo — Pessoas';

  @override
  String get backup_lentRecords => 'Emprestado/Empréstimo — Registros';

  @override
  String get backup_assets => 'Ativos';

  @override
  String get backup_categories => 'Categorias';

  @override
  String get backup_settings => 'Configurações';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Backup salvo com sucesso:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Falha no backup: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return '(atualizado de v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Dados restaurados com sucesso!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Falha na restauração: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Falha na restauração: o arquivo pode estar corrompido ou não ser um backup Expensy.';

  @override
  String get budget_noBudgetsYet => 'Ainda sem orçamentos';

  @override
  String get budget_tapToAddBudget =>
      'Toque em + para definir um limite de gastos por categoria';

  @override
  String get budget_budgeted => 'Orçamentado';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Restante para gastar';

  @override
  String get budget_spent => 'Gasto';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Acima do limite';

  @override
  String get budget_unknown => 'Desconhecido';

  @override
  String get budget_weeklyLabel => 'Semanal';

  @override
  String get budget_monthlyLabel => 'Mensalmente';

  @override
  String budget_overAmount(Object amount) {
    return '$amount excedido';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount restante';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent usado';
  }

  @override
  String get budget_editBudget => 'Editar orçamento';

  @override
  String get budget_setBudget => 'Adicionar novo orçamento';

  @override
  String get budget_budgetAmount => 'Montante do orçamento';

  @override
  String budget_previewFor(Object catName) {
    return 'Visualização de \\\"$catName\\\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Gasto: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'de $amount';
  }

  @override
  String get budget_saveChanges => 'Salvar alterações';

  @override
  String get budget_budget => 'Orçamento';

  @override
  String get budget_rollover => 'Rollover (Envelopes)';

  @override
  String get budget_rolloverDesc =>
      'Transferir excedentes não utilizados ou déficits para o próximo período';

  @override
  String get budget_rolloverBadge => 'Acumulado';

  @override
  String budget_base(Object amount) {
    return 'Base: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Acumulado ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Total disponível: $amount';
  }

  @override
  String get budget_lastWeek => 'Semana passada';

  @override
  String get pacing_dailyBudget => 'Gasto seguro';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Gasto seguro: $amount/dia ($days dias restantes)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Ritmo acelerado — limite a $amount/dia';
  }

  @override
  String get pacing_overPaced =>
      'Alerta de ritmo — reduza o ritmo para ficar no orçamento';

  @override
  String get pacing_budgetExhausted =>
      'Orçamento esgotado — sem saldo diário restante';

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
  String get pacing_onTrack => 'No ritmo certo';

  @override
  String get pacing_fast => 'Ritmo rápido';

  @override
  String get pacing_alert => 'Alerta de ritmo';

  @override
  String pacing_daysLeft(Object days) {
    return '$days dias restantes';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Toque para definir limites de orçamento →';

  @override
  String get pacing_dailyAvgPace => 'Ritmo diário';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / dia';
  }

  @override
  String get calendar_title => 'Calendário financeiro';

  @override
  String get calendar_subtitle => 'Mapa de calor de gastos e vencimentos';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count dias sem gastos';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Dia sem gastos!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Excelente disciplina financeira sem nenhum gasto hoje.';

  @override
  String get calendar_billsDue => 'Contas e assinaturas a vencer';

  @override
  String get calendar_loansDue => 'Parcelas de empréstimo a vencer';

  @override
  String get calendar_forwardBills => 'Contas e assinaturas';

  @override
  String get calendar_forwardLoans => 'Parcelas de empréstimo';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Reembolsos esperados';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transações ($count)';
  }

  @override
  String get calendar_noActivity => 'Nenhuma transação ou obrigação nesta data';

  @override
  String get calendar_today => 'Hoje';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Média diária: $amount';
  }

  @override
  String get wrapped_title => 'Retrospectiva Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Sua retrospectiva de $month está pronta!';
  }

  @override
  String get wrapped_bannerSub =>
      'Toque para ver sua história financeira mensal';

  @override
  String get wrapped_theBigPicture => 'Visão geral';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Veja como seu dinheiro se movimentou em $month';
  }

  @override
  String get wrapped_totalInflow => 'Entradas totais';

  @override
  String get wrapped_totalOutflow => 'Saídas totais';

  @override
  String get wrapped_netSavings => 'Economia líquida';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Taxa de economia: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Para onde foi?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Sua principal categoria de gastos foi $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent do seu gasto total';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Maior gasto';

  @override
  String get wrapped_biggestSplurgeSub => 'Sua maior despesa individual do mês';

  @override
  String get wrapped_noSplurge =>
      'Sem extravagâncias! Você não teve despesas este mês.';

  @override
  String get wrapped_heroHabitTitle => 'Hábito heróico';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count dias com zero gastos';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Você conseguiu $count dias sem gastos. Disciplina financeira excepcional!';
  }

  @override
  String get wrapped_receiptTitle => 'Extrato mensal';

  @override
  String get wrapped_obscureToggle => 'Ocultar valores para compartilhar';

  @override
  String get wrapped_showToggle => 'Mostrar valores';

  @override
  String get wrapped_replay => 'Rever história';

  @override
  String get insights_other => 'Outros';

  @override
  String get insights_noDataYet => 'Ainda não há dados';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Adicione algumas transações para ver insights';

  @override
  String get insights_thisMonthVsLastMonth => 'Este mês vs mês passado';

  @override
  String get insights_dailyAverage => 'Média Diária';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'por dia · com base em $days dias deste mês';
  }

  @override
  String get insights_incomeVsExpenses => 'Receitas vs Despesas';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Receitas $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Despesas $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent economizados este mês';
  }

  @override
  String get insights_topSpendingCategories =>
      'Principais categorias de gastos';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent do total';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'Maior despesa deste mês';

  @override
  String get insights_categoryTrends =>
      'Tendências da categoria (vs mês passado)';

  @override
  String get insights_12MonthTrend => 'Tendência de 12 meses';

  @override
  String get insights_incomeLabel => 'Renda';

  @override
  String get insights_expensesLabel => 'Despesas';

  @override
  String get categories_expenseLabel => 'Despesa';

  @override
  String get categories_incomeLabel => 'Renda';

  @override
  String get categories_editCategory => 'Editar categoria';

  @override
  String get categories_addCategory => 'Adicionar categoria';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Nome da categoria';

  @override
  String get categories_saveChanges => 'Salvar alterações';

  @override
  String get statistics_other => 'Outros';

  @override
  String get statistics_allAccounts => 'Todas as contas';

  @override
  String get statistics_income => 'Renda';

  @override
  String get statistics_expenses => 'Despesas';

  @override
  String get statistics_expense => 'Despesa';

  @override
  String get statistics_net => 'Líquido';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'Visão geral de 6 meses · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Visão geral de 6 meses';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent do orçamento';
  }

  @override
  String get add_transaction_editTransaction => 'Editar transação';

  @override
  String get add_transaction_addTransaction => 'Insira a transação';

  @override
  String get add_transaction_amount => 'Montante';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount será deduzido de $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'conta';

  @override
  String get add_transaction_descriptionOptional => 'Descrição (opcional)';

  @override
  String get add_transaction_noteOptional => 'Nota (opcional)';

  @override
  String get add_transaction_saveChanges => 'Salvar alterações';

  @override
  String get more_statistics => 'Estatísticas';

  @override
  String get more_statisticsSub => 'Gráficos e resumo mensal';

  @override
  String get more_insights => 'Informações';

  @override
  String get more_insightsSub => 'Tendências, médias e análise de categorias';

  @override
  String get more_currencyConverter => 'Conversor de moeda';

  @override
  String get more_currencyConverterSub =>
      'Converta entre moedas instantaneamente';

  @override
  String get more_wishlist => 'Lista de desejos';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Dinheiro Emprestado';

  @override
  String more_lentMoneySub(Object count) {
    return '$count em aberto';
  }

  @override
  String get more_assets => 'Ativos';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Categorias';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorias',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Transações de exportação';

  @override
  String get more_exportTransactionsSub => 'Salvar como Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Backup e restauração';

  @override
  String get more_backupRestoreSub => 'Salve ou carregue seus dados';

  @override
  String get more_settings => 'Configurações';

  @override
  String get more_settingsSub => 'Tema, moeda e preferências';

  @override
  String get more_sectionTools => 'Ferramentas financeiras';

  @override
  String get more_sectionAnalytics => 'Análises e Insights';

  @override
  String get more_sectionPreferences => 'Preferências e Dados';

  @override
  String home_greeting(Object name) {
    return 'Olá, $name 👋';
  }

  @override
  String get home_there => 'aí';

  @override
  String get home_income => 'Renda';

  @override
  String get home_expenses => 'Despesas';

  @override
  String get home_net => 'Líquido';

  @override
  String get wishlist_noItems => 'Nenhum item da lista de desejos';

  @override
  String get wishlist_noItemsSub =>
      'Toque em + para adicionar itens para os quais você está salvando';

  @override
  String get wishlist_editItem => 'Editar item';

  @override
  String get wishlist_addWishlistItem => 'Adicionar item à lista de desejos';

  @override
  String get wishlist_itemName => 'Nome do item';

  @override
  String get wishlist_targetPrice => 'Preço Alvo';

  @override
  String get wishlist_priorityLow => 'Baixo';

  @override
  String get wishlist_priorityMedium => 'Médio';

  @override
  String get wishlist_priorityHigh => 'Alto';

  @override
  String get wishlist_notesOptional => 'Notas (opcional)';

  @override
  String get wishlist_saveChanges => 'Salvar alterações';

  @override
  String get wishlist_addItem => 'Adicionar item';

  @override
  String get wishlist_fundThisItem => 'Financiar item';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent financiado ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Meta alcançada — pronto para comprar!';

  @override
  String get wishlist_buyNow => 'Comprar agora';

  @override
  String get wishlist_purchaseTitle => 'Comprar item da lista';

  @override
  String get wishlist_purchasePrompt =>
      'Deseja registrar uma despesa e deduzir o valor de uma conta?';

  @override
  String get wishlist_recordAndDeduct => 'Registrar e deduzir';

  @override
  String get wishlist_markPurchasedOnly => 'Apenas marcar como comprado';

  @override
  String wishlist_itemPurchased(String name) {
    return '\"$name\" marcado como comprado!';
  }

  @override
  String get wishlist_viewGoal => 'Ver meta de economia';

  @override
  String savings_linkedWishlist(String item) {
    return 'Vinculado à lista de desejos: $item';
  }

  @override
  String get lended_theyOweMe => 'Eles me devem';

  @override
  String get lended_iOweThem => 'Eu devo a eles';

  @override
  String get lended_net => 'Líquido';

  @override
  String get lended_noOneYet => 'Ninguém ainda';

  @override
  String get lended_noOneYetSub =>
      'Toque em + para adicionar uma pessoa a quem você empresta ou pede emprestado';

  @override
  String get lended_owesYou => 'Devo a você';

  @override
  String get lended_youOwe => 'Você deve';

  @override
  String get lended_settledUp => 'Resolvido';

  @override
  String get lended_noActiveRecords => 'Nenhum registro ativo';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros ativos',
      one: '1 registro ativo',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Editar Pessoa';

  @override
  String get lended_addPerson => 'Adicionar Pessoa';

  @override
  String get lended_name => 'Nome';

  @override
  String get lended_notesOptional => 'Notas (opcional)';

  @override
  String get lended_saveChanges => 'Salvar alterações';

  @override
  String get assets_totalAssets => 'Ativo total';

  @override
  String get assets_items => 'Itens';

  @override
  String get assets_noAssetsYet => 'Ainda não há ativos';

  @override
  String get assets_noAssetsYetSub =>
      'Toque em + para adicionar um produto ou ativo';

  @override
  String get assets_editAsset => 'Editar recurso';

  @override
  String get assets_addAsset => 'Adicionar ativo';

  @override
  String get assets_productAssetName => 'Nome do produto/ativo';

  @override
  String get assets_value => 'Valor';

  @override
  String get assets_notesOptional => 'Notas (opcional)';

  @override
  String get assets_saveChanges => 'Salvar alterações';

  @override
  String get currency_converter_loadingRates => 'Carregando taxas de câmbio…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Taxas de câmbio indisponíveis. Conecte-se à Internet e sincronize.';

  @override
  String get currency_converter_rateAgeJustNow => 'Agora mesmo';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return 'há $minutes min';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '${hours}h atrás';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'há $days d';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Conversões comuns de $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'De ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'Para ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Taxas de câmbio não carregadas — o montante será transferido no estado em que se encontra';

  @override
  String get transfer_amount => 'Montante';

  @override
  String get transfer_noteOptional => 'Nota (opcional)';

  @override
  String get export_from => 'De';

  @override
  String get export_to => 'Para';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações no período',
      one: '1 transação no período',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Salvo: $path';
  }

  @override
  String get export_complete => 'Exportação concluída';

  @override
  String get export_exporting => 'Exportando...';

  @override
  String get export_exportAsExcel => 'Exportar como Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'Excluir \"$name\"? Isso não pode ser desfeito.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Pesquise por código ou nome...';

  @override
  String get accounts_accounts => 'Contas';

  @override
  String get accounts_totalBalance => 'Saldo Total';

  @override
  String get accounts_excluded => 'Excluído';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Preço do ouro ainda não carregado. Aguarde e tente novamente.';

  @override
  String get accounts_accountType => 'Tipo de Conta';

  @override
  String get accounts_currency => 'Moeda';

  @override
  String get accounts_goldPurityKarat => 'Pureza do Ouro (Quilates)';

  @override
  String get accounts_weight => 'Peso';

  @override
  String get accounts_excludeFromTotalBala => 'Excluir do Saldo Total';

  @override
  String get accounts_dontLinkToCard => 'Não vincular ao cartão';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Gerenciar o saldo manualmente e impedir que cartões sejam vinculados';

  @override
  String get accounts_color => 'Cor';

  @override
  String get accounts_liveGoldValue => 'Valor do Ouro em Tempo Real';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Insira o peso acima para ver o valor';

  @override
  String get add_transaction_expense => 'Despesa';

  @override
  String get add_transaction_income => 'Receita';

  @override
  String get add_transaction_account => 'Conta';

  @override
  String get add_transaction_category => 'Categoria';

  @override
  String get assets_assets => 'Ativos';

  @override
  String get backup_restoreBackup => 'Restaurar Backup?';

  @override
  String get backup_cancel => 'Cancelar';

  @override
  String get backup_replaceData => 'Substituir Dados';

  @override
  String get backup_backupRestore => 'Backup e Restauração';

  @override
  String get backup_everythingAlways => 'Tudo, sempre';

  @override
  String get backup_createBackup => 'Criar Backup';

  @override
  String get backup_saveAsJson => 'Salvar como JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exporta TODOS os dados do app para um arquivo';

  @override
  String get backup_restoreBackup_ => 'Restaurar Backup';

  @override
  String get backup_loadFromJson => 'Carregar do JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Escolhe um arquivo de backup e o restaura';

  @override
  String get backup_thisOverwritesAllCur =>
      'Isso sobrescreve TODOS os dados atuais.';

  @override
  String get budget_budgets => 'Orçamentos';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Acima do orçamento';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Esta categoria já tem um orçamento. Toque para editar.';

  @override
  String get budget_period => 'Período';

  @override
  String get budget_monthly => 'Mensal';

  @override
  String get budget_weekly => 'Semanal';

  @override
  String get budget_category => 'Categoria';

  @override
  String get categories_categories => 'Categorias';

  @override
  String get categories_expense => 'Despesa';

  @override
  String get categories_income => 'Receita';

  @override
  String get categories_color => 'Cor';

  @override
  String get categories_icon => 'Ícone';

  @override
  String get categories_autoBasedOnName => 'Auto (baseado no nome)';

  @override
  String get categories_expenseCategories => 'Categorias de Despesas';

  @override
  String get categories_incomeCategories => 'Categorias de Receitas';

  @override
  String get currency_converter_currencyConverter => 'Conversor de Moedas';

  @override
  String get currency_converter_amount => 'Valor';

  @override
  String get currency_converter_convertedTo => 'Convertido para';

  @override
  String get export_exportTransactions => 'Exportar Transações';

  @override
  String get export_dateRange => 'Período';

  @override
  String get export_formatExcelXlsx => 'Formato: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Exportar como relatório PDF';

  @override
  String get export_formatPdf => 'Formato: Relatório financeiro em PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Gerando PDF...';

  @override
  String get export_pdfTitle => 'Relatório Financeiro';

  @override
  String get export_pdfSummary => 'Resumo executivo';

  @override
  String get export_pdfInflow => 'Entradas totais';

  @override
  String get export_pdfOutflow => 'Saídas totais';

  @override
  String get export_pdfNet => 'Economia líquida';

  @override
  String get export_pdfSavingsRate => 'Taxa de economia';

  @override
  String get export_pdfCategoryBreakdown => 'Detalhamento por categorias';

  @override
  String get export_pdfTransactions => 'Transações detalhadas';

  @override
  String get export_pdfNetWorthBreakdown => 'Ativos e Passivos';

  @override
  String get export_pdfShare => 'Compartilhar relatório';

  @override
  String get export_pdfPrint => 'Imprimir / Visualizar';

  @override
  String get export_pdfGeneratedBy => 'Gerado por Expensy • Privado & Offline';

  @override
  String get home_totalBalance => 'Saldo Total';

  @override
  String get home_accounts => 'Contas';

  @override
  String get home_recentTransactions => 'Transações Recentes';

  @override
  String get home_noTransactionsYet => 'Nenhuma transação ainda';

  @override
  String get home_add => 'Adicionar';

  @override
  String get home_goodMorning => 'Bom dia';

  @override
  String get home_goodAfternoon => 'Boa tarde';

  @override
  String get home_goodEvening => 'Boa noite';

  @override
  String get home_transferAction => 'Transferir';

  @override
  String get home_converterAction => 'Conversor';

  @override
  String get home_insightsAction => 'Análises';

  @override
  String get home_calendarAction => 'Calendário';

  @override
  String get home_forecastAction => 'Previsão';

  @override
  String get home_manage => 'Gerenciar';

  @override
  String get home_seeAll => 'Ver todos';

  @override
  String get home_addAccount => 'Adicionar conta';

  @override
  String get home_cards => 'Cartões';

  @override
  String get home_addCard => 'Adicionar cartão';

  @override
  String get home_monthlyOverview => 'Visão geral mensal';

  @override
  String get home_savingsRate => 'Taxa de poupança';

  @override
  String get insights_insights => 'Informações';

  @override
  String get lended_person_deletePerson => 'Excluir pessoa';

  @override
  String get lended_person_editPerson => 'Editar Pessoa';

  @override
  String get lended_person_color => 'Cor';

  @override
  String get lended_person_saveChanges => 'Salvar Alterações';

  @override
  String get lended_person_settled => 'QUITADO';

  @override
  String get lended_person_settle => 'Quitar';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Defina uma data de vencimento primeiro para ativar lembretes.';

  @override
  String get lended_person_iLent => 'Eu Emprestei';

  @override
  String get lended_person_iBorrowed => 'Eu Peguei Emprestado';

  @override
  String get lended_person_accountOptional => 'Conta (opcional)';

  @override
  String get lended_person_dueDateReminder => 'Lembrete de Vencimento';

  @override
  String get lended_person_remindMeAt => 'Lembrar-me às';

  @override
  String get lended_person_active => 'Ativo';

  @override
  String get lended_person_settled_ => 'Quitado';

  @override
  String get lended_lentMoney => 'Dinheiro Emprestado';

  @override
  String get lended_overdue => 'ATRASADO';

  @override
  String get lended_color => 'Cor';

  @override
  String get more_more => 'Mais';

  @override
  String get onboarding_back => 'Voltar';

  @override
  String get onboarding_welcomeToExpensy => 'Bem-vindo ao Expensy!';

  @override
  String get onboarding_restoreABackup => 'Restaurar um Backup';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Carregar um arquivo JSON do Expensy salvo anteriormente';

  @override
  String get onboarding_or => 'ou';

  @override
  String get onboarding_startFresh => 'Começar do Zero';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Primeiro, como devemos chamá-lo?';

  @override
  String get onboarding_defaultCurrency => 'Moeda Padrão';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Isso será usado em todo o app.\nVocê pode mudar isso depois nas Configurações.';

  @override
  String get onboarding_searchAllCurrencies => 'Pesquisar todas as moedas';

  @override
  String get onboarding_yourFirstAccount => 'Sua Primeira Conta';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Configure sua conta principal para começar a rastrear.';

  @override
  String get onboarding_accountType => 'Tipo de Conta';

  @override
  String get onboarding_currency => 'Moeda';

  @override
  String get onboarding_color => 'Cor';

  @override
  String get recurring_recurring => 'Recorrente';

  @override
  String get recurring_income => 'RECEITA';

  @override
  String recurring_2D(String days) {
    return '-2d';
  }

  @override
  String get recurring_skipNextPayment => 'Pular Próximo Pagamento?';

  @override
  String get recurring_cancel => 'Cancelar';

  @override
  String get recurring_skip => 'Pular';

  @override
  String get recurring_noHistoryYet => 'Nenhum histórico ainda';

  @override
  String get recurring_expense => 'Despesa';

  @override
  String get recurring_income_ => 'Receita';

  @override
  String get recurring_every => 'A cada ';

  @override
  String get recurring_days => 'Dias';

  @override
  String get recurring_weeks => 'Semanas';

  @override
  String get recurring_months => 'Meses';

  @override
  String get recurring_years => 'Anos';

  @override
  String get recurring_payments => 'Pagamentos';

  @override
  String get recurring_totalCost => 'Custo Total';

  @override
  String get recurring_account => 'Conta';

  @override
  String get recurring_category => 'Categoria';

  @override
  String get recurring_paymentReminder => 'Lembrete de Pagamento';

  @override
  String get recurring_notificationWillFire =>
      'A notificação disparará na próxima data de vencimento neste horário.';

  @override
  String get recurring_remind2DaysBefore => 'Lembrar 2 dias antes';

  @override
  String get statistics_statistics => 'Estatísticas';

  @override
  String get statistics_expensesByCategory => 'Despesas por Categoria';

  @override
  String get transactions_transactions => 'Transações';

  @override
  String get transactions_settled => 'Quitado';

  @override
  String get transfer_transfer => 'Transferência';

  @override
  String get transfer_from => 'DE';

  @override
  String get transfer_to => 'PARA';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Insira um valor para ver a conversão';

  @override
  String get wishlist_wishlist => 'Lista de Desejos';

  @override
  String get wishlist_priority => 'Prioridade';

  @override
  String get shared_widgets_delete => 'Excluir?';

  @override
  String get shared_widgets_cancel => 'Cancelar';

  @override
  String get shared_widgets_delete_ => 'Excluir';

  @override
  String get shared_widgets_none => 'Nenhum';

  @override
  String get shared_widgets_selectCurrency => 'Selecionar Moeda';

  @override
  String get main_home => 'Início';

  @override
  String get main_transactions => 'Transações';

  @override
  String get main_recurring => 'Recorrente';

  @override
  String get main_accounts => 'Contas';

  @override
  String get main_budgets => 'Orçamentos';

  @override
  String get main_more => 'Mais';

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
  String get onboarding_chooseLanguage => 'Escolha o idioma';

  @override
  String get error_required => 'Este campo é obrigatório';

  @override
  String recurring_subscriptions(Object count) {
    return 'Assinaturas ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Parcelas ($count)';
  }

  @override
  String get recurring_recurringType => 'Tipo recorrente';

  @override
  String get recurring_subscription => 'Assinatura';

  @override
  String get recurring_installment => 'Parcelamento';

  @override
  String get recurring_installmentsRequireEndDate =>
      'As parcelas devem ter uma data final de pagamento.';

  @override
  String get backup_importFromOtherApps => 'Importar de outros aplicativos';

  @override
  String get backup_importDescription =>
      'Importar dados de aplicativos suportados';

  @override
  String get backup_importFromGreenStash => 'Importar do GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Backup Automático';

  @override
  String get backup_dailyAutoBackup => 'Backup automático diário';

  @override
  String backup_runsDailyAt(String time) {
    return 'Funciona diariamente às $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Último backup: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Salvando em: $path';
  }

  @override
  String get backup_changeTime => 'Alterar horário';

  @override
  String get backup_changeFolder => 'Alterar pasta';

  @override
  String get budget_budgetsAndGoals => 'Orçamentos e Metas';

  @override
  String get onboarding_restoreGreenStash => 'Restaurar do GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Meta não encontrada';

  @override
  String get savings_savedSoFar => 'Salvo até agora';

  @override
  String get savings_target => 'Alvo';

  @override
  String savings_targetDate(String date) {
    return 'Data alvo: $date';
  }

  @override
  String get savings_contribute => 'Contribua';

  @override
  String get savings_withdraw => 'Retirar';

  @override
  String get savings_noAccounts =>
      'Nenhuma conta disponível. Adicione uma conta primeiro.';

  @override
  String get settings_budgetAlerts => 'Alertas de orçamento';

  @override
  String get settings_budgetAlertsSub =>
      'Notificar quando um orçamento ou meta for atingido';

  @override
  String get settings_dailyReminder => 'Lembrete Diário';

  @override
  String get settings_dailyReminderSub =>
      'Lembre de registrar transações diariamente';

  @override
  String get settings_reminderTime => 'Hora do lembrete';

  @override
  String get settings_hapticFeedback => 'Feedback tátil';

  @override
  String get settings_hapticFeedbackSub => 'Vibrar nas interações';

  @override
  String get savings_saveGoal => 'Salvar meta';

  @override
  String get more_loans => 'Empréstimos';

  @override
  String more_loansSub(num count) {
    return 'Empréstimos ativos';
  }

  @override
  String get loans_title => 'Empréstimos';

  @override
  String get loans_addLoan => 'Adicionar empréstimo';

  @override
  String get loans_editLoan => 'Editar empréstimo';

  @override
  String get loans_loanName => 'Nome do empréstimo';

  @override
  String get loans_amount => 'Valor';

  @override
  String get loans_startDate => 'Data de início';

  @override
  String get loans_endDate => 'Data de término';

  @override
  String get loans_interestRateOptional => 'Taxa de juros (Opcional)';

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
  String get loans_account => 'Conta vinculada';

  @override
  String get loans_monthlyPayment => 'Pagamento mensal';

  @override
  String get loans_totalPayable => 'Total a pagar';

  @override
  String get loans_remaining => 'Restante';

  @override
  String get loans_paid => 'Pago';

  @override
  String get loans_logPayment => 'Registrar pagamento';

  @override
  String get loans_paymentReminder => 'Lembrete de pagamento';

  @override
  String get loans_reminderDay => 'Dia do lembrete';

  @override
  String get loans_notes => 'Notas';

  @override
  String get loans_saveLoan => 'Salvar empréstimo';

  @override
  String get loans_deleteLoan => 'Excluir empréstimo';

  @override
  String get loans_settled => 'Quitado';

  @override
  String loans_durationMonths(num count) {
    return 'Meses';
  }

  @override
  String get loans_paymentHistory => 'Histórico de pagamentos';

  @override
  String get loans_noPayments => 'Nenhum pagamento registrado ainda';

  @override
  String get loans_outstandingDebt => 'Dívida pendente';

  @override
  String get loans_monthlyObligation => 'Obrigação mensal';

  @override
  String get insights_loans => 'Empréstimos';

  @override
  String get backup_loans => 'Empréstimos';

  @override
  String get backup_loanPayments => 'Pagamentos de empréstimos';

  @override
  String get more_yearlyAnalysis => 'Análise anual';

  @override
  String get more_yearlyAnalysisSub => 'Previsão de fluxo de caixa mês a mês';

  @override
  String get yearly_title => 'Análise anual';

  @override
  String get yearly_recurringExp => 'Despesas recorrentes';

  @override
  String get yearly_recurringInc => 'Receitas recorrentes';

  @override
  String get yearly_loans => 'Pagamentos de empréstimos';

  @override
  String get yearly_borrowed => 'Dívidas a pagar';

  @override
  String get yearly_lentDue => 'Valores a receber';

  @override
  String get yearly_inflow => 'Entradas';

  @override
  String get yearly_outflow => 'Saídas';

  @override
  String get yearly_netFlow => 'Fluxo líquido';

  @override
  String get yearly_totalInflow => 'Entrada total';

  @override
  String get yearly_totalOutflow => 'Saída total';

  @override
  String get yearly_netCashFlow => 'Fluxo de caixa líquido';

  @override
  String get yearly_noData => 'Sem atividade projetada';

  @override
  String get yearly_noDataSub =>
      'Adicione pagamentos recorrentes ou empréstimos para ver a previsão';

  @override
  String get budget_addBudget => 'Adicionar orçamento';

  @override
  String get budget_addGoal => 'Adicionar meta de economia';

  @override
  String get add_transaction_possibleDuplicate => 'Possível duplicata';

  @override
  String get add_transaction_goBack => 'Voltar';

  @override
  String get add_transaction_saveAnyway => 'Salvar mesmo assim';

  @override
  String get loans_confirmDeleteLoan =>
      'Tem certeza de que deseja excluir este empréstimo e todos os seus pagamentos?';

  @override
  String get loans_deletePayment => 'Excluir pagamento';

  @override
  String get loans_confirmDeletePayment =>
      'Tem certeza de que deseja excluir este registro de pagamento?';

  @override
  String get split_transactions_title => 'Dividir categorias';

  @override
  String get split_transactions_badge => 'Dividido';

  @override
  String get split_transactions_addSplit => 'Adicionar divisão';

  @override
  String get split_transactions_removeSplit => 'Remover divisão';

  @override
  String get split_transactions_allocated => 'Alocado';

  @override
  String get split_transactions_remaining => 'Restante';

  @override
  String get split_transactions_fillRemaining => 'Preencher restante';

  @override
  String get split_transactions_breakdown => 'Detalhamento da divisão';

  @override
  String get split_transactions_mismatchError =>
      'Os valores divididos devem corresponder exatamente ao valor total.';

  @override
  String get netWorth_title => 'Patrimônio líquido';

  @override
  String get netWorth_subtitle =>
      'Acompanhe ativos, passivos e patrimônio ao longo do tempo';

  @override
  String get netWorth_current => 'Patrimônio líquido atual';

  @override
  String get netWorth_trend => 'Tendência do patrimônio líquido';

  @override
  String get netWorth_totalAssets => 'Total de ativos';

  @override
  String get netWorth_totalLiabilities => 'Total de passivos';

  @override
  String get netWorth_liquidCash => 'Dinheiro e contas bancárias';

  @override
  String get netWorth_goldValuation => 'Ouro físico';

  @override
  String get netWorth_fixedAssets => 'Bens e investimentos';

  @override
  String get netWorth_moneyLent => 'Dinheiro emprestado (A receber)';

  @override
  String get netWorth_creditDebt => 'Cartões de crédito e cheque especial';

  @override
  String get netWorth_loanDebt => 'Empréstimos a pagar';

  @override
  String get netWorth_moneyBorrowed => 'Dinheiro tomado emprestado (A pagar)';

  @override
  String get netWorth_assetBreakdown => 'Detalhamento de ativos';

  @override
  String get netWorth_liabilityBreakdown => 'Detalhamento de passivos';

  @override
  String get netWorth_noHistory =>
      'O histórico do patrimônio líquido será gerado automaticamente com os registros diários.';

  @override
  String get netWorth_debtRatio => 'Taxa de endividamento';

  @override
  String get netWorth_quickActions => 'Ações rápidas';

  @override
  String get netWorth_history => 'Histórico de registros';

  @override
  String get creditCard_utilization => 'Uso do crédito';

  @override
  String get creditCard_availableCredit => 'Disponível';

  @override
  String get creditCard_limit => 'Limite';

  @override
  String get creditCard_statementBalance => 'Saldo da fatura';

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
  String get creditCard_unbilledBalance => 'Lançamentos futuros';

  @override
  String get creditCard_payBill => 'Pagar fatura';

  @override
  String get creditCard_allCaughtUp => 'Tudo em dia! Sem fatura pendente';

  @override
  String get creditCard_payBillTitle => 'Pagar fatura do cartão';

  @override
  String get creditCard_payFromAccount => 'Pagar com a conta';

  @override
  String get creditCard_paymentAmount => 'Valor do pagamento';

  @override
  String get creditCard_fullStatement => 'Saldo da fatura';

  @override
  String get creditCard_fullBalance => 'Saldo total';

  @override
  String get creditCard_minPayment => 'Pagamento mínimo';

  @override
  String get creditCard_customAmount => 'Outro valor';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Pago $amount para $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'O valor ultrapassa o saldo disponível';

  @override
  String get creditCard_invalidAmount => 'Informe um valor de pagamento válido';

  @override
  String get onboarding_skipForNow => 'Pular por enquanto';

  @override
  String get onboarding_addCard => 'Adicionar um cartão';

  @override
  String get onboarding_skipCardDesc =>
      'Você pode pular esta etapa se não quiser adicionar um cartão agora.';

  @override
  String get onboarding_cardNameLabel => 'Nome do cartão (ex.: Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Cartão de débito';

  @override
  String get onboarding_creditLimit => 'Limite de crédito';

  @override
  String get onboarding_amountUsed => 'Valor utilizado';

  @override
  String get accounts_cardHolderOptional => 'Nome do titular (Opcional)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Últimos 4 dígitos';
  }

  @override
  String get accounts_expiryDate => 'Data de validade (MM/AA)';

  @override
  String get accounts_creditLimitOptional => 'Limite de crédito (Opcional)';

  @override
  String get accounts_minPaymentOptional => 'Pagamento mínimo (Opcional)';

  @override
  String get accounts_statementDayOptional => 'Dia do fechamento (Opcional)';

  @override
  String accounts_statementDayExample(String day) {
    return 'ex.: 20';
  }

  @override
  String get accounts_dueDayOptional => 'Dia do vencimento (Opcional)';

  @override
  String accounts_dueDayExample(String day) {
    return 'ex.: 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Conta bancária vinculada (Opcional)';

  @override
  String get accounts_excludeCardBalance =>
      'Excluir saldo do cartão do saldo da conta';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'O saldo deste cartão não será adicionado à conta bancária vinculada.';

  @override
  String get accounts_cardHolderHeader => 'TITULAR';

  @override
  String get accounts_expHeader => 'VALIDADE';

  @override
  String get accounts_notifyOnDueDate =>
      'Você será notificado na data de vencimento';

  @override
  String get accounts_notifyWhenDue =>
      'Receber notificação no vencimento do pagamento';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Receber aviso com 2 dias de antecedência do vencimento';

  @override
  String get accounts_targetSaved => 'Meta / Economizado';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionados',
      one: '1 selecionado',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Alterar categoria';

  @override
  String get transactions_deleteSelected => 'Excluir selecionados';

  @override
  String get transactions_advancedFilters => 'Filtros avançados';

  @override
  String get transactions_clearAll => 'Limpar tudo';

  @override
  String get transactions_amountRange => 'Faixa de valor';

  @override
  String get transactions_minAmount => 'Valor mínimo';

  @override
  String get transactions_maxAmount => 'Valor máximo';

  @override
  String get transactions_applyFilters => 'Aplicar filtros';

  @override
  String get presets_new => 'Novo';

  @override
  String get presets_presetName => 'Nome do modelo (ex.: Café da manhã)';

  @override
  String get presets_defaultAmount => 'Valor padrão';

  @override
  String get savings_goalName => 'Nome da meta';

  @override
  String get savings_goalNameHint => 'ex.: Carro novo, Férias';

  @override
  String get savings_targetAmount => 'Valor da meta';

  @override
  String get savings_targetDateOptional => 'Data da meta (Opcional)';

  @override
  String get savings_selectDate => 'Selecionar data';

  @override
  String get savings_amountRequired => 'O valor é obrigatório';

  @override
  String get savings_noteOptional => 'Nota (Opcional)';

  @override
  String get loans_skipInstallment => 'Pular a próxima parcela do empréstimo?';

  @override
  String get recurring_confirmDelete =>
      'Tem certeza de que deseja excluir este pagamento recorrente?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Relatório em PDF';

  @override
  String get export_pdfNoTransactions =>
      'Nenhuma transação registrada neste período.';

  @override
  String get savings_saved => 'Economizado';

  @override
  String get export_pdfDate => 'Data';

  @override
  String get export_pdfDescription => 'Descrição';

  @override
  String get accounts_noCardsYet => 'Nenhum cartão';

  @override
  String get accounts_tapToAddCard =>
      'Toque em + para adicionar seu primeiro cartão';

  @override
  String get savings_noGoalsYet => 'Nenhuma meta de economia';

  @override
  String get savings_tapToAddGoal => 'Toque em + para definir uma nova meta';

  @override
  String get netWorth_recordSnapshot => 'Gravar instantâneo';

  @override
  String get netWorth_snapshotRecorded => 'Instantâneo gravado';

  @override
  String get savings_noContributionsYet => 'Nenhuma contribuição ainda';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Encerra o ciclo de faturamento da fatura atual';

  @override
  String get creditCard_clearsTotalDebt =>
      'Quita a dívida total do cartão integralmente';

  @override
  String get creditCard_requiredMinPayment => 'Pagamento mínimo obrigatório';

  @override
  String get creditCard_specifyCustomAmount =>
      'Especificar valor de pagamento personalizado';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" excluído';
  }

  @override
  String get common_accountDeleted => 'Conta excluída';

  @override
  String get common_cardDeleted => 'Cartão excluído';

  @override
  String get common_transactionDeleted => 'Transação excluída';

  @override
  String get common_recordDeleted => 'Registro excluído';

  @override
  String get common_paymentDeleted => 'Pagamento excluído';

  @override
  String get loans_skippedInstallment => 'Parcela do empréstimo ignorada';

  @override
  String loans_loggedPayment(String amount) {
    return 'Pagamento de $amount registrado';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Permissão de notificações necessária';

  @override
  String get creditCard_selectFundingAccount => 'Selecione uma conta de origem';

  @override
  String get presets_presetUpdated => 'Modelo atualizado';

  @override
  String get presets_presetAdded => 'Modelo adicionado';

  @override
  String get presets_presetDeleted => 'Modelo excluído';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText itens excluídos',
      one: '1 item excluído',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Pelo menos 2 categorias são necessárias para dividir.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Cada item dividido deve ter uma categoria e valor > 0.';
  }

  @override
  String get presets_addQuickPresets => 'Adicionar modelos rápidos com 1 toque';

  @override
  String get presets_quickPresetsDesc =>
      'Registre café, transporte ou refeições frequentes com um toque';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Registrado $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Criar modelo';

  @override
  String get presets_editQuickPreset => 'Editar modelo rápido';

  @override
  String get presets_newQuickPreset => 'Novo modelo rápido';

  @override
  String get savings_addContribution => 'Adicionar contribuição';

  @override
  String get savings_withdrawFromGoal => 'Retirar da meta';

  @override
  String get savings_contribution => 'Contribuição';

  @override
  String get savings_withdrawal => 'Retirada';

  @override
  String get savings_unknownAccount => 'Conta desconhecida';

  @override
  String get savings_fromAccount => 'Da conta';

  @override
  String get savings_toAccount => 'Para a conta';

  @override
  String get presets_quickLog => 'Registro rápido';

  @override
  String accounts_dueOnDay(String day) {
    return 'Vence no dia $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Não é possível excluir a conta';

  @override
  String get common_ok => 'OK';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Depósitos a Prazo & Certificados';

  @override
  String get certificates_addCertificate => 'Adicionar certificado';

  @override
  String get certificates_editCertificate => 'Editar certificado';

  @override
  String get certificates_noCertificates => 'Nenhum certificado ainda';

  @override
  String get certificates_noCertificatesDesc =>
      'Acompanhe seus investimentos em depósitos a prazo e rendimentos periódicos.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Ativo';

  @override
  String get certificates_matured => 'Vencido';

  @override
  String get certificates_amount => 'Valor principal';

  @override
  String get certificates_collectionType => 'Recebimento de juros';

  @override
  String get certificates_collectedSoFar => 'Recebido até agora';

  @override
  String get certificates_expectedTotal => 'Retorno total esperado';

  @override
  String get certificates_startDate => 'Data de início';

  @override
  String get certificates_endDate => 'Data de vencimento';

  @override
  String get certificates_redeem => 'Resgatar certificado';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Tem certeza de que deseja resgatar \"$name\"? O principal de $amount será devolvido à sua conta bancária.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Certificado resgatado e valor principal devolvido com sucesso.';

  @override
  String get certificates_name => 'Nome do certificado';

  @override
  String get certificates_interestRate => 'Taxa de juros anual (%)';

  @override
  String get certificates_linkedBankAccount => 'Conta bancária vinculada';

  @override
  String get certificates_periodicYield => 'Rendimento periódico de juros';

  @override
  String get certificates_paymentReminder => 'Lembrete de pagamento de juros';

  @override
  String get certificates_reminderTime => 'Hora do lembrete';

  @override
  String get certificates_reminder2DaysBefore => 'Lembrete 2 dias antes';

  @override
  String get certificates_deleteCertificate => 'Excluir certificado';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Tem certeza de que deseja excluir este certificado? Todas as transações associadas serão removidas e o dinheiro devolvido à sua conta.';

  @override
  String get certificates_deleted => 'Certificado excluído';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Mantenha o controle das suas finanças';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Ative lembretes para nunca perder um pagamento, fatura atrasada ou limite de orçamento.';

  @override
  String get onboarding_featureBillTitle =>
      'Lembretes de faturas e vencimentos';

  @override
  String get onboarding_featureBillDesc =>
      'Receba alertas antes das datas de fechamento da fatura e parcelas de empréstimos.';

  @override
  String get onboarding_featureBudgetTitle => 'Alertas de orçamento';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Receba notificações ao atingir 80% ou 100% do limite de gastos por categoria.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Assinaturas recorrentes';

  @override
  String get onboarding_featureRecurringDesc =>
      'Fique informado antes que faturas e assinaturas sejam renovadas automaticamente.';

  @override
  String get onboarding_allowNotifications => 'Permitir notificações';

  @override
  String get onboarding_maybeLater => 'Talvez mais tarde';

  @override
  String get categories_subcategories => 'Subcategorias';

  @override
  String get categories_addSubcategory => 'Adicionar subcategoria';

  @override
  String get categories_parentCategory => 'Categoria principal';

  @override
  String get categories_noneRoot => 'Nenhuma (Categoria principal)';

  @override
  String get categories_loadDefaults => 'Carregar subcategorias padrão';

  @override
  String categories_defaultsLoaded(String count) {
    return '$count subcategorias padrão carregadas';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'As subcategorias padrão já foram carregadas';

  @override
  String get statistics_byCategory => 'Por categoria';

  @override
  String get statistics_bySubcategory => 'Por subcategoria';

  @override
  String get backup_importFromTrackWallet => 'Importar do TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '$count transações importadas com sucesso!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'Importar do TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Transferência (Categoria padrão e única)';

  @override
  String get loans_noLoans => 'Nenhum empréstimo registrado';

  @override
  String get loans_noLoansSub =>
      'Toque em + para registrar financiamentos ou empréstimos';

  @override
  String get certificates_noCertificatesSub =>
      'Toque em + para acompanhar CDBs e depósitos a prazo';

  @override
  String get common_undo => 'Desfazer';

  @override
  String get common_close => 'Fechar';

  @override
  String get common_required => 'Obrigatório';

  @override
  String get common_invalid => 'Inválido';

  @override
  String get common_none => 'Nenhum';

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
    return 'Ativo ($time)';
  }

  @override
  String get common_disabled => 'Desativado';

  @override
  String get freq_daily => 'Diário';

  @override
  String get freq_yearly => 'Anual';

  @override
  String recurring_transfers(Object count) {
    return 'Transferências ($count)';
  }

  @override
  String get recurring_transfer => 'Transferência';

  @override
  String get recurring_transferCaps => 'TRANSFERÊNCIA';

  @override
  String get recurring_noRecurringTransfers =>
      'Nenhuma transferência recorrente';

  @override
  String recurring_subtitleCount(String count) {
    return '$count assinaturas e recorrências';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / semana';
  }

  @override
  String get recurring_perMonth => '/ mês';

  @override
  String get recurring_fromAccount => 'Da conta';

  @override
  String get recurring_toAccount => 'Para a conta';

  @override
  String recurring_targetAmount(String currency) {
    return 'Valor de destino ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Pagamento automático às';

  @override
  String get recurring_autoPayOnDueDate =>
      'Pagar automaticamente no vencimento';

  @override
  String get recurring_autoPayEnabledSub =>
      'Registrado automaticamente no vencimento';

  @override
  String get recurring_autoPayDisabledSub =>
      'Registrar este pagamento automaticamente no vencimento';

  @override
  String get recurring_autoPayTime => 'Horário do pagamento automático';

  @override
  String get recurring_reminderEnabledSub =>
      'Você será notificado na data de vencimento';

  @override
  String get recurring_reminderDisabledSub =>
      'Receber notificação quando o pagamento vencer';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Aviso extra 2 dias antes no mesmo horário';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Também ser notificado 2 dias antes do vencimento';

  @override
  String get recurring_addRecurringBtn => 'Adicionar recorrência';

  @override
  String get recurring_paymentDetails => 'Detalhes do pagamento';

  @override
  String get recurring_linkedAccount => 'Conta vinculada';

  @override
  String get recurring_deletedAccount => 'Conta excluída';

  @override
  String get recurring_frequency => 'Frequência';

  @override
  String get recurring_type => 'Tipo';

  @override
  String get recurring_startDate => 'Data de início';

  @override
  String get recurring_nextDueDate => 'Próximo vencimento';

  @override
  String get recurring_autoPay => 'Pagamento automático';

  @override
  String get recurring_reminder => 'Lembrete';

  @override
  String get recurring_endDate => 'Data de término';

  @override
  String get recurring_totalValue => 'Valor total';

  @override
  String get recurring_notes => 'Notas';

  @override
  String get recurring_amountVaries => 'Variável';

  @override
  String get recurring_upcomingPayments => 'Próximos pagamentos';

  @override
  String recurring_remainingCount(String count) {
    return '$count restantes';
  }

  @override
  String get recurring_allInstallmentsCompleted =>
      'Todas as parcelas concluídas';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num de $total';
  }

  @override
  String get recurring_paymentPaid => 'Pagamento efetuado';

  @override
  String get recurring_paymentSkipped => 'Pagamento ignorado';

  @override
  String get presets_transfer => 'Transferência';

  @override
  String get presets_selectDifferentAccounts =>
      'Selecione contas de origem e destino diferentes.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Valor em $currency (Opcional)';
  }

  @override
  String get transactions_transfers => 'Transferências';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText itens selecionados',
      one: '1 item selecionado',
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
      other: '$countText lançamentos',
      one: '1 lançamento',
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
  String get transactions_clearSelection => 'Limpar seleção';

  @override
  String get transactions_transferTitle => 'Transação de transferência';

  @override
  String get transactions_transferBody =>
      'Esta transação faz parte de uma transferência entre contas e não pode ser editada isoladamente. Deseja excluir esta transferência?';

  @override
  String get transactions_deleteTransfer => 'Excluir transferência';

  @override
  String get transactions_transferDeleted => 'Transferência excluída';

  @override
  String get transactions_certTitle => 'Transação de certificado';

  @override
  String get transactions_certBody =>
      'Esta transação está vinculada a um certificado/depósito. Gerencie-a na tela de Certificados para manter os saldos corretos.';

  @override
  String get transactions_viewCertificate => 'Ver certificado';

  @override
  String get transactions_openCertificates => 'Abrir certificados';

  @override
  String get transactions_loanFallback => 'Empréstimo';

  @override
  String get transactions_loanPayment => 'Pagamento de empréstimo';

  @override
  String get transactions_goalContribution => 'Aporte para meta';

  @override
  String get transactions_goalWithdrawal => 'Retirada de meta';

  @override
  String get calendar_repayment => 'Reembolso';

  @override
  String get calendar_transfersDue => 'Transferências recorrentes previstas';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText contas',
      one: '1 conta',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Contas';

  @override
  String get accounts_tabCards => 'Cartões';

  @override
  String get accounts_addCardBtn => 'Adicionar cartão';

  @override
  String get accounts_addNewCardBtn => 'Adicionar novo cartão';

  @override
  String get accounts_editCard => 'Editar cartão';

  @override
  String get accounts_cardNameHint => 'Nome do cartão (ex. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Cartão de débito';

  @override
  String get accounts_prepaidCard => 'Cartão pré-pago';

  @override
  String get accounts_pinToWidget => 'Fixar no widget';

  @override
  String get accounts_unpinFromWidget => 'Desafixar do widget';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'Não é possível fixar mais de 3 contas';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Selecione uma conta bancária vinculada para este cartão.';

  @override
  String get accounts_debitSharesBalance =>
      'Cartões de débito compartilham o saldo da conta bancária vinculada.';

  @override
  String get accounts_linkedBankRequired =>
      'Conta bancária vinculada (Obrigatório)';

  @override
  String get accounts_amountCurrentlyOwed => 'Valor devido atualmente';

  @override
  String get accounts_initialAmountOwed => 'Valor devido inicial';

  @override
  String get accounts_cardDebtHint =>
      'Informe a fatura em aberto deste cartão (salvo como dívida)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Próximo fechamento por volta do dia $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Preço à vista (ouro ${karat}k/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Peso × pureza';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'A conta possui $count pagamentos recorrentes ativos. Reatribua ou exclua-os primeiro.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'A conta possui $count empréstimos ativos. Reatribua ou exclua-os primeiro.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'A conta possui $count certificados ativos. Resgate ou exclua-os primeiro.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'A conta possui $count registros em aberto. Quite-os primeiro.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'A conta é usada em $count contribuições de metas. Reatribua ou exclua-as primeiro.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'A conta é usada por $count predefinições. Reatribua ou exclua-as primeiro.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'A conta está vinculada a $count cartões. Desvincule ou exclua-os primeiro.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Selecione uma conta ou cartão.';

  @override
  String get add_transaction_balanced => 'Equilibrado';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Já existem $countText transações semelhantes:',
      one: 'Já existe uma transação semelhante:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets orçamentos · $goals metas';
  }

  @override
  String get budget_savingsGoalsCaps => 'METAS DE ECONOMIA';

  @override
  String budget_percentSaved(String percent) {
    return '$percent economizado';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'de $amount';
  }

  @override
  String get budget_goalsTab => 'Metas';

  @override
  String get budget_completed => 'Concluído';

  @override
  String get savings_newGoal => 'Nova meta de economia';

  @override
  String get savings_editGoal => 'Editar meta de economia';

  @override
  String get certificates_activePrincipal => 'Principal ativo';

  @override
  String get certificates_activeCount => 'Quantidade ativa';

  @override
  String certificates_linkedBank(String name) {
    return 'Vinculado: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendimento: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Vencimento: $date';
  }

  @override
  String get certificates_settledCaps => 'RESGATADO';

  @override
  String get certificates_activeCaps => 'ATIVO';

  @override
  String get certificates_annualRate => 'Taxa anual';

  @override
  String get certificates_periodicYieldLabel => 'Rendimento periódico';

  @override
  String get certificates_maturedAndSettled => 'Vencido e resgatado';

  @override
  String get certificates_payoutOverride => 'Rendimento (manual)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Dia (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'Nenhuma conta bancária disponível. Crie uma conta para receber rendimentos.';

  @override
  String get certificates_selectLinkedBank =>
      'Selecione uma conta bancária vinculada.';

  @override
  String get creditCard_noFundingAccounts =>
      'Nenhuma conta bancária ou em dinheiro disponível.';

  @override
  String get creditCard_processing => 'Processando...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Pagar $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Pagamentos de empréstimos este mês';

  @override
  String get insights_spendingForecast => 'Previsão de gastos';

  @override
  String get insights_forecastPrefix => 'Nesse ritmo, você gastará ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' até o fim de $month — faltam $days dias.';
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
      'Projeção baseada nos gastos atuais; não inclui contas recorrentes futuras.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Com base nos primeiros $days dias — a precisão melhora ao longo do mês.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Prev.: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent do orçamento)';
  }

  @override
  String get insights_outstanding => 'Saldo devedor';

  @override
  String get insights_monthlyObligation => 'Parcela mensal';

  @override
  String get loans_principal => 'Valor principal';

  @override
  String get loans_interestRate => 'Taxa de juros';

  @override
  String get loans_duration => 'Duração';

  @override
  String get loans_transferTo => 'Transferir valor do empréstimo para';

  @override
  String get loans_payFrom => 'Pagar parcelas de';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Vencimento: Dia $day às $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count ativos';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count ferramentas e preferências';
  }

  @override
  String get more_totalWealthCaps => 'PATRIMÔNIO TOTAL';

  @override
  String get more_liveNetWorthSub =>
      'Patrimônio líquido agregado em tempo real';

  @override
  String more_assetsAmount(String amount) {
    return 'Ativos: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Passivos: $amount';
  }

  @override
  String get netWorth_debtFree => 'Livre de dívidas';

  @override
  String get netWorth_showLess => 'Mostrar menos';

  @override
  String netWorth_showAll(String count) {
    return 'Ver tudo ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Zero passivos registrados! Suas dívidas estão zeradas.';
  }

  @override
  String get netWorth_lentDebts => 'Emprestado / Dívidas';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Ativos: $assets · Contas: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'O nome é obrigatório';

  @override
  String get onboarding_popularCurrencies => 'Moedas populares';

  @override
  String get onboarding_debitCardNextStep =>
      'Você pode adicionar um cartão de débito para esta conta no próximo passo';

  @override
  String get onboarding_addDebitCardTitle => 'Adicionar cartão de débito';

  @override
  String get onboarding_addDebitCardDesc =>
      'Vincule um cartão de débito à sua conta para registrar gastos com facilidade.';

  @override
  String get onboarding_cardName => 'Nome do cartão';

  @override
  String get onboarding_cardholderName => 'Titular do cartão';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Últimos 4 dígitos';
  }

  @override
  String get onboarding_cardColor => 'Cor do cartão';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'de $total dias sem gastos';
  }

  @override
  String get wrapped_savingsRateLabel => 'Taxa de economia';

  @override
  String get wrapped_topCategoryLabel => 'Maior categoria';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Dias sem gastos';

  @override
  String get wrapped_footerTag => '★ Finanças Privadas e Offline ★';

  @override
  String get yearly_tapToExpand => 'Toque para expandir';

  @override
  String get yearly_noDataBadge => 'Sem dados';

  @override
  String get export_formatHeader => 'FORMATO DE EXPORTAÇÃO';

  @override
  String export_pdfPeriod(String range) {
    return 'Período: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Moeda: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Gerado: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Página $page de $total';
  }

  @override
  String get export_pdfTotalAssets => 'Total de ativos';

  @override
  String get export_pdfTotalLiabilities => 'Total de passivos';

  @override
  String get export_pdfCurrentNetWorth => 'Patrimônio líquido atual';

  @override
  String get export_pdfCategory => 'Categoria';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Valor ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% das despesas totais';

  @override
  String get backup_encryptedTitle => 'Backup criptografado';

  @override
  String get backup_encryptedPrompt =>
      'Digite a senha usada para criptografar este backup:';

  @override
  String get backup_password => 'Senha';

  @override
  String get backup_confirmPassword => 'Confirmar senha';

  @override
  String get backup_decryptContinue => 'Descriptografar e continuar';

  @override
  String get backup_chooseRestoreMode => 'Escolher modo de restauração';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Escolha se deseja restaurar tudo ou apenas dados específicos.';

  @override
  String get backup_selectiveRestore => 'Restauração seletiva';

  @override
  String get backup_selectiveRestoreDesc =>
      'Escolha itens específicos sem apagar os outros dados.';

  @override
  String get backup_fullRestore => 'Restauração completa';

  @override
  String get backup_fullRestoreDesc =>
      'Substitui completamente todos os dados e configurações atuais.';

  @override
  String get backup_selectiveBackup => 'Backup seletivo';

  @override
  String get backup_selectiveBackupBtn => 'Backup seletivo...';

  @override
  String get backup_selectiveBackupDesc =>
      'Escolha os dados financeiros que deseja exportar em JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Dados selecionados restaurados com sucesso!';

  @override
  String get backup_savingsGoals => 'Metas de economia';

  @override
  String get backup_savingsContributions => 'Aportes em metas';

  @override
  String get backup_encryptionDisabled => 'Criptografia de backup desativada';

  @override
  String get backup_encryptionEnabled => 'Criptografia de backup ativada';

  @override
  String backup_encryptionFailed(String error) {
    return 'Falha ao ativar criptografia: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Criptografar backups automáticos';

  @override
  String get backup_encryptAutoDesc =>
      'Protege seus backups com AES-GCM-256. Se esquecer a senha, não será possível restaurar.';

  @override
  String get backup_passwordEmpty => 'A senha não pode ficar vazia';

  @override
  String get backup_passwordsMismatch => 'As senhas não coincidem';

  @override
  String get backup_setPassword => 'Definir senha';

  @override
  String backup_autoCreated(String file) {
    return 'Backup automático criado: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Falha no backup automático: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Todas as noites às ~2:00 na pasta escolhida';
  }

  @override
  String get backup_noFolderSelected => 'Nenhuma pasta selecionada';

  @override
  String get backup_keepCopies => 'Manter cópias:';

  @override
  String get backup_encryptAes => 'Criptografar (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Falha: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Último: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Fazendo backup...';

  @override
  String get backup_backUpNow => 'Fazer backup agora';

  @override
  String backup_androidIdleNote(String time) {
    return 'Executa às ~2:00. O Android pode atrasar com o celular ocioso.';
  }

  @override
  String get backup_selectAll => 'Selecionar tudo';

  @override
  String get backup_deselectAll => 'Desmarcar tudo';

  @override
  String get backup_selectiveSaved => 'Backup seletivo salvo com sucesso!';

  @override
  String backup_exportFailed(String error) {
    return 'Falha na exportação: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Exportar ($count) selecionados';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Restaurar ($count) selecionados';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Apenas os itens marcados serão restaurados. O restante permanece intacto.';

  @override
  String backup_countInBackup(String count) {
    return '$count no backup';
  }

  @override
  String get backup_entityTxSplitsPresets => 'Transações, divisões e atalhos';

  @override
  String get backup_entityRecurringHistory =>
      'Pagamentos recorrentes e histórico';

  @override
  String get backup_entityLoansPayments => 'Empréstimos e pagamentos';

  @override
  String get backup_entityLentContacts => 'Emprestado e contatos';

  @override
  String get backup_entityAssetsValuables => 'Ativos e bens';

  @override
  String get backup_entityWishlistGoals => 'Lista de desejos e metas';

  @override
  String get common_perDay => '/ dia';

  @override
  String common_daysShort(String count) {
    return '$count d';
  }

  @override
  String get common_splitCaps => 'DIVIDIDO';

  @override
  String budget_deletedCategory(String name) {
    return '$name excluído';
  }

  @override
  String get loans_paymentDeleted => 'Pagamento excluído';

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
    return '$frequency (Dia $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount em $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Pagamento de fatura — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Banco Principal';

  @override
  String get onboarding_defaultCardholder => 'MEMBRO EXPENSY';

  @override
  String get onboarding_defaultUser => 'Usuário';

  @override
  String get export_excelSheetName => 'Transações';

  @override
  String get export_headerDate => 'Data';

  @override
  String get export_headerDescription => 'Descrição';

  @override
  String get export_headerType => 'Tipo';

  @override
  String get export_headerAmount => 'Valor';

  @override
  String get export_headerCurrency => 'Moeda';

  @override
  String get export_headerAccount => 'Conta';

  @override
  String get export_headerCategory => 'Categoria';

  @override
  String get export_headerSubcategory => 'Subcategoria';

  @override
  String get export_headerNote => 'Nota';

  @override
  String get cat_food_exp => 'Alimentação';

  @override
  String get cat_transport => 'Transporte';

  @override
  String get cat_shopping => 'Compras';

  @override
  String get cat_bills => 'Contas e Serviços';

  @override
  String get cat_health => 'Saúde';

  @override
  String get cat_entertainment => 'Entretenimento';

  @override
  String get cat_education => 'Educação';

  @override
  String get cat_personal => 'Cuidados Pessoais';

  @override
  String get cat_salary => 'Salário';

  @override
  String get cat_freelance => 'Freelance';

  @override
  String get cat_investments => 'Investimentos';

  @override
  String get cat_gifts => 'Presentes';

  @override
  String get cat_other_inc => 'Outras Receitas';

  @override
  String get cat_other_exp => 'Outras Despesas';

  @override
  String get cat_sys_transfer => 'Transferência';

  @override
  String get cat_sys_investment => 'Investimento';

  @override
  String get sub_groceries => 'Supermercado';

  @override
  String get sub_restaurants => 'Restaurantes';

  @override
  String get sub_delivery => 'Entrega';

  @override
  String get sub_coffee_tea => 'Café e Chá';

  @override
  String get sub_fuel => 'Combustível';

  @override
  String get sub_public_transit => 'Transporte Público';

  @override
  String get sub_taxi_ride => 'Táxi e Corridas';

  @override
  String get sub_maintenance => 'Manutenção';

  @override
  String get sub_parking_tolls => 'Estacionamento e Pedágio';

  @override
  String get sub_clothing => 'Roupas';

  @override
  String get sub_electronics => 'Eletrônicos';

  @override
  String get sub_home_furniture => 'Casa e Móveis';

  @override
  String get sub_gifts => 'Presentes';

  @override
  String get sub_electricity => 'Energia';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Água';

  @override
  String get sub_phone => 'Telefone';

  @override
  String get sub_medicine => 'Medicamentos';

  @override
  String get sub_doctor => 'Médico';

  @override
  String get sub_movies => 'Filmes';

  @override
  String get sub_games => 'Jogos';

  @override
  String get sub_subscriptions => 'Assinaturas';

  @override
  String get notif_overBudgetTitle => '🚨 Orçamento excedido';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount acima do seu limite ($period)';
  }

  @override
  String get notif_goalReachedTitle => ' Meta atingida';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Você atingiu sua meta de $amount para $name!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Rendimento do certificado devido';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Próximo rendimento do certificado';

  @override
  String notif_certPayoutBody(String name) {
    return 'O rendimento de $name vence hoje.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'O rendimento de $name vence em 2 dias.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Fatura vence hoje';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Fatura vence em breve';

  @override
  String get notif_dailyReminderTitle => '📝 Lembrete diário';

  @override
  String get notif_dailyReminderBody =>
      'Não se esqueça de registrar os gastos de hoje.';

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
    return '$emoji Vence: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Parcela do empréstimo devida';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'A parcela de $name vence hoje.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Falha no backup automático';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy não pôde criar seu backup agendado: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Transferência de $amount pendente';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Receita de $amount prevista';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Pagamento de $amount pendente';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Sua fatura de $name vence hoje.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Sua fatura de $name vence em 2 dias.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount que você emprestou para $name vence hoje';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount que você pegou emprestado de $name vence hoje';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Transferência de $amount vence em 2 dias';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount esperado em 2 dias';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount vence em 2 dias';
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
  String get version_stateUnknown => 'Ainda não verificada';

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
  String get correction_title => 'Correção de saldo';

  @override
  String get correction_deposit => 'Depósito';

  @override
  String get correction_withdrawal => 'Saque';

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
  String get version_stateLatest => 'Versão mais recente';

  @override
  String get version_stateUpdate => 'Atualização disponível';

  @override
  String get version_stateOutdated => 'Desatualizada';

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
