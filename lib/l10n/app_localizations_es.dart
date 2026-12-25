// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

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
  String get settings_title => 'Ajustes';

  @override
  String get settings_appearance => 'Apariencia';

  @override
  String get settings_theme => 'Tema';

  @override
  String get settings_system => 'Sistema';

  @override
  String get settings_light => 'Luz';

  @override
  String get settings_dark => 'Oscuro';

  @override
  String get settings_amoledTitle => 'Negro puro (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'Fuerza fondos negros en modo oscuro';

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
  String get settings_systemDefault => 'Valor predeterminado del sistema';

  @override
  String get settings_dynamicColor => 'Color dinámico';

  @override
  String get settings_dynamicColorSubtitle =>
      'Usar colores de fondo de pantalla del sistema';

  @override
  String get settings_accentColor => 'Color de acento';

  @override
  String get settings_accentColorSubtitle =>
      'Elige un color de semilla para la aplicación';

  @override
  String get settings_appFont => 'Fuente de la aplicación';

  @override
  String get settings_currency => 'Divisa';

  @override
  String get settings_defaultCurrency => 'Moneda predeterminada';

  @override
  String get settings_preferences => 'Preferencias';

  @override
  String get settings_weekStartsOn => 'La semana comienza';

  @override
  String get settings_monday => 'Lunes';

  @override
  String get settings_sunday => 'Domingo';

  @override
  String get settings_hideBalance => 'Ocultar saldo';

  @override
  String get settings_hideBalanceSubtitle =>
      'Mostrar ••••• en lugar de cantidades';

  @override
  String get settings_language => 'Idioma';

  @override
  String get settings_profile => 'Perfil';

  @override
  String get settings_displayName => 'Nombre para mostrar';

  @override
  String get settings_notSet => 'No establecido';

  @override
  String get settings_about => 'Acerca de';

  @override
  String get settings_version => 'Versión';

  @override
  String get settings_privacy => 'Privacidad';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Todos los datos almacenados localmente: 100% sin conexión';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'Ver código fuente';

  @override
  String get settings_developer => 'Revelador';

  @override
  String get settings_developerSubtitle =>
      'Descubre más proyectos de Mina Android';

  @override
  String get settings_githubProfile => 'Perfil de GitHub';

  @override
  String get settings_developerWebsite => 'Sitio web del desarrollador';

  @override
  String get settings_close => 'Cerca';

  @override
  String get settings_yourName => 'Su nombre';

  @override
  String get settings_cancel => 'Cancelar';

  @override
  String get settings_save => 'Ahorrar';

  @override
  String recurring_expenses(Object count) {
    return 'Gastos ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Ingresos ($count)';
  }

  @override
  String get recurring_monthly => 'Mensual';

  @override
  String get recurring_weekly => 'Semanalmente';

  @override
  String get recurring_noRecurringExpenses => 'Sin gastos recurrentes';

  @override
  String get recurring_noRecurringIncome => 'Sin ingresos recurrentes';

  @override
  String get recurring_addExpense => 'Agregar gastos';

  @override
  String get recurring_addIncome => 'Agregar ingresos';

  @override
  String get recurring_tapPlusToAddOne => 'Toca + para agregar uno';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'Desde$date· En curso';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/${total}pagado';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Total:$amount';
  }

  @override
  String get recurring_overdue => '¡Atrasado!';

  @override
  String get recurring_dueToday => 'Vencimiento hoy';

  @override
  String recurring_dueInDays(Object days) {
    return 'Vencimiento en${days}d';
  }

  @override
  String get recurring_edit => 'Editar';

  @override
  String get recurring_skipBtn => 'Saltar';

  @override
  String recurring_nextDate(Object date) {
    return 'Siguiente:$date';
  }

  @override
  String get recurring_pay => 'Pagar';

  @override
  String get recurring_del => 'Elim.';

  @override
  String recurring_historyCount(Object count) {
    return 'Historial ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Historial de pagos';

  @override
  String get recurring_notificationPermissionDenied =>
      'Permiso de notificación denegado. Habilítelo en Configuración → Aplicaciones → Expensy → Notificaciones.';

  @override
  String get recurring_remindMeAt => 'Recuérdamelo a';

  @override
  String get recurring_editRecurring => 'Editar recurrente';

  @override
  String get recurring_addRecurring => 'Agregar un pago recurrente';

  @override
  String get recurring_name => 'Nombre';

  @override
  String get recurring_amountPerPayment => 'Monto por pago';

  @override
  String recurring_firstDate(Object date) {
    return 'Primero:$date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Último:$date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'Sin último pago (en curso)';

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
  String get accounts_refreshExchangeRates => 'Actualizar tipos de cambio';

  @override
  String get accounts_noAccounts => 'Sin cuentas';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Toca + para agregar tu primera cuenta';

  @override
  String get accounts_fetchingExchangeRates => 'Obteniendo tipos de cambio...';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Tipos de cambio no disponibles (fuera de línea). Saldos mostrados en moneda nativa.';

  @override
  String get accounts_unknown => 'Desconocido';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Tarifas actualizadas$timeStr· Toque ↺ para actualizar';
  }

  @override
  String get accounts_goldCaps => 'ORO';

  @override
  String get accounts_balance => 'Saldo';

  @override
  String get accounts_income => 'Ingreso';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Gastos';

  @override
  String get accounts_txs => 'txs';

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
  String get accounts_perGram => 'Por gramo';

  @override
  String get accounts_bank => 'Banco';

  @override
  String get accounts_cash => 'Dinero';

  @override
  String get accounts_savings => 'Ahorros';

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
  String get accounts_creditCard => 'Tarjeta de crédito';

  @override
  String get accounts_eWallet => 'Monedero electrónico';

  @override
  String get accounts_gold => 'Oro';

  @override
  String get accounts_editAccount => 'Editar cuenta';

  @override
  String get accounts_addAccount => 'Agregar nueva cuenta';

  @override
  String get accounts_accountName => 'Nombre de cuenta';

  @override
  String get accounts_weightInGrams => 'Peso en gramos';

  @override
  String get accounts_initialBalance => 'Saldo inicial';

  @override
  String get accounts_wontCountTowardYourHome =>
      'No contará para el total de tu pantalla de inicio';

  @override
  String get accounts_saveChanges => 'Guardar cambios';

  @override
  String get accounts_addAccountBtn => 'Agregar cuenta';

  @override
  String get accounts_fetchingGoldPrice => 'Obteniendo el precio del oro...';

  @override
  String get accounts_goldPriceUnavailable =>
      'Precio del oro no disponible: comprueba tu conexión';

  @override
  String lended_person_owesYou(Object name) {
    return '${name}te debe';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Le debes$name';
  }

  @override
  String get lended_person_allSettledUp => 'Todo arreglado';

  @override
  String get lended_person_noRecordsYet => 'Aún no hay registros';

  @override
  String get lended_person_tapPlusToLog =>
      'Toca + para registrar dinero prestado o prestado';

  @override
  String get lended_person_name => 'Nombre';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Notas (opcional)';

  @override
  String get lended_person_lent => 'Cuaresma';

  @override
  String get lended_person_borrowed => 'Prestado';

  @override
  String get lended_person_overdue => '¡Atrasado!';

  @override
  String lended_person_due(Object date) {
    return 'Vencimiento$date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Recordatorio en$time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Permiso de notificación denegado. Habilítelo en Configuración → Aplicaciones → Expensy → Notificaciones.';

  @override
  String get lended_person_remindMeAtPrompt => 'Recuérdamelo a';

  @override
  String get lended_person_editRecord => 'Editar registro';

  @override
  String get lended_person_addRecord => 'Agregar registro';

  @override
  String get lended_person_amount => 'Cantidad';

  @override
  String lended_person_dueColon(Object date) {
    return 'Vencimiento:$date';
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
  String get lended_person_noDueDate => 'Sin fecha de vencimiento';

  @override
  String get lended_person_setDueFirst =>
      'Primero establezca una fecha de vencimiento';

  @override
  String get lended_person_notifiedOnDue =>
      'Se le notificará la fecha de vencimiento';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Recibir una notificación cuando esto venza';

  @override
  String get lended_person_thatTimePassed =>
      'Esa hora de hoy ya pasó; en su lugar, se te notificará en breve.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'La notificación se activa en${date}a las$time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Guardar cambios';

  @override
  String get lended_person_addRecordBtn => 'Agregar registro';

  @override
  String get transactions_searchTransactions => 'Buscar transacciones...';

  @override
  String get transactions_all => 'Todo';

  @override
  String get transactions_income => 'Ingreso';

  @override
  String get transactions_expenses => 'Gastos';

  @override
  String get transactions_lent => 'Cuaresma';

  @override
  String get transactions_borrowed => 'Prestado';

  @override
  String get transactions_noTransactions => 'Sin transacciones';

  @override
  String get transactions_tapPlusToAddOne => 'Toca + para agregar uno';

  @override
  String get transactions_today => 'Hoy';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Ayer';

  @override
  String transactions_lentTo(Object name) {
    return 'Prestado a$name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Tomado prestado de$name';
  }

  @override
  String get transactions_unknown => 'Desconocido';

  @override
  String transactions_due(Object date) {
    return 'Vencimiento$date';
  }

  @override
  String get transactions_unsettled => 'Inestable';

  @override
  String get onboarding_restoreFailed =>
      'Error de restauración: el archivo puede estar dañado o no ser una copia de seguridad de Expensy.';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_getStarted => 'Empezar';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Su rastreador de finanzas personal, 100% fuera de línea.\n¿Ya tienes una copia de seguridad de otro dispositivo o una instalación anterior?';
  }

  @override
  String get onboarding_restoring => 'Restaurando...';

  @override
  String get onboarding_chooseBackupFile =>
      'Elija el archivo de copia de seguridad';

  @override
  String get onboarding_letsGetYouSetUp => 'Vamos a configurarlo';

  @override
  String get onboarding_yourName => 'Su nombre';

  @override
  String get onboarding_accountName => 'Nombre de cuenta';

  @override
  String get onboarding_bank => 'Banco';

  @override
  String get onboarding_cash => 'Dinero';

  @override
  String get onboarding_savings => 'Ahorros';

  @override
  String get onboarding_credit => 'Crédito';

  @override
  String get onboarding_wallet => 'Billetera';

  @override
  String get onboarding_startingBalance => 'Saldo inicial';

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
      'Esto reemplazará TODOS sus datos actuales con la copia de seguridad.\nEsto no se puede deshacer.';

  @override
  String get backup_whatsIncluded => '¿Qué está incluido?';

  @override
  String get backup_backupDescription =>
      'Cada copia de seguridad incluye todos sus datos: cuentas, transacciones, pagos recurrentes y su historial de pagos/saltos, presupuestos, elementos de la lista de deseos, personas y registros prestados y prestados, activos, categorías y configuraciones de aplicaciones.';

  @override
  String get backup_saving => 'Ahorro...';

  @override
  String get backup_saveBackup => 'Guardar copia de seguridad';

  @override
  String get backup_restoring => 'Restaurando...';

  @override
  String get backup_restoreBackupBtn => 'Restaurar copia de seguridad';

  @override
  String get backup_restoreWarningText =>
      'Compatible con copias de seguridad desde cualquier versión de la aplicación. Los campos que faltan se completan con valores predeterminados seguros.';

  @override
  String get backup_included => 'incluido';

  @override
  String get backup_accounts => 'Cuentas';

  @override
  String get backup_transactions => 'Actas';

  @override
  String get backup_recurringPayments => 'Pagos recurrentes';

  @override
  String get backup_recurringHistory => 'Historia recurrente';

  @override
  String get backup_budgets => 'Presupuestos';

  @override
  String get backup_wishlist => 'Lista de deseos';

  @override
  String get backup_lentPeople => 'Cuaresma/Préstamo — Personas';

  @override
  String get backup_lentRecords => 'Prestado/prestado - Registros';

  @override
  String get backup_assets => 'Activos';

  @override
  String get backup_categories => 'Categorías';

  @override
  String get backup_settings => 'Ajustes';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Copia de seguridad guardada exitosamente:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Error de copia de seguridad:$error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return '(actualizado desde v$originalVersion→ v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return '¡Datos restaurados exitosamente!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Error de restauración:$error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Error de restauración: el archivo puede estar dañado o no ser una copia de seguridad de Expensy.';

  @override
  String get budget_noBudgetsYet => 'Aún no hay presupuestos';

  @override
  String get budget_tapToAddBudget =>
      'Toque + para establecer un límite de gasto por categoría';

  @override
  String get budget_budgeted => 'Presupuestado';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Restante por gastar';

  @override
  String get budget_spent => 'Gastado';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'por encima del límite';

  @override
  String get budget_unknown => 'Desconocido';

  @override
  String get budget_weeklyLabel => 'Semanalmente';

  @override
  String get budget_monthlyLabel => 'Mensual';

  @override
  String budget_overAmount(Object amount) {
    return '${amount}terminado';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '${amount}izquierda';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent utilizado';
  }

  @override
  String get budget_editBudget => 'Editar presupuesto';

  @override
  String get budget_setBudget => 'Agregar nuevo presupuesto';

  @override
  String get budget_budgetAmount => 'Monto del presupuesto';

  @override
  String budget_previewFor(Object catName) {
    return 'Vista previa de \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Gastado:$amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'de$amount';
  }

  @override
  String get budget_saveChanges => 'Guardar cambios';

  @override
  String get budget_budget => 'Presupuesto';

  @override
  String get budget_rollover => 'Transferencia (Sobres)';

  @override
  String get budget_rolloverDesc =>
      'Transferir excedentes no utilizados o déficits al siguiente período';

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
    return 'Total disponible: $amount';
  }

  @override
  String get budget_lastWeek => 'Semana pasada';

  @override
  String get pacing_dailyBudget => 'Gasto seguro';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Gasto seguro: $amount/día ($days días restantes)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Ritmo acelerado — limita a $amount/día';
  }

  @override
  String get pacing_overPaced =>
      'Alerta de ritmo — reduce gastos para no exceder';

  @override
  String get pacing_budgetExhausted =>
      'Presupuesto agotado — sin margen diario';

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
  String get pacing_onTrack => 'En buen ritmo';

  @override
  String get pacing_fast => 'Ritmo rápido';

  @override
  String get pacing_alert => 'Alerta de ritmo';

  @override
  String pacing_daysLeft(Object days) {
    return '$days días restantes';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Toca para fijar límites de presupuesto →';

  @override
  String get pacing_dailyAvgPace => 'Ritmo diario';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / día';
  }

  @override
  String get calendar_title => 'Calendario financiero';

  @override
  String get calendar_subtitle => 'Mapa de calor de gastos y vencimientos';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count días sin gastos';
  }

  @override
  String get calendar_zeroSpendDayTitle => '¡Día de cero gastos!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Excelente disciplina financiera sin gastos hoy.';

  @override
  String get calendar_billsDue => 'Facturas y suscripciones pendientes';

  @override
  String get calendar_loansDue => 'Cuotas de préstamos pendientes';

  @override
  String get calendar_forwardBills => 'Facturas y suscripciones';

  @override
  String get calendar_forwardLoans => 'Cuotas de préstamos';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Reembolsos esperados';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transacciones ($count)';
  }

  @override
  String get calendar_noActivity =>
      'Sin transacciones ni compromisos en esta fecha';

  @override
  String get calendar_today => 'Hoy';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Promedio diario: $amount';
  }

  @override
  String get wrapped_title => 'Resumen Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return '¡Tu resumen de $month está listo!';
  }

  @override
  String get wrapped_bannerSub =>
      'Toca para ver tu historia financiera mensual';

  @override
  String get wrapped_theBigPicture => 'El panorama general';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Así se movió tu dinero en $month';
  }

  @override
  String get wrapped_totalInflow => 'Ingresos totales';

  @override
  String get wrapped_totalOutflow => 'Gastos totales';

  @override
  String get wrapped_netSavings => 'Ahorro neto';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Tasa de ahorro: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => '¿A dónde se fue?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Tu categoría con más gastos fue $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent de tus gastos totales';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Mayor gasto';

  @override
  String get wrapped_biggestSplurgeSub => 'Tu mayor gasto individual del mes';

  @override
  String get wrapped_noSplurge => '¡Sin lujos! No tuviste gastos este mes.';

  @override
  String get wrapped_heroHabitTitle => 'Hábito heroico';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count días sin gastos';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Lograste $count días con cero gastos. ¡Excelente disciplina financiera!';
  }

  @override
  String get wrapped_receiptTitle => 'Estado mensual';

  @override
  String get wrapped_obscureToggle => 'Ocultar montos para compartir';

  @override
  String get wrapped_showToggle => 'Mostrar montos';

  @override
  String get wrapped_replay => 'Repetir historia';

  @override
  String get insights_other => 'Otro';

  @override
  String get insights_noDataYet => 'Aún no hay datos';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Agregue algunas transacciones para ver información valiosa';

  @override
  String get insights_thisMonthVsLastMonth => 'Este mes versus el mes pasado';

  @override
  String get insights_dailyAverage => 'Promedio diario';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'por día · basado en${days}días este mes';
  }

  @override
  String get insights_incomeVsExpenses => 'Ingresos vs Gastos';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Ingresos$amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Gastos$amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent ahorrado este mes';
  }

  @override
  String get insights_topSpendingCategories =>
      'Principales categorías de gasto';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent del total';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'Mayor gasto este mes';

  @override
  String get insights_categoryTrends =>
      'Tendencias de categorías (frente al mes pasado)';

  @override
  String get insights_12MonthTrend => 'Tendencia de 12 meses';

  @override
  String get insights_incomeLabel => 'Ingreso';

  @override
  String get insights_expensesLabel => 'Gastos';

  @override
  String get categories_expenseLabel => 'Gastos';

  @override
  String get categories_incomeLabel => 'Ingreso';

  @override
  String get categories_editCategory => 'Editar categoría';

  @override
  String get categories_addCategory => 'Agregar categoría';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Nombre de categoría';

  @override
  String get categories_saveChanges => 'Guardar cambios';

  @override
  String get statistics_other => 'Otro';

  @override
  String get statistics_allAccounts => 'Todas las cuentas';

  @override
  String get statistics_income => 'Ingreso';

  @override
  String get statistics_expenses => 'Gastos';

  @override
  String get statistics_expense => 'Gastos';

  @override
  String get statistics_net => 'Neto';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'Resumen de 6 meses ·$accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Resumen de 6 meses';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent del presupuesto';
  }

  @override
  String get add_transaction_editTransaction => 'Editar transacción';

  @override
  String get add_transaction_addTransaction => 'Ingresar transacción';

  @override
  String get add_transaction_amount => 'Cantidad';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈${amount}se deducirá de$accountName';
  }

  @override
  String get add_transaction_accountFallback => 'cuenta';

  @override
  String get add_transaction_descriptionOptional => 'Descripción (opcional)';

  @override
  String get add_transaction_noteOptional => 'Nota (opcional)';

  @override
  String get add_transaction_saveChanges => 'Guardar cambios';

  @override
  String get more_statistics => 'Estadística';

  @override
  String get more_statisticsSub => 'Gráficos y resumen mensual';

  @override
  String get more_insights => 'Perspectivas';

  @override
  String get more_insightsSub =>
      'Tendencias, promedios y análisis de categorías';

  @override
  String get more_currencyConverter => 'Convertidor de moneda';

  @override
  String get more_currencyConverterSub => 'Convierta entre monedas al instante';

  @override
  String get more_wishlist => 'Lista de deseos';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Dinero prestado';

  @override
  String more_lentMoneySub(Object count) {
    return '${count}pendiente';
  }

  @override
  String get more_assets => 'Activos';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '1 activo',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Categorías';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Transacciones de exportación';

  @override
  String get more_exportTransactionsSub => 'Guardar como Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Copia de seguridad y restauración';

  @override
  String get more_backupRestoreSub => 'Guarda o carga tus datos';

  @override
  String get more_settings => 'Ajustes';

  @override
  String get more_settingsSub => 'Tema, moneda y preferencias';

  @override
  String get more_sectionTools => 'Herramientas financieras';

  @override
  String get more_sectionAnalytics => 'Análisis y estadísticas';

  @override
  String get more_sectionPreferences => 'Preferencias y datos';

  @override
  String home_greeting(Object name) {
    return 'Hola,$name👋';
  }

  @override
  String get home_there => 'allá';

  @override
  String get home_income => 'Ingreso';

  @override
  String get home_expenses => 'Gastos';

  @override
  String get home_net => 'Neto';

  @override
  String get wishlist_noItems => 'No hay artículos en la lista de deseos';

  @override
  String get wishlist_noItemsSub =>
      'Toca + para agregar elementos para los que estás guardando';

  @override
  String get wishlist_editItem => 'Editar artículo';

  @override
  String get wishlist_addWishlistItem =>
      'Agregar artículo a la lista de deseos';

  @override
  String get wishlist_itemName => 'Nombre del artículo';

  @override
  String get wishlist_targetPrice => 'Precio objetivo';

  @override
  String get wishlist_priorityLow => 'Bajo';

  @override
  String get wishlist_priorityMedium => 'Medio';

  @override
  String get wishlist_priorityHigh => 'Alto';

  @override
  String get wishlist_notesOptional => 'Notas (opcional)';

  @override
  String get wishlist_saveChanges => 'Guardar cambios';

  @override
  String get wishlist_addItem => 'Agregar artículo';

  @override
  String get wishlist_fundThisItem => 'Financiar artículo';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent financiado ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => '¡Meta alcanzada — listo para comprar!';

  @override
  String get wishlist_buyNow => 'Comprar ahora';

  @override
  String get wishlist_purchaseTitle => 'Comprar artículo de la lista';

  @override
  String get wishlist_purchasePrompt =>
      '¿Desea registrar una transacción de gasto y deducir el importe de una cuenta?';

  @override
  String get wishlist_recordAndDeduct => 'Registrar y deducir';

  @override
  String get wishlist_markPurchasedOnly => 'Solo marcar como comprado';

  @override
  String wishlist_itemPurchased(String name) {
    return '¡\"$name\" marcado como comprado!';
  }

  @override
  String get wishlist_viewGoal => 'Ver meta de ahorro';

  @override
  String savings_linkedWishlist(String item) {
    return 'Vinculado a lista de deseos: $item';
  }

  @override
  String get lended_theyOweMe => 'Me deben';

  @override
  String get lended_iOweThem => 'les debo';

  @override
  String get lended_net => 'Neto';

  @override
  String get lended_noOneYet => 'nadie todavía';

  @override
  String get lended_noOneYetSub =>
      'Toca + para agregar a una persona a la que le prestas o a la que le prestas dinero';

  @override
  String get lended_owesYou => 'te debe';

  @override
  String get lended_youOwe => 'tu debes';

  @override
  String get lended_settledUp => 'resuelto';

  @override
  String get lended_noActiveRecords => 'No hay registros activos';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros activos',
      one: '1 registro activo',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Editar persona';

  @override
  String get lended_addPerson => 'Agregar persona';

  @override
  String get lended_name => 'Nombre';

  @override
  String get lended_notesOptional => 'Notas (opcional)';

  @override
  String get lended_saveChanges => 'Guardar cambios';

  @override
  String get assets_totalAssets => 'Activos totales';

  @override
  String get assets_items => 'Elementos';

  @override
  String get assets_noAssetsYet => 'Aún no hay activos';

  @override
  String get assets_noAssetsYetSub =>
      'Toca + para agregar un producto o activo';

  @override
  String get assets_editAsset => 'Editar activo';

  @override
  String get assets_addAsset => 'Agregar activo';

  @override
  String get assets_productAssetName => 'Nombre del producto/activo';

  @override
  String get assets_value => 'Valor';

  @override
  String get assets_notesOptional => 'Notas (opcional)';

  @override
  String get assets_saveChanges => 'Guardar cambios';

  @override
  String get currency_converter_loadingRates => 'Cargando tipos de cambio…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Tipos de cambio no disponibles. Conéctese a Internet y sincronice.';

  @override
  String get currency_converter_rateAgeJustNow => 'En este momento';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return 'Hace${minutes}m';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return 'Hace${hours}h';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'Hace${days}d';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Conversiones comunes de$fromCurrency';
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
      'Tipos de cambio no cargados: el monto se transferirá tal como está';

  @override
  String get transfer_amount => 'Cantidad';

  @override
  String get transfer_noteOptional => 'Nota (opcional)';

  @override
  String get export_from => 'De';

  @override
  String get export_to => 'A';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones en el rango',
      one: '1 transacción en el rango',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Guardado:$path';
  }

  @override
  String get export_complete => 'Exportación completa';

  @override
  String get export_exporting => 'Exportador...';

  @override
  String get export_exportAsExcel => 'Exportar como Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return '¿Eliminar \"$name\"? Esto no se puede deshacer.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Buscar por código o nombre...';

  @override
  String get accounts_accounts => 'Cuentas';

  @override
  String get accounts_totalBalance => 'Saldo total';

  @override
  String get accounts_excluded => 'excluido';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'El precio del oro aún no se ha cargado. Espere un momento y vuelva a intentarlo.';

  @override
  String get accounts_accountType => 'Tipo de cuenta';

  @override
  String get accounts_currency => 'Divisa';

  @override
  String get accounts_goldPurityKarat => 'Pureza del oro (quilates)';

  @override
  String get accounts_weight => 'Peso';

  @override
  String get accounts_excludeFromTotalBala => 'Excluir del saldo total';

  @override
  String get accounts_dontLinkToCard => 'No vincular a tarjeta';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Administrar el saldo manualmente y evitar que las tarjetas se vinculen';

  @override
  String get accounts_color => 'Color';

  @override
  String get accounts_liveGoldValue => 'Valor del oro vivo';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Ingrese el peso arriba para ver el valor';

  @override
  String get add_transaction_expense => 'Gastos';

  @override
  String get add_transaction_income => 'Ingreso';

  @override
  String get add_transaction_account => 'Cuenta';

  @override
  String get add_transaction_category => 'Categoría';

  @override
  String get assets_assets => 'Activos';

  @override
  String get backup_restoreBackup => '¿Restaurar copia de seguridad?';

  @override
  String get backup_cancel => 'Cancelar';

  @override
  String get backup_replaceData => 'Reemplazar datos';

  @override
  String get backup_backupRestore => 'Copia de seguridad y restauración';

  @override
  String get backup_everythingAlways => 'todo, siempre';

  @override
  String get backup_createBackup => 'Crear copia de seguridad';

  @override
  String get backup_saveAsJson => 'Guardar como JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exporta TODOS los datos de la aplicación a un archivo portátil';

  @override
  String get backup_restoreBackup_ => 'Restaurar copia de seguridad';

  @override
  String get backup_loadFromJson => 'Cargar desde JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Elige un archivo de respaldo y lo restaura';

  @override
  String get backup_thisOverwritesAllCur =>
      'Esto sobrescribe TODOS los datos actuales.';

  @override
  String get budget_budgets => 'Presupuestos';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Por encima del presupuesto';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Esta categoría ya tiene presupuesto. Tócalo para editar.';

  @override
  String get budget_period => 'Período';

  @override
  String get budget_monthly => 'Mensual';

  @override
  String get budget_weekly => 'Semanalmente';

  @override
  String get budget_category => 'Categoría';

  @override
  String get categories_categories => 'Categorías';

  @override
  String get categories_expense => 'Gastos';

  @override
  String get categories_income => 'Ingreso';

  @override
  String get categories_color => 'Color';

  @override
  String get categories_icon => 'Icono';

  @override
  String get categories_autoBasedOnName => 'Auto (basado en el nombre)';

  @override
  String get categories_expenseCategories => 'Categorías de gastos';

  @override
  String get categories_incomeCategories => 'Categorías de ingresos';

  @override
  String get currency_converter_currencyConverter => 'Convertidor de moneda';

  @override
  String get currency_converter_amount => 'Cantidad';

  @override
  String get currency_converter_convertedTo => 'Convertido a';

  @override
  String get export_exportTransactions => 'Transacciones de exportación';

  @override
  String get export_dateRange => 'Rango de fechas';

  @override
  String get export_formatExcelXlsx => 'Formato: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Exportar como informe PDF';

  @override
  String get export_formatPdf => 'Formato: Informe financiero PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Generando PDF...';

  @override
  String get export_pdfTitle => 'Informe Financiero';

  @override
  String get export_pdfSummary => 'Resumen Ejecutivo';

  @override
  String get export_pdfInflow => 'Ingresos totales';

  @override
  String get export_pdfOutflow => 'Gastos totales';

  @override
  String get export_pdfNet => 'Ahorro neto';

  @override
  String get export_pdfSavingsRate => 'Tasa de ahorro';

  @override
  String get export_pdfCategoryBreakdown => 'Desglose por categorías';

  @override
  String get export_pdfTransactions => 'Transacciones detalladas';

  @override
  String get export_pdfNetWorthBreakdown => 'Activos y Pasivos';

  @override
  String get export_pdfShare => 'Compartir informe';

  @override
  String get export_pdfPrint => 'Imprimir / Vista previa';

  @override
  String get export_pdfGeneratedBy =>
      'Generado por Expensy • Privado y sin conexión';

  @override
  String get home_totalBalance => 'Saldo total';

  @override
  String get home_accounts => 'Cuentas';

  @override
  String get home_recentTransactions => 'Transacciones recientes';

  @override
  String get home_noTransactionsYet => 'Aún no hay transacciones';

  @override
  String get home_add => 'Agregar';

  @override
  String get home_goodMorning => 'Buenos días';

  @override
  String get home_goodAfternoon => 'Buenas tardes';

  @override
  String get home_goodEvening => 'Buenas noches';

  @override
  String get home_transferAction => 'Transferir';

  @override
  String get home_converterAction => 'Conversor';

  @override
  String get home_insightsAction => 'Estadísticas';

  @override
  String get home_calendarAction => 'Calendario';

  @override
  String get home_forecastAction => 'Pronóstico';

  @override
  String get home_manage => 'Gestionar';

  @override
  String get home_seeAll => 'Ver todo';

  @override
  String get home_addAccount => 'Añadir cuenta';

  @override
  String get home_cards => 'Tarjetas';

  @override
  String get home_addCard => 'Añadir tarjeta';

  @override
  String get home_monthlyOverview => 'Resumen mensual';

  @override
  String get home_savingsRate => 'Tasa de ahorro';

  @override
  String get insights_insights => 'Perspectivas';

  @override
  String get lended_person_deletePerson => 'Eliminar persona';

  @override
  String get lended_person_editPerson => 'Editar persona';

  @override
  String get lended_person_color => 'Color';

  @override
  String get lended_person_saveChanges => 'Guardar cambios';

  @override
  String get lended_person_settled => 'ESTABLECIDO';

  @override
  String get lended_person_settle => 'Asentarse';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Primero establezca una fecha de vencimiento para habilitar los recordatorios.';

  @override
  String get lended_person_iLent => 'yo presté';

  @override
  String get lended_person_iBorrowed => 'tomé prestado';

  @override
  String get lended_person_accountOptional => 'Cuenta (opcional)';

  @override
  String get lended_person_dueDateReminder =>
      'Recordatorio de fecha de vencimiento';

  @override
  String get lended_person_remindMeAt => 'Recuérdamelo a';

  @override
  String get lended_person_active => 'Activo';

  @override
  String get lended_person_settled_ => 'Establecido';

  @override
  String get lended_lentMoney => 'Dinero prestado';

  @override
  String get lended_overdue => 'ATRASADO';

  @override
  String get lended_color => 'Color';

  @override
  String get more_more => 'Más';

  @override
  String get onboarding_back => 'Atrás';

  @override
  String get onboarding_welcomeToExpensy => '¡Bienvenido a Caro!';

  @override
  String get onboarding_restoreABackup => 'Restaurar una copia de seguridad';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Cargue un archivo JSON Expensy previamente guardado';

  @override
  String get onboarding_or => 'o';

  @override
  String get onboarding_startFresh => 'Empezar de nuevo';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Primero, ¿cómo deberíamos llamarte?';

  @override
  String get onboarding_defaultCurrency => 'Moneda predeterminada';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Esto se usará en toda la aplicación.\\nPuedes cambiarlo más tarde en Configuración.';

  @override
  String get onboarding_searchAllCurrencies => 'Buscar todas las monedas';

  @override
  String get onboarding_yourFirstAccount => 'Tu primera cuenta';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Configure su cuenta principal para comenzar a rastrear.';

  @override
  String get onboarding_accountType => 'Tipo de cuenta';

  @override
  String get onboarding_currency => 'Divisa';

  @override
  String get onboarding_color => 'Color';

  @override
  String get recurring_recurring => 'Periódico';

  @override
  String get recurring_income => 'INGRESO';

  @override
  String recurring_2D(String days) {
    return '-2d';
  }

  @override
  String get recurring_skipNextPayment => '¿Omitir el siguiente pago?';

  @override
  String get recurring_cancel => 'Cancelar';

  @override
  String get recurring_skip => 'Saltar';

  @override
  String get recurring_noHistoryYet => 'Aún no hay historial';

  @override
  String get recurring_expense => 'Gastos';

  @override
  String get recurring_income_ => 'Ingreso';

  @override
  String get recurring_every => 'Cada';

  @override
  String get recurring_days => 'Días';

  @override
  String get recurring_weeks => 'Semanas';

  @override
  String get recurring_months => 'Meses';

  @override
  String get recurring_years => 'Años';

  @override
  String get recurring_payments => 'Pagos';

  @override
  String get recurring_totalCost => 'Costo total';

  @override
  String get recurring_account => 'Cuenta';

  @override
  String get recurring_category => 'Categoría';

  @override
  String get recurring_paymentReminder => 'Recordatorio de pago';

  @override
  String get recurring_notificationWillFire =>
      'La notificación se activará en la próxima fecha de vencimiento a esta hora.';

  @override
  String get recurring_remind2DaysBefore => 'Recordar 2 días antes';

  @override
  String get statistics_statistics => 'Estadística';

  @override
  String get statistics_expensesByCategory => 'Gastos por categoría';

  @override
  String get transactions_transactions => 'Actas';

  @override
  String get transactions_settled => 'Establecido';

  @override
  String get transfer_transfer => 'Transferir';

  @override
  String get transfer_from => 'DE';

  @override
  String get transfer_to => 'A';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Ingrese una cantidad para ver la conversión';

  @override
  String get wishlist_wishlist => 'Lista de deseos';

  @override
  String get wishlist_priority => 'Prioridad';

  @override
  String get shared_widgets_delete => '¿Borrar?';

  @override
  String get shared_widgets_cancel => 'Cancelar';

  @override
  String get shared_widgets_delete_ => 'Borrar';

  @override
  String get shared_widgets_none => 'Ninguno';

  @override
  String get shared_widgets_selectCurrency => 'Seleccionar moneda';

  @override
  String get main_home => 'Hogar';

  @override
  String get main_transactions => 'Actas';

  @override
  String get main_recurring => 'Periódico';

  @override
  String get main_accounts => 'Cuentas';

  @override
  String get main_budgets => 'Presupuestos';

  @override
  String get main_more => 'Más';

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
  String get onboarding_chooseLanguage => 'Elija idioma';

  @override
  String get error_required => 'Este campo es obligatorio';

  @override
  String recurring_subscriptions(Object count) {
    return 'Suscripciones ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Cuotas ($count)';
  }

  @override
  String get recurring_recurringType => 'Tipo recurrente';

  @override
  String get recurring_subscription => 'Suscripción';

  @override
  String get recurring_installment => 'Entrega';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Las cuotas deben tener una fecha de pago final.';

  @override
  String get backup_importFromOtherApps => 'Importar desde otras aplicaciones';

  @override
  String get backup_importDescription =>
      'Importar datos de aplicaciones compatibles';

  @override
  String get backup_importFromGreenStash => 'Importar desde GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Copia de seguridad automática';

  @override
  String get backup_dailyAutoBackup => 'Copia de seguridad automática diaria';

  @override
  String backup_runsDailyAt(String time) {
    return 'Diario a las $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Última copia: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Guardando en: $path';
  }

  @override
  String get backup_changeTime => 'Cambiar hora';

  @override
  String get backup_changeFolder => 'Cambiar carpeta';

  @override
  String get budget_budgetsAndGoals => 'Presupuestos y objetivos';

  @override
  String get onboarding_restoreGreenStash =>
      'Restaurar desde GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Objetivo no encontrado';

  @override
  String get savings_savedSoFar => 'Guardado hasta ahora';

  @override
  String get savings_target => 'Objetivo';

  @override
  String savings_targetDate(String date) {
    return 'Fecha objetivo: $date';
  }

  @override
  String get savings_contribute => 'Contribuir';

  @override
  String get savings_withdraw => 'Retirar';

  @override
  String get savings_noAccounts =>
      'No hay cuentas disponibles. Primero agregue una cuenta.';

  @override
  String get settings_budgetAlerts => 'Alertas de presupuesto';

  @override
  String get settings_budgetAlertsSub =>
      'Notificar cuando se alcanza un presupuesto u objetivo';

  @override
  String get settings_dailyReminder => 'Recordatorio diario';

  @override
  String get settings_dailyReminderSub =>
      'Recuerde registrar transacciones diariamente';

  @override
  String get settings_reminderTime => 'Hora del recordatorio';

  @override
  String get settings_hapticFeedback => 'Retroalimentación háptica';

  @override
  String get settings_hapticFeedbackSub => 'Vibrar en las interacciones';

  @override
  String get savings_saveGoal => 'Guardar objetivo';

  @override
  String get more_loans => 'Préstamos';

  @override
  String more_loansSub(num count) {
    return 'Préstamos activos';
  }

  @override
  String get loans_title => 'Préstamos';

  @override
  String get loans_addLoan => 'Añadir préstamo';

  @override
  String get loans_editLoan => 'Editar préstamo';

  @override
  String get loans_loanName => 'Nombre del préstamo';

  @override
  String get loans_amount => 'Monto';

  @override
  String get loans_startDate => 'Fecha de inicio';

  @override
  String get loans_endDate => 'Fecha de finalización';

  @override
  String get loans_interestRateOptional => 'Tasa de interés (Opcional)';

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
  String get loans_account => 'Cuenta vinculada';

  @override
  String get loans_monthlyPayment => 'Pago mensual';

  @override
  String get loans_totalPayable => 'Total a pagar';

  @override
  String get loans_remaining => 'Restante';

  @override
  String get loans_paid => 'Pagado';

  @override
  String get loans_logPayment => 'Registrar pago';

  @override
  String get loans_paymentReminder => 'Recordatorio de pago';

  @override
  String get loans_reminderDay => 'Día de recordatorio';

  @override
  String get loans_notes => 'Notas';

  @override
  String get loans_saveLoan => 'Guardar préstamo';

  @override
  String get loans_deleteLoan => 'Eliminar préstamo';

  @override
  String get loans_settled => 'Saldado';

  @override
  String loans_durationMonths(num count) {
    return 'Meses';
  }

  @override
  String get loans_paymentHistory => 'Historial de pagos';

  @override
  String get loans_noPayments => 'Aún no hay pagos registrados';

  @override
  String get loans_outstandingDebt => 'Deuda pendiente';

  @override
  String get loans_monthlyObligation => 'Obligación mensual';

  @override
  String get insights_loans => 'Préstamos';

  @override
  String get backup_loans => 'Préstamos';

  @override
  String get backup_loanPayments => 'Pagos de préstamos';

  @override
  String get more_yearlyAnalysis => 'Análisis anual';

  @override
  String get more_yearlyAnalysisSub => 'Pronóstico de flujo de caja mes a mes';

  @override
  String get yearly_title => 'Análisis anual';

  @override
  String get yearly_recurringExp => 'Gastos recurrentes';

  @override
  String get yearly_recurringInc => 'Ingresos recurrentes';

  @override
  String get yearly_loans => 'Pagos de préstamos';

  @override
  String get yearly_borrowed => 'Deuda prestada';

  @override
  String get yearly_lentDue => 'Préstamos a cobrar';

  @override
  String get yearly_inflow => 'Entradas';

  @override
  String get yearly_outflow => 'Salidas';

  @override
  String get yearly_netFlow => 'Flujo neto';

  @override
  String get yearly_totalInflow => 'Entrada total';

  @override
  String get yearly_totalOutflow => 'Salida total';

  @override
  String get yearly_netCashFlow => 'Flujo de caja neto';

  @override
  String get yearly_noData => 'Sin actividad proyectada';

  @override
  String get yearly_noDataSub =>
      'Añada pagos recurrentes o préstamos para ver un pronóstico';

  @override
  String get budget_addBudget => 'Añadir presupuesto';

  @override
  String get budget_addGoal => 'Añadir meta de ahorro';

  @override
  String get add_transaction_possibleDuplicate => 'Posible duplicado';

  @override
  String get add_transaction_goBack => 'Volver';

  @override
  String get add_transaction_saveAnyway => 'Guardar de todos modos';

  @override
  String get loans_confirmDeleteLoan =>
      '¿Seguro que deseas eliminar este préstamo y todos sus pagos?';

  @override
  String get loans_deletePayment => 'Eliminar pago';

  @override
  String get loans_confirmDeletePayment =>
      '¿Seguro que deseas eliminar este registro de pago?';

  @override
  String get split_transactions_title => 'Dividir categorías';

  @override
  String get split_transactions_badge => 'Dividida';

  @override
  String get split_transactions_addSplit => 'Añadir división';

  @override
  String get split_transactions_removeSplit => 'Eliminar división';

  @override
  String get split_transactions_allocated => 'Asignado';

  @override
  String get split_transactions_remaining => 'Restante';

  @override
  String get split_transactions_fillRemaining => 'Llenar restante';

  @override
  String get split_transactions_breakdown => 'Desglose de división';

  @override
  String get split_transactions_mismatchError =>
      'Los importes divididos deben coincidir exactamente con el total.';

  @override
  String get netWorth_title => 'Patrimonio neto';

  @override
  String get netWorth_subtitle =>
      'Rastrea activos, pasivos y riqueza a lo largo del tiempo';

  @override
  String get netWorth_current => 'Patrimonio neto actual';

  @override
  String get netWorth_trend => 'Tendencia del patrimonio neto';

  @override
  String get netWorth_totalAssets => 'Total de activos';

  @override
  String get netWorth_totalLiabilities => 'Total de pasivos';

  @override
  String get netWorth_liquidCash => 'Efectivo y cuentas bancarias';

  @override
  String get netWorth_goldValuation => 'Oro físico';

  @override
  String get netWorth_fixedAssets => 'Propiedades e inversiones';

  @override
  String get netWorth_moneyLent => 'Dinero prestado (Por cobrar)';

  @override
  String get netWorth_creditDebt => 'Tarjetas de crédito y sobregiros';

  @override
  String get netWorth_loanDebt => 'Préstamos por pagar';

  @override
  String get netWorth_moneyBorrowed => 'Dinero pedido prestado (Por pagar)';

  @override
  String get netWorth_assetBreakdown => 'Desglose de activos';

  @override
  String get netWorth_liabilityBreakdown => 'Desglose de pasivos';

  @override
  String get netWorth_noHistory =>
      'El historial de patrimonio neto se acumulará automáticamente con los registros diarios.';

  @override
  String get netWorth_debtRatio => 'Ratio de endeudamiento';

  @override
  String get netWorth_quickActions => 'Acciones rápidas';

  @override
  String get netWorth_history => 'Historial de instantáneas';

  @override
  String get creditCard_utilization => 'Uso del crédito';

  @override
  String get creditCard_availableCredit => 'Disponible';

  @override
  String get creditCard_limit => 'Límite';

  @override
  String get creditCard_statementBalance => 'Saldo del estado de cuenta';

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
  String get creditCard_unbilledBalance => 'No facturado';

  @override
  String get creditCard_payBill => 'Pagar tarjeta';

  @override
  String get creditCard_allCaughtUp => '¡Todo al día! Sin saldo pendiente';

  @override
  String get creditCard_payBillTitle => 'Pagar estado de cuenta';

  @override
  String get creditCard_payFromAccount => 'Pagar desde cuenta';

  @override
  String get creditCard_paymentAmount => 'Monto a pagar';

  @override
  String get creditCard_fullStatement => 'Saldo del estado de cuenta';

  @override
  String get creditCard_fullBalance => 'Saldo total';

  @override
  String get creditCard_minPayment => 'Pago mínimo';

  @override
  String get creditCard_customAmount => 'Monto personalizado';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Se pagaron $amount a $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'El monto supera el saldo disponible';

  @override
  String get creditCard_invalidAmount => 'Por favor ingresa un monto válido';

  @override
  String get onboarding_skipForNow => 'Omitir por ahora';

  @override
  String get onboarding_addCard => 'Añadir tarjeta';

  @override
  String get onboarding_skipCardDesc =>
      'Puedes omitir esto si no deseas añadir una tarjeta ahora mismo.';

  @override
  String get onboarding_cardNameLabel =>
      'Nombre de la tarjeta (ej. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Tarjeta de débito';

  @override
  String get onboarding_creditLimit => 'Límite de crédito';

  @override
  String get onboarding_amountUsed => 'Monto utilizado';

  @override
  String get accounts_cardHolderOptional => 'Titular de la tarjeta (Opcional)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Últimos 4 dígitos';
  }

  @override
  String get accounts_expiryDate => 'Fecha de vencimiento (MM/AA)';

  @override
  String get accounts_creditLimitOptional => 'Límite de crédito (Opcional)';

  @override
  String get accounts_minPaymentOptional => 'Pago mínimo (Opcional)';

  @override
  String get accounts_statementDayOptional => 'Día de corte (Opcional)';

  @override
  String accounts_statementDayExample(String day) {
    return 'ej. 20';
  }

  @override
  String get accounts_dueDayOptional => 'Día de pago (Opcional)';

  @override
  String accounts_dueDayExample(String day) {
    return 'ej. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Cuenta bancaria vinculada (Opcional)';

  @override
  String get accounts_excludeCardBalance =>
      'Excluir saldo de la tarjeta del total de la cuenta';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'El saldo de esta tarjeta no se sumará a la cuenta bancaria vinculada.';

  @override
  String get accounts_cardHolderHeader => 'TITULAR';

  @override
  String get accounts_expHeader => 'VENCE';

  @override
  String get accounts_notifyOnDueDate =>
      'Se te notificará en la fecha de vencimiento';

  @override
  String get accounts_notifyWhenDue =>
      'Recibir recordatorio cuando venza el pago';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Recibir aviso 2 días antes de la fecha de vencimiento';

  @override
  String get accounts_targetSaved => 'Meta / Ahorrado';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Cambiar categoría';

  @override
  String get transactions_deleteSelected => 'Eliminar seleccionados';

  @override
  String get transactions_advancedFilters => 'Filtros avanzados';

  @override
  String get transactions_clearAll => 'Limpiar todo';

  @override
  String get transactions_amountRange => 'Rango de monto';

  @override
  String get transactions_minAmount => 'Monto mínimo';

  @override
  String get transactions_maxAmount => 'Monto máximo';

  @override
  String get transactions_applyFilters => 'Aplicar filtros';

  @override
  String get presets_new => 'Nuevo';

  @override
  String get presets_presetName => 'Nombre de plantilla (ej. Café matutino)';

  @override
  String get presets_defaultAmount => 'Monto predeterminado';

  @override
  String get savings_goalName => 'Nombre de la meta';

  @override
  String get savings_goalNameHint => 'ej. Auto nuevo, Vacaciones';

  @override
  String get savings_targetAmount => 'Monto objetivo';

  @override
  String get savings_targetDateOptional => 'Fecha objetivo (Opcional)';

  @override
  String get savings_selectDate => 'Seleccionar fecha';

  @override
  String get savings_amountRequired => 'El monto es obligatorio';

  @override
  String get savings_noteOptional => 'Nota (Opcional)';

  @override
  String get loans_skipInstallment => '¿Omitir la próxima cuota del préstamo?';

  @override
  String get recurring_confirmDelete =>
      '¿Estás seguro de que deseas eliminar este pago recurrente?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Informe PDF';

  @override
  String get export_pdfNoTransactions =>
      'No hay transacciones registradas en este rango de fechas.';

  @override
  String get savings_saved => 'Ahorrado';

  @override
  String get export_pdfDate => 'Fecha';

  @override
  String get export_pdfDescription => 'Descripción';

  @override
  String get accounts_noCardsYet => 'Sin tarjetas';

  @override
  String get accounts_tapToAddCard => 'Toca + para agregar tu primera tarjeta';

  @override
  String get savings_noGoalsYet => 'Sin objetivos de ahorro';

  @override
  String get savings_tapToAddGoal => 'Toca + para establecer una nueva meta';

  @override
  String get netWorth_recordSnapshot => 'Registrar instantánea';

  @override
  String get netWorth_snapshotRecorded => 'Instantánea registrada';

  @override
  String get savings_noContributionsYet => 'Aún no hay contribuciones';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Cierra el ciclo de facturación del estado actual';

  @override
  String get creditCard_clearsTotalDebt =>
      'Liquida la deuda total de la tarjeta por completo';

  @override
  String get creditCard_requiredMinPayment => 'Pago mínimo requerido';

  @override
  String get creditCard_specifyCustomAmount =>
      'Especificar monto de pago personalizado';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" eliminado';
  }

  @override
  String get common_accountDeleted => 'Cuenta eliminada';

  @override
  String get common_cardDeleted => 'Tarjeta eliminada';

  @override
  String get common_transactionDeleted => 'Transacción eliminada';

  @override
  String get common_recordDeleted => 'Registro eliminado';

  @override
  String get common_paymentDeleted => 'Pago eliminado';

  @override
  String get loans_skippedInstallment => 'Cuota del préstamo omitida';

  @override
  String loans_loggedPayment(String amount) {
    return 'Pago registrado de $amount';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Se requiere permiso de notificaciones';

  @override
  String get creditCard_selectFundingAccount =>
      'Por favor, seleccione una cuenta de origen';

  @override
  String get presets_presetUpdated => 'Plantilla actualizada';

  @override
  String get presets_presetAdded => 'Plantilla agregada';

  @override
  String get presets_presetDeleted => 'Plantilla eliminada';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText elementos eliminados',
      one: '1 elemento eliminado',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Se requieren al menos 2 categorías para dividir.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Cada elemento dividido debe tener una categoría y un monto > 0.';
  }

  @override
  String get presets_addQuickPresets => 'Agregar preajustes rápidos de 1 toque';

  @override
  String get presets_quickPresetsDesc =>
      'Registra café frecuente, transporte o comidas con un solo toque';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Registrado $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Crear plantilla';

  @override
  String get presets_editQuickPreset => 'Editar preajuste rápido';

  @override
  String get presets_newQuickPreset => 'Nuevo preajuste rápido';

  @override
  String get savings_addContribution => 'Agregar contribución';

  @override
  String get savings_withdrawFromGoal => 'Retirar del objetivo';

  @override
  String get savings_contribution => 'Contribución';

  @override
  String get savings_withdrawal => 'Retiro';

  @override
  String get savings_unknownAccount => 'Cuenta desconocida';

  @override
  String get savings_fromAccount => 'Desde cuenta';

  @override
  String get savings_toAccount => 'A cuenta';

  @override
  String get presets_quickLog => 'Registro rápido';

  @override
  String accounts_dueOnDay(String day) {
    return 'Vence el $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'No se puede eliminar la cuenta';

  @override
  String get common_ok => 'Aceptar';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Depósitos a Plazo y Certificados';

  @override
  String get certificates_addCertificate => 'Añadir certificado';

  @override
  String get certificates_editCertificate => 'Editar certificado';

  @override
  String get certificates_noCertificates => 'Aún no hay certificados';

  @override
  String get certificates_noCertificatesDesc =>
      'Realiza un seguimiento de tus depósitos a plazo, rendimientos y pagos de intereses.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Activo';

  @override
  String get certificates_matured => 'Vencido';

  @override
  String get certificates_amount => 'Monto principal';

  @override
  String get certificates_collectionType => 'Cobro de intereses';

  @override
  String get certificates_collectedSoFar => 'Cobrado hasta ahora';

  @override
  String get certificates_expectedTotal => 'Retorno total esperado';

  @override
  String get certificates_startDate => 'Fecha de inicio';

  @override
  String get certificates_endDate => 'Fecha de vencimiento';

  @override
  String get certificates_redeem => 'Canjear certificado';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return '¿Estás seguro de que deseas canjear \"$name\"? El principal de $amount se devolverá a tu cuenta bancaria.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Certificado canjeado y monto principal devuelto con éxito.';

  @override
  String get certificates_name => 'Nombre del certificado';

  @override
  String get certificates_interestRate => 'Tasa de interés anual (%)';

  @override
  String get certificates_linkedBankAccount => 'Cuenta bancaria vinculada';

  @override
  String get certificates_periodicYield => 'Rendimiento periódico de intereses';

  @override
  String get certificates_paymentReminder =>
      'Recordatorio de cobro de intereses';

  @override
  String get certificates_reminderTime => 'Hora del recordatorio';

  @override
  String get certificates_reminder2DaysBefore => 'Recordatorio 2 días antes';

  @override
  String get certificates_deleteCertificate => 'Eliminar certificado';

  @override
  String get certificates_confirmDeleteCertificate =>
      '¿Estás seguro de que deseas eliminar este certificado? Se eliminarán todas las transacciones asociadas y el dinero se devolverá a tu cuenta.';

  @override
  String get certificates_deleted => 'Certificado eliminado';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Mantén el control de tus finanzas';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Activa recordatorios oportunos para no perder pagos, facturas vencidas o límites de presupuesto.';

  @override
  String get onboarding_featureBillTitle =>
      'Recordatorios de facturas y fechas de vencimiento';

  @override
  String get onboarding_featureBillDesc =>
      'Recibe alertas antes de las fechas de corte de tarjetas de crédito y cuotas de préstamos.';

  @override
  String get onboarding_featureBudgetTitle => 'Alertas de presupuesto';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Recibe alertas cuando alcances el 80% o el 100% de tu límite de gasto por categoría.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Suscripciones recurrentes';

  @override
  String get onboarding_featureRecurringDesc =>
      'Mantente informado antes de que se renueven automáticamente tus facturas y membresías.';

  @override
  String get onboarding_allowNotifications => 'Permitir notificaciones';

  @override
  String get onboarding_maybeLater => 'Quizás más tarde';

  @override
  String get categories_subcategories => 'Subcategorías';

  @override
  String get categories_addSubcategory => 'Añadir subcategoría';

  @override
  String get categories_parentCategory => 'Categoría principal';

  @override
  String get categories_noneRoot => 'Ninguna (Categoría principal)';

  @override
  String get categories_loadDefaults => 'Cargar subcategorías predeterminadas';

  @override
  String categories_defaultsLoaded(String count) {
    return 'Se cargaron $count subcategorías predeterminadas';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Las subcategorías predeterminadas ya están cargadas';

  @override
  String get statistics_byCategory => 'Por categoría';

  @override
  String get statistics_bySubcategory => 'Por subcategoría';

  @override
  String get backup_importFromTrackWallet =>
      'Importar desde TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '¡$count transacciones importadas con éxito!';
  }

  @override
  String get onboarding_restoreTrackWallet =>
      'Importar desde TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Transferencia (Categoría predeterminada y única)';

  @override
  String get loans_noLoans => 'Aún no hay préstamos registrados';

  @override
  String get loans_noLoansSub =>
      'Toca + para registrar hipotecas, préstamos o cuotas';

  @override
  String get certificates_noCertificatesSub =>
      'Toca + para seguir certificados y depósitos a plazo';

  @override
  String get common_undo => 'Deshacer';

  @override
  String get common_close => 'Cerrar';

  @override
  String get common_required => 'Requerido';

  @override
  String get common_invalid => 'Inválido';

  @override
  String get common_none => 'Ninguno';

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
    return 'Activado ($time)';
  }

  @override
  String get common_disabled => 'Desactivado';

  @override
  String get freq_daily => 'Diario';

  @override
  String get freq_yearly => 'Anual';

  @override
  String recurring_transfers(Object count) {
    return 'Transferencias ($count)';
  }

  @override
  String get recurring_transfer => 'Transferencia';

  @override
  String get recurring_transferCaps => 'TRANSFERENCIA';

  @override
  String get recurring_noRecurringTransfers => 'Sin transferencias recurrentes';

  @override
  String recurring_subtitleCount(String count) {
    return '$count suscripciones y recurrentes';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / semana';
  }

  @override
  String get recurring_perMonth => '/ mes';

  @override
  String get recurring_fromAccount => 'Desde cuenta';

  @override
  String get recurring_toAccount => 'Hacia cuenta';

  @override
  String recurring_targetAmount(String currency) {
    return 'Monto destino ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Pago automático a las';

  @override
  String get recurring_autoPayOnDueDate => 'Pago automático al vencimiento';

  @override
  String get recurring_autoPayEnabledSub =>
      'Se registra automáticamente al vencer';

  @override
  String get recurring_autoPayDisabledSub =>
      'Registrar este pago automáticamente al vencer';

  @override
  String get recurring_autoPayTime => 'Hora de pago automático';

  @override
  String get recurring_reminderEnabledSub =>
      'Recibirás una notificación en la fecha límite';

  @override
  String get recurring_reminderDisabledSub =>
      'Recibir aviso cuando venza un pago';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Aviso adicional 2 días antes a la misma hora';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'También avisar 2 días antes del vencimiento';

  @override
  String get recurring_addRecurringBtn => 'Añadir recurrente';

  @override
  String get recurring_paymentDetails => 'Detalles del pago';

  @override
  String get recurring_linkedAccount => 'Cuenta vinculada';

  @override
  String get recurring_deletedAccount => 'Cuenta eliminada';

  @override
  String get recurring_frequency => 'Frecuencia';

  @override
  String get recurring_type => 'Tipo';

  @override
  String get recurring_startDate => 'Fecha de inicio';

  @override
  String get recurring_nextDueDate => 'Próximo vencimiento';

  @override
  String get recurring_autoPay => 'Pago automático';

  @override
  String get recurring_reminder => 'Recordatorio';

  @override
  String get recurring_endDate => 'Fecha de fin';

  @override
  String get recurring_totalValue => 'Valor total';

  @override
  String get recurring_notes => 'Notas';

  @override
  String get recurring_amountVaries => 'Variable';

  @override
  String get recurring_upcomingPayments => 'Próximos pagos';

  @override
  String recurring_remainingCount(String count) {
    return '$count restantes';
  }

  @override
  String get recurring_allInstallmentsCompleted =>
      'Todas las cuotas completadas';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num de $total';
  }

  @override
  String get recurring_paymentPaid => 'Pago realizado';

  @override
  String get recurring_paymentSkipped => 'Pago omitido';

  @override
  String get presets_transfer => 'Transferencia';

  @override
  String get presets_selectDifferentAccounts =>
      'Selecciona cuentas de origen y destino diferentes.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Monto destino en $currency (Opcional)';
  }

  @override
  String get transactions_transfers => 'Transferencias';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText elementos seleccionados',
      one: '1 elemento seleccionado',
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
      other: '$countText registros',
      one: '1 registro',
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
  String get transactions_clearSelection => 'Limpiar selección';

  @override
  String get transactions_transferTitle => 'Transferencia';

  @override
  String get transactions_transferBody =>
      'Esta transacción es parte de una transferencia entre cuentas. No se puede editar un lado individualmente. ¿Deseas eliminar esta transferencia?';

  @override
  String get transactions_deleteTransfer => 'Eliminar transferencia';

  @override
  String get transactions_transferDeleted => 'Transferencia eliminada';

  @override
  String get transactions_certTitle => 'Transacción de certificado';

  @override
  String get transactions_certBody =>
      'Esta transacción está vinculada a un depósito a plazo / certificado. Adminístrala desde la pantalla de Certificados.';

  @override
  String get transactions_viewCertificate => 'Ver certificado';

  @override
  String get transactions_openCertificates => 'Abrir certificados';

  @override
  String get transactions_loanFallback => 'Préstamo';

  @override
  String get transactions_loanPayment => 'Cuota de préstamo';

  @override
  String get transactions_goalContribution => 'Aporte a meta';

  @override
  String get transactions_goalWithdrawal => 'Retiro de meta';

  @override
  String get calendar_repayment => 'Reembolso';

  @override
  String get calendar_transfersDue => 'Transferencias recurrentes';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText cuentas',
      one: '1 cuenta',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Cuentas';

  @override
  String get accounts_tabCards => 'Tarjetas';

  @override
  String get accounts_addCardBtn => 'Añadir tarjeta';

  @override
  String get accounts_addNewCardBtn => 'Añadir nueva tarjeta';

  @override
  String get accounts_editCard => 'Editar tarjeta';

  @override
  String get accounts_cardNameHint => 'Nombre de tarjeta (ej. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Tarjeta de débito';

  @override
  String get accounts_prepaidCard => 'Tarjeta prepago';

  @override
  String get accounts_pinToWidget => 'Fijar en el widget';

  @override
  String get accounts_unpinFromWidget => 'Desfijar del widget';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'No puedes fijar más de 3 cuentas';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Selecciona una cuenta bancaria vinculada para esta tarjeta.';

  @override
  String get accounts_debitSharesBalance =>
      'Las tarjetas de débito comparten el saldo con su cuenta bancaria.';

  @override
  String get accounts_linkedBankRequired =>
      'Cuenta bancaria vinculada (Obligatorio)';

  @override
  String get accounts_amountCurrentlyOwed => 'Monto adeudado actual';

  @override
  String get accounts_initialAmountOwed => 'Monto adeudado inicial';

  @override
  String get accounts_cardDebtHint =>
      'Ingresa el saldo adeudado actual en esta tarjeta';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'El próximo cierre es alrededor del día $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Precio spot (oro ${karat}k/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Peso × pureza';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'La cuenta tiene $count pagos recurrentes activos. Reasígnalos o elimínalos primero.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'La cuenta tiene $count préstamos activos. Reasígnalos o elimínalos primero.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'La cuenta tiene $count certificados activos. Canjéalos o elimínalos primero.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'La cuenta tiene $count registros pendientes de préstamo. Liquídalos primero.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'La cuenta se usa en $count aportes de ahorro. Reasígnalos o elimínalos primero.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'La cuenta se usa en $count atajos rápidos. Reasígnalos o elimínalos primero.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'La cuenta está vinculada a $count tarjetas. Desvincúlalas o elimínalas primero.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Selecciona una cuenta o tarjeta.';

  @override
  String get add_transaction_balanced => 'Cuadrado';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ya existen $countText transacciones similares:',
      one: 'Ya existe una transacción similar:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets presupuestos · $goals metas';
  }

  @override
  String get budget_savingsGoalsCaps => 'METAS DE AHORRO';

  @override
  String budget_percentSaved(String percent) {
    return '$percent ahorrado';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'de $amount objetivo';
  }

  @override
  String get budget_goalsTab => 'Metas';

  @override
  String get budget_completed => 'Completado';

  @override
  String get savings_newGoal => 'Nueva meta de ahorro';

  @override
  String get savings_editGoal => 'Editar meta de ahorro';

  @override
  String get certificates_activePrincipal => 'Capital activo';

  @override
  String get certificates_activeCount => 'Activos';

  @override
  String certificates_linkedBank(String name) {
    return 'Vinculado: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendimiento: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Vence el: $date';
  }

  @override
  String get certificates_settledCaps => 'LIQUIDADO';

  @override
  String get certificates_activeCaps => 'ACTIVO';

  @override
  String get certificates_annualRate => 'Tasa anual';

  @override
  String get certificates_periodicYieldLabel => 'Rendimiento periódico';

  @override
  String get certificates_maturedAndSettled => 'Vencido y liquidado';

  @override
  String get certificates_payoutOverride => 'Pago (personalizado)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Día (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'No hay cuentas bancarias. Crea una cuenta bancaria para recibir rendimientos.';

  @override
  String get certificates_selectLinkedBank =>
      'Selecciona una cuenta bancaria vinculada.';

  @override
  String get creditCard_noFundingAccounts =>
      'No hay cuentas de banco o efectivo disponibles para pagar.';

  @override
  String get creditCard_processing => 'Procesando...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Pagar $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Pagos de deuda/préstamos este mes';

  @override
  String get insights_spendingForecast => 'Pronóstico de gastos';

  @override
  String get insights_forecastPrefix => 'A este ritmo gastarás ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' al final de $month — quedan $days días.';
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
      'Proyección basada en gastos actuales; no incluye pagos recurrentes futuros.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Basado en los primeros $days días — la precisión mejora con el mes.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Proy.: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent del presupuesto)';
  }

  @override
  String get insights_outstanding => 'Pendiente';

  @override
  String get insights_monthlyObligation => 'Cuota mensual';

  @override
  String get loans_principal => 'Capital';

  @override
  String get loans_interestRate => 'Tasa de interés';

  @override
  String get loans_duration => 'Duración';

  @override
  String get loans_transferTo => 'Transferir monto del préstamo a';

  @override
  String get loans_payFrom => 'Pagar cuotas desde';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Vence: Día $day a las $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count activos';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count herramientas y preferencias';
  }

  @override
  String get more_totalWealthCaps => 'PATRIMONIO TOTAL';

  @override
  String get more_liveNetWorthSub =>
      'Patrimonio neto en vivo de todas tus cuentas';

  @override
  String more_assetsAmount(String amount) {
    return 'Activos: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Pasivos: $amount';
  }

  @override
  String get netWorth_debtFree => 'Sin deudas';

  @override
  String get netWorth_showLess => 'Mostrar menos';

  @override
  String netWorth_showAll(String count) {
    return 'Ver todo ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return '¡Cero pasivos registrados! Tu deuda actual es \$0.00.';
  }

  @override
  String get netWorth_lentDebts => 'Préstamos / Deudas';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Activos: $assets · Cuentas: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'El nombre es obligatorio';

  @override
  String get onboarding_popularCurrencies => 'Monedas populares';

  @override
  String get onboarding_debitCardNextStep =>
      'Puedes añadir una tarjeta de débito para esta cuenta en el siguiente paso';

  @override
  String get onboarding_addDebitCardTitle => 'Añadir tarjeta de débito';

  @override
  String get onboarding_addDebitCardDesc =>
      'Vincula una tarjeta de débito a tu cuenta bancaria para registrar gastos fácilmente.';

  @override
  String get onboarding_cardName => 'Nombre de tarjeta';

  @override
  String get onboarding_cardholderName => 'Titular de la tarjeta';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Últimos 4 dígitos';
  }

  @override
  String get onboarding_cardColor => 'Color de tarjeta';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'de $total días sin gastos';
  }

  @override
  String get wrapped_savingsRateLabel => 'Tasa de ahorro';

  @override
  String get wrapped_topCategoryLabel => 'Categoría principal';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Días sin gastos';

  @override
  String get wrapped_footerTag => '★ Finanzas Privadas y Sin Conexión ★';

  @override
  String get yearly_tapToExpand => 'Toca para ampliar';

  @override
  String get yearly_noDataBadge => 'Sin datos';

  @override
  String get export_formatHeader => 'FORMATO DE EXPORTACIÓN';

  @override
  String export_pdfPeriod(String range) {
    return 'Período: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Moneda: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Generado: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Página $page de $total';
  }

  @override
  String get export_pdfTotalAssets => 'Activos totales';

  @override
  String get export_pdfTotalLiabilities => 'Pasivos totales';

  @override
  String get export_pdfCurrentNetWorth => 'Patrimonio neto actual';

  @override
  String get export_pdfCategory => 'Categoría';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Monto ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% del gasto total';

  @override
  String get backup_encryptedTitle => 'Copia cifrada';

  @override
  String get backup_encryptedPrompt =>
      'Ingresa la contraseña usada para cifrar esta copia:';

  @override
  String get backup_password => 'Contraseña';

  @override
  String get backup_confirmPassword => 'Confirmar contraseña';

  @override
  String get backup_decryptContinue => 'Descifrar y continuar';

  @override
  String get backup_chooseRestoreMode => 'Elegir modo de restauración';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Elige si deseas restaurar toda la copia o solo datos específicos.';

  @override
  String get backup_selectiveRestore => 'Restauración selectiva';

  @override
  String get backup_selectiveRestoreDesc =>
      'Elige elementos específicos sin borrar tus demás datos.';

  @override
  String get backup_fullRestore => 'Restauración completa';

  @override
  String get backup_fullRestoreDesc =>
      'Reemplaza por completo todos los datos y ajustes actuales.';

  @override
  String get backup_selectiveBackup => 'Copia selectiva';

  @override
  String get backup_selectiveBackupBtn => 'Copia selectiva...';

  @override
  String get backup_selectiveBackupDesc =>
      'Elige las entidades de datos que deseas exportar a JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      '¡Datos seleccionados restaurados con éxito!';

  @override
  String get backup_savingsGoals => 'Metas de ahorro';

  @override
  String get backup_savingsContributions => 'Aportes a metas';

  @override
  String get backup_encryptionDisabled => 'Cifrado de copia desactivado';

  @override
  String get backup_encryptionEnabled => 'Cifrado de copia activado';

  @override
  String backup_encryptionFailed(String error) {
    return 'Error al activar cifrado: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Cifrar copias automáticas';

  @override
  String get backup_encryptAutoDesc =>
      'Protege tus copias con AES-GCM-256. Si olvidas la contraseña, no podrás restaurarlas.';

  @override
  String get backup_passwordEmpty => 'La contraseña no puede estar vacía';

  @override
  String get backup_passwordsMismatch => 'Las contraseñas no coinciden';

  @override
  String get backup_setPassword => 'Definir contraseña';

  @override
  String backup_autoCreated(String file) {
    return 'Copia automática creada: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Error en copia automática: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Cada noche ~2:00 AM en la carpeta elegida';
  }

  @override
  String get backup_noFolderSelected => 'Ninguna carpeta seleccionada';

  @override
  String get backup_keepCopies => 'Conservar copias:';

  @override
  String get backup_encryptAes => 'Cifrar copia (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Error: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Último: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Creando copia...';

  @override
  String get backup_backUpNow => 'Respaldar ahora';

  @override
  String backup_androidIdleNote(String time) {
    return 'Se ejecuta ~2:00 AM. Android puede retrasarlo en reposo.';
  }

  @override
  String get backup_selectAll => 'Seleccionar todo';

  @override
  String get backup_deselectAll => 'Deseleccionar todo';

  @override
  String get backup_selectiveSaved => '¡Copia selectiva guardada!';

  @override
  String backup_exportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Exportar ($count) seleccionados';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Restaurar ($count) seleccionados';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Solo se restaurarán los elementos marcados. El resto permanecerá intacto.';

  @override
  String backup_countInBackup(String count) {
    return '$count en la copia';
  }

  @override
  String get backup_entityTxSplitsPresets =>
      'Transacciones, divisiones y atajos';

  @override
  String get backup_entityRecurringHistory => 'Pagos recurrentes e historial';

  @override
  String get backup_entityLoansPayments => 'Préstamos y pagos';

  @override
  String get backup_entityLentContacts => 'Dinero prestado y contactos';

  @override
  String get backup_entityAssetsValuables => 'Activos y bienes';

  @override
  String get backup_entityWishlistGoals => 'Lista de deseos y metas';

  @override
  String get common_perDay => '/ día';

  @override
  String common_daysShort(String count) {
    return '$count d';
  }

  @override
  String get common_splitCaps => 'DIVIDIDO';

  @override
  String budget_deletedCategory(String name) {
    return '$name eliminado';
  }

  @override
  String get loans_paymentDeleted => 'Pago eliminado';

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
    return '$frequency (Día $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount el $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Pago de tarjeta de crédito — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Banco Principal';

  @override
  String get onboarding_defaultCardholder => 'MIEMBRO EXPENSY';

  @override
  String get onboarding_defaultUser => 'Usuario';

  @override
  String get export_excelSheetName => 'Transacciones';

  @override
  String get export_headerDate => 'Fecha';

  @override
  String get export_headerDescription => 'Descripción';

  @override
  String get export_headerType => 'Tipo';

  @override
  String get export_headerAmount => 'Monto';

  @override
  String get export_headerCurrency => 'Moneda';

  @override
  String get export_headerAccount => 'Cuenta';

  @override
  String get export_headerCategory => 'Categoría';

  @override
  String get export_headerSubcategory => 'Subcategoría';

  @override
  String get export_headerNote => 'Nota';

  @override
  String get cat_food_exp => 'Comida y Restaurantes';

  @override
  String get cat_transport => 'Transporte';

  @override
  String get cat_shopping => 'Compras';

  @override
  String get cat_bills => 'Facturas y Servicios';

  @override
  String get cat_health => 'Salud';

  @override
  String get cat_entertainment => 'Entretenimiento';

  @override
  String get cat_education => 'Educación';

  @override
  String get cat_personal => 'Cuidado Personal';

  @override
  String get cat_salary => 'Salario';

  @override
  String get cat_freelance => 'Freelance';

  @override
  String get cat_investments => 'Inversiones';

  @override
  String get cat_gifts => 'Regalos';

  @override
  String get cat_other_inc => 'Otros Ingresos';

  @override
  String get cat_other_exp => 'Otros Gastos';

  @override
  String get cat_sys_transfer => 'Transferencia';

  @override
  String get cat_sys_investment => 'Inversión';

  @override
  String get sub_groceries => 'Supermercado';

  @override
  String get sub_restaurants => 'Restaurantes';

  @override
  String get sub_delivery => 'Domicilio';

  @override
  String get sub_coffee_tea => 'Café y Té';

  @override
  String get sub_fuel => 'Combustible';

  @override
  String get sub_public_transit => 'Transporte Público';

  @override
  String get sub_taxi_ride => 'Taxi y Viajes';

  @override
  String get sub_maintenance => 'Mantenimiento';

  @override
  String get sub_parking_tolls => 'Estacionamiento y Peajes';

  @override
  String get sub_clothing => 'Ropa';

  @override
  String get sub_electronics => 'Electrónica';

  @override
  String get sub_home_furniture => 'Hogar y Muebles';

  @override
  String get sub_gifts => 'Regalos';

  @override
  String get sub_electricity => 'Electricidad';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Agua';

  @override
  String get sub_phone => 'Teléfono';

  @override
  String get sub_medicine => 'Medicinas';

  @override
  String get sub_doctor => 'Médico';

  @override
  String get sub_movies => 'Cine';

  @override
  String get sub_games => 'Juegos';

  @override
  String get sub_subscriptions => 'Suscripciones';

  @override
  String get notif_overBudgetTitle => '🚨 Presupuesto excedido';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount por encima de tu límite $period';
  }

  @override
  String get notif_goalReachedTitle => ' ¡Meta alcanzada!';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return '¡Alcanzaste tu meta de $amount para $name!';
  }

  @override
  String get notif_certPayoutDueTitle =>
      '📈 Rendimiento de certificado vencido';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Próximo rendimiento de certificado';

  @override
  String notif_certPayoutBody(String name) {
    return 'El rendimiento de $name vence hoy.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'El rendimiento de $name vence en 2 días.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Factura vence hoy';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Factura vence pronto';

  @override
  String get notif_dailyReminderTitle => '📝 Recordatorio diario';

  @override
  String get notif_dailyReminderBody =>
      'No olvides registrar tus gastos de hoy.';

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
  String get notif_loanPaymentDueTitle => '🏦 Cuota de préstamo vencida';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'La cuota de $name vence hoy.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Fallo de copia automática';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy no pudo crear tu copia programada: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Transferencia de $amount pendiente';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Ingreso de $amount pendiente';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Pago de $amount pendiente';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Su factura de $name vence hoy.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Su factura de $name vence en 2 días.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount que prestaste a $name vence hoy';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount que pediste prestado a $name vence hoy';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Transferencia de $amount vence en 2 días';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount esperado en 2 días';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount vence en 2 días';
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
  String get version_stateUnknown => 'Aún sin comprobar';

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
  String get correction_title => 'Corrección de saldo';

  @override
  String get correction_deposit => 'Depósito';

  @override
  String get correction_withdrawal => 'Retiro';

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
  String get version_stateLatest => 'Última versión';

  @override
  String get version_stateUpdate => 'Actualización disponible';

  @override
  String get version_stateOutdated => 'Desactualizada';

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
