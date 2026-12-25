// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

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
  String get appTitle => 'Teuer';

  @override
  String get settings_title => 'Einstellungen';

  @override
  String get settings_appearance => 'Erscheinungsbild';

  @override
  String get settings_theme => 'Thema';

  @override
  String get settings_system => 'System';

  @override
  String get settings_light => 'Hell';

  @override
  String get settings_dark => 'Dunkel';

  @override
  String get settings_amoledTitle => 'Reines Schwarz (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'Erzwingt schwarze Hintergründe im dunklen Modus';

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
  String get settings_systemDefault => 'Systemstandard';

  @override
  String get settings_dynamicColor => 'Dynamische Farbe';

  @override
  String get settings_dynamicColorSubtitle =>
      'Verwenden Sie Systemhintergrundfarben';

  @override
  String get settings_accentColor => 'Akzentfarbe';

  @override
  String get settings_accentColorSubtitle =>
      'Wählen Sie eine Ausgangsfarbe für die App';

  @override
  String get settings_appFont => 'App-Schriftart';

  @override
  String get settings_currency => 'Währung';

  @override
  String get settings_defaultCurrency => 'Standardwährung';

  @override
  String get settings_preferences => 'Präferenzen';

  @override
  String get settings_weekStartsOn => 'Woche beginnt am';

  @override
  String get settings_monday => 'Montag';

  @override
  String get settings_sunday => 'Sonntag';

  @override
  String get settings_hideBalance => 'Guthaben ausblenden';

  @override
  String get settings_hideBalanceSubtitle =>
      'Zeige ••••• anstelle von Beträgen';

  @override
  String get settings_language => 'Sprache';

  @override
  String get settings_profile => 'Profil';

  @override
  String get settings_displayName => 'Anzeigename';

  @override
  String get settings_notSet => 'Nicht festgelegt';

  @override
  String get settings_about => 'Über';

  @override
  String get settings_version => 'Version';

  @override
  String get settings_privacy => 'Datenschutz';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Alle Daten werden lokal gespeichert — 100% offline';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'Quellcode anzeigen';

  @override
  String get settings_developer => 'Entwickler';

  @override
  String get settings_developerSubtitle =>
      'Entdecken Sie weitere Projekte von Mina Android';

  @override
  String get settings_githubProfile => 'GitHub-Profil';

  @override
  String get settings_developerWebsite => 'Entwickler-Website';

  @override
  String get settings_close => 'Schließen';

  @override
  String get settings_yourName => 'Dein Name';

  @override
  String get settings_cancel => 'Abbrechen';

  @override
  String get settings_save => 'Speichern';

  @override
  String recurring_expenses(Object count) {
    return 'Ausgaben ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Einnahmen ($count)';
  }

  @override
  String get recurring_monthly => 'Monatlich';

  @override
  String get recurring_weekly => 'Wöchentlich';

  @override
  String get recurring_noRecurringExpenses => 'Keine wiederkehrenden Ausgaben';

  @override
  String get recurring_noRecurringIncome => 'Keine wiederkehrenden Einnahmen';

  @override
  String get recurring_addExpense => 'Ausgabe hinzufügen';

  @override
  String get recurring_addIncome => 'Einnahme hinzufügen';

  @override
  String get recurring_tapPlusToAddOne => 'Tippe auf +, um eine hinzuzufügen';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'Ab $date · Laufend';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total bezahlt';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Gesamt: $amount';
  }

  @override
  String get recurring_overdue => 'Überfällig!';

  @override
  String get recurring_dueToday => 'Heute fällig';

  @override
  String recurring_dueInDays(Object days) {
    return 'Fällig in $days T';
  }

  @override
  String get recurring_edit => 'Bearbeiten';

  @override
  String get recurring_skipBtn => 'Überspringen';

  @override
  String recurring_nextDate(Object date) {
    return 'Nächste: $date';
  }

  @override
  String get recurring_pay => 'Bezahlen';

  @override
  String get recurring_del => 'Löschen';

  @override
  String recurring_historyCount(Object count) {
    return 'Verlauf ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Zahlungsverlauf';

  @override
  String get recurring_notificationPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert. Aktiviere sie unter Einstellungen → Apps → Expensy → Benachrichtigungen.';

  @override
  String get recurring_remindMeAt => 'Erinnere mich um';

  @override
  String get recurring_editRecurring => 'Wiederkehrende bearbeiten';

  @override
  String get recurring_addRecurring => 'Wiederkehrende Zahlung';

  @override
  String get recurring_name => 'Name';

  @override
  String get recurring_amountPerPayment => 'Betrag pro Zahlung';

  @override
  String recurring_firstDate(Object date) {
    return 'Erste: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Letzte: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'Keine letzte Zahlung (laufend)';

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
  String get accounts_refreshExchangeRates => 'Wechselkurse aktualisieren';

  @override
  String get accounts_noAccounts => 'Keine Konten';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Tippe auf +, um dein erstes Konto hinzuzufügen';

  @override
  String get accounts_fetchingExchangeRates => 'Wechselkurse werden abgerufen…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Wechselkurse nicht verfügbar (offline). Guthaben in Landeswährung angezeigt.';

  @override
  String get accounts_unknown => 'Unbekannt';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Kurse aktualisiert $timeStr · Tippe auf ↺ zum Aktualisieren';
  }

  @override
  String get accounts_goldCaps => 'GOLD';

  @override
  String get accounts_balance => 'Guthaben';

  @override
  String get accounts_income => 'Einnahmen';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Ausgaben';

  @override
  String get accounts_txs => 'Transaktionen';

  @override
  String get accounts_value => 'Wert';

  @override
  String get accounts_karat => 'Karat';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage rein';
  }

  @override
  String get accounts_weightLabel => 'Gewicht';

  @override
  String get accounts_perGram => 'Pro Gramm';

  @override
  String get accounts_bank => 'Bank';

  @override
  String get accounts_cash => 'Bargeld';

  @override
  String get accounts_savings => 'Ersparnisse';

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
  String get accounts_creditCard => 'Kreditkarte';

  @override
  String get accounts_eWallet => 'E-Wallet';

  @override
  String get accounts_gold => 'Gold';

  @override
  String get accounts_editAccount => 'Konto bearbeiten';

  @override
  String get accounts_addAccount => 'Neues Konto hinzufügen';

  @override
  String get accounts_accountName => 'Kontoname';

  @override
  String get accounts_weightInGrams => 'Gewicht in Gramm';

  @override
  String get accounts_initialBalance => 'Anfangssaldo';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Zählt nicht zur Startbildschirm-Gesamtsumme';

  @override
  String get accounts_saveChanges => 'Änderungen speichern';

  @override
  String get accounts_addAccountBtn => 'Konto hinzufügen';

  @override
  String get accounts_fetchingGoldPrice => 'Goldpreis wird abgerufen…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Goldpreis nicht verfügbar — überprüfe deine Verbindung';

  @override
  String lended_person_owesYou(Object name) {
    return '$name schuldet dir';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Du schuldest $name';
  }

  @override
  String get lended_person_allSettledUp => 'Alles beglichen';

  @override
  String get lended_person_noRecordsYet => 'Noch keine Einträge';

  @override
  String get lended_person_tapPlusToLog =>
      'Tippe auf +, um verliehenes oder geliehenes Geld zu protokollieren';

  @override
  String get lended_person_name => 'Name';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Notizen (optional)';

  @override
  String get lended_person_lent => 'Verliehen';

  @override
  String get lended_person_borrowed => 'Geliehen';

  @override
  String get lended_person_overdue => 'Überfällig!';

  @override
  String lended_person_due(Object date) {
    return 'Fällig am $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Erinnerung um $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert. Aktiviere sie unter Einstellungen → Apps → Expensy → Benachrichtigungen.';

  @override
  String get lended_person_remindMeAtPrompt => 'Erinnere mich um';

  @override
  String get lended_person_editRecord => 'Eintrag bearbeiten';

  @override
  String get lended_person_addRecord => 'Eintrag hinzufügen';

  @override
  String get lended_person_amount => 'Betrag';

  @override
  String lended_person_dueColon(Object date) {
    return 'Fällig: $date';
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
  String get lended_person_noDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get lended_person_setDueFirst =>
      'Lege zuerst ein Fälligkeitsdatum fest';

  @override
  String get lended_person_notifiedOnDue =>
      'Du wirst am Fälligkeitsdatum benachrichtigt';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Werde benachrichtigt, wenn dies fällig ist';

  @override
  String get lended_person_thatTimePassed =>
      'Diese Zeit ist heute bereits vergangen — du wirst stattdessen in Kürze benachrichtigt.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'Benachrichtigung wird am $date um $time ausgelöst.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Änderungen speichern';

  @override
  String get lended_person_addRecordBtn => 'Eintrag hinzufügen';

  @override
  String get transactions_searchTransactions => 'Transaktionen suchen...';

  @override
  String get transactions_all => 'Alle';

  @override
  String get transactions_income => 'Einnahmen';

  @override
  String get transactions_expenses => 'Ausgaben';

  @override
  String get transactions_lent => 'Verliehen';

  @override
  String get transactions_borrowed => 'Geliehen';

  @override
  String get transactions_noTransactions => 'Keine Transaktionen';

  @override
  String get transactions_tapPlusToAddOne =>
      'Tippe auf +, um eine hinzuzufügen';

  @override
  String get transactions_today => 'Heute';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Gestern';

  @override
  String transactions_lentTo(Object name) {
    return 'Verliehen an $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Geliehen von $name';
  }

  @override
  String get transactions_unknown => 'Unbekannt';

  @override
  String transactions_due(Object date) {
    return 'Fällig am $date';
  }

  @override
  String get transactions_unsettled => 'Offen';

  @override
  String get onboarding_restoreFailed =>
      'Wiederherstellung fehlgeschlagen: Die Datei ist möglicherweise beschädigt oder kein Expensy-Backup.';

  @override
  String get onboarding_continue => 'Weiter';

  @override
  String get onboarding_getStarted => 'Loslegen';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Dein persönlicher, 100% Offline-Finanztracker.\nHast du bereits ein Backup von einem anderen Gerät oder einer vorherigen Installation?';
  }

  @override
  String get onboarding_restoring => 'Wird wiederhergestellt...';

  @override
  String get onboarding_chooseBackupFile => 'Backup-Datei auswählen';

  @override
  String get onboarding_letsGetYouSetUp => 'Lass uns dich einrichten';

  @override
  String get onboarding_yourName => 'Dein Name';

  @override
  String get onboarding_accountName => 'Kontoname';

  @override
  String get onboarding_bank => 'Bank';

  @override
  String get onboarding_cash => 'Bargeld';

  @override
  String get onboarding_savings => 'Ersparnisse';

  @override
  String get onboarding_credit => 'Kredit';

  @override
  String get onboarding_wallet => 'Geldbörse';

  @override
  String get onboarding_startingBalance => 'Anfangssaldo';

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
      'Dies wird ALLE deine aktuellen Daten durch das Backup ersetzen.\nDies kann nicht rückgängig gemacht werden.';

  @override
  String get backup_whatsIncluded => 'Was enthalten ist';

  @override
  String get backup_backupDescription =>
      'Jedes Backup enthält all deine Daten — Konten, Transaktionen, wiederkehrende Zahlungen und deren Zahlungs-/Überspringungsverlauf, Budgets, Wunschlisten-Artikel, verliehene & geliehene Personen und Einträge, Vermögenswerte, Kategorien und App-Einstellungen.';

  @override
  String get backup_saving => 'Wird gespeichert...';

  @override
  String get backup_saveBackup => 'Backup speichern';

  @override
  String get backup_restoring => 'Wird wiederhergestellt...';

  @override
  String get backup_restoreBackupBtn => 'Backup wiederherstellen';

  @override
  String get backup_restoreWarningText =>
      'Kompatibel mit Backups von jeder App-Version. Fehlende Felder werden mit sicheren Standardwerten gefüllt.';

  @override
  String get backup_included => 'enthalten';

  @override
  String get backup_accounts => 'Konten';

  @override
  String get backup_transactions => 'Transaktionen';

  @override
  String get backup_recurringPayments => 'Wiederkehrende Zahlungen';

  @override
  String get backup_recurringHistory => 'Verlauf der wiederkehrenden Zahlungen';

  @override
  String get backup_budgets => 'Budgets';

  @override
  String get backup_wishlist => 'Wunschliste';

  @override
  String get backup_lentPeople => 'Verliehen/Geliehen — Personen';

  @override
  String get backup_lentRecords => 'Verliehen/Geliehen — Einträge';

  @override
  String get backup_assets => 'Vermögenswerte';

  @override
  String get backup_categories => 'Kategorien';

  @override
  String get backup_settings => 'Einstellungen';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Backup erfolgreich gespeichert:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Backup fehlgeschlagen: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (aktualisiert von v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Daten erfolgreich wiederhergestellt!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Wiederherstellung fehlgeschlagen: Die Datei ist möglicherweise beschädigt oder kein Expensy-Backup.';

  @override
  String get budget_noBudgetsYet => 'Noch keine Budgets';

  @override
  String get budget_tapToAddBudget =>
      'Tippe auf +, um ein Ausgabenlimit pro Kategorie festzulegen';

  @override
  String get budget_budgeted => 'Budgetiert';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Noch verfügbar';

  @override
  String get budget_spent => 'Ausgegeben';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Über dem Limit';

  @override
  String get budget_unknown => 'Unbekannt';

  @override
  String get budget_weeklyLabel => 'Wöchentlich';

  @override
  String get budget_monthlyLabel => 'Monatlich';

  @override
  String budget_overAmount(Object amount) {
    return '$amount darüber';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount übrig';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent verbraucht';
  }

  @override
  String get budget_editBudget => 'Budget bearbeiten';

  @override
  String get budget_setBudget => 'Neues Budget hinzufügen';

  @override
  String get budget_budgetAmount => 'Budgetbetrag';

  @override
  String budget_previewFor(Object catName) {
    return 'Vorschau für \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Ausgegeben: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'von $amount';
  }

  @override
  String get budget_saveChanges => 'Änderungen speichern';

  @override
  String get budget_budget => 'Budget';

  @override
  String get budget_rollover => 'Übertrag (Umschlag)';

  @override
  String get budget_rolloverDesc =>
      'Ungenutzte Überschüsse oder Fehlbeträge in die nächste Periode übertragen';

  @override
  String get budget_rolloverBadge => 'Übertrag';

  @override
  String budget_base(Object amount) {
    return 'Basis: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Übertrag ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Gesamt verfügbar: $amount';
  }

  @override
  String get budget_lastWeek => 'Letzte Woche';

  @override
  String get pacing_dailyBudget => 'Sicher ausgeben';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Sicher ausgeben: $amount/Tag (noch $days Tage)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Erhöhtes Tempo — begrenzen auf $amount/Tag';
  }

  @override
  String get pacing_overPaced => 'Tempo-Warnung — Ausgaben drosseln';

  @override
  String get pacing_budgetExhausted =>
      'Budget erreicht — kein Tageslimit mehr übrig';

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
  String get pacing_onTrack => 'Im Plan';

  @override
  String get pacing_fast => 'Zu schnell';

  @override
  String get pacing_alert => 'Tempo-Warnung';

  @override
  String pacing_daysLeft(Object days) {
    return 'Noch $days Tage';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Tippen zum Festlegen von Budgetgrenzen →';

  @override
  String get pacing_dailyAvgPace => 'Tagesdurchschnitt';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / Tag';
  }

  @override
  String get calendar_title => 'Finanzkalender';

  @override
  String get calendar_subtitle => 'Ausgaben-Heatmap & Fälligkeitstermine';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count No-Spend-Tage';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Kein-Ausgaben-Tag!';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Großartige Finanzdisziplin ohne Ausgaben an diesem Tag.';

  @override
  String get calendar_billsDue => 'Fällige Rechnungen & Abos';

  @override
  String get calendar_loansDue => 'Fällige Kreditraten';

  @override
  String get calendar_forwardBills => 'Rechnungen & Abos';

  @override
  String get calendar_forwardLoans => 'Kreditraten';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Erwartete Rückzahlungen';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transaktionen ($count)';
  }

  @override
  String get calendar_noActivity =>
      'Keine Transaktionen oder Fälligkeiten an diesem Tag';

  @override
  String get calendar_today => 'Heute';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Tagesdurchschnitt: $amount';
  }

  @override
  String get wrapped_title => 'Expensy Rückblick';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Dein $month-Rückblick ist bereit!';
  }

  @override
  String get wrapped_bannerSub =>
      'Tippe, um deine monatliche Finanzgeschichte zu sehen';

  @override
  String get wrapped_theBigPicture => 'Das Gesamtbild';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'So hat sich dein Geld im $month bewegt';
  }

  @override
  String get wrapped_totalInflow => 'Gesamteinnahmen';

  @override
  String get wrapped_totalOutflow => 'Gesamtausgaben';

  @override
  String get wrapped_netSavings => 'Netto gespart';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Sparquote: $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Wohin ging das Geld?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Deine Top-Ausgabenkategorie war $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent deiner Gesamtausgaben';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Größte Einzelausgabe';

  @override
  String get wrapped_biggestSplurgeSub =>
      'Deine größte Einzelausgabe dieses Monats';

  @override
  String get wrapped_noSplurge =>
      'Keine großen Ausgaben! Du hattest diesen Monat keine Ausgaben.';

  @override
  String get wrapped_heroHabitTitle => 'Helden-Gewohnheit';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count Tage ohne Ausgaben';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Du hast $count Tage ohne Ausgaben geschafft. Hervorragende Finanzdisziplin!';
  }

  @override
  String get wrapped_receiptTitle => 'Monatsabrechnung';

  @override
  String get wrapped_obscureToggle => 'Beträge zum Teilen verbergen';

  @override
  String get wrapped_showToggle => 'Beträge anzeigen';

  @override
  String get wrapped_replay => 'Story wiederholen';

  @override
  String get insights_other => 'Andere';

  @override
  String get insights_noDataYet => 'Noch keine Daten';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Füge einige Transaktionen hinzu, um Einblicke zu sehen';

  @override
  String get insights_thisMonthVsLastMonth => 'Dieser Monat vs. Letzter Monat';

  @override
  String get insights_dailyAverage => 'Tagesdurchschnitt';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'pro Tag · basierend auf $days Tagen diesen Monat';
  }

  @override
  String get insights_incomeVsExpenses => 'Einnahmen vs. Ausgaben';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Einnahmen $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Ausgaben $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent diesen Monat gespart';
  }

  @override
  String get insights_topSpendingCategories => 'Top Ausgabenkategorien';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent der Gesamtsumme';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'Größte Ausgabe diesen Monat';

  @override
  String get insights_categoryTrends => 'Kategorietrends (vs. Letzter Monat)';

  @override
  String get insights_12MonthTrend => '12-Monats-Trend';

  @override
  String get insights_incomeLabel => 'Einnahmen';

  @override
  String get insights_expensesLabel => 'Ausgaben';

  @override
  String get categories_expenseLabel => 'Ausgabe';

  @override
  String get categories_incomeLabel => 'Einnahme';

  @override
  String get categories_editCategory => 'Kategorie bearbeiten';

  @override
  String get categories_addCategory => 'Kategorie hinzufügen';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Kategoriename';

  @override
  String get categories_saveChanges => 'Änderungen speichern';

  @override
  String get statistics_other => 'Andere';

  @override
  String get statistics_allAccounts => 'Alle Konten';

  @override
  String get statistics_income => 'Einnahmen';

  @override
  String get statistics_expenses => 'Ausgaben';

  @override
  String get statistics_expense => 'Ausgabe';

  @override
  String get statistics_net => 'Netto';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return '6-Monats-Übersicht · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-Monats-Übersicht';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent des Budgets';
  }

  @override
  String get add_transaction_editTransaction => 'Transaktion bearbeiten';

  @override
  String get add_transaction_addTransaction => 'Transaktion eingeben';

  @override
  String get add_transaction_amount => 'Betrag';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount wird von $accountName abgezogen';
  }

  @override
  String get add_transaction_accountFallback => 'Konto';

  @override
  String get add_transaction_descriptionOptional => 'Beschreibung (optional)';

  @override
  String get add_transaction_noteOptional => 'Notiz (optional)';

  @override
  String get add_transaction_saveChanges => 'Änderungen speichern';

  @override
  String get more_statistics => 'Statistiken';

  @override
  String get more_statisticsSub => 'Diagramme & monatliche Zusammenfassung';

  @override
  String get more_insights => 'Einblicke';

  @override
  String get more_insightsSub => 'Trends, Durchschnitte & Kategorieanalyse';

  @override
  String get more_currencyConverter => 'Währungsrechner';

  @override
  String get more_currencyConverterSub => 'Sofort zwischen Währungen umrechnen';

  @override
  String get more_wishlist => 'Wunschliste';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artikel',
      one: '1 Artikel',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Verliehenes Geld';

  @override
  String more_lentMoneySub(Object count) {
    return '$count ausstehend';
  }

  @override
  String get more_assets => 'Vermögenswerte';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Objekte',
      one: '1 Objekt',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Kategorien';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '1 Kategorie',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Transaktionen exportieren';

  @override
  String get more_exportTransactionsSub => 'Als Excel speichern (.xlsx)';

  @override
  String get more_backupRestore => 'Backup & Wiederherstellen';

  @override
  String get more_backupRestoreSub => 'Daten speichern oder laden';

  @override
  String get more_settings => 'Einstellungen';

  @override
  String get more_settingsSub => 'Thema, Währung & Präferenzen';

  @override
  String get more_sectionTools => 'Finanztools';

  @override
  String get more_sectionAnalytics => 'Analysen & Einblicke';

  @override
  String get more_sectionPreferences => 'Einstellungen & Daten';

  @override
  String home_greeting(Object name) {
    return 'Hallo, $name 👋';
  }

  @override
  String get home_there => 'da';

  @override
  String get home_income => 'Einnahmen';

  @override
  String get home_expenses => 'Ausgaben';

  @override
  String get home_net => 'Netto';

  @override
  String get wishlist_noItems => 'Keine Wunschlisten-Artikel';

  @override
  String get wishlist_noItemsSub =>
      'Tippe auf +, um Artikel hinzuzufügen, für die du sparst';

  @override
  String get wishlist_editItem => 'Artikel bearbeiten';

  @override
  String get wishlist_addWishlistItem => 'Wunschlisten-Artikel hinzufügen';

  @override
  String get wishlist_itemName => 'Artikelname';

  @override
  String get wishlist_targetPrice => 'Zielpreis';

  @override
  String get wishlist_priorityLow => 'Niedrig';

  @override
  String get wishlist_priorityMedium => 'Mittel';

  @override
  String get wishlist_priorityHigh => 'Hoch';

  @override
  String get wishlist_notesOptional => 'Notizen (optional)';

  @override
  String get wishlist_saveChanges => 'Änderungen speichern';

  @override
  String get wishlist_addItem => 'Artikel hinzufügen';

  @override
  String get wishlist_fundThisItem => 'Artikel ansparen';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent gespart ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Ziel erreicht — bereit zum Kauf!';

  @override
  String get wishlist_buyNow => 'Jetzt kaufen';

  @override
  String get wishlist_purchaseTitle => 'Wunschartikel kaufen';

  @override
  String get wishlist_purchasePrompt =>
      'Möchten Sie eine Ausgabe erfassen und den Betrag von einem Konto abbuchen?';

  @override
  String get wishlist_recordAndDeduct => 'Buchen & abbuchen';

  @override
  String get wishlist_markPurchasedOnly => 'Nur als gekauft markieren';

  @override
  String wishlist_itemPurchased(String name) {
    return '„$name“ als gekauft markiert!';
  }

  @override
  String get wishlist_viewGoal => 'Sparziel anzeigen';

  @override
  String savings_linkedWishlist(String item) {
    return 'Verknüpft mit Wunschliste: $item';
  }

  @override
  String get lended_theyOweMe => 'Sie schulden mir';

  @override
  String get lended_iOweThem => 'Ich schulde ihnen';

  @override
  String get lended_net => 'Netto';

  @override
  String get lended_noOneYet => 'Noch niemand';

  @override
  String get lended_noOneYetSub =>
      'Tippe auf +, um eine Person hinzuzufügen, der du Geld leihst oder von der du Geld leihst';

  @override
  String get lended_owesYou => 'Schuldet dir';

  @override
  String get lended_youOwe => 'Du schuldest';

  @override
  String get lended_settledUp => 'Beglichen';

  @override
  String get lended_noActiveRecords => 'Keine aktiven Einträge';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Einträge',
      one: '1 aktiver Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Person bearbeiten';

  @override
  String get lended_addPerson => 'Person hinzufügen';

  @override
  String get lended_name => 'Name';

  @override
  String get lended_notesOptional => 'Notizen (optional)';

  @override
  String get lended_saveChanges => 'Änderungen speichern';

  @override
  String get assets_totalAssets => 'Gesamtvermögen';

  @override
  String get assets_items => 'Artikel';

  @override
  String get assets_noAssetsYet => 'Noch keine Vermögenswerte';

  @override
  String get assets_noAssetsYetSub =>
      'Tippe auf +, um ein Produkt oder einen Vermögenswert hinzuzufügen';

  @override
  String get assets_editAsset => 'Vermögenswert bearbeiten';

  @override
  String get assets_addAsset => 'Vermögenswert hinzufügen';

  @override
  String get assets_productAssetName => 'Produkt- / Vermögenswertname';

  @override
  String get assets_value => 'Wert';

  @override
  String get assets_notesOptional => 'Notizen (optional)';

  @override
  String get assets_saveChanges => 'Änderungen speichern';

  @override
  String get currency_converter_loadingRates => 'Wechselkurse werden geladen…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Wechselkurse nicht verfügbar. Stelle eine Internetverbindung her und synchronisiere.';

  @override
  String get currency_converter_rateAgeJustNow => 'Gerade eben';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return 'Vor $minutes Min';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return 'Vor $hours Std';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'Vor $days T';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Häufige Umrechnungen von $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'Von ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'Nach ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Wechselkurse nicht geladen — Betrag wird unverändert überwiesen';

  @override
  String get transfer_amount => 'Betrag';

  @override
  String get transfer_noteOptional => 'Notiz (optional)';

  @override
  String get export_from => 'Von';

  @override
  String get export_to => 'Bis';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen im Zeitraum',
      one: '1 Transaktion im Zeitraum',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Gespeichert: $path';
  }

  @override
  String get export_complete => 'Export abgeschlossen';

  @override
  String get export_exporting => 'Wird exportiert...';

  @override
  String get export_exportAsExcel => 'Als Excel exportieren';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return '\"$name\" löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Nach Code oder Name suchen...';

  @override
  String get accounts_accounts => 'Konten';

  @override
  String get accounts_totalBalance => 'Gesamtsaldo';

  @override
  String get accounts_excluded => 'Ausgeschlossen';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Goldpreis noch nicht geladen. Warten Sie einen Moment und versuchen Sie es erneut.';

  @override
  String get accounts_accountType => 'Kontotyp';

  @override
  String get accounts_currency => 'Währung';

  @override
  String get accounts_goldPurityKarat => 'Goldreinheit (Karat)';

  @override
  String get accounts_weight => 'Gewicht';

  @override
  String get accounts_excludeFromTotalBala => 'Vom Gesamtsaldo ausschließen';

  @override
  String get accounts_dontLinkToCard => 'Nicht mit Karte verknüpfen';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Diesen Kontostand manuell verwalten und Kartenverknüpfung verhindern';

  @override
  String get accounts_color => 'Farbe';

  @override
  String get accounts_liveGoldValue => 'Aktueller Goldwert';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Geben Sie oben das Gewicht ein, um den Wert zu sehen';

  @override
  String get add_transaction_expense => 'Ausgabe';

  @override
  String get add_transaction_income => 'Einnahme';

  @override
  String get add_transaction_account => 'Konto';

  @override
  String get add_transaction_category => 'Kategorie';

  @override
  String get assets_assets => 'Vermögen';

  @override
  String get backup_restoreBackup => 'Backup wiederherstellen?';

  @override
  String get backup_cancel => 'Abbrechen';

  @override
  String get backup_replaceData => 'Daten ersetzen';

  @override
  String get backup_backupRestore => 'Sichern & Wiederherstellen';

  @override
  String get backup_everythingAlways => 'Alles, immer';

  @override
  String get backup_createBackup => 'Backup erstellen';

  @override
  String get backup_saveAsJson => 'Als JSON speichern';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exportiert alle App-Daten in eine tragbare Datei';

  @override
  String get backup_restoreBackup_ => 'Backup wiederherstellen';

  @override
  String get backup_loadFromJson => 'Aus JSON laden';

  @override
  String get backup_picksABackupFileAndR =>
      'Wählt eine Backup-Datei aus und stellt sie wieder her';

  @override
  String get backup_thisOverwritesAllCur =>
      'Dies überschreibt ALLE aktuellen Daten.';

  @override
  String get budget_budgets => 'Budgets';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Budget überschritten';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Diese Kategorie hat bereits ein Budget. Tippen zum Bearbeiten.';

  @override
  String get budget_period => 'Zeitraum';

  @override
  String get budget_monthly => 'Monatlich';

  @override
  String get budget_weekly => 'Wöchentlich';

  @override
  String get budget_category => 'Kategorie';

  @override
  String get categories_categories => 'Kategorien';

  @override
  String get categories_expense => 'Ausgabe';

  @override
  String get categories_income => 'Einnahme';

  @override
  String get categories_color => 'Farbe';

  @override
  String get categories_icon => 'Symbol';

  @override
  String get categories_autoBasedOnName => 'Auto (basierend auf Namen)';

  @override
  String get categories_expenseCategories => 'Ausgabenkategorien';

  @override
  String get categories_incomeCategories => 'Einnahmenkategorien';

  @override
  String get currency_converter_currencyConverter => 'Währungsrechner';

  @override
  String get currency_converter_amount => 'Betrag';

  @override
  String get currency_converter_convertedTo => 'Umrechnung in';

  @override
  String get export_exportTransactions => 'Transaktionen exportieren';

  @override
  String get export_dateRange => 'Datumsbereich';

  @override
  String get export_formatExcelXlsx => 'Format: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Als PDF-Bericht exportieren';

  @override
  String get export_formatPdf => 'Format: PDF-Finanzbericht (.pdf)';

  @override
  String get export_pdfGenerating => 'PDF wird generiert...';

  @override
  String get export_pdfTitle => 'Finanzbericht';

  @override
  String get export_pdfSummary => 'Zusammenfassung';

  @override
  String get export_pdfInflow => 'Gesamteinnahmen';

  @override
  String get export_pdfOutflow => 'Gesamtausgaben';

  @override
  String get export_pdfNet => 'Netto gespart';

  @override
  String get export_pdfSavingsRate => 'Sparquote';

  @override
  String get export_pdfCategoryBreakdown => 'Kategorieübersicht';

  @override
  String get export_pdfTransactions => 'Einzelne Transaktionen';

  @override
  String get export_pdfNetWorthBreakdown => 'Vermögen & Verbindlichkeiten';

  @override
  String get export_pdfShare => 'Bericht teilen';

  @override
  String get export_pdfPrint => 'Drucken / Vorschau';

  @override
  String get export_pdfGeneratedBy => 'Erstellt mit Expensy • Privat & Offline';

  @override
  String get home_totalBalance => 'Gesamtsaldo';

  @override
  String get home_accounts => 'Konten';

  @override
  String get home_recentTransactions => 'Letzte Transaktionen';

  @override
  String get home_noTransactionsYet => 'Noch keine Transaktionen';

  @override
  String get home_add => 'Hinzufügen';

  @override
  String get home_goodMorning => 'Guten Morgen';

  @override
  String get home_goodAfternoon => 'Guten Tag';

  @override
  String get home_goodEvening => 'Guten Abend';

  @override
  String get home_transferAction => 'Überweisen';

  @override
  String get home_converterAction => 'Umrechner';

  @override
  String get home_insightsAction => 'Einblicke';

  @override
  String get home_calendarAction => 'Kalender';

  @override
  String get home_forecastAction => 'Prognose';

  @override
  String get home_manage => 'Verwalten';

  @override
  String get home_seeAll => 'Alle ansehen';

  @override
  String get home_addAccount => 'Konto hinzufügen';

  @override
  String get home_cards => 'Karten';

  @override
  String get home_addCard => 'Karte hinzufügen';

  @override
  String get home_monthlyOverview => 'Monatsübersicht';

  @override
  String get home_savingsRate => 'Sparquote';

  @override
  String get insights_insights => 'Einblicke';

  @override
  String get lended_person_deletePerson => 'Person löschen';

  @override
  String get lended_person_editPerson => 'Person bearbeiten';

  @override
  String get lended_person_color => 'Farbe';

  @override
  String get lended_person_saveChanges => 'Änderungen speichern';

  @override
  String get lended_person_settled => 'BEGLICHEN';

  @override
  String get lended_person_settle => 'Begleichen';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Legen Sie zuerst ein Fälligkeitsdatum fest, um Erinnerungen zu aktivieren.';

  @override
  String get lended_person_iLent => 'Ich habe verliehen';

  @override
  String get lended_person_iBorrowed => 'Ich habe geliehen';

  @override
  String get lended_person_accountOptional => 'Konto (optional)';

  @override
  String get lended_person_dueDateReminder => 'Fälligkeitserinnerung';

  @override
  String get lended_person_remindMeAt => 'Erinnere mich um';

  @override
  String get lended_person_active => 'Aktiv';

  @override
  String get lended_person_settled_ => 'Beglichen';

  @override
  String get lended_lentMoney => 'Verliehenes Geld';

  @override
  String get lended_overdue => 'ÜBERFÄLLIG';

  @override
  String get lended_color => 'Farbe';

  @override
  String get more_more => 'Mehr';

  @override
  String get onboarding_back => 'Zurück';

  @override
  String get onboarding_welcomeToExpensy => 'Willkommen bei Expensy!';

  @override
  String get onboarding_restoreABackup => 'Ein Backup wiederherstellen';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Laden Sie eine zuvor gespeicherte Expensy JSON-Datei';

  @override
  String get onboarding_or => 'oder';

  @override
  String get onboarding_startFresh => 'Neu anfangen';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Zuerst, wie sollen wir Sie nennen?';

  @override
  String get onboarding_defaultCurrency => 'Standardwährung';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Dies wird in der gesamten App verwendet.\nSie können dies später in den Einstellungen ändern.';

  @override
  String get onboarding_searchAllCurrencies => 'Alle Währungen durchsuchen';

  @override
  String get onboarding_yourFirstAccount => 'Ihr erstes Konto';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Richten Sie Ihr Hauptkonto ein, um mit der Verfolgung zu beginnen.';

  @override
  String get onboarding_accountType => 'Kontotyp';

  @override
  String get onboarding_currency => 'Währung';

  @override
  String get onboarding_color => 'Farbe';

  @override
  String get recurring_recurring => 'Wiederkehrend';

  @override
  String get recurring_income => 'EINNAHME';

  @override
  String recurring_2D(String days) {
    return '−2t';
  }

  @override
  String get recurring_skipNextPayment => 'Nächste Zahlung überspringen?';

  @override
  String get recurring_cancel => 'Abbrechen';

  @override
  String get recurring_skip => 'Überspringen';

  @override
  String get recurring_noHistoryYet => 'Noch kein Verlauf';

  @override
  String get recurring_expense => 'Ausgabe';

  @override
  String get recurring_income_ => 'Einnahme';

  @override
  String get recurring_every => 'Alle ';

  @override
  String get recurring_days => 'Tage';

  @override
  String get recurring_weeks => 'Wochen';

  @override
  String get recurring_months => 'Monate';

  @override
  String get recurring_years => 'Jahre';

  @override
  String get recurring_payments => 'Zahlungen';

  @override
  String get recurring_totalCost => 'Gesamtkosten';

  @override
  String get recurring_account => 'Konto';

  @override
  String get recurring_category => 'Kategorie';

  @override
  String get recurring_paymentReminder => 'Zahlungserinnerung';

  @override
  String get recurring_notificationWillFire =>
      'Die Benachrichtigung wird am nächsten Fälligkeitsdatum zu dieser Zeit ausgelöst.';

  @override
  String get recurring_remind2DaysBefore => '2 Tage vorher erinnern';

  @override
  String get statistics_statistics => 'Statistiken';

  @override
  String get statistics_expensesByCategory => 'Ausgaben nach Kategorie';

  @override
  String get transactions_transactions => 'Transaktionen';

  @override
  String get transactions_settled => 'Beglichen';

  @override
  String get transfer_transfer => 'Überweisung';

  @override
  String get transfer_from => 'VON';

  @override
  String get transfer_to => 'AN';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Geben Sie einen Betrag ein, um die Umrechnung zu sehen';

  @override
  String get wishlist_wishlist => 'Wunschzettel';

  @override
  String get wishlist_priority => 'Priorität';

  @override
  String get shared_widgets_delete => 'Löschen?';

  @override
  String get shared_widgets_cancel => 'Abbrechen';

  @override
  String get shared_widgets_delete_ => 'Löschen';

  @override
  String get shared_widgets_none => 'Keine';

  @override
  String get shared_widgets_selectCurrency => 'Währung wählen';

  @override
  String get main_home => 'Start';

  @override
  String get main_transactions => 'Transaktionen';

  @override
  String get main_recurring => 'Wiederkehrend';

  @override
  String get main_accounts => 'Konten';

  @override
  String get main_budgets => 'Budgets';

  @override
  String get main_more => 'Mehr';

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
  String get onboarding_chooseLanguage => 'Sprache wählen';

  @override
  String get error_required => 'Dieses Feld ist erforderlich';

  @override
  String recurring_subscriptions(Object count) {
    return 'Abonnements ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Ratenzahlungen ($count)';
  }

  @override
  String get recurring_recurringType => 'Wiederholungsart';

  @override
  String get recurring_subscription => 'Abonnement';

  @override
  String get recurring_installment => 'Ratenzahlung';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Ratenzahlungen müssen ein endgültiges Zahlungsdatum haben.';

  @override
  String get backup_importFromOtherApps => 'Aus anderen Apps importieren';

  @override
  String get backup_importDescription =>
      'Daten aus unterstützten Apps importieren';

  @override
  String get backup_importFromGreenStash =>
      'Aus GreenStash importieren (.json)';

  @override
  String get backup_automaticBackup => 'Automatische Sicherung';

  @override
  String get backup_dailyAutoBackup => 'Tägliche automatische Sicherung';

  @override
  String backup_runsDailyAt(String time) {
    return 'Läuft täglich um $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Letzte Sicherung: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Speichern unter: $path';
  }

  @override
  String get backup_changeTime => 'Zeit ändern';

  @override
  String get backup_changeFolder => 'Ordner ändern';

  @override
  String get budget_budgetsAndGoals => 'Budgets und Ziele';

  @override
  String get onboarding_restoreGreenStash =>
      'Wiederherstellung von GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Ziel nicht gefunden';

  @override
  String get savings_savedSoFar => 'Bisher gespeichert';

  @override
  String get savings_target => 'Ziel';

  @override
  String savings_targetDate(String date) {
    return 'Zieldatum: $date';
  }

  @override
  String get savings_contribute => 'Mitmachen';

  @override
  String get savings_withdraw => 'Zurückziehen';

  @override
  String get savings_noAccounts =>
      'Keine Konten verfügbar. Bitte fügen Sie zuerst ein Konto hinzu.';

  @override
  String get settings_budgetAlerts => 'Budgetwarnungen';

  @override
  String get settings_budgetAlertsSub =>
      'Benachrichtigen, wenn ein Budget oder Ziel erreicht ist';

  @override
  String get settings_dailyReminder => 'Tägliche Erinnerung';

  @override
  String get settings_dailyReminderSub =>
      'Erinnern Sie daran, Transaktionen täglich zu protokollieren';

  @override
  String get settings_reminderTime => 'Erinnerungszeit';

  @override
  String get settings_hapticFeedback => 'Haptisches Feedback';

  @override
  String get settings_hapticFeedbackSub => 'Bei Interaktionen vibrieren';

  @override
  String get savings_saveGoal => 'Ziel speichern';

  @override
  String get more_loans => 'Kredite';

  @override
  String more_loansSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Kredite',
      one: '1 aktiver Kredit',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'Kredite';

  @override
  String get loans_addLoan => 'Kredit hinzufügen';

  @override
  String get loans_editLoan => 'Kredit bearbeiten';

  @override
  String get loans_loanName => 'Kreditname';

  @override
  String get loans_amount => 'Betrag';

  @override
  String get loans_startDate => 'Startdatum';

  @override
  String get loans_endDate => 'Enddatum';

  @override
  String get loans_interestRateOptional => 'Zinssatz (Optional)';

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
  String get loans_account => 'Verknüpftes Konto';

  @override
  String get loans_monthlyPayment => 'Monatliche Rate';

  @override
  String get loans_totalPayable => 'Gesamtrückzahlung';

  @override
  String get loans_remaining => 'Verbleibend';

  @override
  String get loans_paid => 'Bezahlt';

  @override
  String get loans_logPayment => 'Zahlung erfassen';

  @override
  String get loans_paymentReminder => 'Zahlungserinnerung';

  @override
  String get loans_reminderDay => 'Erinnerungstag';

  @override
  String get loans_notes => 'Notizen';

  @override
  String get loans_saveLoan => 'Kredit speichern';

  @override
  String get loans_deleteLoan => 'Kredit löschen';

  @override
  String get loans_settled => 'Beglichen';

  @override
  String loans_durationMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'Zahlungsverlauf';

  @override
  String get loans_noPayments => 'Noch keine Zahlungen erfasst';

  @override
  String get loans_outstandingDebt => 'Restschuld';

  @override
  String get loans_monthlyObligation => 'Monatliche Verpflichtung';

  @override
  String get insights_loans => 'Kredite';

  @override
  String get backup_loans => 'Kredite';

  @override
  String get backup_loanPayments => 'Kreditzahlungen';

  @override
  String get more_yearlyAnalysis => 'Jahresanalyse';

  @override
  String get more_yearlyAnalysisSub => 'Monatliche Cashflow-Prognose';

  @override
  String get yearly_title => 'Jahresanalyse';

  @override
  String get yearly_recurringExp => 'Wiederkehrende Ausgaben';

  @override
  String get yearly_recurringInc => 'Wiederkehrende Einnahmen';

  @override
  String get yearly_loans => 'Kredit-Zahlungen';

  @override
  String get yearly_borrowed => 'Fällige Schulden';

  @override
  String get yearly_lentDue => 'Fällige Forderungen';

  @override
  String get yearly_inflow => 'Einnahmen';

  @override
  String get yearly_outflow => 'Ausgaben';

  @override
  String get yearly_netFlow => 'Netto-Cashflow';

  @override
  String get yearly_totalInflow => 'Gesamteinnahmen';

  @override
  String get yearly_totalOutflow => 'Gesamtausgaben';

  @override
  String get yearly_netCashFlow => 'Netto-Cashflow';

  @override
  String get yearly_noData => 'Noch keine geplante Aktivität';

  @override
  String get yearly_noDataSub =>
      'Fügen Sie wiederkehrende Zahlungen, Kredite oder geliehenes Geld mit Fälligkeitsdatum hinzu, um eine Prognose zu sehen';

  @override
  String get budget_addBudget => 'Budget hinzufügen';

  @override
  String get budget_addGoal => 'Sparziel hinzufügen';

  @override
  String get add_transaction_possibleDuplicate => 'Mögliches Duplikat';

  @override
  String get add_transaction_goBack => 'Zurück';

  @override
  String get add_transaction_saveAnyway => 'Trotzdem speichern';

  @override
  String get loans_confirmDeleteLoan =>
      'Möchten Sie diesen Kredit und alle seine Zahlungen wirklich löschen?';

  @override
  String get loans_deletePayment => 'Zahlung löschen';

  @override
  String get loans_confirmDeletePayment =>
      'Möchten Sie diese Zahlung wirklich löschen?';

  @override
  String get split_transactions_title => 'Kategorien aufteilen';

  @override
  String get split_transactions_badge => 'Aufgeteilt';

  @override
  String get split_transactions_addSplit => 'Aufteilung hinzufügen';

  @override
  String get split_transactions_removeSplit => 'Aufteilung entfernen';

  @override
  String get split_transactions_allocated => 'Zugewiesen';

  @override
  String get split_transactions_remaining => 'Verbleibend';

  @override
  String get split_transactions_fillRemaining => 'Rest ausfüllen';

  @override
  String get split_transactions_breakdown => 'Aufteilungsdetails';

  @override
  String get split_transactions_mismatchError =>
      'Die Aufteilungsbeträge müssen dem Gesamtbetrag entsprechen.';

  @override
  String get netWorth_title => 'Nettovermögen';

  @override
  String get netWorth_subtitle =>
      'Verfolge Gesamtvermögen, Verbindlichkeiten und Wohlstand';

  @override
  String get netWorth_current => 'Aktuelles Nettovermögen';

  @override
  String get netWorth_trend => 'Nettovermögens-Trend';

  @override
  String get netWorth_totalAssets => 'Gesamtvermögen';

  @override
  String get netWorth_totalLiabilities => 'Gesamtverbindlichkeiten';

  @override
  String get netWorth_liquidCash => 'Bargeld & Bankkonten';

  @override
  String get netWorth_goldValuation => 'Physisches Gold';

  @override
  String get netWorth_fixedAssets => 'Immobilien & Anlagen';

  @override
  String get netWorth_moneyLent => 'Verliehenes Geld (Forderungen)';

  @override
  String get netWorth_creditDebt => 'Kreditkarten & Überziehung';

  @override
  String get netWorth_loanDebt => 'Verbindliche Kredite';

  @override
  String get netWorth_moneyBorrowed => 'Geliehenes Geld (Verbindlichkeiten)';

  @override
  String get netWorth_assetBreakdown => 'Vermögensaufteilung';

  @override
  String get netWorth_liabilityBreakdown => 'Verbindlichkeitenaufteilung';

  @override
  String get netWorth_noHistory =>
      'Der Verlauf des Nettovermögens baut sich im Laufe der Zeit automatisch auf.';

  @override
  String get netWorth_debtRatio => 'Schuldenquote';

  @override
  String get netWorth_quickActions => 'Schnellaktionen';

  @override
  String get netWorth_history => 'Verlauf der Schnappschüsse';

  @override
  String get creditCard_utilization => 'Kreditkartenauslastung';

  @override
  String get creditCard_availableCredit => 'Verfügbar';

  @override
  String get creditCard_limit => 'Kreditrahmen';

  @override
  String get creditCard_statementBalance => 'Abrechnungssaldo';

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
  String get creditCard_unbilledBalance => 'Nicht abgerechnet';

  @override
  String get creditCard_payBill => 'Kartenabrechnung zahlen';

  @override
  String get creditCard_allCaughtUp => 'Alles beglichen! Kein fälliger Betrag';

  @override
  String get creditCard_payBillTitle => 'Kreditkartenabrechnung begleichen';

  @override
  String get creditCard_payFromAccount => 'Zahlen von Konto';

  @override
  String get creditCard_paymentAmount => 'Zahlungsbetrag';

  @override
  String get creditCard_fullStatement => 'Abrechnungssaldo';

  @override
  String get creditCard_fullBalance => 'Gesamtsaldo';

  @override
  String get creditCard_minPayment => 'Mindestzahlung';

  @override
  String get creditCard_customAmount => 'Benutzerdefinierter Betrag';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '$amount an $cardName gezahlt';
  }

  @override
  String get creditCard_insufficientFunds =>
      'Betrag übersteigt verfügbares Guthaben';

  @override
  String get creditCard_invalidAmount =>
      'Bitte einen gültigen Zahlungsbetrag eingeben';

  @override
  String get onboarding_skipForNow => 'Jetzt überspringen';

  @override
  String get onboarding_addCard => 'Karte hinzufügen';

  @override
  String get onboarding_skipCardDesc =>
      'Sie können diesen Schritt überspringen, wenn Sie jetzt keine Karte hinzufügen möchten.';

  @override
  String get onboarding_cardNameLabel => 'Kartenname (z. B. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Debitkarte';

  @override
  String get onboarding_creditLimit => 'Kreditlimit';

  @override
  String get onboarding_amountUsed => 'Genutzter Betrag';

  @override
  String get accounts_cardHolderOptional => 'Karteninhaber (Optional)';

  @override
  String accounts_last4Digits(String digits) {
    return 'Letzte 4 Ziffern';
  }

  @override
  String get accounts_expiryDate => 'Ablaufdatum (MM/JJ)';

  @override
  String get accounts_creditLimitOptional => 'Kreditlimit (Optional)';

  @override
  String get accounts_minPaymentOptional => 'Mindestzahlung (Optional)';

  @override
  String get accounts_statementDayOptional => 'Abrechnungstag (Optional)';

  @override
  String accounts_statementDayExample(String day) {
    return 'z. B. 20';
  }

  @override
  String get accounts_dueDayOptional => 'Fälligkeitstag (Optional)';

  @override
  String accounts_dueDayExample(String day) {
    return 'z. B. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Verknüpftes Bankkonto (Optional)';

  @override
  String get accounts_excludeCardBalance =>
      'Kartensaldo vom Kontostand ausschließen';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'Das Guthaben dieser Karte wird nicht zum verknüpften Bankkonto hinzugerechnet.';

  @override
  String get accounts_cardHolderHeader => 'KARTENINHABER';

  @override
  String get accounts_expHeader => 'GÜLTIG BIS';

  @override
  String get accounts_notifyOnDueDate =>
      'Sie werden am Fälligkeitstag benachrichtigt';

  @override
  String get accounts_notifyWhenDue =>
      'Benachrichtigung bei Fälligkeit erhalten';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      '2 Tage vor dem Fälligkeitstermin vorab erinnert werden';

  @override
  String get accounts_targetSaved => 'Ziel / Gespart';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '1 ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Kategorie ändern';

  @override
  String get transactions_deleteSelected => 'Ausgewählte löschen';

  @override
  String get transactions_advancedFilters => 'Erweiterte Filter';

  @override
  String get transactions_clearAll => 'Alles zurücksetzen';

  @override
  String get transactions_amountRange => 'Betragsbereich';

  @override
  String get transactions_minAmount => 'Mindestbetrag';

  @override
  String get transactions_maxAmount => 'Höchstbetrag';

  @override
  String get transactions_applyFilters => 'Filter anwenden';

  @override
  String get presets_new => 'Neu';

  @override
  String get presets_presetName => 'Vorlagenname (z. B. Morgenkaffee)';

  @override
  String get presets_defaultAmount => 'Standardbetrag';

  @override
  String get savings_goalName => 'Zielname';

  @override
  String get savings_goalNameHint => 'z. B. Neues Auto, Urlaub';

  @override
  String get savings_targetAmount => 'Zielbetrag';

  @override
  String get savings_targetDateOptional => 'Zieldatum (Optional)';

  @override
  String get savings_selectDate => 'Datum auswählen';

  @override
  String get savings_amountRequired => 'Betrag ist erforderlich';

  @override
  String get savings_noteOptional => 'Notiz (Optional)';

  @override
  String get loans_skipInstallment => 'Nächste Kreditrate überspringen?';

  @override
  String get recurring_confirmDelete =>
      'Möchten Sie diese wiederkehrende Zahlung wirklich löschen?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF-Bericht';

  @override
  String get export_pdfNoTransactions =>
      'Keine Transaktionen in diesem Zeitraum erfasst.';

  @override
  String get savings_saved => 'Gespart';

  @override
  String get export_pdfDate => 'Datum';

  @override
  String get export_pdfDescription => 'Beschreibung';

  @override
  String get accounts_noCardsYet => 'Keine Karten';

  @override
  String get accounts_tapToAddCard =>
      'Tippe auf +, um deine erste Karte hinzuzufügen';

  @override
  String get savings_noGoalsYet => 'Keine Sparziele';

  @override
  String get savings_tapToAddGoal =>
      'Tippe auf +, um ein neues Ziel festzulegen';

  @override
  String get netWorth_recordSnapshot => 'Schnappschuss aufnehmen';

  @override
  String get netWorth_snapshotRecorded => 'Schnappschuss aufgezeichnet';

  @override
  String get savings_noContributionsYet => 'Noch keine Einzahlungen';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Schließt den aktuellen Abrechnungszyklus';

  @override
  String get creditCard_clearsTotalDebt =>
      'Begleicht die gesamten Kartenschulden vollständig';

  @override
  String get creditCard_requiredMinPayment => 'Erforderliche Mindestzahlung';

  @override
  String get creditCard_specifyCustomAmount =>
      'Benutzerdefinierten Zahlungsbetrag angeben';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" gelöscht';
  }

  @override
  String get common_accountDeleted => 'Konto gelöscht';

  @override
  String get common_cardDeleted => 'Karte gelöscht';

  @override
  String get common_transactionDeleted => 'Transaktion gelöscht';

  @override
  String get common_recordDeleted => 'Eintrag gelöscht';

  @override
  String get common_paymentDeleted => 'Zahlung gelöscht';

  @override
  String get loans_skippedInstallment => 'Darlehensrate übersprungen';

  @override
  String loans_loggedPayment(String amount) {
    return 'Zahlung von $amount erfasst';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Benachrichtigungsberechtigung erforderlich';

  @override
  String get creditCard_selectFundingAccount =>
      'Bitte ein Auszahlungskonto auswählen';

  @override
  String get presets_presetUpdated => 'Vorlage aktualisiert';

  @override
  String get presets_presetAdded => 'Vorlage hinzugefügt';

  @override
  String get presets_presetDeleted => 'Vorlage gelöscht';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText Elemente gelöscht',
      one: '1 Element gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Mindestens 2 Kategorien für Aufteilung erforderlich.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Jeder Teilbetrag muss eine Kategorie und einen Betrag > 0 haben.';
  }

  @override
  String get presets_addQuickPresets => '1-Tap Schnellvorlagen hinzufügen';

  @override
  String get presets_quickPresetsDesc =>
      'Häufige Ausgaben wie Kaffee, Fahrt oder Essen mit einem Tippen erfassen';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '$title ($amount) erfasst';
  }

  @override
  String get presets_createPreset => 'Vorlage erstellen';

  @override
  String get presets_editQuickPreset => 'Schnellvorlage bearbeiten';

  @override
  String get presets_newQuickPreset => 'Neue Schnellvorlage';

  @override
  String get savings_addContribution => 'Einzahlung hinzufügen';

  @override
  String get savings_withdrawFromGoal => 'Vom Ziel abheben';

  @override
  String get savings_contribution => 'Einzahlung';

  @override
  String get savings_withdrawal => 'Abhebung';

  @override
  String get savings_unknownAccount => 'Unbekanntes Konto';

  @override
  String get savings_fromAccount => 'Von Konto';

  @override
  String get savings_toAccount => 'Auf Konto';

  @override
  String get presets_quickLog => 'Schnell erfassen';

  @override
  String accounts_dueOnDay(String day) {
    return 'Fällig am $day.';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Konto kann nicht gelöscht werden';

  @override
  String get common_ok => 'OK';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Termingelder & Sparbriefe';

  @override
  String get certificates_addCertificate => 'Zertifikat hinzufügen';

  @override
  String get certificates_editCertificate => 'Zertifikat bearbeiten';

  @override
  String get certificates_noCertificates => 'Noch keine Zertifikate';

  @override
  String get certificates_noCertificatesDesc =>
      'Verfolgen Sie Ihre Festgelder, Zinserträge und automatischen Auszahlungen.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Aktiv';

  @override
  String get certificates_matured => 'Fällig';

  @override
  String get certificates_amount => 'Anlagebetrag';

  @override
  String get certificates_collectionType => 'Zinsauszahlung';

  @override
  String get certificates_collectedSoFar => 'Bisher erhalten';

  @override
  String get certificates_expectedTotal => 'Erwartete Gesamtrendite';

  @override
  String get certificates_startDate => 'Startdatum';

  @override
  String get certificates_endDate => 'Fälligkeitsdatum';

  @override
  String get certificates_redeem => 'Zertifikat auflösen';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Möchten Sie \"$name\" wirklich auflösen? Der Anlagebetrag von $amount wird Ihrem Bankkonto gutgeschrieben.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Zertifikat aufgelöst und Anlagebetrag erfolgreich gutgeschrieben.';

  @override
  String get certificates_name => 'Zertifikatsname';

  @override
  String get certificates_interestRate => 'Jährlicher Zinssatz (%)';

  @override
  String get certificates_linkedBankAccount => 'Verknüpftes Bankkonto';

  @override
  String get certificates_periodicYield => 'Periodischer Zinsertrag';

  @override
  String get certificates_paymentReminder => 'Erinnerung an Zinsgutschrift';

  @override
  String get certificates_reminderTime => 'Erinnerungszeit';

  @override
  String get certificates_reminder2DaysBefore => 'Erinnerung 2 Tage vorher';

  @override
  String get certificates_deleteCertificate => 'Zertifikat löschen';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Möchten Sie dieses Zertifikat wirklich löschen? Alle zugehörigen Buchungen werden entfernt und der Betrag Ihrem Konto gutgeschrieben.';

  @override
  String get certificates_deleted => 'Zertifikat gelöscht';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Behalten Sie Ihre Finanzen im Blick';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Aktivieren Sie Erinnerungen, um keine Zahlung, überfällige Rechnung oder Budgetgrenze zu verpassen.';

  @override
  String get onboarding_featureBillTitle =>
      'Rechnungs- & Fälligkeitserinnerungen';

  @override
  String get onboarding_featureBillDesc =>
      'Erhalten Sie rechtzeitig Benachrichtigungen vor Kreditkartenabrechnungen und Kreditraten.';

  @override
  String get onboarding_featureBudgetTitle => 'Budgetwarnungen';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Erhalten Sie Benachrichtigungen bei 80% oder 100% Ihres Ausgabenlimits.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Wiederkehrende Abonnements';

  @override
  String get onboarding_featureRecurringDesc =>
      'Bleiben Sie informiert, bevor sich Abonnements automatisch verlängern.';

  @override
  String get onboarding_allowNotifications => 'Benachrichtigungen erlauben';

  @override
  String get onboarding_maybeLater => 'Vielleicht später';

  @override
  String get categories_subcategories => 'Unterkategorien';

  @override
  String get categories_addSubcategory => 'Unterkategorie hinzufügen';

  @override
  String get categories_parentCategory => 'Übergeordnete Kategorie';

  @override
  String get categories_noneRoot => 'Keine (Hauptkategorie)';

  @override
  String get categories_loadDefaults => 'Standard-Unterkategorien laden';

  @override
  String categories_defaultsLoaded(String count) {
    return '$count Standard-Unterkategorien geladen';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Standard-Unterkategorien sind bereits geladen';

  @override
  String get statistics_byCategory => 'Nach Kategorie';

  @override
  String get statistics_bySubcategory => 'Nach Unterkategorie';

  @override
  String get backup_importFromTrackWallet =>
      'Aus TrackWallet importieren (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '$count Transaktionen erfolgreich importiert!';
  }

  @override
  String get onboarding_restoreTrackWallet =>
      'Aus TrackWallet importieren (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Umbuchung (Standard- & einzige Kategorie)';

  @override
  String get loans_noLoans => 'Noch keine Kredite erfasst';

  @override
  String get loans_noLoansSub =>
      'Tippe auf +, um Hypotheken, Raten- oder Privatkredite zu erfassen';

  @override
  String get certificates_noCertificatesSub =>
      'Tippe auf +, um Sparbriefe und Festgelder zu erfassen';

  @override
  String get common_undo => 'Rückgängig';

  @override
  String get common_close => 'Schließen';

  @override
  String get common_required => 'Erforderlich';

  @override
  String get common_invalid => 'Ungültig';

  @override
  String get common_none => 'Keine';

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
    return 'Aktiv ($time)';
  }

  @override
  String get common_disabled => 'Deaktiviert';

  @override
  String get freq_daily => 'Täglich';

  @override
  String get freq_yearly => 'Jährlich';

  @override
  String recurring_transfers(Object count) {
    return 'Umbuchungen ($count)';
  }

  @override
  String get recurring_transfer => 'Umbuchung';

  @override
  String get recurring_transferCaps => 'UMBUCHUNG';

  @override
  String get recurring_noRecurringTransfers =>
      'Keine wiederkehrenden Umbuchungen';

  @override
  String recurring_subtitleCount(String count) {
    return '$count Abos & Wiederkehrendes';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / Woche';
  }

  @override
  String get recurring_perMonth => '/ Monat';

  @override
  String get recurring_fromAccount => 'Von Konto';

  @override
  String get recurring_toAccount => 'Auf Konto';

  @override
  String recurring_targetAmount(String currency) {
    return 'Zielbetrag ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Auto-Zahlung um';

  @override
  String get recurring_autoPayOnDueDate => 'Auto-Zahlung am Fälligkeitstag';

  @override
  String get recurring_autoPayEnabledSub =>
      'Wird am Fälligkeitstag automatisch gebucht';

  @override
  String get recurring_autoPayDisabledSub =>
      'Zahlung bei Fälligkeit automatisch buchen';

  @override
  String get recurring_autoPayTime => 'Auto-Zahlungszeit';

  @override
  String get recurring_reminderEnabledSub =>
      'Du wirst am Fälligkeitstag benachrichtigt';

  @override
  String get recurring_reminderDisabledSub =>
      'Erhalte eine Erinnerung bei Fälligkeit';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Zusätzliche Erinnerung 2 Tage vorher';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Auch 2 Tage vor Fälligkeit erinnern';

  @override
  String get recurring_addRecurringBtn => 'Wiederkehrend hinzufügen';

  @override
  String get recurring_paymentDetails => 'Zahlungsdetails';

  @override
  String get recurring_linkedAccount => 'Verknüpftes Konto';

  @override
  String get recurring_deletedAccount => 'Gelöschtes Konto';

  @override
  String get recurring_frequency => 'Häufigkeit';

  @override
  String get recurring_type => 'Typ';

  @override
  String get recurring_startDate => 'Startdatum';

  @override
  String get recurring_nextDueDate => 'Nächste Fälligkeit';

  @override
  String get recurring_autoPay => 'Auto-Zahlung';

  @override
  String get recurring_reminder => 'Erinnerung';

  @override
  String get recurring_endDate => 'Enddatum';

  @override
  String get recurring_totalValue => 'Gesamtwert';

  @override
  String get recurring_notes => 'Notizen';

  @override
  String get recurring_amountVaries => 'Variabel';

  @override
  String get recurring_upcomingPayments => 'Anstehende Zahlungen';

  @override
  String recurring_remainingCount(String count) {
    return '$count verbleibend';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'Alle Raten abgeschlossen';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num von $total';
  }

  @override
  String get recurring_paymentPaid => 'Zahlung beglichen';

  @override
  String get recurring_paymentSkipped => 'Zahlung übersprungen';

  @override
  String get presets_transfer => 'Umbuchung';

  @override
  String get presets_selectDifferentAccounts =>
      'Bitte wähle unterschiedliche Quell- und Zielkonten.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Zielbetrag in $currency (Optional)';
  }

  @override
  String get transactions_transfers => 'Umbuchungen';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText Elemente ausgewählt',
      one: '1 Element ausgewählt',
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
      other: '$countText Einträge',
      one: '1 Eintrag',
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
  String get transactions_clearSelection => 'Auswahl aufheben';

  @override
  String get transactions_transferTitle => 'Umbuchung';

  @override
  String get transactions_transferBody =>
      'Diese Buchung ist Teil einer Konto-Umbuchung. Einzelne Teile können nicht direkt bearbeitet werden. Möchtest du die gesamte Umbuchung löschen?';

  @override
  String get transactions_deleteTransfer => 'Umbuchung löschen';

  @override
  String get transactions_transferDeleted => 'Umbuchung gelöscht';

  @override
  String get transactions_certTitle => 'Festgeldbuchung';

  @override
  String get transactions_certBody =>
      'Diese Buchung gehört zu einem Festgeld / Zertifikat. Verwalte sie über den Zertifikate-Bildschirm.';

  @override
  String get transactions_viewCertificate => 'Zertifikat ansehen';

  @override
  String get transactions_openCertificates => 'Zertifikate öffnen';

  @override
  String get transactions_loanFallback => 'Kredit';

  @override
  String get transactions_loanPayment => 'Kreditrate';

  @override
  String get transactions_goalContribution => 'Sparziel-Einzahlung';

  @override
  String get transactions_goalWithdrawal => 'Sparziel-Abhebung';

  @override
  String get calendar_repayment => 'Rückzahlung';

  @override
  String get calendar_transfersDue => 'Fällige Umbuchungen';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText Konten',
      one: '1 Konto',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Konten';

  @override
  String get accounts_tabCards => 'Karten';

  @override
  String get accounts_addCardBtn => 'Karte hinzufügen';

  @override
  String get accounts_addNewCardBtn => 'Neue Karte hinzufügen';

  @override
  String get accounts_editCard => 'Karte bearbeiten';

  @override
  String get accounts_cardNameHint => 'Kartenname (z. B. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Debitkarte';

  @override
  String get accounts_prepaidCard => 'Prepaid-Karte';

  @override
  String get accounts_pinToWidget => 'An Widget anheften';

  @override
  String get accounts_unpinFromWidget => 'Vom Widget lösen';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'Maximal 3 Konten anheftbar';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Bitte verknüpftes Bankkonto für diese Debitkarte wählen.';

  @override
  String get accounts_debitSharesBalance =>
      'Debitkarten teilen sich den Saldo mit dem verknüpften Bankkonto.';

  @override
  String get accounts_linkedBankRequired =>
      'Verknüpftes Bankkonto (Erforderlich)';

  @override
  String get accounts_amountCurrentlyOwed => 'Aktuell geschuldeter Betrag';

  @override
  String get accounts_initialAmountOwed => 'Anfänglich geschuldeter Betrag';

  @override
  String get accounts_cardDebtHint =>
      'Aktuellen Schuldenstand dieser Karte eingeben (wird als Schuld gespeichert)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Nächste Abrechnung schließt um Tag $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Spotpreis (${karat}k Gold/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Gewicht × Feingehalt';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'Konto hat $count aktive Daueraufträge. Bitte zuerst umbuchen oder löschen.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'Konto hat $count aktive Kredite. Bitte zuerst umbuchen oder löschen.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'Konto hat $count aktive Sparbriefe. Bitte zuerst einlösen oder löschen.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'Konto hat $count offene Leih-/Schuldeinträge. Bitte zuerst begleichen.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'Konto wird von $count Sparbeiträgen verwendet. Bitte zuerst ändern oder löschen.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'Konto wird in $count Vorlagen verwendet. Bitte zuerst ändern oder löschen.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'Konto ist mit $count Karten verknüpft. Bitte Verknüpfung aufheben oder Karten löschen.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Bitte ein Konto oder eine Karte wählen.';

  @override
  String get add_transaction_balanced => 'Ausgeglichen';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText ähnliche Transaktionen existieren bereits:',
      one: 'Eine ähnliche Transaktion existiert bereits:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets Budgets · $goals Ziele';
  }

  @override
  String get budget_savingsGoalsCaps => 'SPARZIELE';

  @override
  String budget_percentSaved(String percent) {
    return '$percent gespart';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'von $amount Ziel';
  }

  @override
  String get budget_goalsTab => 'Ziele';

  @override
  String get budget_completed => 'Abgeschlossen';

  @override
  String get savings_newGoal => 'Neues Sparziel';

  @override
  String get savings_editGoal => 'Sparziel bearbeiten';

  @override
  String get certificates_activePrincipal => 'Aktives Kapital';

  @override
  String get certificates_activeCount => 'Aktive Anzahl';

  @override
  String certificates_linkedBank(String name) {
    return 'Verknüpft: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendite: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Fällig am: $date';
  }

  @override
  String get certificates_settledCaps => 'EINGELÖST';

  @override
  String get certificates_activeCaps => 'AKTIV';

  @override
  String get certificates_annualRate => 'Jahreszins';

  @override
  String get certificates_periodicYieldLabel => 'Periodische Rendite';

  @override
  String get certificates_maturedAndSettled => 'Fällig & Abgerechnet';

  @override
  String get certificates_payoutOverride => 'Auszahlung (manuell)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Tag (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'Keine Bankkonten verfügbar. Bitte erst ein Bankkonto für Auszahlungen anlegen.';

  @override
  String get certificates_selectLinkedBank =>
      'Bitte ein verknüpftes Bankkonto wählen.';

  @override
  String get creditCard_noFundingAccounts =>
      'Keine Bank- oder Barkonten für die Zahlung verfügbar.';

  @override
  String get creditCard_processing => 'Wird verarbeitet...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '$amount zahlen';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Schulden- & Kreditraten diesen Monat';

  @override
  String get insights_spendingForecast => 'Ausgabenprognose';

  @override
  String get insights_forecastPrefix => 'Bei diesem Tempo gibst du ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' bis Ende $month aus — noch $days Tage.';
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
      'Schätzung anhand bisheriger Ausgaben ohne künftige Daueraufträge.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Basierend auf den ersten $days Tagen — Genauigkeit steigt im Monatsverlauf.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Progn.: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent vom Budget)';
  }

  @override
  String get insights_outstanding => 'Ausstehend';

  @override
  String get insights_monthlyObligation => 'Monatliche Rate';

  @override
  String get loans_principal => 'Kreditbetrag';

  @override
  String get loans_interestRate => 'Zinssatz';

  @override
  String get loans_duration => 'Laufzeit';

  @override
  String get loans_transferTo => 'Kreditbetrag gutschreiben auf';

  @override
  String get loans_payFrom => 'Raten zahlen von';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Fällig: Tag $day um $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count aktiv';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count Finanztools & Einstellungen';
  }

  @override
  String get more_totalWealthCaps => 'GESAMTVERMÖGEN';

  @override
  String get more_liveNetWorthSub =>
      'Live-Nettovermögen über alle Konten und Anlagen';

  @override
  String more_assetsAmount(String amount) {
    return 'Vermögen: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Schulden: $amount';
  }

  @override
  String get netWorth_debtFree => 'Schuldenfrei';

  @override
  String get netWorth_showLess => 'Weniger anzeigen';

  @override
  String netWorth_showAll(String count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Keine Verbindlichkeiten erfasst! Aktuelle Schulden betragen 0,00.';
  }

  @override
  String get netWorth_lentDebts => 'Verliehen / Schulden';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Vermögen: $assets · Konten: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Name ist erforderlich';

  @override
  String get onboarding_popularCurrencies => 'Beliebte Währungen';

  @override
  String get onboarding_debitCardNextStep =>
      'Du kannst im nächsten Schritt eine Debitkarte für dieses Bankkonto hinzufügen';

  @override
  String get onboarding_addDebitCardTitle => 'Debitkarte hinzufügen';

  @override
  String get onboarding_addDebitCardDesc =>
      'Verknüpfe eine Debitkarte mit deinem neuen Bankkonto für müheloses Tracking.';

  @override
  String get onboarding_cardName => 'Kartenname';

  @override
  String get onboarding_cardholderName => 'Karteninhaber';

  @override
  String onboarding_last4Digits(String digits) {
    return 'Letzte 4 Ziffern';
  }

  @override
  String get onboarding_cardColor => 'Kartenfarbe';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'von $total Tagen ohne Ausgaben';
  }

  @override
  String get wrapped_savingsRateLabel => 'Sparquote';

  @override
  String get wrapped_topCategoryLabel => 'Top-Kategorie';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Tage ohne Ausgaben';

  @override
  String get wrapped_footerTag => '★ Private & Offline Finanzkontrolle ★';

  @override
  String get yearly_tapToExpand => 'Tippen zum Erweitern';

  @override
  String get yearly_noDataBadge => 'Keine Daten';

  @override
  String get export_formatHeader => 'EXPORTFORMAT';

  @override
  String export_pdfPeriod(String range) {
    return 'Zeitraum: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Währung: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Erstellt: $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Seite $page von $total';
  }

  @override
  String get export_pdfTotalAssets => 'Gesamtvermögen';

  @override
  String get export_pdfTotalLiabilities => 'Gesamtverbindlichkeiten';

  @override
  String get export_pdfCurrentNetWorth => 'Aktuelles Nettovermögen';

  @override
  String get export_pdfCategory => 'Kategorie';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Betrag ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% der Gesamtausgaben';

  @override
  String get backup_encryptedTitle => 'Verschlüsseltes Backup';

  @override
  String get backup_encryptedPrompt =>
      'Gib das Passwort ein, mit dem diese Backupdatei verschlüsselt wurde:';

  @override
  String get backup_password => 'Passwort';

  @override
  String get backup_confirmPassword => 'Passwort bestätigen';

  @override
  String get backup_decryptContinue => 'Entschlüsseln & Fortfahren';

  @override
  String get backup_chooseRestoreMode => 'Wiederherstellungsmodus wählen';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Wähle, ob das gesamte Backup oder nur bestimmte Finanzdaten wiederhergestellt werden sollen.';

  @override
  String get backup_selectiveRestore => 'Selektive Wiederherstellung';

  @override
  String get backup_selectiveRestoreDesc =>
      'Bestimmte Daten wiederherstellen, ohne den Rest zu überschreiben.';

  @override
  String get backup_fullRestore => 'Vollständige Wiederherstellung';

  @override
  String get backup_fullRestoreDesc =>
      'Ersetzt alle aktuellen Tabellen und Einstellungen vollständig mit den Backupdaten.';

  @override
  String get backup_selectiveBackup => 'Selektives Backup';

  @override
  String get backup_selectiveBackupBtn => 'Selektives Backup...';

  @override
  String get backup_selectiveBackupDesc =>
      'Wähle die Finanzdaten aus, die in JSON exportiert werden sollen.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Ausgewählte Daten erfolgreich wiederhergestellt!';

  @override
  String get backup_savingsGoals => 'Sparziele';

  @override
  String get backup_savingsContributions => 'Sparbeiträge';

  @override
  String get backup_encryptionDisabled => 'Backup-Verschlüsselung deaktiviert';

  @override
  String get backup_encryptionEnabled => 'Backup-Verschlüsselung aktiviert';

  @override
  String backup_encryptionFailed(String error) {
    return 'Aktivierung fehlgeschlagen: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Auto-Backups verschlüsseln';

  @override
  String get backup_encryptAutoDesc =>
      'Schützt Auto-Backups mit AES-GCM-256. Ohne Passwort sind Backups unwiederbringlich.';

  @override
  String get backup_passwordEmpty => 'Passwort darf nicht leer sein';

  @override
  String get backup_passwordsMismatch => 'Passwörter stimmen nicht überein';

  @override
  String get backup_setPassword => 'Passwort festlegen';

  @override
  String backup_autoCreated(String file) {
    return 'Auto-Backup erstellt: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Auto-Backup fehlgeschlagen: $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Nächtlich um ca. 02:00 Uhr in gewählten Ordner';
  }

  @override
  String get backup_noFolderSelected => 'Kein Ordner ausgewählt';

  @override
  String get backup_keepCopies => 'Kopien behalten:';

  @override
  String get backup_encryptAes => 'Backup verschlüsseln (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Fehlgeschlagen: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Zuletzt: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Wird gesichert...';

  @override
  String get backup_backUpNow => 'Jetzt sichern';

  @override
  String backup_androidIdleNote(String time) {
    return 'Läuft um ca. 02:00 Uhr. Android kann die Ausführung im Ruhezustand verzögern.';
  }

  @override
  String get backup_selectAll => 'Alle auswählen';

  @override
  String get backup_deselectAll => 'Alle abwählen';

  @override
  String get backup_selectiveSaved => 'Selektives Backup gespeichert!';

  @override
  String backup_exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String backup_exportSelected(String count) {
    return '$count Kategorien exportieren';
  }

  @override
  String backup_restoreSelected(String count) {
    return '$count Kategorien wiederherstellen';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Nur ausgewählte Bereiche werden wiederhergestellt. Übrige Konten und Daten bleiben erhalten.';

  @override
  String backup_countInBackup(String count) {
    return '$count im Backup';
  }

  @override
  String get backup_entityTxSplitsPresets =>
      'Transaktionen, Aufteilungen & Vorlagen';

  @override
  String get backup_entityRecurringHistory => 'Daueraufträge & Verlauf';

  @override
  String get backup_entityLoansPayments => 'Kredite & Zahlungen';

  @override
  String get backup_entityLentContacts => 'Verliehenes Geld & Kontakte';

  @override
  String get backup_entityAssetsValuables => 'Vermögenswerte & Wertsachen';

  @override
  String get backup_entityWishlistGoals => 'Wunschliste & Sparziele';

  @override
  String get common_perDay => '/ Tag';

  @override
  String common_daysShort(String count) {
    return '$count T';
  }

  @override
  String get common_splitCaps => 'GETEILT';

  @override
  String budget_deletedCategory(String name) {
    return '$name gelöscht';
  }

  @override
  String get loans_paymentDeleted => 'Zahlung gelöscht';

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
    return '$frequency (Tag $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount am $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Kreditkartenabrechnung — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Hauptbank';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY MITGLIED';

  @override
  String get onboarding_defaultUser => 'Benutzer';

  @override
  String get export_excelSheetName => 'Transaktionen';

  @override
  String get export_headerDate => 'Datum';

  @override
  String get export_headerDescription => 'Beschreibung';

  @override
  String get export_headerType => 'Typ';

  @override
  String get export_headerAmount => 'Betrag';

  @override
  String get export_headerCurrency => 'Währung';

  @override
  String get export_headerAccount => 'Konto';

  @override
  String get export_headerCategory => 'Kategorie';

  @override
  String get export_headerSubcategory => 'Unterkategorie';

  @override
  String get export_headerNote => 'Notiz';

  @override
  String get cat_food_exp => 'Essen & Trinken';

  @override
  String get cat_transport => 'Verkehr';

  @override
  String get cat_shopping => 'Einkaufen';

  @override
  String get cat_bills => 'Rechnungen & Nebenkosten';

  @override
  String get cat_health => 'Gesundheit';

  @override
  String get cat_entertainment => 'Unterhaltung';

  @override
  String get cat_education => 'Bildung';

  @override
  String get cat_personal => 'Körperpflege';

  @override
  String get cat_salary => 'Gehalt';

  @override
  String get cat_freelance => 'Freiberuf';

  @override
  String get cat_investments => 'Investitionen';

  @override
  String get cat_gifts => 'Geschenke';

  @override
  String get cat_other_inc => 'Sonstige Einnahmen';

  @override
  String get cat_other_exp => 'Sonstige Ausgaben';

  @override
  String get cat_sys_transfer => 'Überweisung';

  @override
  String get cat_sys_investment => 'Anlage';

  @override
  String get sub_groceries => 'Lebensmittel';

  @override
  String get sub_restaurants => 'Restaurants';

  @override
  String get sub_delivery => 'Lieferdienst';

  @override
  String get sub_coffee_tea => 'Kaffee & Tee';

  @override
  String get sub_fuel => 'Kraftstoff';

  @override
  String get sub_public_transit => 'Öffentliche Verkehrsmittel';

  @override
  String get sub_taxi_ride => 'Taxi & Fahrten';

  @override
  String get sub_maintenance => 'Wartung';

  @override
  String get sub_parking_tolls => 'Parken & Maut';

  @override
  String get sub_clothing => 'Kleidung';

  @override
  String get sub_electronics => 'Elektronik';

  @override
  String get sub_home_furniture => 'Haus & Möbel';

  @override
  String get sub_gifts => 'Geschenke';

  @override
  String get sub_electricity => 'Strom';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Wasser';

  @override
  String get sub_phone => 'Telefon';

  @override
  String get sub_medicine => 'Medikamente';

  @override
  String get sub_doctor => 'Arzt';

  @override
  String get sub_movies => 'Filme';

  @override
  String get sub_games => 'Spiele';

  @override
  String get sub_subscriptions => 'Abonnements';

  @override
  String get notif_overBudgetTitle => '🚨 Budget überschritten';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount über Ihrem $period-Limit';
  }

  @override
  String get notif_goalReachedTitle => ' Sparziel erreicht';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Sie haben Ihr Sparziel von $amount für $name erreicht!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Zertifikatsausschüttung fällig';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Bevorstehende Zertifikatsausschüttung';

  @override
  String notif_certPayoutBody(String name) {
    return 'Zinsertrag für $name ist heute fällig.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Zinsertrag für $name ist in 2 Tagen fällig.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Rechnung heute fällig';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Rechnung bald fällig';

  @override
  String get notif_dailyReminderTitle => '📝 Tägliche Erinnerung';

  @override
  String get notif_dailyReminderBody =>
      'Vergessen Sie nicht, Ihre heutigen Ausgaben einzutragen.';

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
    return '$emoji Fällig: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Kreditrate fällig';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'Die Rate für $name ist heute fällig.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Auto-Backup fehlgeschlagen';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy konnte Ihr geplantes Backup nicht erstellen: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Überweisung über $amount fällig';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Einnahme über $amount fällig';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Zahlung über $amount fällig';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Ihre $name-Rechnung ist heute fällig.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Ihre $name-Rechnung ist in 2 Tagen fällig.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount, die Sie an $name verliehen haben, sind heute fällig';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount, die Sie von $name geliehen haben, sind heute fällig';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Überweisung über $amount in 2 Tagen fällig';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount in 2 Tagen erwartet';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount in 2 Tagen fällig';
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
  String get version_stateUnknown => 'Noch nicht geprüft';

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
  String get correction_title => 'Kontokorrektur';

  @override
  String get correction_deposit => 'Einzahlung';

  @override
  String get correction_withdrawal => 'Auszahlung';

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
  String get version_stateLatest => 'Neueste Version';

  @override
  String get version_stateUpdate => 'Update verfügbar';

  @override
  String get version_stateOutdated => 'Veraltet';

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
