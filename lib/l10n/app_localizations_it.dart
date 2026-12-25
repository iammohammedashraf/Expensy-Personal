// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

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
  String get settings_title => 'Impostazioni';

  @override
  String get settings_appearance => 'Aspetto';

  @override
  String get settings_theme => 'Tema';

  @override
  String get settings_system => 'Sistema';

  @override
  String get settings_light => 'Chiaro';

  @override
  String get settings_dark => 'Scuro';

  @override
  String get settings_amoledTitle => 'Nero puro (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'Forza gli sfondi neri in modalità oscura';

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
  String get settings_systemDefault => 'Predefinito di Sistema';

  @override
  String get settings_dynamicColor => 'Colore dinamico';

  @override
  String get settings_dynamicColorSubtitle =>
      'Usa i colori dello sfondo del sistema';

  @override
  String get settings_accentColor => 'Colore in risalto';

  @override
  String get settings_accentColorSubtitle => 'Scegli un colore seed per l\'app';

  @override
  String get settings_appFont => 'Carattere dell\'app';

  @override
  String get settings_currency => 'Valuta';

  @override
  String get settings_defaultCurrency => 'Valuta predefinita';

  @override
  String get settings_preferences => 'Preferenze';

  @override
  String get settings_weekStartsOn => 'La settimana inizia il';

  @override
  String get settings_monday => 'Lunedì';

  @override
  String get settings_sunday => 'Domenica';

  @override
  String get settings_hideBalance => 'Nascondi saldo';

  @override
  String get settings_hideBalanceSubtitle =>
      'Mostra ••••• invece degli importi';

  @override
  String get settings_language => 'Lingua';

  @override
  String get settings_profile => 'Profilo';

  @override
  String get settings_displayName => 'Nome visualizzato';

  @override
  String get settings_notSet => 'Non impostato';

  @override
  String get settings_about => 'Informazioni';

  @override
  String get settings_version => 'Versione';

  @override
  String get settings_privacy => 'Privacy';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Tutti i dati archiviati localmente: 100% offline';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'Visualizza il codice sorgente';

  @override
  String get settings_developer => 'Sviluppatore';

  @override
  String get settings_developerSubtitle =>
      'Scopri altri progetti di Mina Android';

  @override
  String get settings_githubProfile => 'Profilo GitHub';

  @override
  String get settings_developerWebsite => 'Sito web dello sviluppatore';

  @override
  String get settings_close => 'Chiudi';

  @override
  String get settings_yourName => 'Il tuo nome';

  @override
  String get settings_cancel => 'Annulla';

  @override
  String get settings_save => 'Salva';

  @override
  String recurring_expenses(Object count) {
    return 'Spese ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Reddito ($count)';
  }

  @override
  String get recurring_monthly => 'Mensile';

  @override
  String get recurring_weekly => 'Settimanale';

  @override
  String get recurring_noRecurringExpenses => 'Nessuna spesa ricorrente';

  @override
  String get recurring_noRecurringIncome => 'Nessun reddito ricorrente';

  @override
  String get recurring_addExpense => 'Aggiungi spesa';

  @override
  String get recurring_addIncome => 'Aggiungi reddito';

  @override
  String get recurring_tapPlusToAddOne => 'Tocca + per aggiungerne uno';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'Dal $date · Continuo';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total pagati';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Totale: $amount';
  }

  @override
  String get recurring_overdue => 'In ritardo!';

  @override
  String get recurring_dueToday => 'Scadenza oggi';

  @override
  String recurring_dueInDays(Object days) {
    return 'Tra $days g';
  }

  @override
  String get recurring_edit => 'Modifica';

  @override
  String get recurring_skipBtn => 'Salta';

  @override
  String recurring_nextDate(Object date) {
    return 'Prossima: $date';
  }

  @override
  String get recurring_pay => 'Paga';

  @override
  String get recurring_del => 'Elim.';

  @override
  String recurring_historyCount(Object count) {
    return 'Cronologia ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Cronologia dei pagamenti';

  @override
  String get recurring_notificationPermissionDenied =>
      'Autorizzazione di notifica negata. Abilitalo in Impostazioni → App → Costose → Notifiche.';

  @override
  String get recurring_remindMeAt => 'Ricordamelo a';

  @override
  String get recurring_editRecurring => 'Modifica Ricorrente';

  @override
  String get recurring_addRecurring => 'Aggiungi un pagamento ricorrente';

  @override
  String get recurring_name => 'Nome';

  @override
  String get recurring_amountPerPayment => 'Importo per pagamento';

  @override
  String recurring_firstDate(Object date) {
    return 'Prima: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Ultima: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing =>
      'Nessun ultimo pagamento (in corso)';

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
  String get accounts_refreshExchangeRates => 'Aggiorna tassi di cambio';

  @override
  String get accounts_noAccounts => 'Nessun account';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Tocca + per aggiungere il tuo primo account';

  @override
  String get accounts_fetchingExchangeRates => 'Recupero tassi di cambio…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Tassi di cambio non disponibili (offline). Saldi indicati nella valuta nativa.';

  @override
  String get accounts_unknown => 'Sconosciuto';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Tariffe aggiornate $timeStr · Tocca ↺ per aggiornare';
  }

  @override
  String get accounts_goldCaps => 'ORO';

  @override
  String get accounts_balance => 'Saldo';

  @override
  String get accounts_income => 'Reddito';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Spesa';

  @override
  String get accounts_txs => 'Tx';

  @override
  String get accounts_value => 'Valore';

  @override
  String get accounts_karat => 'Carato';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage puro';
  }

  @override
  String get accounts_weightLabel => 'Peso';

  @override
  String get accounts_perGram => 'Al grammo';

  @override
  String get accounts_bank => 'Banca';

  @override
  String get accounts_cash => 'Contanti';

  @override
  String get accounts_savings => 'Risparmio';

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
  String get accounts_creditCard => 'Carta di credito';

  @override
  String get accounts_eWallet => 'Portafoglio elettronico';

  @override
  String get accounts_gold => 'Oro';

  @override
  String get accounts_editAccount => 'Modifica account';

  @override
  String get accounts_addAccount => 'Aggiungi nuovo account';

  @override
  String get accounts_accountName => 'Nome account';

  @override
  String get accounts_weightInGrams => 'Peso in grammi';

  @override
  String get accounts_initialBalance => 'Saldo iniziale';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Non verrà conteggiato nel totale della schermata iniziale';

  @override
  String get accounts_saveChanges => 'Salva modifiche';

  @override
  String get accounts_addAccountBtn => 'Aggiungi account';

  @override
  String get accounts_fetchingGoldPrice => 'Recupero del prezzo dell\'oro…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Prezzo dell\'oro non disponibile: controlla la connessione';

  @override
  String lended_person_owesYou(Object name) {
    return '$name ti deve';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Devi a $name';
  }

  @override
  String get lended_person_allSettledUp => 'Tutto sistemato';

  @override
  String get lended_person_noRecordsYet => 'Ancora nessun record';

  @override
  String get lended_person_tapPlusToLog =>
      'Tocca + per registrare il denaro prestato o preso in prestito';

  @override
  String get lended_person_name => 'Nome';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Note (facoltativo)';

  @override
  String get lended_person_lent => 'Quaresima';

  @override
  String get lended_person_borrowed => 'In prestito';

  @override
  String get lended_person_overdue => 'In ritardo!';

  @override
  String lended_person_due(Object date) {
    return 'Scadenza $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Promemoria alle $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Autorizzazione di notifica negata. Abilitalo in Impostazioni → App → Costose → Notifiche.';

  @override
  String get lended_person_remindMeAtPrompt => 'Ricordamelo a';

  @override
  String get lended_person_editRecord => 'Modifica record';

  @override
  String get lended_person_addRecord => 'Aggiungi record';

  @override
  String get lended_person_amount => 'Quantità';

  @override
  String lended_person_dueColon(Object date) {
    return 'Scadenza: $date';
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
  String get lended_person_noDueDate => 'Nessuna data di scadenza';

  @override
  String get lended_person_setDueFirst => 'Imposta prima una data di scadenza';

  @override
  String get lended_person_notifiedOnDue =>
      'Riceverai una notifica alla data di scadenza';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Ricevi una notifica quando è dovuto';

  @override
  String get lended_person_thatTimePassed =>
      'Oggi quel momento è già passato: riceverai invece una notifica a breve.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'La notifica viene attivata il $date alle $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Salva modifiche';

  @override
  String get lended_person_addRecordBtn => 'Aggiungi record';

  @override
  String get transactions_searchTransactions => 'Cerca transazioni...';

  @override
  String get transactions_all => 'Tutti';

  @override
  String get transactions_income => 'Reddito';

  @override
  String get transactions_expenses => 'Spese';

  @override
  String get transactions_lent => 'Quaresima';

  @override
  String get transactions_borrowed => 'In prestito';

  @override
  String get transactions_noTransactions => 'Nessuna transazione';

  @override
  String get transactions_tapPlusToAddOne => 'Tocca + per aggiungerne uno';

  @override
  String get transactions_today => 'Oggi';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Ieri';

  @override
  String transactions_lentTo(Object name) {
    return 'Prestato a $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Preso in prestito da $name';
  }

  @override
  String get transactions_unknown => 'Sconosciuto';

  @override
  String transactions_due(Object date) {
    return 'Scade $date';
  }

  @override
  String get transactions_unsettled => 'Instabile';

  @override
  String get onboarding_restoreFailed =>
      'Ripristino non riuscito: il file potrebbe essere danneggiato o non essere un backup Expensy.';

  @override
  String get onboarding_continue => 'Continua';

  @override
  String get onboarding_getStarted => 'Inizia';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Il tuo tracker finanziario personale, offline al 100%.\nHai già un backup da un altro dispositivo o da un\'installazione precedente?';
  }

  @override
  String get onboarding_restoring => 'Ripristino...';

  @override
  String get onboarding_chooseBackupFile => 'Scegli File di backup';

  @override
  String get onboarding_letsGetYouSetUp => 'Iniziamo la configurazione';

  @override
  String get onboarding_yourName => 'Il tuo nome';

  @override
  String get onboarding_accountName => 'Nome account';

  @override
  String get onboarding_bank => 'Banca';

  @override
  String get onboarding_cash => 'Contanti';

  @override
  String get onboarding_savings => 'Risparmio';

  @override
  String get onboarding_credit => 'Credito';

  @override
  String get onboarding_wallet => 'Portafoglio';

  @override
  String get onboarding_startingBalance => 'Saldo iniziale';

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
      'Questo sostituirà TUTTI i tuoi dati attuali con il backup.\nQuesta operazione non può essere annullata.';

  @override
  String get backup_whatsIncluded => 'Cosa è incluso';

  @override
  String get backup_backupDescription =>
      'Ogni backup include tutti i tuoi dati: account, transazioni, pagamenti ricorrenti e la relativa cronologia di pagamenti/salti, budget, elementi della lista dei desideri, persone e record prestati e presi in prestito, risorse, categorie e impostazioni dell\'app.';

  @override
  String get backup_saving => 'Salvataggio in corso...';

  @override
  String get backup_saveBackup => 'Salva backup';

  @override
  String get backup_restoring => 'Ripristino...';

  @override
  String get backup_restoreBackupBtn => 'Ripristina backup';

  @override
  String get backup_restoreWarningText =>
      'Compatibile con i backup di qualsiasi versione dell\'app. I campi mancanti sono riempiti con valori predefiniti sicuri.';

  @override
  String get backup_included => 'incluso';

  @override
  String get backup_accounts => 'Conti';

  @override
  String get backup_transactions => 'Transazioni';

  @override
  String get backup_recurringPayments => 'Pagamenti ricorrenti';

  @override
  String get backup_recurringHistory => 'Storia ricorrente';

  @override
  String get backup_budgets => 'Budget';

  @override
  String get backup_wishlist => 'Lista dei desideri';

  @override
  String get backup_lentPeople => 'Prestato/Preso in prestito — Persone';

  @override
  String get backup_lentRecords => 'Prestato/Preso in prestito — Documenti';

  @override
  String get backup_assets => 'Patrimonio';

  @override
  String get backup_categories => 'Categorie';

  @override
  String get backup_settings => 'Impostazioni';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Backup salvato:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Backup fallito: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return '(aggiornato da v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Dati ripristinati con successo!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Ripristino fallito: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Ripristino non riuscito: il file potrebbe essere danneggiato o non essere un backup Expensy.';

  @override
  String get budget_noBudgetsYet => 'Nessun budget ancora';

  @override
  String get budget_tapToAddBudget =>
      'Tocca + per impostare un limite di spesa per categoria';

  @override
  String get budget_budgeted => 'Budget';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Rimanente da spendere';

  @override
  String get budget_spent => 'Speso';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Oltre il limite';

  @override
  String get budget_unknown => 'Sconosciuto';

  @override
  String get budget_weeklyLabel => 'Settimanale';

  @override
  String get budget_monthlyLabel => 'Mensile';

  @override
  String budget_overAmount(Object amount) {
    return '$amount oltre il limite';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount rimanenti';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent utilizzato';
  }

  @override
  String get budget_editBudget => 'Modifica budget';

  @override
  String get budget_setBudget => 'Aggiungi nuovo budget';

  @override
  String get budget_budgetAmount => 'Importo del bilancio';

  @override
  String budget_previewFor(Object catName) {
    return 'Anteprima per \\\"$catName\\\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Speso: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'su $amount';
  }

  @override
  String get budget_saveChanges => 'Salva modifiche';

  @override
  String get budget_budget => 'Bilancio';

  @override
  String get budget_rollover => 'Riporto (Busta)';

  @override
  String get budget_rolloverDesc =>
      'Riporta le eccedenze o i disavanzi inutilizzati al periodo successivo';

  @override
  String get budget_rolloverBadge => 'Riporto';

  @override
  String budget_base(Object amount) {
    return 'Base: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Riporto ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Totale disponibile: $amount';
  }

  @override
  String get budget_lastWeek => 'Settimana scorsa';

  @override
  String get pacing_dailyBudget => 'Spesa sicura';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Spesa sicura: $amount/giorno ($days giorni rimasti)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Ritmo elevato — limita a $amount/giorno';
  }

  @override
  String get pacing_overPaced =>
      'Avviso ritmo — rallenta per rispettare il budget';

  @override
  String get pacing_budgetExhausted =>
      'Budget raggiunto — nessun margine giornaliero rimasto';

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
  String get pacing_onTrack => 'In linea';

  @override
  String get pacing_fast => 'Ritmo elevato';

  @override
  String get pacing_alert => 'Avviso ritmo';

  @override
  String pacing_daysLeft(Object days) {
    return '$days giorni rimasti';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Tocca per impostare i limiti di budget →';

  @override
  String get pacing_dailyAvgPace => 'Ritmo giornaliero';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / giorno';
  }

  @override
  String get calendar_title => 'Calendario finanziario';

  @override
  String get calendar_subtitle => 'Mappa termica delle spese e scadenze';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count giorni senza spese';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Giorno a zero spese!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Ottima disciplina finanziaria senza spese per oggi.';

  @override
  String get calendar_billsDue => 'Bollette e abbonamenti in scadenza';

  @override
  String get calendar_loansDue => 'Rate del prestito in scadenza';

  @override
  String get calendar_forwardBills => 'Bollette e abbonamenti';

  @override
  String get calendar_forwardLoans => 'Rate del prestito';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Rimborsi attesi';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transazioni ($count)';
  }

  @override
  String get calendar_noActivity =>
      'Nessuna transazione o impegno per questa data';

  @override
  String get calendar_today => 'Oggi';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Media giornaliera: $amount';
  }

  @override
  String get wrapped_title => 'Riepilogo Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Il tuo riepilogo di $month è pronto!';
  }

  @override
  String get wrapped_bannerSub =>
      'Tocca per esplorare la tua storia finanziaria mensile';

  @override
  String get wrapped_theBigPicture => 'Il quadro generale';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Ecco come si è mosso il tuo denaro a $month';
  }

  @override
  String get wrapped_totalInflow => 'Entrate totali';

  @override
  String get wrapped_totalOutflow => 'Uscite totali';

  @override
  String get wrapped_netSavings => 'Risparmio netto';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Tasso di risparmio: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Dove sono finiti?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'La tua categoria di spesa principale è stata $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent della tua spesa totale';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Spesa più grande';

  @override
  String get wrapped_biggestSplurgeSub => 'La tua spesa più grande del mese';

  @override
  String get wrapped_noSplurge =>
      'Nessuna spesa! Non hai avuto uscite questo mese.';

  @override
  String get wrapped_heroHabitTitle => 'Abitudine virtuosa';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count giorni a spesa zero';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Hai raggiunto $count giorni a spesa zero. Straordinaria disciplina finanziaria!';
  }

  @override
  String get wrapped_receiptTitle => 'Rendiconto mensile';

  @override
  String get wrapped_obscureToggle => 'Nascondi importi per condividere';

  @override
  String get wrapped_showToggle => 'Mostra importi';

  @override
  String get wrapped_replay => 'Rivedi storia';

  @override
  String get insights_other => 'Altro';

  @override
  String get insights_noDataYet => 'Nessun dato ancora';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Aggiungi alcune transazioni per visualizzare gli approfondimenti';

  @override
  String get insights_thisMonthVsLastMonth =>
      'Questo mese contro il mese scorso';

  @override
  String get insights_dailyAverage => 'Media giornaliera';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'al giorno · in base a $days giorni di questo mese';
  }

  @override
  String get insights_incomeVsExpenses => 'Entrate vs uscite';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Entrate $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Spese $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent risparmiato questo mese';
  }

  @override
  String get insights_topSpendingCategories => 'Principali categorie di spesa';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent del totale';
  }

  @override
  String get insights_biggestExpenseThisMonth =>
      'La spesa più grande di questo mese';

  @override
  String get insights_categoryTrends =>
      'Tendenze delle categorie (rispetto al mese scorso)';

  @override
  String get insights_12MonthTrend => 'Tendenza su 12 mesi';

  @override
  String get insights_incomeLabel => 'Reddito';

  @override
  String get insights_expensesLabel => 'Spese';

  @override
  String get categories_expenseLabel => 'Spesa';

  @override
  String get categories_incomeLabel => 'Reddito';

  @override
  String get categories_editCategory => 'Modifica categoria';

  @override
  String get categories_addCategory => 'Aggiungi categoria';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Nome della categoria';

  @override
  String get categories_saveChanges => 'Salva modifiche';

  @override
  String get statistics_other => 'Altro';

  @override
  String get statistics_allAccounts => 'Tutti gli account';

  @override
  String get statistics_income => 'Reddito';

  @override
  String get statistics_expenses => 'Spese';

  @override
  String get statistics_expense => 'Spesa';

  @override
  String get statistics_net => 'Netto';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'Panoramica di 6 mesi · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Panoramica di 6 mesi';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent del budget';
  }

  @override
  String get add_transaction_editTransaction => 'Modifica transazione';

  @override
  String get add_transaction_addTransaction => 'Inserisci la transazione';

  @override
  String get add_transaction_amount => 'Importo';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount saranno addebitati su $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'conto';

  @override
  String get add_transaction_descriptionOptional => 'Descrizione (facoltativa)';

  @override
  String get add_transaction_noteOptional => 'Nota (facoltativa)';

  @override
  String get add_transaction_saveChanges => 'Salva modifiche';

  @override
  String get more_statistics => 'Statistiche';

  @override
  String get more_statisticsSub => 'Grafici e riepilogo mensile';

  @override
  String get more_insights => 'Approfondimenti';

  @override
  String get more_insightsSub => 'Tendenze, medie e analisi di categoria';

  @override
  String get more_currencyConverter => 'Convertitore di valuta';

  @override
  String get more_currencyConverterSub => 'Converti istantaneamente tra valute';

  @override
  String get more_wishlist => 'Lista dei desideri';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Soldi prestati';

  @override
  String more_lentMoneySub(Object count) {
    return '$count in sospeso';
  }

  @override
  String get more_assets => 'Patrimonio';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beni',
      one: '1 bene',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Categorie';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Transazioni di esportazione';

  @override
  String get more_exportTransactionsSub => 'Salva come Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Backup e ripristino';

  @override
  String get more_backupRestoreSub => 'Salva o carica i tuoi dati';

  @override
  String get more_settings => 'Impostazioni';

  @override
  String get more_settingsSub => 'Tema, valuta e preferenze';

  @override
  String get more_sectionTools => 'Strumenti finanziari';

  @override
  String get more_sectionAnalytics => 'Analisi e Statistiche';

  @override
  String get more_sectionPreferences => 'Preferenze e Dati';

  @override
  String home_greeting(Object name) {
    return 'Ciao, $name 👋';
  }

  @override
  String get home_there => 'lì';

  @override
  String get home_income => 'Reddito';

  @override
  String get home_expenses => 'Spese';

  @override
  String get home_net => 'Netto';

  @override
  String get wishlist_noItems => 'Nessun articolo nella lista dei desideri';

  @override
  String get wishlist_noItemsSub =>
      'Tocca + per aggiungere gli elementi che stai salvando per';

  @override
  String get wishlist_editItem => 'Modifica elemento';

  @override
  String get wishlist_addWishlistItem =>
      'Aggiungi articolo alla lista dei desideri';

  @override
  String get wishlist_itemName => 'Nome elemento';

  @override
  String get wishlist_targetPrice => 'Prezzo indicativo';

  @override
  String get wishlist_priorityLow => 'Basso';

  @override
  String get wishlist_priorityMedium => 'Medio';

  @override
  String get wishlist_priorityHigh => 'Alto';

  @override
  String get wishlist_notesOptional => 'Note (facoltativo)';

  @override
  String get wishlist_saveChanges => 'Salva modifiche';

  @override
  String get wishlist_addItem => 'Aggiungi elemento';

  @override
  String get wishlist_fundThisItem => 'Fanzia articolo';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent finanziato ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved =>
      'Obiettivo raggiunto — pronto per l\'acquisto!';

  @override
  String get wishlist_buyNow => 'Acquista ora';

  @override
  String get wishlist_purchaseTitle => 'Acquista articolo dei desideri';

  @override
  String get wishlist_purchasePrompt =>
      'Vuoi registrare una spesa e scalare l\'importo da un conto?';

  @override
  String get wishlist_recordAndDeduct => 'Registra e scala';

  @override
  String get wishlist_markPurchasedOnly => 'Segna solo come acquistato';

  @override
  String wishlist_itemPurchased(String name) {
    return '\"$name\" segnato come acquistato!';
  }

  @override
  String get wishlist_viewGoal => 'Visualizza obiettivo di risparmio';

  @override
  String savings_linkedWishlist(String item) {
    return 'Collegato alla lista desideri: $item';
  }

  @override
  String get lended_theyOweMe => 'Sono in debito con me';

  @override
  String get lended_iOweThem => 'Glielo devo';

  @override
  String get lended_net => 'Netto';

  @override
  String get lended_noOneYet => 'Ancora nessuno';

  @override
  String get lended_noOneYetSub =>
      'Tocca + per aggiungere una persona a cui fai o da cui prendi in prestito';

  @override
  String get lended_owesYou => 'Ti devo';

  @override
  String get lended_youOwe => 'Sei in debito con';

  @override
  String get lended_settledUp => 'Sistemato';

  @override
  String get lended_noActiveRecords => 'Nessun record attivo';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci attive',
      one: '1 voce attiva',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Modifica persona';

  @override
  String get lended_addPerson => 'Aggiungi persona';

  @override
  String get lended_name => 'Nome';

  @override
  String get lended_notesOptional => 'Note (facoltativo)';

  @override
  String get lended_saveChanges => 'Salva modifiche';

  @override
  String get assets_totalAssets => 'Totale attivo';

  @override
  String get assets_items => 'Elementi';

  @override
  String get assets_noAssetsYet => 'Ancora nessuna risorsa';

  @override
  String get assets_noAssetsYetSub =>
      'Tocca + per aggiungere un prodotto o una risorsa';

  @override
  String get assets_editAsset => 'Modifica risorsa';

  @override
  String get assets_addAsset => 'Aggiungi risorsa';

  @override
  String get assets_productAssetName => 'Nome prodotto/risorsa';

  @override
  String get assets_value => 'Valore';

  @override
  String get assets_notesOptional => 'Note (facoltativo)';

  @override
  String get assets_saveChanges => 'Salva modifiche';

  @override
  String get currency_converter_loadingRates => 'Caricamento tassi di cambio…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Tassi di cambio non disponibili. Connettiti a Internet e sincronizza.';

  @override
  String get currency_converter_rateAgeJustNow => 'Proprio adesso';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return '$minutes min fa';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return '$hours ore fa';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return '$days giorni fa';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Conversioni comuni da $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'Da ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'A ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Tassi di cambio non caricati: l\'importo verrà trasferito così com\'è';

  @override
  String get transfer_amount => 'Importo';

  @override
  String get transfer_noteOptional => 'Nota (facoltativa)';

  @override
  String get export_from => 'Da';

  @override
  String get export_to => 'A';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transazioni nell\'intervallo',
      one: '1 transazione nell\'intervallo',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Salvato: $path';
  }

  @override
  String get export_complete => 'Esportazione completata';

  @override
  String get export_exporting => 'Esportazione...';

  @override
  String get export_exportAsExcel => 'Esporta come Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'Eliminare \"$name\"? Azione irreversibile.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Cerca per codice o nome...';

  @override
  String get accounts_accounts => 'Conti';

  @override
  String get accounts_totalBalance => 'Saldo Totale';

  @override
  String get accounts_excluded => 'Escluso';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Prezzo dell\'oro non ancora caricato. Attendi un momento e riprova.';

  @override
  String get accounts_accountType => 'Tipo di Conto';

  @override
  String get accounts_currency => 'Valuta';

  @override
  String get accounts_goldPurityKarat => 'Purezza Oro (Carati)';

  @override
  String get accounts_weight => 'Peso';

  @override
  String get accounts_excludeFromTotalBala => 'Escludi dal Saldo Totale';

  @override
  String get accounts_dontLinkToCard => 'Non collegare alla carta';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Gestisci il saldo manualmente e impedisci il collegamento delle carte';

  @override
  String get accounts_color => 'Colore';

  @override
  String get accounts_liveGoldValue => 'Valore dell\'Oro in Tempo Reale';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Inserisci il peso sopra per vedere il valore';

  @override
  String get add_transaction_expense => 'Spesa';

  @override
  String get add_transaction_income => 'Entrata';

  @override
  String get add_transaction_account => 'Conto';

  @override
  String get add_transaction_category => 'Categoria';

  @override
  String get assets_assets => 'Asset';

  @override
  String get backup_restoreBackup => 'Ripristinare il backup?';

  @override
  String get backup_cancel => 'Annulla';

  @override
  String get backup_replaceData => 'Sostituisci Dati';

  @override
  String get backup_backupRestore => 'Backup e Ripristino';

  @override
  String get backup_everythingAlways => 'Tutto, sempre';

  @override
  String get backup_createBackup => 'Crea Backup';

  @override
  String get backup_saveAsJson => 'Salva come JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Esporta TUTTI i dati dell\'app in un file portatile';

  @override
  String get backup_restoreBackup_ => 'Ripristina Backup';

  @override
  String get backup_loadFromJson => 'Carica da JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Sceglie un file di backup e lo ripristina';

  @override
  String get backup_thisOverwritesAllCur =>
      'Questo sovrascriverà TUTTI i dati attuali.';

  @override
  String get budget_budgets => 'Budget';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Fuori budget';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Questa categoria ha già un budget. Tocca per modificare.';

  @override
  String get budget_period => 'Periodo';

  @override
  String get budget_monthly => 'Mensile';

  @override
  String get budget_weekly => 'Settimanale';

  @override
  String get budget_category => 'Categoria';

  @override
  String get categories_categories => 'Categorie';

  @override
  String get categories_expense => 'Spesa';

  @override
  String get categories_income => 'Entrata';

  @override
  String get categories_color => 'Colore';

  @override
  String get categories_icon => 'Icona';

  @override
  String get categories_autoBasedOnName => 'Auto (basato sul nome)';

  @override
  String get categories_expenseCategories => 'Categorie Spese';

  @override
  String get categories_incomeCategories => 'Categorie Entrate';

  @override
  String get currency_converter_currencyConverter => 'Convertitore di Valute';

  @override
  String get currency_converter_amount => 'Importo';

  @override
  String get currency_converter_convertedTo => 'Convertito in';

  @override
  String get export_exportTransactions => 'Esporta Transazioni';

  @override
  String get export_dateRange => 'Intervallo di Date';

  @override
  String get export_formatExcelXlsx => 'Formato: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Esporta come report PDF';

  @override
  String get export_formatPdf => 'Formato: Report finanziario PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Generazione PDF in corso...';

  @override
  String get export_pdfTitle => 'Report Finanziario';

  @override
  String get export_pdfSummary => 'Riepilogo esecutivo';

  @override
  String get export_pdfInflow => 'Entrate totali';

  @override
  String get export_pdfOutflow => 'Uscite totali';

  @override
  String get export_pdfNet => 'Risparmio netto';

  @override
  String get export_pdfSavingsRate => 'Tasso di risparmio';

  @override
  String get export_pdfCategoryBreakdown => 'Dettaglio categorie';

  @override
  String get export_pdfTransactions => 'Transazioni dettagliate';

  @override
  String get export_pdfNetWorthBreakdown => 'Attività e passività';

  @override
  String get export_pdfShare => 'Condividi report';

  @override
  String get export_pdfPrint => 'Stampa / Anteprima';

  @override
  String get export_pdfGeneratedBy => 'Generato da Expensy • Privato & Offline';

  @override
  String get home_totalBalance => 'Saldo Totale';

  @override
  String get home_accounts => 'Conti';

  @override
  String get home_recentTransactions => 'Transazioni Recenti';

  @override
  String get home_noTransactionsYet => 'Ancora nessuna transazione';

  @override
  String get home_add => 'Aggiungi';

  @override
  String get home_goodMorning => 'Buongiorno';

  @override
  String get home_goodAfternoon => 'Buon pomeriggio';

  @override
  String get home_goodEvening => 'Buonasera';

  @override
  String get home_transferAction => 'Trasferisci';

  @override
  String get home_converterAction => 'Convertitore';

  @override
  String get home_insightsAction => 'Analisi';

  @override
  String get home_calendarAction => 'Calendario';

  @override
  String get home_forecastAction => 'Previsioni';

  @override
  String get home_manage => 'Gestisci';

  @override
  String get home_seeAll => 'Vedi tutti';

  @override
  String get home_addAccount => 'Aggiungi conto';

  @override
  String get home_cards => 'Carte';

  @override
  String get home_addCard => 'Aggiungi carta';

  @override
  String get home_monthlyOverview => 'Panoramica mensile';

  @override
  String get home_savingsRate => 'Tasso di risparmio';

  @override
  String get insights_insights => 'Statistiche Dettagliate';

  @override
  String get lended_person_deletePerson => 'Elimina persona';

  @override
  String get lended_person_editPerson => 'Modifica Persona';

  @override
  String get lended_person_color => 'Colore';

  @override
  String get lended_person_saveChanges => 'Salva Modifiche';

  @override
  String get lended_person_settled => 'SALDATO';

  @override
  String get lended_person_settle => 'Salda';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Imposta prima una data di scadenza per attivare i promemoria.';

  @override
  String get lended_person_iLent => 'Ho Prestato';

  @override
  String get lended_person_iBorrowed => 'Ho Preso in Prestito';

  @override
  String get lended_person_accountOptional => 'Conto (opzionale)';

  @override
  String get lended_person_dueDateReminder => 'Promemoria Scadenza';

  @override
  String get lended_person_remindMeAt => 'Ricordamelo alle';

  @override
  String get lended_person_active => 'Attivo';

  @override
  String get lended_person_settled_ => 'Saldato';

  @override
  String get lended_lentMoney => 'Denaro Prestato';

  @override
  String get lended_overdue => 'IN RITARDO';

  @override
  String get lended_color => 'Colore';

  @override
  String get more_more => 'Altro';

  @override
  String get onboarding_back => 'Indietro';

  @override
  String get onboarding_welcomeToExpensy => 'Benvenuto in Expensy!';

  @override
  String get onboarding_restoreABackup => 'Ripristina un Backup';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Carica un file JSON Expensy salvato in precedenza';

  @override
  String get onboarding_or => 'oppure';

  @override
  String get onboarding_startFresh => 'Inizia da Zero';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Per prima cosa, come dovremmo chiamarti?';

  @override
  String get onboarding_defaultCurrency => 'Valuta Predefinita';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Verrà utilizzata in tutta l\'app.\nPuoi cambiarla in seguito nelle Impostazioni.';

  @override
  String get onboarding_searchAllCurrencies => 'Cerca tutte le valute';

  @override
  String get onboarding_yourFirstAccount => 'Il Tuo Primo Conto';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Imposta il tuo conto principale per iniziare a monitorare.';

  @override
  String get onboarding_accountType => 'Tipo di Conto';

  @override
  String get onboarding_currency => 'Valuta';

  @override
  String get onboarding_color => 'Colore';

  @override
  String get recurring_recurring => 'Ricorrente';

  @override
  String get recurring_income => 'ENTRATA';

  @override
  String recurring_2D(String days) {
    return '−2g';
  }

  @override
  String get recurring_skipNextPayment => 'Saltare il prossimo pagamento?';

  @override
  String get recurring_cancel => 'Annulla';

  @override
  String get recurring_skip => 'Salta';

  @override
  String get recurring_noHistoryYet => 'Ancora nessuna cronologia';

  @override
  String get recurring_expense => 'Spesa';

  @override
  String get recurring_income_ => 'Entrata';

  @override
  String get recurring_every => 'Ogni ';

  @override
  String get recurring_days => 'Giorni';

  @override
  String get recurring_weeks => 'Settimane';

  @override
  String get recurring_months => 'Mesi';

  @override
  String get recurring_years => 'Anni';

  @override
  String get recurring_payments => 'Pagamenti';

  @override
  String get recurring_totalCost => 'Costo Totale';

  @override
  String get recurring_account => 'Conto';

  @override
  String get recurring_category => 'Categoria';

  @override
  String get recurring_paymentReminder => 'Promemoria di Pagamento';

  @override
  String get recurring_notificationWillFire =>
      'La notifica scatterà alla prossima data di scadenza a quest\'ora.';

  @override
  String get recurring_remind2DaysBefore => 'Ricorda 2 giorni prima';

  @override
  String get statistics_statistics => 'Statistiche';

  @override
  String get statistics_expensesByCategory => 'Spese per Categoria';

  @override
  String get transactions_transactions => 'Transazioni';

  @override
  String get transactions_settled => 'Saldato';

  @override
  String get transfer_transfer => 'Trasferimento';

  @override
  String get transfer_from => 'DA';

  @override
  String get transfer_to => 'A';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Inserisci un importo per vedere la conversione';

  @override
  String get wishlist_wishlist => 'Lista dei Desideri';

  @override
  String get wishlist_priority => 'Priorità';

  @override
  String get shared_widgets_delete => 'Eliminare?';

  @override
  String get shared_widgets_cancel => 'Annulla';

  @override
  String get shared_widgets_delete_ => 'Elimina';

  @override
  String get shared_widgets_none => 'Nessuno';

  @override
  String get shared_widgets_selectCurrency => 'Seleziona Valuta';

  @override
  String get main_home => 'Inizio';

  @override
  String get main_transactions => 'Transazioni';

  @override
  String get main_recurring => 'Ricorrente';

  @override
  String get main_accounts => 'Conti';

  @override
  String get main_budgets => 'Budget';

  @override
  String get main_more => 'Altro';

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
  String get onboarding_chooseLanguage => 'Scegli la lingua';

  @override
  String get error_required => 'Questo campo è obbligatorio';

  @override
  String recurring_subscriptions(Object count) {
    return 'Abbonamenti ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Rate ($count)';
  }

  @override
  String get recurring_recurringType => 'Tipo ricorrente';

  @override
  String get recurring_subscription => 'Sottoscrizione';

  @override
  String get recurring_installment => 'Rata';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Le rate devono avere una data di pagamento finale.';

  @override
  String get backup_importFromOtherApps => 'Importa da altre app';

  @override
  String get backup_importDescription => 'Importa dati dalle app supportate';

  @override
  String get backup_importFromGreenStash => 'Importa da GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Backup automatico';

  @override
  String get backup_dailyAutoBackup => 'Backup automatico giornaliero';

  @override
  String backup_runsDailyAt(String time) {
    return 'Viene eseguito ogni giorno alle $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Ultimo backup: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Salvataggio in: $path';
  }

  @override
  String get backup_changeTime => 'Cambia orario';

  @override
  String get backup_changeFolder => 'Cambia cartella';

  @override
  String get budget_budgetsAndGoals => 'Budget e obiettivi';

  @override
  String get onboarding_restoreGreenStash => 'Ripristina da GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Obiettivo non trovato';

  @override
  String get savings_savedSoFar => 'Salvato finora';

  @override
  String get savings_target => 'Obiettivo';

  @override
  String savings_targetDate(String date) {
    return 'Data obiettivo: $date';
  }

  @override
  String get savings_contribute => 'Contribuisci';

  @override
  String get savings_withdraw => 'Ritiro';

  @override
  String get savings_noAccounts =>
      'Nessun account disponibile. Aggiungi prima un account.';

  @override
  String get settings_budgetAlerts => 'Avvisi sul budget';

  @override
  String get settings_budgetAlertsSub =>
      'Avvisa quando viene raggiunto un budget o un obiettivo';

  @override
  String get settings_dailyReminder => 'Promemoria quotidiano';

  @override
  String get settings_dailyReminderSub =>
      'Ricorda di registrare le transazioni ogni giorno';

  @override
  String get settings_reminderTime => 'Orario del promemoria';

  @override
  String get settings_hapticFeedback => 'Feedback tattile';

  @override
  String get settings_hapticFeedbackSub => 'Vibra nelle interazioni';

  @override
  String get savings_saveGoal => 'Salva obiettivo';

  @override
  String get more_loans => 'Prestiti';

  @override
  String more_loansSub(num count) {
    return 'Prestiti attivi';
  }

  @override
  String get loans_title => 'Prestiti';

  @override
  String get loans_addLoan => 'Aggiungi prestito';

  @override
  String get loans_editLoan => 'Modifica prestito';

  @override
  String get loans_loanName => 'Nome prestito';

  @override
  String get loans_amount => 'Importo';

  @override
  String get loans_startDate => 'Data inizio';

  @override
  String get loans_endDate => 'Data fine';

  @override
  String get loans_interestRateOptional => 'Tasso di interesse (Opzionale)';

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
  String get loans_account => 'Conto collegato';

  @override
  String get loans_monthlyPayment => 'Pagamento mensile';

  @override
  String get loans_totalPayable => 'Totale da pagare';

  @override
  String get loans_remaining => 'Rimanente';

  @override
  String get loans_paid => 'Pagato';

  @override
  String get loans_logPayment => 'Registra pagamento';

  @override
  String get loans_paymentReminder => 'Promemoria pagamento';

  @override
  String get loans_reminderDay => 'Giorno promemoria';

  @override
  String get loans_notes => 'Note';

  @override
  String get loans_saveLoan => 'Salva prestito';

  @override
  String get loans_deleteLoan => 'Elimina prestito';

  @override
  String get loans_settled => 'Saldato';

  @override
  String loans_durationMonths(num count) {
    return 'Mesi';
  }

  @override
  String get loans_paymentHistory => 'Cronologia pagamenti';

  @override
  String get loans_noPayments => 'Nessun pagamento ancora registrato';

  @override
  String get loans_outstandingDebt => 'Debito residuo';

  @override
  String get loans_monthlyObligation => 'Impegno mensile';

  @override
  String get insights_loans => 'Prestiti';

  @override
  String get backup_loans => 'Prestiti';

  @override
  String get backup_loanPayments => 'Pagamenti prestiti';

  @override
  String get more_yearlyAnalysis => 'Analisi annuale';

  @override
  String get more_yearlyAnalysisSub =>
      'Previsione flusso di cassa mese per mese';

  @override
  String get yearly_title => 'Analisi annuale';

  @override
  String get yearly_recurringExp => 'Spese ricorrenti';

  @override
  String get yearly_recurringInc => 'Entrate ricorrenti';

  @override
  String get yearly_loans => 'Pagamenti prestiti';

  @override
  String get yearly_borrowed => 'Debiti in scadenza';

  @override
  String get yearly_lentDue => 'Crediti da incassare';

  @override
  String get yearly_inflow => 'Entrate';

  @override
  String get yearly_outflow => 'Uscite';

  @override
  String get yearly_netFlow => 'Flusso netto';

  @override
  String get yearly_totalInflow => 'Entrate totali';

  @override
  String get yearly_totalOutflow => 'Uscite totali';

  @override
  String get yearly_netCashFlow => 'Flusso di cassa netto';

  @override
  String get yearly_noData => 'Nessuna attività prevista';

  @override
  String get yearly_noDataSub =>
      'Aggiungi pagamenti ricorrenti o prestiti per vedere le previsioni';

  @override
  String get budget_addBudget => 'Aggiungi budget';

  @override
  String get budget_addGoal => 'Aggiungi obiettivo di risparmio';

  @override
  String get add_transaction_possibleDuplicate => 'Possibile duplicato';

  @override
  String get add_transaction_goBack => 'Torna indietro';

  @override
  String get add_transaction_saveAnyway => 'Salva comunque';

  @override
  String get loans_confirmDeleteLoan =>
      'Sei sicuro di voler eliminare questo prestito e tutti i relativi pagamenti?';

  @override
  String get loans_deletePayment => 'Elimina pagamento';

  @override
  String get loans_confirmDeletePayment =>
      'Sei sicuro di voler eliminare questo record di pagamento?';

  @override
  String get split_transactions_title => 'Dividi categorie';

  @override
  String get split_transactions_badge => 'Diviso';

  @override
  String get split_transactions_addSplit => 'Aggiungi divisione';

  @override
  String get split_transactions_removeSplit => 'Rimuovi divisione';

  @override
  String get split_transactions_allocated => 'Allocato';

  @override
  String get split_transactions_remaining => 'Rimanente';

  @override
  String get split_transactions_fillRemaining => 'Riempi rimanente';

  @override
  String get split_transactions_breakdown => 'Dettaglio suddivisione';

  @override
  String get split_transactions_mismatchError =>
      'Gli importi suddivisi devono corrispondere all\'importo totale.';

  @override
  String get netWorth_title => 'Patrimonio netto';

  @override
  String get netWorth_subtitle =>
      'Monitora attività, passività e patrimonio nel tempo';

  @override
  String get netWorth_current => 'Patrimonio netto attuale';

  @override
  String get netWorth_trend => 'Andamento del patrimonio netto';

  @override
  String get netWorth_totalAssets => 'Attività totali';

  @override
  String get netWorth_totalLiabilities => 'Passività totali';

  @override
  String get netWorth_liquidCash => 'Contanti e conti bancari';

  @override
  String get netWorth_goldValuation => 'Oro fisico';

  @override
  String get netWorth_fixedAssets => 'Proprietà e investimenti';

  @override
  String get netWorth_moneyLent => 'Denaro prestato (Crediti)';

  @override
  String get netWorth_creditDebt => 'Carte di credito e scoperto';

  @override
  String get netWorth_loanDebt => 'Prestiti da rimborsare';

  @override
  String get netWorth_moneyBorrowed => 'Denaro preso in prestito (Debiti)';

  @override
  String get netWorth_assetBreakdown => 'Dettaglio delle attività';

  @override
  String get netWorth_liabilityBreakdown => 'Dettaglio delle passività';

  @override
  String get netWorth_noHistory =>
      'La cronologia del patrimonio netto si accumulerà automaticamente nel tempo.';

  @override
  String get netWorth_debtRatio => 'Rapporto di indebitamento';

  @override
  String get netWorth_quickActions => 'Azioni rapide';

  @override
  String get netWorth_history => 'Cronologia snapshot';

  @override
  String get creditCard_utilization => 'Utilizzo del credito';

  @override
  String get creditCard_availableCredit => 'Disponibile';

  @override
  String get creditCard_limit => 'Limite';

  @override
  String get creditCard_statementBalance => 'Saldo estratto conto';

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
  String get creditCard_unbilledBalance => 'Non fatturato';

  @override
  String get creditCard_payBill => 'Paga conto carta';

  @override
  String get creditCard_allCaughtUp => 'Tutto in regola! Nessun saldo dovuto';

  @override
  String get creditCard_payBillTitle => 'Paga estratto conto carta';

  @override
  String get creditCard_payFromAccount => 'Paga dal conto';

  @override
  String get creditCard_paymentAmount => 'Importo pagamento';

  @override
  String get creditCard_fullStatement => 'Saldo estratto conto';

  @override
  String get creditCard_fullBalance => 'Saldo totale';

  @override
  String get creditCard_minPayment => 'Pagamento minimo';

  @override
  String get creditCard_customAmount => 'Importo personalizzato';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Pagati $amount per $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'L\'importo supera il saldo disponibile';

  @override
  String get creditCard_invalidAmount =>
      'Inserisci un importo di pagamento valido';

  @override
  String get onboarding_skipForNow => 'Salta per ora';

  @override
  String get onboarding_addCard => 'Aggiungi una carta';

  @override
  String get onboarding_skipCardDesc =>
      'Puoi saltare questo passaggio se non desideri aggiungere una carta adesso.';

  @override
  String get onboarding_cardNameLabel => 'Nome della carta (es. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Carta di debito';

  @override
  String get onboarding_creditLimit => 'Limite di credito';

  @override
  String get onboarding_amountUsed => 'Importo utilizzato';

  @override
  String get accounts_cardHolderOptional => 'Titolare della carta (Opzionale)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Ultime 4 cifre';
  }

  @override
  String get accounts_expiryDate => 'Data di scadenza (MM/AA)';

  @override
  String get accounts_creditLimitOptional => 'Limite di credito (Opzionale)';

  @override
  String get accounts_minPaymentOptional => 'Pagamento minimo (Opzionale)';

  @override
  String get accounts_statementDayOptional =>
      'Giorno estratto conto (Opzionale)';

  @override
  String accounts_statementDayExample(String day) {
    return 'es. 20';
  }

  @override
  String get accounts_dueDayOptional => 'Giorno di scadenza (Opzionale)';

  @override
  String accounts_dueDayExample(String day) {
    return 'es. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Conto bancario collegato (Opzionale)';

  @override
  String get accounts_excludeCardBalance =>
      'Escludi saldo carta dal saldo del conto';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'Il saldo di questa carta non verrà aggiunto al conto bancario collegato.';

  @override
  String get accounts_cardHolderHeader => 'TITOLARE';

  @override
  String get accounts_expHeader => 'SCAD';

  @override
  String get accounts_notifyOnDueDate =>
      'Riceverai una notifica alla data di scadenza';

  @override
  String get accounts_notifyWhenDue =>
      'Ricevi una notifica alla scadenza del pagamento';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Ricevi un promemoria 2 giorni prima della scadenza';

  @override
  String get accounts_targetSaved => 'Obiettivo / Risparmiato';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Cambia categoria';

  @override
  String get transactions_deleteSelected => 'Elimina selezionati';

  @override
  String get transactions_advancedFilters => 'Filtri avanzati';

  @override
  String get transactions_clearAll => 'Cancella tutto';

  @override
  String get transactions_amountRange => 'Intervallo importo';

  @override
  String get transactions_minAmount => 'Importo minimo';

  @override
  String get transactions_maxAmount => 'Importo massimo';

  @override
  String get transactions_applyFilters => 'Applica filtri';

  @override
  String get presets_new => 'Nuovo';

  @override
  String get presets_presetName => 'Nome modello (es. Caffè mattutino)';

  @override
  String get presets_defaultAmount => 'Importo predefinito';

  @override
  String get savings_goalName => 'Nome obiettivo';

  @override
  String get savings_goalNameHint => 'es. Nuova auto, Vacanze';

  @override
  String get savings_targetAmount => 'Importo obiettivo';

  @override
  String get savings_targetDateOptional => 'Data obiettivo (Opzionale)';

  @override
  String get savings_selectDate => 'Seleziona data';

  @override
  String get savings_amountRequired => 'L\'importo è obbligatorio';

  @override
  String get savings_noteOptional => 'Nota (Opzionale)';

  @override
  String get loans_skipInstallment => 'Saltare la prossima rata del prestito?';

  @override
  String get recurring_confirmDelete =>
      'Sei sicuro di voler eliminare questo pagamento ricorrente?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Report PDF';

  @override
  String get export_pdfNoTransactions =>
      'Nessuna transazione registrata in questo intervallo di date.';

  @override
  String get savings_saved => 'Risparmiato';

  @override
  String get export_pdfDate => 'Data';

  @override
  String get export_pdfDescription => 'Descrizione';

  @override
  String get accounts_noCardsYet => 'Nessuna carta';

  @override
  String get accounts_tapToAddCard =>
      'Tocca + per aggiungere la tua prima carta';

  @override
  String get savings_noGoalsYet => 'Nessun obiettivo di risparmio';

  @override
  String get savings_tapToAddGoal => 'Tocca + per impostare un nuovo obiettivo';

  @override
  String get netWorth_recordSnapshot => 'Registra istantanea';

  @override
  String get netWorth_snapshotRecorded => 'Istantanea registrata';

  @override
  String get savings_noContributionsYet => 'Nessun contributo finora';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Chiude il ciclo di fatturazione dell\'estratto conto attuale';

  @override
  String get creditCard_clearsTotalDebt =>
      'Estingue completamente l\'intero debito della carta';

  @override
  String get creditCard_requiredMinPayment => 'Pagamento minimo richiesto';

  @override
  String get creditCard_specifyCustomAmount =>
      'Specifica importo di pagamento personalizzato';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" eliminato';
  }

  @override
  String get common_accountDeleted => 'Conto eliminato';

  @override
  String get common_cardDeleted => 'Carta eliminata';

  @override
  String get common_transactionDeleted => 'Transazione eliminata';

  @override
  String get common_recordDeleted => 'Record eliminato';

  @override
  String get common_paymentDeleted => 'Pagamento eliminato';

  @override
  String get loans_skippedInstallment => 'Rata del prestito saltata';

  @override
  String loans_loggedPayment(String amount) {
    return 'Pagamento di $amount registrato';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Autorizzazione notifiche richiesta';

  @override
  String get creditCard_selectFundingAccount =>
      'Seleziona un conto di addebito';

  @override
  String get presets_presetUpdated => 'Preimpostazione aggiornata';

  @override
  String get presets_presetAdded => 'Preimpostazione aggiunta';

  @override
  String get presets_presetDeleted => 'Preimpostazione eliminata';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText elementi eliminati',
      one: '1 elemento eliminato',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Almeno 2 categorie richieste per la suddivisione.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Ogni elemento suddiviso deve avere una categoria e un importo > 0.';
  }

  @override
  String get presets_addQuickPresets => 'Aggiungi modelli rapidi a 1 tocco';

  @override
  String get presets_quickPresetsDesc =>
      'Registra caffè frequenti, tragitti o pasti con un solo tocco';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Registrato $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Crea preimpostazione';

  @override
  String get presets_editQuickPreset => 'Modifica modello rapido';

  @override
  String get presets_newQuickPreset => 'Nuovo modello rapido';

  @override
  String get savings_addContribution => 'Aggiungi contributo';

  @override
  String get savings_withdrawFromGoal => 'Preleva dall\'obiettivo';

  @override
  String get savings_contribution => 'Contributo';

  @override
  String get savings_withdrawal => 'Prelievo';

  @override
  String get savings_unknownAccount => 'Conto sconosciuto';

  @override
  String get savings_fromAccount => 'Dal conto';

  @override
  String get savings_toAccount => 'Al conto';

  @override
  String get presets_quickLog => 'Registrazione rapida';

  @override
  String accounts_dueOnDay(String day) {
    return 'Scadenza il $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Impossibile eliminare l\'account';

  @override
  String get common_ok => 'OK';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Depositi a Termine e Certificati';

  @override
  String get certificates_addCertificate => 'Aggiungi certificato';

  @override
  String get certificates_editCertificate => 'Modifica certificato';

  @override
  String get certificates_noCertificates => 'Nessun certificato';

  @override
  String get certificates_noCertificatesDesc =>
      'Monitora i tuoi depositi ad alto rendimento, interessi maturati e scadenze.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Attivo';

  @override
  String get certificates_matured => 'Scaduto';

  @override
  String get certificates_amount => 'Importo capitale';

  @override
  String get certificates_collectionType => 'Incasso interessi';

  @override
  String get certificates_collectedSoFar => 'Incassato finora';

  @override
  String get certificates_expectedTotal => 'Rendimento totale previsto';

  @override
  String get certificates_startDate => 'Data di inizio';

  @override
  String get certificates_endDate => 'Data di scadenza';

  @override
  String get certificates_redeem => 'Riscatta certificato';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Sei sicuro di voler riscattare \"$name\"? Il capitale di $amount verrà riaccreditato sul tuo conto bancario.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Certificato riscattato e capitale riaccreditato con successo.';

  @override
  String get certificates_name => 'Nome certificato';

  @override
  String get certificates_interestRate => 'Tasso di interesse annuo (%)';

  @override
  String get certificates_linkedBankAccount => 'Conto bancario collegato';

  @override
  String get certificates_periodicYield =>
      'Rendimento periodico degli interessi';

  @override
  String get certificates_paymentReminder => 'Notifica promemoria liquidazione';

  @override
  String get certificates_reminderTime => 'Ora del promemoria';

  @override
  String get certificates_reminder2DaysBefore => 'Promemoria 2 giorni prima';

  @override
  String get certificates_deleteCertificate => 'Elimina certificato';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Sei sicuro di voler eliminare questo certificato? Tutte le transazioni associate verranno rimosse e i fondi riaccreditati sul tuo conto.';

  @override
  String get certificates_deleted => 'Certificato eliminato';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Tieni sotto controllo le tue finanze';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Attiva promemoria tempestivi per non perdere mai un pagamento, una scadenza o una soglia di budget.';

  @override
  String get onboarding_featureBillTitle => 'Promemoria bollette e scadenze';

  @override
  String get onboarding_featureBillDesc =>
      'Ricevi avvisi prima delle date dell\'estratto conto e delle rate dei prestiti.';

  @override
  String get onboarding_featureBudgetTitle => 'Avvisi di monitoraggio budget';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Ricevi notifiche quando raggiungi l\'80% o il 100% del limite di spesa.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Abbonamenti ricorrenti';

  @override
  String get onboarding_featureRecurringDesc =>
      'Rimani informato prima del rinnovo automatico di abbonamenti e fatture.';

  @override
  String get onboarding_allowNotifications => 'Consenti notifiche';

  @override
  String get onboarding_maybeLater => 'Forse più tardi';

  @override
  String get categories_subcategories => 'Sottocategorie';

  @override
  String get categories_addSubcategory => 'Aggiungi sottocategoria';

  @override
  String get categories_parentCategory => 'Categoria principale';

  @override
  String get categories_noneRoot => 'Nessuna (Categoria principale)';

  @override
  String get categories_loadDefaults => 'Carica sottocategorie predefinite';

  @override
  String categories_defaultsLoaded(String count) {
    return 'Caricate $count sottocategorie predefinite';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Le sottocategorie predefinite sono già caricate';

  @override
  String get statistics_byCategory => 'Per categoria';

  @override
  String get statistics_bySubcategory => 'Per sottocategoria';

  @override
  String get backup_importFromTrackWallet => 'Importa da TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '$count transazioni importate con successo!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'Importa da TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Trasferimento (Categoria predefinita e unica)';

  @override
  String get loans_noLoans => 'Nessun prestito monitorato';

  @override
  String get loans_noLoansSub =>
      'Tocca + per monitorare mutui, prestiti o rate';

  @override
  String get certificates_noCertificatesSub =>
      'Tocca + per monitorare certificati e depositi vincolati';

  @override
  String get common_undo => 'Annulla';

  @override
  String get common_close => 'Chiudi';

  @override
  String get common_required => 'Obbligatorio';

  @override
  String get common_invalid => 'Non valido';

  @override
  String get common_none => 'Nessuno';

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
    return 'Attivo ($time)';
  }

  @override
  String get common_disabled => 'Disattivato';

  @override
  String get freq_daily => 'Giornaliero';

  @override
  String get freq_yearly => 'Annuale';

  @override
  String recurring_transfers(Object count) {
    return 'Trasferimenti ($count)';
  }

  @override
  String get recurring_transfer => 'Trasferimento';

  @override
  String get recurring_transferCaps => 'TRASFERIMENTO';

  @override
  String get recurring_noRecurringTransfers =>
      'Nessun trasferimento ricorrente';

  @override
  String recurring_subtitleCount(String count) {
    return '$count abbonamenti e ricorrenze';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / settimana';
  }

  @override
  String get recurring_perMonth => '/ mese';

  @override
  String get recurring_fromAccount => 'Dal conto';

  @override
  String get recurring_toAccount => 'Al conto';

  @override
  String recurring_targetAmount(String currency) {
    return 'Importo di destinazione ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Pagamento auto alle';

  @override
  String get recurring_autoPayOnDueDate => 'Paga automaticamente alla scadenza';

  @override
  String get recurring_autoPayEnabledSub =>
      'Registrato automaticamente alla scadenza';

  @override
  String get recurring_autoPayDisabledSub =>
      'Registra automaticamente questo pagamento alla scadenza';

  @override
  String get recurring_autoPayTime => 'Orario pagamento auto';

  @override
  String get recurring_reminderEnabledSub =>
      'Riceverai una notifica il giorno di scadenza';

  @override
  String get recurring_reminderDisabledSub =>
      'Ricevi una notifica alla scadenza del pagamento';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Avviso extra 2 giorni prima alla stessa ora';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Ricevi un avviso anche 2 giorni prima';

  @override
  String get recurring_addRecurringBtn => 'Aggiungi ricorrenza';

  @override
  String get recurring_paymentDetails => 'Dettagli pagamento';

  @override
  String get recurring_linkedAccount => 'Conto collegato';

  @override
  String get recurring_deletedAccount => 'Conto eliminato';

  @override
  String get recurring_frequency => 'Frequenza';

  @override
  String get recurring_type => 'Tipo';

  @override
  String get recurring_startDate => 'Data di inizio';

  @override
  String get recurring_nextDueDate => 'Prossima scadenza';

  @override
  String get recurring_autoPay => 'Pagamento automatico';

  @override
  String get recurring_reminder => 'Promemoria';

  @override
  String get recurring_endDate => 'Data di fine';

  @override
  String get recurring_totalValue => 'Valore totale';

  @override
  String get recurring_notes => 'Note';

  @override
  String get recurring_amountVaries => 'Variabile';

  @override
  String get recurring_upcomingPayments => 'Pagamenti in arrivo';

  @override
  String recurring_remainingCount(String count) {
    return '$count rimanenti';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'Tutte le rate completate';

  @override
  String recurring_installmentOf(String num, String total) {
    return 'N. $num di $total';
  }

  @override
  String get recurring_paymentPaid => 'Pagamento effettuato';

  @override
  String get recurring_paymentSkipped => 'Pagamento saltato';

  @override
  String get presets_transfer => 'Trasferimento';

  @override
  String get presets_selectDifferentAccounts =>
      'Seleziona conti di origine e destinazione diversi.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Importo in $currency (Opzionale)';
  }

  @override
  String get transactions_transfers => 'Trasferimenti';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText elementi selezionati',
      one: '1 elemento selezionato',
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
      other: '$countText voci',
      one: '1 voce',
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
  String get transactions_clearSelection => 'Deseleziona tutto';

  @override
  String get transactions_transferTitle => 'Transazione di trasferimento';

  @override
  String get transactions_transferBody =>
      'Questa transazione fa parte di un trasferimento tra conti e non può essere modificata singolarmente. Vuoi eliminare il trasferimento?';

  @override
  String get transactions_deleteTransfer => 'Elimina trasferimento';

  @override
  String get transactions_transferDeleted => 'Trasferimento eliminato';

  @override
  String get transactions_certTitle => 'Transazione certificato';

  @override
  String get transactions_certBody =>
      'Questa transazione è collegata a un certificato di deposito. Gestiscila dalla schermata Certificati per mantenere i saldi sincronizzati.';

  @override
  String get transactions_viewCertificate => 'Vedi certificato';

  @override
  String get transactions_openCertificates => 'Apri certificati';

  @override
  String get transactions_loanFallback => 'Prestito';

  @override
  String get transactions_loanPayment => 'Rata prestito';

  @override
  String get transactions_goalContribution => 'Versamento obiettivo';

  @override
  String get transactions_goalWithdrawal => 'Prelievo obiettivo';

  @override
  String get calendar_repayment => 'Rimborso';

  @override
  String get calendar_transfersDue => 'Trasferimenti ricorrenti dovuti';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText conti',
      one: '1 conto',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Conti';

  @override
  String get accounts_tabCards => 'Carte';

  @override
  String get accounts_addCardBtn => 'Aggiungi carta';

  @override
  String get accounts_addNewCardBtn => 'Aggiungi nuova carta';

  @override
  String get accounts_editCard => 'Modifica carta';

  @override
  String get accounts_cardNameHint => 'Nome carta (es. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Carta di debito';

  @override
  String get accounts_prepaidCard => 'Carta prepagata';

  @override
  String get accounts_pinToWidget => 'Fissa nel widget';

  @override
  String get accounts_unpinFromWidget => 'Rimuovi dal widget';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'Non puoi fissare più di 3 conti';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Seleziona un conto bancario collegato per questa carta di debito.';

  @override
  String get accounts_debitSharesBalance =>
      'Le carte di debito condividono il saldo con il conto bancario collegato.';

  @override
  String get accounts_linkedBankRequired =>
      'Conto bancario collegato (Obbligatorio)';

  @override
  String get accounts_amountCurrentlyOwed => 'Importo attualmente dovuto';

  @override
  String get accounts_initialAmountOwed => 'Importo dovuto iniziale';

  @override
  String get accounts_cardDebtHint =>
      'Inserisci il debito attuale su questa carta (salvato come debito)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Il prossimo ciclo chiude intorno al giorno $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Prezzo spot (oro ${karat}k/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Peso × purezza';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'Il conto ha $count pagamenti ricorrenti attivi. Riassegnali o eliminali prima.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'Il conto ha $count prestiti attivi. Riassegnali o eliminali prima.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'Il conto ha $count certificati attivi. Riscattali o eliminali prima.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'Il conto ha $count prestiti non saldati. Saldali prima.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'Il conto è usato da $count contributi di risparmio. Riassegnali o eliminali prima.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'Il conto è usato in $count modelli rapidi. Riassegnali o eliminali prima.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'Il conto è collegato a $count carte. Scollegale o eliminale prima.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Seleziona un conto o una carta.';

  @override
  String get add_transaction_balanced => 'Bilanciato';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esistono già $countText transazioni simili:',
      one: 'Esiste già una transazione simile:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets budget · $goals obiettivi';
  }

  @override
  String get budget_savingsGoalsCaps => 'OBIETTIVI DI RISPARMIO';

  @override
  String budget_percentSaved(String percent) {
    return '$percent risparmiato';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'su $amount';
  }

  @override
  String get budget_goalsTab => 'Obiettivi';

  @override
  String get budget_completed => 'Completato';

  @override
  String get savings_newGoal => 'Nuovo obiettivo di risparmio';

  @override
  String get savings_editGoal => 'Modifica obiettivo di risparmio';

  @override
  String get certificates_activePrincipal => 'Capitale attivo';

  @override
  String get certificates_activeCount => 'Attivi';

  @override
  String certificates_linkedBank(String name) {
    return 'Collegato: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendimento: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get certificates_settledCaps => 'ESTINTO';

  @override
  String get certificates_activeCaps => 'ATTIVO';

  @override
  String get certificates_annualRate => 'Tasso annuo';

  @override
  String get certificates_periodicYieldLabel => 'Rendimento periodico';

  @override
  String get certificates_maturedAndSettled => 'Scaduto ed estinto';

  @override
  String get certificates_payoutOverride => 'Cedola (manuale)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Giorno (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'Nessun conto bancario disponibile. Crea un conto per ricevere gli interessi.';

  @override
  String get certificates_selectLinkedBank =>
      'Seleziona un conto bancario collegato.';

  @override
  String get creditCard_noFundingAccounts =>
      'Nessun conto bancario o contanti disponibile per il pagamento.';

  @override
  String get creditCard_processing => 'Elaborazione...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Paga $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Rate debiti / prestiti questo mese';

  @override
  String get insights_spendingForecast => 'Previsione di spesa';

  @override
  String get insights_forecastPrefix => 'A questo ritmo spenderai ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' entro fine $month — $days giorni rimasti.';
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
      'Proiezione basata sulle spese attuali, escluse le bollette ricorrenti future.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Basato sui primi $days giorni — la precisione migliora durante il mese.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Stima: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent del budget)';
  }

  @override
  String get insights_outstanding => 'Residuo';

  @override
  String get insights_monthlyObligation => 'Rata mensile';

  @override
  String get loans_principal => 'Capitale';

  @override
  String get loans_interestRate => 'Tasso d\'interesse';

  @override
  String get loans_duration => 'Durata';

  @override
  String get loans_transferTo => 'Accredita importo del prestito su';

  @override
  String get loans_payFrom => 'Paga rate da';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Scadenza: Giorno $day alle $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count attivi';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count strumenti e preferenze';
  }

  @override
  String get more_totalWealthCaps => 'PATRIMONIO TOTALE';

  @override
  String get more_liveNetWorthSub =>
      'Patrimonio netto aggregato in tempo reale';

  @override
  String more_assetsAmount(String amount) {
    return 'Attività: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Passività: $amount';
  }

  @override
  String get netWorth_debtFree => 'Senza debiti';

  @override
  String get netWorth_showLess => 'Mostra meno';

  @override
  String netWorth_showAll(String count) {
    return 'Mostra tutto ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Nessuna passività registrata! I debiti attuali sono \$0.00.';
  }

  @override
  String get netWorth_lentDebts => 'Prestiti / Debiti';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Beni: $assets · Conti: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Il nome è obbligatorio';

  @override
  String get onboarding_popularCurrencies => 'Valute popolari';

  @override
  String get onboarding_debitCardNextStep =>
      'Puoi aggiungere una carta di debito per questo conto nel prossimo passaggio';

  @override
  String get onboarding_addDebitCardTitle => 'Aggiungi carta di debito';

  @override
  String get onboarding_addDebitCardDesc =>
      'Collega una carta di debito al tuo conto per tracciare le spese senza sforzo.';

  @override
  String get onboarding_cardName => 'Nome carta';

  @override
  String get onboarding_cardholderName => 'Titolare della carta';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Ultime 4 cifre';
  }

  @override
  String get onboarding_cardColor => 'Colore carta';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'su $total giorni senza spese';
  }

  @override
  String get wrapped_savingsRateLabel => 'Tasso di risparmio';

  @override
  String get wrapped_topCategoryLabel => 'Categoria principale';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Giorni senza spese';

  @override
  String get wrapped_footerTag => '★ Gestione Finanziaria Privata & Offline ★';

  @override
  String get yearly_tapToExpand => 'Tocca per espandere';

  @override
  String get yearly_noDataBadge => 'Nessun dato';

  @override
  String get export_formatHeader => 'FORMATO ESPORTAZIONE';

  @override
  String export_pdfPeriod(String range) {
    return 'Periodo: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Valuta: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Generato: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Pagina $page di $total';
  }

  @override
  String get export_pdfTotalAssets => 'Totale attività';

  @override
  String get export_pdfTotalLiabilities => 'Totale passività';

  @override
  String get export_pdfCurrentNetWorth => 'Patrimonio netto attuale';

  @override
  String get export_pdfCategory => 'Categoria';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Importo ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% delle spese totali';

  @override
  String get backup_encryptedTitle => 'Backup crittografato';

  @override
  String get backup_encryptedPrompt =>
      'Inserisci la password usata per cifrare questo backup:';

  @override
  String get backup_password => 'Password';

  @override
  String get backup_confirmPassword => 'Conferma password';

  @override
  String get backup_decryptContinue => 'Decifra e continua';

  @override
  String get backup_chooseRestoreMode => 'Scegli modalità ripristino';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Scegli se ripristinare l\'intero backup o solo dati specifici.';

  @override
  String get backup_selectiveRestore => 'Ripristino selettivo';

  @override
  String get backup_selectiveRestoreDesc =>
      'Scegli dati specifici senza cancellare gli altri dati o impostazioni.';

  @override
  String get backup_fullRestore => 'Ripristino completo';

  @override
  String get backup_fullRestoreDesc =>
      'Sostituisce completamente tutte le tabelle e impostazioni correnti.';

  @override
  String get backup_selectiveBackup => 'Backup selettivo';

  @override
  String get backup_selectiveBackupBtn => 'Backup selettivo...';

  @override
  String get backup_selectiveBackupDesc =>
      'Scegli i dati finanziari da esportare in JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Dati selezionati ripristinati con successo!';

  @override
  String get backup_savingsGoals => 'Obiettivi di risparmio';

  @override
  String get backup_savingsContributions => 'Contributi ai risparmi';

  @override
  String get backup_encryptionDisabled => 'Crittografia backup disattivata';

  @override
  String get backup_encryptionEnabled => 'Crittografia backup attivata';

  @override
  String backup_encryptionFailed(String error) {
    return 'Attivazione crittografia fallita: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Cifra backup automatici';

  @override
  String get backup_encryptAutoDesc =>
      'Proteggi i backup con AES-GCM-256. Se dimentichi la password i dati sono persi.';

  @override
  String get backup_passwordEmpty => 'La password non può essere vuota';

  @override
  String get backup_passwordsMismatch => 'Le password non corrispondono';

  @override
  String get backup_setPassword => 'Imposta password';

  @override
  String backup_autoCreated(String file) {
    return 'Backup automatico creato: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Backup automatico fallito: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Ogni notte alle ~2:00 nella cartella scelta';
  }

  @override
  String get backup_noFolderSelected => 'Nessuna cartella selezionata';

  @override
  String get backup_keepCopies => 'Mantieni copie:';

  @override
  String get backup_encryptAes => 'Cifra backup (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Errore: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Ultimo: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Salvataggio in corso...';

  @override
  String get backup_backUpNow => 'Esegui backup ora';

  @override
  String backup_androidIdleNote(String time) {
    return 'Eseguito alle ~2:00. Android può ritardarlo a schermo spento.';
  }

  @override
  String get backup_selectAll => 'Seleziona tutto';

  @override
  String get backup_deselectAll => 'Deseleziona tutto';

  @override
  String get backup_selectiveSaved => 'Backup selettivo salvato!';

  @override
  String backup_exportFailed(String error) {
    return 'Esportazione fallita: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Esporta ($count) elementi';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Ripristina ($count) elementi';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Verranno ripristinati solo gli elementi scelti. Gli altri dati rimarranno intatti.';

  @override
  String backup_countInBackup(String count) {
    return '$count nel backup';
  }

  @override
  String get backup_entityTxSplitsPresets =>
      'Transazioni, suddivisioni e modelli';

  @override
  String get backup_entityRecurringHistory =>
      'Pagamenti ricorrenti e cronologia';

  @override
  String get backup_entityLoansPayments => 'Prestiti e pagamenti';

  @override
  String get backup_entityLentContacts => 'Prestiti personali e contatti';

  @override
  String get backup_entityAssetsValuables => 'Beni e proprietà';

  @override
  String get backup_entityWishlistGoals => 'Lista desideri e obiettivi';

  @override
  String get common_perDay => '/ giorno';

  @override
  String common_daysShort(String count) {
    return '$count g';
  }

  @override
  String get common_splitCaps => 'DIVISO';

  @override
  String budget_deletedCategory(String name) {
    return '$name eliminato';
  }

  @override
  String get loans_paymentDeleted => 'Pagamento eliminato';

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
    return '$frequency (Giorno $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount il $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Pagamento carta di credito — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Banca Principale';

  @override
  String get onboarding_defaultCardholder => 'MEMBRO EXPENSY';

  @override
  String get onboarding_defaultUser => 'Utente';

  @override
  String get export_excelSheetName => 'Transazioni';

  @override
  String get export_headerDate => 'Data';

  @override
  String get export_headerDescription => 'Descrizione';

  @override
  String get export_headerType => 'Tipo';

  @override
  String get export_headerAmount => 'Importo';

  @override
  String get export_headerCurrency => 'Valuta';

  @override
  String get export_headerAccount => 'Conto';

  @override
  String get export_headerCategory => 'Categoria';

  @override
  String get export_headerSubcategory => 'Sottocategoria';

  @override
  String get export_headerNote => 'Nota';

  @override
  String get cat_food_exp => 'Cibo e Ristoranti';

  @override
  String get cat_transport => 'Trasporti';

  @override
  String get cat_shopping => 'Acquisti';

  @override
  String get cat_bills => 'Bollette e Utenze';

  @override
  String get cat_health => 'Salute';

  @override
  String get cat_entertainment => 'Intrattenimento';

  @override
  String get cat_education => 'Istruzione';

  @override
  String get cat_personal => 'Cura Personale';

  @override
  String get cat_salary => 'Stipendio';

  @override
  String get cat_freelance => 'Freelance';

  @override
  String get cat_investments => 'Investimenti';

  @override
  String get cat_gifts => 'Regali';

  @override
  String get cat_other_inc => 'Altre Entrate';

  @override
  String get cat_other_exp => 'Altre Spese';

  @override
  String get cat_sys_transfer => 'Trasferimento';

  @override
  String get cat_sys_investment => 'Investimento';

  @override
  String get sub_groceries => 'Spesa';

  @override
  String get sub_restaurants => 'Ristoranti';

  @override
  String get sub_delivery => 'Consegna';

  @override
  String get sub_coffee_tea => 'Caffè e Tè';

  @override
  String get sub_fuel => 'Carburante';

  @override
  String get sub_public_transit => 'Trasporto Pubblico';

  @override
  String get sub_taxi_ride => 'Taxi e Corse';

  @override
  String get sub_maintenance => 'Manutenzione';

  @override
  String get sub_parking_tolls => 'Parcheggio e Pedaggi';

  @override
  String get sub_clothing => 'Abbigliamento';

  @override
  String get sub_electronics => 'Elettronica';

  @override
  String get sub_home_furniture => 'Casa e Arredo';

  @override
  String get sub_gifts => 'Regali';

  @override
  String get sub_electricity => 'Elettricità';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Acqua';

  @override
  String get sub_phone => 'Telefono';

  @override
  String get sub_medicine => 'Farmaci';

  @override
  String get sub_doctor => 'Medico';

  @override
  String get sub_movies => 'Cinema';

  @override
  String get sub_games => 'Giochi';

  @override
  String get sub_subscriptions => 'Abbonamenti';

  @override
  String get notif_overBudgetTitle => '🚨 Budget superato';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount oltre il tuo limite ($period)';
  }

  @override
  String get notif_goalReachedTitle => ' Obiettivo raggiunto';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Hai raggiunto il tuo obiettivo di $amount per $name!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Cedola certificato in scadenza';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 Prossima cedola certificato';

  @override
  String notif_certPayoutBody(String name) {
    return 'Il rendimento per $name scade oggi.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Il rendimento per $name scade tra 2 giorni.';
  }

  @override
  String get notif_creditBillDueTodayTitle =>
      '💳 Estratto conto in scadenza oggi';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Estratto conto in scadenza';

  @override
  String get notif_dailyReminderTitle => '📝 Promemoria giornaliero';

  @override
  String get notif_dailyReminderBody =>
      'Non dimenticare di registrare le spese di oggi.';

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
    return '$emoji Scadenza: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Rata prestito in scadenza';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'La rata di $name scade oggi.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Backup automatico non riuscito';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy non è riuscito a creare il backup programmato: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Trasferimento di $amount in scadenza';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Entrata di $amount in scadenza';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Pagamento di $amount in scadenza';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'La tua fattura $name scade oggi.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'La tua fattura $name scade tra 2 giorni.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount che hai prestato a $name scade oggi';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount che hai preso in prestito da $name scade oggi';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Trasferimento di $amount in scadenza tra 2 giorni';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount atteso tra 2 giorni';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount in scadenza tra 2 giorni';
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
  String get version_stateUnknown => 'Non ancora verificata';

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
  String get correction_title => 'Correzione del saldo';

  @override
  String get correction_deposit => 'Deposito';

  @override
  String get correction_withdrawal => 'Prelievo';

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
  String get version_stateLatest => 'Ultima versione';

  @override
  String get version_stateUpdate => 'Aggiornamento disponibile';

  @override
  String get version_stateOutdated => 'Obsoleta';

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
