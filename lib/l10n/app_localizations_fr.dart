// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
  String get appTitle => 'Dépense';

  @override
  String get settings_title => 'Paramètres';

  @override
  String get settings_appearance => 'Apparence';

  @override
  String get settings_theme => 'Thème';

  @override
  String get settings_system => 'Système';

  @override
  String get settings_light => 'Clair';

  @override
  String get settings_dark => 'Sombre';

  @override
  String get settings_amoledTitle => 'Noir pur (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'Force les arrière-plans noirs en mode sombre';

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
  String get settings_systemDefault => 'Défaut du système';

  @override
  String get settings_dynamicColor => 'Couleur dynamique';

  @override
  String get settings_dynamicColorSubtitle =>
      'Utiliser les couleurs du papier peint du système';

  @override
  String get settings_accentColor => 'Couleur d\'accentuation';

  @override
  String get settings_accentColorSubtitle =>
      'Choisissez une couleur de graine pour l\'application';

  @override
  String get settings_appFont => 'Police de l\'application';

  @override
  String get settings_currency => 'Devise';

  @override
  String get settings_defaultCurrency => 'Devise par défaut';

  @override
  String get settings_preferences => 'Préférences';

  @override
  String get settings_weekStartsOn => 'La semaine commence le';

  @override
  String get settings_monday => 'Lundi';

  @override
  String get settings_sunday => 'Dimanche';

  @override
  String get settings_hideBalance => 'Masquer le solde';

  @override
  String get settings_hideBalanceSubtitle =>
      'Afficher ••••• au lieu des montants';

  @override
  String get settings_language => 'Langue';

  @override
  String get settings_profile => 'Profil';

  @override
  String get settings_displayName => 'Nom d\'affichage';

  @override
  String get settings_notSet => 'Non défini';

  @override
  String get settings_about => 'À propos';

  @override
  String get settings_version => 'Version';

  @override
  String get settings_privacy => 'Confidentialité';

  @override
  String settings_privacySubtitle(String percent) {
    return 'Toutes les données stockées localement — 100% hors ligne';
  }

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'Voir le code source';

  @override
  String get settings_developer => 'Développeur';

  @override
  String get settings_developerSubtitle =>
      'Découvrez d\'autres projets par Mina Android';

  @override
  String get settings_githubProfile => 'Profil GitHub';

  @override
  String get settings_developerWebsite => 'Site du développeur';

  @override
  String get settings_close => 'Fermer';

  @override
  String get settings_yourName => 'Votre nom';

  @override
  String get settings_cancel => 'Annuler';

  @override
  String get settings_save => 'Enregistrer';

  @override
  String recurring_expenses(Object count) {
    return 'Dépenses ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Revenus ($count)';
  }

  @override
  String get recurring_monthly => 'Mensuel';

  @override
  String get recurring_weekly => 'Hebdomadaire';

  @override
  String get recurring_noRecurringExpenses => 'Aucune dépense récurrente';

  @override
  String get recurring_noRecurringIncome => 'Aucun revenu récurrent';

  @override
  String get recurring_addExpense => 'Ajouter une dépense';

  @override
  String get recurring_addIncome => 'Ajouter un revenu';

  @override
  String get recurring_tapPlusToAddOne => 'Appuyez sur + pour en ajouter';

  @override
  String recurring_nextDue(Object date) {
    return 'Next due $date';
  }

  @override
  String recurring_fromOngoing(Object date) {
    return 'Depuis le $date · En cours';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total payés';
  }

  @override
  String recurring_totalAmount(Object amount) {
    return 'Total : $amount';
  }

  @override
  String get recurring_overdue => 'En retard !';

  @override
  String get recurring_dueToday => 'Dû aujourd\'hui';

  @override
  String recurring_dueInDays(Object days) {
    return 'Dû dans $days j';
  }

  @override
  String get recurring_edit => 'Modifier';

  @override
  String get recurring_skipBtn => 'Passer';

  @override
  String recurring_nextDate(Object date) {
    return 'Prochain : $date';
  }

  @override
  String get recurring_pay => 'Payer';

  @override
  String get recurring_del => 'Suppr';

  @override
  String recurring_historyCount(Object count) {
    return 'Historique ($count)';
  }

  @override
  String get recurring_paymentHistory => 'Historique des paiements';

  @override
  String get recurring_notificationPermissionDenied =>
      'Permission de notification refusée. Activez-la dans Paramètres → Applications → Expensy → Notifications.';

  @override
  String get recurring_remindMeAt => 'Me le rappeler à';

  @override
  String get recurring_editRecurring => 'Modifier la récurrence';

  @override
  String get recurring_addRecurring => 'Ajouter un paiement récurrent';

  @override
  String get recurring_name => 'Nom';

  @override
  String get recurring_amountPerPayment => 'Montant par paiement';

  @override
  String recurring_firstDate(Object date) {
    return 'Premier : $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Dernier : $date';
  }

  @override
  String get recurring_noLastPaymentOngoing =>
      'Pas de dernier paiement (en cours)';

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
  String get accounts_refreshExchangeRates => 'Actualiser les taux de change';

  @override
  String get accounts_noAccounts => 'Aucun compte';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Appuyez sur + pour ajouter votre premier compte';

  @override
  String get accounts_fetchingExchangeRates =>
      'Récupération des taux de change…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Taux de change indisponibles (hors ligne). Soldes affichés dans la devise native.';

  @override
  String get accounts_unknown => 'Inconnu';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Taux mis à jour à $timeStr · Appuyez sur ↺ pour rafraîchir';
  }

  @override
  String get accounts_goldCaps => 'OR';

  @override
  String get accounts_balance => 'Solde';

  @override
  String get accounts_income => 'Revenus';

  @override
  String get accounts_movedThisMonth => 'Moved this month';

  @override
  String get accounts_noMovementThisMonth =>
      'Nothing moved in this account this month';

  @override
  String get accounts_expense => 'Dépenses';

  @override
  String get accounts_txs => 'Émissions';

  @override
  String get accounts_value => 'Valeur';

  @override
  String get accounts_karat => 'Carat';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage pur';
  }

  @override
  String get accounts_weightLabel => 'Poids';

  @override
  String get accounts_perGram => 'Par gramme';

  @override
  String get accounts_bank => 'Banque';

  @override
  String get accounts_cash => 'Espèces';

  @override
  String get accounts_savings => 'Épargne';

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
  String get accounts_creditCard => 'Carte de crédit';

  @override
  String get accounts_eWallet => 'Portefeuille électronique';

  @override
  String get accounts_gold => 'Or';

  @override
  String get accounts_editAccount => 'Modifier le compte';

  @override
  String get accounts_addAccount => 'Ajouter un nouveau compte';

  @override
  String get accounts_accountName => 'Nom du compte';

  @override
  String get accounts_weightInGrams => 'Poids en grammes';

  @override
  String get accounts_initialBalance => 'Solde initial';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Ne comptera pas dans le total de votre écran d\'accueil';

  @override
  String get accounts_saveChanges => 'Enregistrer les modifications';

  @override
  String get accounts_addAccountBtn => 'Ajouter un compte';

  @override
  String get accounts_fetchingGoldPrice => 'Récupération du prix de l\'or…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Prix de l\'or indisponible — vérifiez votre connexion';

  @override
  String lended_person_owesYou(Object name) {
    return '$name vous doit';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Vous devez à $name';
  }

  @override
  String get lended_person_allSettledUp => 'Tout est réglé';

  @override
  String get lended_person_noRecordsYet => 'Aucun enregistrement';

  @override
  String get lended_person_tapPlusToLog =>
      'Appuyez sur + pour consigner l\'argent prêté ou emprunté';

  @override
  String get lended_person_name => 'Nom';

  @override
  String get lended_person_folderOptional =>
      'Folder (optional, e.g. Family Home)';

  @override
  String get lended_person_notesOptional => 'Notes (facultatif)';

  @override
  String get lended_person_lent => 'Prêté';

  @override
  String get lended_person_borrowed => 'Emprunté';

  @override
  String get lended_person_overdue => 'En retard !';

  @override
  String lended_person_due(Object date) {
    return 'Dû le $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Rappel à $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Permission de notification refusée. Activez-la dans Paramètres → Applications → Expensy → Notifications.';

  @override
  String get lended_person_remindMeAtPrompt => 'Me le rappeler à';

  @override
  String get lended_person_editRecord => 'Modifier l\'enregistrement';

  @override
  String get lended_person_addRecord => 'Ajouter un enregistrement';

  @override
  String get lended_person_amount => 'Montant';

  @override
  String lended_person_dueColon(Object date) {
    return 'Dû : $date';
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
  String get lended_person_noDueDate => 'Pas de date d\'échéance';

  @override
  String get lended_person_setDueFirst =>
      'Définir d\'abord une date d\'échéance';

  @override
  String get lended_person_notifiedOnDue =>
      'Vous serez averti à la date d\'échéance';

  @override
  String get lended_person_getNotifiedWhenDue => 'Être averti à l\'échéance';

  @override
  String get lended_person_thatTimePassed =>
      'Cette heure est déjà passée aujourd\'hui — vous serez bientôt averti à la place.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'La notification se déclenche le $date à $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Enregistrer les modifications';

  @override
  String get lended_person_addRecordBtn => 'Ajouter un enregistrement';

  @override
  String get transactions_searchTransactions =>
      'Rechercher des transactions...';

  @override
  String get transactions_all => 'Tout';

  @override
  String get transactions_income => 'Revenus';

  @override
  String get transactions_expenses => 'Dépenses';

  @override
  String get transactions_lent => 'Prêté';

  @override
  String get transactions_borrowed => 'Emprunté';

  @override
  String get transactions_noTransactions => 'Aucune transaction';

  @override
  String get transactions_tapPlusToAddOne => 'Appuyez sur + pour en ajouter';

  @override
  String get transactions_today => 'Aujourd\'hui';

  @override
  String get transactions_dayNet => 'Net';

  @override
  String get transactions_yesterday => 'Hier';

  @override
  String transactions_lentTo(Object name) {
    return 'Prêté à $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Emprunté à $name';
  }

  @override
  String get transactions_unknown => 'Inconnu';

  @override
  String transactions_due(Object date) {
    return 'Dû le $date';
  }

  @override
  String get transactions_unsettled => 'Non réglé';

  @override
  String get onboarding_restoreFailed =>
      'Échec de la restauration : le fichier est peut-être corrompu ou ne correspond pas à une sauvegarde Expensy.';

  @override
  String get onboarding_continue => 'Continuer';

  @override
  String get onboarding_getStarted => 'Commencer';

  @override
  String onboarding_yourPersonalTracker(String percent) {
    return 'Votre outil de suivi financier personnel 100% hors ligne.\nVous avez déjà une sauvegarde d\'un autre appareil ou d\'une installation précédente ?';
  }

  @override
  String get onboarding_restoring => 'Restauration...';

  @override
  String get onboarding_chooseBackupFile => 'Choisir un fichier de sauvegarde';

  @override
  String get onboarding_letsGetYouSetUp => 'Installons votre profil';

  @override
  String get onboarding_yourName => 'Votre nom';

  @override
  String get onboarding_accountName => 'Nom du compte';

  @override
  String get onboarding_bank => 'Banque';

  @override
  String get onboarding_cash => 'Espèces';

  @override
  String get onboarding_savings => 'Épargne';

  @override
  String get onboarding_credit => 'Crédit';

  @override
  String get onboarding_wallet => 'Portefeuille';

  @override
  String get onboarding_startingBalance => 'Solde initial';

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
      'Ceci remplacera TOUTES vos données actuelles par la sauvegarde.\nCette action est irréversible.';

  @override
  String get backup_whatsIncluded => 'Ce qui est inclus';

  @override
  String get backup_backupDescription =>
      'Chaque sauvegarde inclut toutes vos données — comptes, transactions, paiements récurrents et leur historique, budgets, liste de souhaits, personnes et enregistrements de prêts, actifs, catégories et paramètres de l\'application.';

  @override
  String get backup_saving => 'Enregistrement...';

  @override
  String get backup_saveBackup => 'Enregistrer la sauvegarde';

  @override
  String get backup_restoring => 'Restauration...';

  @override
  String get backup_restoreBackupBtn => 'Restaurer la sauvegarde';

  @override
  String get backup_restoreWarningText =>
      'Compatible avec les sauvegardes de toute version de l\'application. Les champs manquants sont remplis avec des valeurs par défaut sûres.';

  @override
  String get backup_included => 'inclus';

  @override
  String get backup_accounts => 'Comptes';

  @override
  String get backup_transactions => 'Opérations';

  @override
  String get backup_recurringPayments => 'Paiements récurrents';

  @override
  String get backup_recurringHistory => 'Historique des récurrences';

  @override
  String get backup_budgets => 'Budgets';

  @override
  String get backup_wishlist => 'Liste de souhaits';

  @override
  String get backup_lentPeople => 'Prêts/Emprunts — Personnes';

  @override
  String get backup_lentRecords => 'Prêts/Emprunts — Enregistrements';

  @override
  String get backup_assets => 'Actifs';

  @override
  String get backup_categories => 'Catégories';

  @override
  String get backup_settings => 'Paramètres';

  @override
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Sauvegarde réussie :\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Échec de la sauvegarde : $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (mis à jour de la v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Données restaurées avec succès !$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
    return 'Échec de la restauration : $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Échec de la restauration : le fichier est peut-être corrompu ou ne correspond pas à une sauvegarde Expensy.';

  @override
  String get budget_noBudgetsYet => 'Aucun budget';

  @override
  String get budget_tapToAddBudget =>
      'Appuyez sur + pour définir une limite de dépenses par catégorie';

  @override
  String get budget_budgeted => 'Budgété';

  @override
  String get budget_budgetedPerMonth => 'Budgeted per month';

  @override
  String get budget_leftToSpend => 'Reste à dépenser';

  @override
  String get budget_spent => 'Dépensé';

  @override
  String get budget_spentThisMonth => 'Spent this month';

  @override
  String get budget_overLimit => 'Dépassement';

  @override
  String get budget_unknown => 'Inconnu';

  @override
  String get budget_weeklyLabel => 'Hebdomadaire';

  @override
  String get budget_monthlyLabel => 'Mensuel';

  @override
  String budget_overAmount(Object amount) {
    return 'Dépassement de $amount';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount restants';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent utilisé';
  }

  @override
  String get budget_editBudget => 'Modifier le budget';

  @override
  String get budget_setBudget => 'Ajouter un nouveau budget';

  @override
  String get budget_budgetAmount => 'Montant du budget';

  @override
  String budget_previewFor(Object catName) {
    return 'Aperçu pour \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Dépensé : $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
    return 'sur $amount';
  }

  @override
  String get budget_saveChanges => 'Enregistrer les modifications';

  @override
  String get budget_budget => 'Budget';

  @override
  String get budget_rollover => 'Report de budget (Enveloppe)';

  @override
  String get budget_rolloverDesc =>
      'Reporter les surplus inutilisés ou les déficits sur la période suivante';

  @override
  String get budget_rolloverBadge => 'Report';

  @override
  String budget_base(Object amount) {
    return 'Base : $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Report ($period) : $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Total disponible : $amount';
  }

  @override
  String get budget_lastWeek => 'Semaine dernière';

  @override
  String get pacing_dailyBudget => 'Dépense sereine';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Dépense sereine : $amount/jour ($days jours restants)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Rythme élevé — limiter à $amount/jour';
  }

  @override
  String get pacing_overPaced =>
      'Alerte de rythme — ralentissez pour respecter le budget';

  @override
  String get pacing_budgetExhausted =>
      'Budget épuisé — plus de marge quotidienne';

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
  String get pacing_onTrack => 'Dans les clous';

  @override
  String get pacing_fast => 'Rythme élevé';

  @override
  String get pacing_alert => 'Alerte rythme';

  @override
  String pacing_daysLeft(Object days) {
    return '$days jours restants';
  }

  @override
  String get pacing_setBudgetPrompt => 'Appuyez pour définir des budgets →';

  @override
  String get pacing_dailyAvgPace => 'Rythme quotidien';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / jour';
  }

  @override
  String get calendar_title => 'Calendrier financier';

  @override
  String get calendar_subtitle => 'Carte thermique des dépenses et échéances';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count jours sans dépense';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Journée zéro dépense !';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Belle discipline financière sans aucune dépense aujourd\'hui.';

  @override
  String get calendar_billsDue => 'Factures et abonnements dus';

  @override
  String get calendar_loansDue => 'Mensualités de prêt dues';

  @override
  String get calendar_forwardBills => 'Factures et abonnements';

  @override
  String get calendar_forwardLoans => 'Mensualités de prêt';

  @override
  String get calendar_forwardCards => 'Card statements';

  @override
  String get calendar_lendedDue => 'Remboursements attendus';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transactions ($count)';
  }

  @override
  String get calendar_noActivity =>
      'Aucune transaction ni échéance à cette date';

  @override
  String get calendar_today => 'Aujourd\'hui';

  @override
  String calendar_averageDaily(Object amount) {
    return 'Moyenne quotidienne : $amount';
  }

  @override
  String get wrapped_title => 'Rétrospective Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Votre bilan de $month est prêt !';
  }

  @override
  String get wrapped_bannerSub =>
      'Appuyez pour voir votre histoire financière mensuelle';

  @override
  String get wrapped_theBigPicture => 'Vue d\'ensemble';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Voici comment votre argent a circulé en $month';
  }

  @override
  String get wrapped_totalInflow => 'Revenus totaux';

  @override
  String get wrapped_totalOutflow => 'Dépenses totales';

  @override
  String get wrapped_netSavings => 'Épargne nette';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Taux d\'épargne : $rate';
  }

  @override
  String get wrapped_topCategoryTitle => 'Où est passé votre argent ?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Votre principale catégorie de dépense était $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent de vos dépenses totales';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Plus gros achat';

  @override
  String get wrapped_biggestSplurgeSub => 'Votre plus grosse dépense du mois';

  @override
  String get wrapped_noSplurge =>
      'Pas d\'excès ! Vous n\'avez eu aucune dépense ce mois-ci.';

  @override
  String get wrapped_heroHabitTitle => 'Habitude héroïque';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count jours sans dépenses';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Vous avez atteint $count jours sans dépenses. Discipline financière exceptionnelle !';
  }

  @override
  String get wrapped_receiptTitle => 'Relevé mensuel';

  @override
  String get wrapped_obscureToggle => 'Masquer les montants pour partager';

  @override
  String get wrapped_showToggle => 'Afficher les montants';

  @override
  String get wrapped_replay => 'Rejouer l\'histoire';

  @override
  String get insights_other => 'Autre';

  @override
  String get insights_noDataYet => 'Aucune donnée pour l\'instant';

  @override
  String get compare_nothingToCompare => 'Nothing to compare';

  @override
  String get insights_addSomeTransactions =>
      'Ajoutez des transactions pour voir les statistiques';

  @override
  String get insights_thisMonthVsLastMonth => 'Ce mois vs le mois dernier';

  @override
  String get insights_dailyAverage => 'Moyenne quotidienne';

  @override
  String insights_perDayBasedOn(Object days) {
    return 'par jour · basé sur $days jours ce mois-ci';
  }

  @override
  String get insights_incomeVsExpenses => 'Revenus vs Dépenses';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Revenus $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Dépenses $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent économisés ce mois-ci';
  }

  @override
  String get insights_topSpendingCategories =>
      'Catégories de dépenses principales';

  @override
  String insights_percentOfTotal(Object percent) {
    return '$percent du total';
  }

  @override
  String get insights_biggestExpenseThisMonth =>
      'Plus grande dépense ce mois-ci';

  @override
  String get insights_categoryTrends =>
      'Tendances des catégories (vs le mois dernier)';

  @override
  String get insights_12MonthTrend => 'Tendance sur 12 mois';

  @override
  String get insights_incomeLabel => 'Revenus';

  @override
  String get insights_expensesLabel => 'Dépenses';

  @override
  String get categories_expenseLabel => 'Dépense';

  @override
  String get categories_incomeLabel => 'Revenu';

  @override
  String get categories_editCategory => 'Modifier la catégorie';

  @override
  String get categories_addCategory => 'Ajouter une catégorie';

  @override
  String get categories_nameArabic => 'Arabic name (optional)';

  @override
  String get categories_nameArabicHint => 'Shown when the app is in Arabic';

  @override
  String get categories_categoryName => 'Nom de la catégorie';

  @override
  String get categories_saveChanges => 'Enregistrer les modifications';

  @override
  String get statistics_other => 'Autre';

  @override
  String get statistics_allAccounts => 'Tous les comptes';

  @override
  String get statistics_income => 'Revenus';

  @override
  String get statistics_expenses => 'Dépenses';

  @override
  String get statistics_expense => 'Dépense';

  @override
  String get statistics_net => 'Net';

  @override
  String statistics_6MonthOverviewAccount(Object accountName) {
    return 'Aperçu sur 6 mois · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Aperçu sur 6 mois';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent du budget';
  }

  @override
  String get add_transaction_editTransaction => 'Modifier la transaction';

  @override
  String get add_transaction_addTransaction => 'Saisir une transaction';

  @override
  String get add_transaction_amount => 'Montant';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
    return '≈ $amount seront déduits de $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'compte';

  @override
  String get add_transaction_descriptionOptional => 'Description (facultatif)';

  @override
  String get add_transaction_noteOptional => 'Note (facultatif)';

  @override
  String get add_transaction_saveChanges => 'Enregistrer les modifications';

  @override
  String get more_statistics => 'Statistiques';

  @override
  String get more_statisticsSub => 'Graphiques et résumé mensuel';

  @override
  String get more_insights => 'Aperçus';

  @override
  String get more_insightsSub =>
      'Tendances, moyennes et analyse des catégories';

  @override
  String get more_currencyConverter => 'Convertisseur de devises';

  @override
  String get more_currencyConverterSub =>
      'Convertissez entre les devises instantanément';

  @override
  String get more_wishlist => 'Liste de souhaits';

  @override
  String more_wishlistSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Argent prêté';

  @override
  String more_lentMoneySub(Object count) {
    return '$count en attente';
  }

  @override
  String get more_assets => 'Actifs';

  @override
  String more_assetsSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs',
      one: '1 actif',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Catégories';

  @override
  String more_categoriesSub(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count catégories',
      one: '1 catégorie',
    );
    return '$_temp0';
  }

  @override
  String get more_hubDebts => 'Debts';

  @override
  String get more_hubInstalments => 'Instalments';

  @override
  String get more_exportTransactions => 'Exporter les transactions';

  @override
  String get more_exportTransactionsSub => 'Enregistrer sous Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Sauvegarder et restaurer';

  @override
  String get more_backupRestoreSub => 'Enregistrez ou chargez vos données';

  @override
  String get more_settings => 'Paramètres';

  @override
  String get more_settingsSub => 'Thème, devise et préférences';

  @override
  String get more_sectionTools => 'Outils financiers';

  @override
  String get more_sectionAnalytics => 'Analyses & Aperçus';

  @override
  String get more_sectionPreferences => 'Préférences & Données';

  @override
  String home_greeting(Object name) {
    return 'Salut, $name 👋';
  }

  @override
  String get home_there => 'toi';

  @override
  String get home_income => 'Revenus';

  @override
  String get home_expenses => 'Dépenses';

  @override
  String get home_net => 'Net';

  @override
  String get wishlist_noItems => 'Aucun élément dans la liste de souhaits';

  @override
  String get wishlist_noItemsSub =>
      'Appuyez sur + pour ajouter des éléments pour lesquels vous économisez';

  @override
  String get wishlist_editItem => 'Modifier l\'élément';

  @override
  String get wishlist_addWishlistItem =>
      'Ajouter un élément à la liste de souhaits';

  @override
  String get wishlist_itemName => 'Nom de l\'élément';

  @override
  String get wishlist_targetPrice => 'Prix cible';

  @override
  String get wishlist_priorityLow => 'Basse';

  @override
  String get wishlist_priorityMedium => 'Moyenne';

  @override
  String get wishlist_priorityHigh => 'Haute';

  @override
  String get wishlist_notesOptional => 'Notes (facultatif)';

  @override
  String get wishlist_saveChanges => 'Enregistrer les modifications';

  @override
  String get wishlist_addItem => 'Ajouter l\'élément';

  @override
  String get wishlist_fundThisItem => 'Financer l\'article';

  @override
  String wishlist_funded(String percent, String saved, String target) {
    return '$percent financé ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Objectif atteint — prêt à acheter !';

  @override
  String get wishlist_buyNow => 'Acheter maintenant';

  @override
  String get wishlist_purchaseTitle => 'Acheter un article d\'envies';

  @override
  String get wishlist_purchasePrompt =>
      'Voulez-vous enregistrer une dépense et déduire le montant d\'un compte ?';

  @override
  String get wishlist_recordAndDeduct => 'Enregistrer et déduire';

  @override
  String get wishlist_markPurchasedOnly => 'Marquer comme acheté uniquement';

  @override
  String wishlist_itemPurchased(String name) {
    return '« $name » marqué comme acheté !';
  }

  @override
  String get wishlist_viewGoal => 'Voir l\'objectif d\'épargne';

  @override
  String savings_linkedWishlist(String item) {
    return 'Lié à la liste d\'envies : $item';
  }

  @override
  String get lended_theyOweMe => 'Ils me doivent';

  @override
  String get lended_iOweThem => 'Je leur dois';

  @override
  String get lended_net => 'Filet';

  @override
  String get lended_noOneYet => 'Personne pour le moment';

  @override
  String get lended_noOneYetSub =>
      'Appuyez sur + pour ajouter une personne à qui vous prêtez ou empruntez';

  @override
  String get lended_owesYou => 'Vous doit';

  @override
  String get lended_youOwe => 'Vous devez';

  @override
  String get lended_settledUp => 'Réglé';

  @override
  String get lended_noActiveRecords => 'Aucun enregistrement actif';

  @override
  String lended_activeRecords(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers actifs',
      one: '1 dossier actif',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Modifier la personne';

  @override
  String get lended_addPerson => 'Ajouter une personne';

  @override
  String get lended_name => 'Nom';

  @override
  String get lended_notesOptional => 'Notes (facultatif)';

  @override
  String get lended_saveChanges => 'Enregistrer les modifications';

  @override
  String get assets_totalAssets => 'Total des actifs';

  @override
  String get assets_items => 'Éléments';

  @override
  String get assets_noAssetsYet => 'Aucun actif';

  @override
  String get assets_noAssetsYetSub =>
      'Appuyez sur + pour ajouter un produit ou un actif';

  @override
  String get assets_editAsset => 'Modifier l\'actif';

  @override
  String get assets_addAsset => 'Ajouter un actif';

  @override
  String get assets_productAssetName => 'Nom du produit / actif';

  @override
  String get assets_value => 'Valeur';

  @override
  String get assets_notesOptional => 'Notes (facultatif)';

  @override
  String get assets_saveChanges => 'Enregistrer les modifications';

  @override
  String get currency_converter_loadingRates =>
      'Chargement des taux de change…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Taux de change indisponibles. Connectez-vous à Internet et synchronisez.';

  @override
  String get currency_converter_rateAgeJustNow => 'À l\'instant';

  @override
  String currency_converter_rateAgeMins(Object minutes) {
    return 'Il y a ${minutes}m';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return 'Il y a ${hours}h';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'Il y a ${days}j';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Conversions courantes depuis $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'De ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'Vers ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Taux de change non chargés — le montant sera transféré tel quel';

  @override
  String get transfer_amount => 'Montant';

  @override
  String get transfer_noteOptional => 'Note (facultatif)';

  @override
  String get export_from => 'De';

  @override
  String get export_to => 'À';

  @override
  String export_txCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions sur la période',
      one: '1 transaction sur la période',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Enregistré : $path';
  }

  @override
  String get export_complete => 'Exportation terminée';

  @override
  String get export_exporting => 'Exportation...';

  @override
  String get export_exportAsExcel => 'Exporter sous Excel';

  @override
  String shared_widgets_deleteConfirm(Object name) {
    return 'Supprimer \"$name\" ? Cette action est irréversible.';
  }

  @override
  String get picker_search => 'Search';

  @override
  String get shared_widgets_searchByCode => 'Rechercher par code ou nom...';

  @override
  String get accounts_accounts => 'Comptes';

  @override
  String get accounts_totalBalance => 'Solde total';

  @override
  String get accounts_excluded => 'Exclus';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Le prix de l\'or n\'est pas encore chargé. Attendez un instant et réessayez.';

  @override
  String get accounts_accountType => 'Type de compte';

  @override
  String get accounts_currency => 'Devise';

  @override
  String get accounts_goldPurityKarat => 'Pureté de l\'or (Carat)';

  @override
  String get accounts_weight => 'Poids';

  @override
  String get accounts_excludeFromTotalBala => 'Exclure du solde total';

  @override
  String get accounts_dontLinkToCard => 'Ne pas lier à une carte';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Gérer le solde manuellement et empêcher les cartes de s\'y lier';

  @override
  String get accounts_color => 'Couleur';

  @override
  String get accounts_liveGoldValue => 'Valeur de l\'or en direct';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Entrez le poids ci-dessus pour voir la valeur';

  @override
  String get add_transaction_expense => 'Dépense';

  @override
  String get add_transaction_income => 'Revenu';

  @override
  String get add_transaction_account => 'Compte';

  @override
  String get add_transaction_category => 'Catégorie';

  @override
  String get assets_assets => 'Actifs';

  @override
  String get backup_restoreBackup => 'Restaurer la sauvegarde ?';

  @override
  String get backup_cancel => 'Annuler';

  @override
  String get backup_replaceData => 'Remplacer les données';

  @override
  String get backup_backupRestore => 'Sauvegarde & Restauration';

  @override
  String get backup_everythingAlways => 'Tout, toujours';

  @override
  String get backup_createBackup => 'Créer une sauvegarde';

  @override
  String get backup_saveAsJson => 'Enregistrer au format JSON';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exporte toutes les données de l\'application vers un fichier portable';

  @override
  String get backup_restoreBackup_ => 'Restaurer la sauvegarde';

  @override
  String get backup_loadFromJson => 'Charger depuis JSON';

  @override
  String get backup_picksABackupFileAndR =>
      'Sélectionne un fichier de sauvegarde et le restaure';

  @override
  String get backup_thisOverwritesAllCur =>
      'Ceci écrase TOUTES les données actuelles.';

  @override
  String get budget_budgets => 'Budgets';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Budget dépassé';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Cette catégorie a déjà un budget. Appuyez pour modifier.';

  @override
  String get budget_period => 'Période';

  @override
  String get budget_monthly => 'Mensuel';

  @override
  String get budget_weekly => 'Hebdomadaire';

  @override
  String get budget_category => 'Catégorie';

  @override
  String get categories_categories => 'Catégories';

  @override
  String get categories_expense => 'Dépense';

  @override
  String get categories_income => 'Revenu';

  @override
  String get categories_color => 'Couleur';

  @override
  String get categories_icon => 'Icône';

  @override
  String get categories_autoBasedOnName => 'Auto (basé sur le nom)';

  @override
  String get categories_expenseCategories => 'Catégories de dépenses';

  @override
  String get categories_incomeCategories => 'Catégories de revenus';

  @override
  String get currency_converter_currencyConverter => 'Convertisseur de devises';

  @override
  String get currency_converter_amount => 'Montant';

  @override
  String get currency_converter_convertedTo => 'Converti en';

  @override
  String get export_exportTransactions => 'Exporter les transactions';

  @override
  String get export_dateRange => 'Plage de dates';

  @override
  String get export_formatExcelXlsx => 'Format : Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Exporter en rapport PDF';

  @override
  String get export_formatPdf => 'Format : Rapport financier PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Génération du PDF...';

  @override
  String get export_pdfTitle => 'Rapport Financier';

  @override
  String get export_pdfSummary => 'Résumé exécutif';

  @override
  String get export_pdfInflow => 'Revenus totaux';

  @override
  String get export_pdfOutflow => 'Dépenses totales';

  @override
  String get export_pdfNet => 'Épargne nette';

  @override
  String get export_pdfSavingsRate => 'Taux d\'épargne';

  @override
  String get export_pdfCategoryBreakdown => 'Répartition par catégories';

  @override
  String get export_pdfTransactions => 'Transactions détaillées';

  @override
  String get export_pdfNetWorthBreakdown => 'Actifs et Passifs';

  @override
  String get export_pdfShare => 'Partager le rapport';

  @override
  String get export_pdfPrint => 'Imprimer / Aperçu';

  @override
  String get export_pdfGeneratedBy => 'Généré par Expensy • Privé & Hors-ligne';

  @override
  String get home_totalBalance => 'Solde total';

  @override
  String get home_accounts => 'Comptes';

  @override
  String get home_recentTransactions => 'Transactions récentes';

  @override
  String get home_noTransactionsYet => 'Aucune transaction pour l\'instant';

  @override
  String get home_add => 'Ajouter';

  @override
  String get home_goodMorning => 'Bonjour';

  @override
  String get home_goodAfternoon => 'Bon après-midi';

  @override
  String get home_goodEvening => 'Bonsoir';

  @override
  String get home_transferAction => 'Transférer';

  @override
  String get home_converterAction => 'Convertisseur';

  @override
  String get home_insightsAction => 'Aperçus';

  @override
  String get home_calendarAction => 'Calendrier';

  @override
  String get home_forecastAction => 'Prévisions';

  @override
  String get home_manage => 'Gérer';

  @override
  String get home_seeAll => 'Voir tout';

  @override
  String get home_addAccount => 'Ajouter un compte';

  @override
  String get home_cards => 'Cartes';

  @override
  String get home_addCard => 'Ajouter une carte';

  @override
  String get home_monthlyOverview => 'Aperçu mensuel';

  @override
  String get home_savingsRate => 'Taux d\'épargne';

  @override
  String get insights_insights => 'Aperçus';

  @override
  String get lended_person_deletePerson => 'Supprimer la personne';

  @override
  String get lended_person_editPerson => 'Modifier la personne';

  @override
  String get lended_person_color => 'Couleur';

  @override
  String get lended_person_saveChanges => 'Enregistrer les modifications';

  @override
  String get lended_person_settled => 'RÉGLÉ';

  @override
  String get lended_person_settle => 'Régler';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Définissez d\'abord une date d\'échéance pour activer les rappels.';

  @override
  String get lended_person_iLent => 'J\'ai prêté';

  @override
  String get lended_person_iBorrowed => 'J\'ai emprunté';

  @override
  String get lended_person_accountOptional => 'Compte (optionnel)';

  @override
  String get lended_person_dueDateReminder => 'Rappel de date d\'échéance';

  @override
  String get lended_person_remindMeAt => 'Me rappeler à';

  @override
  String get lended_person_active => 'Actif';

  @override
  String get lended_person_settled_ => 'Réglé';

  @override
  String get lended_lentMoney => 'Argent prêté';

  @override
  String get lended_overdue => 'EN RETARD';

  @override
  String get lended_color => 'Couleur';

  @override
  String get more_more => 'Plus';

  @override
  String get onboarding_back => 'Retour';

  @override
  String get onboarding_welcomeToExpensy => 'Bienvenue sur Expensy !';

  @override
  String get onboarding_restoreABackup => 'Restaurer une sauvegarde';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Charger un fichier JSON Expensy précédemment enregistré';

  @override
  String get onboarding_or => 'ou';

  @override
  String get onboarding_startFresh => 'Commencer à zéro';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Tout d\'abord, comment devons-nous vous appeler ?';

  @override
  String get onboarding_defaultCurrency => 'Devise par défaut';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Ceci sera utilisé dans toute l\'application.\nVous pourrez le modifier plus tard dans les paramètres.';

  @override
  String get onboarding_searchAllCurrencies => 'Rechercher toutes les devises';

  @override
  String get onboarding_yourFirstAccount => 'Votre premier compte';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Configurez votre compte principal pour commencer le suivi.';

  @override
  String get onboarding_accountType => 'Type de compte';

  @override
  String get onboarding_currency => 'Devise';

  @override
  String get onboarding_color => 'Couleur';

  @override
  String get recurring_recurring => 'Récurrent';

  @override
  String get recurring_income => 'REVENU';

  @override
  String recurring_2D(String days) {
    return '−2j';
  }

  @override
  String get recurring_skipNextPayment => 'Ignorer le prochain paiement ?';

  @override
  String get recurring_cancel => 'Annuler';

  @override
  String get recurring_skip => 'Ignorer';

  @override
  String get recurring_noHistoryYet => 'Aucun historique pour l\'instant';

  @override
  String get recurring_expense => 'Dépense';

  @override
  String get recurring_income_ => 'Revenu';

  @override
  String get recurring_every => 'Tous les ';

  @override
  String get recurring_days => 'Jours';

  @override
  String get recurring_weeks => 'Semaines';

  @override
  String get recurring_months => 'Mois';

  @override
  String get recurring_years => 'Années';

  @override
  String get recurring_payments => 'Paiements';

  @override
  String get recurring_totalCost => 'Coût total';

  @override
  String get recurring_account => 'Compte';

  @override
  String get recurring_category => 'Catégorie';

  @override
  String get recurring_paymentReminder => 'Rappel de paiement';

  @override
  String get recurring_notificationWillFire =>
      'La notification se déclenchera à la prochaine date d\'échéance à cette heure.';

  @override
  String get recurring_remind2DaysBefore => 'Rappeler 2 jours avant';

  @override
  String get statistics_statistics => 'Statistiques';

  @override
  String get statistics_expensesByCategory => 'Dépenses par catégorie';

  @override
  String get transactions_transactions => 'Opérations';

  @override
  String get transactions_settled => 'Réglé';

  @override
  String get transfer_transfer => 'Transfert';

  @override
  String get transfer_from => 'DE';

  @override
  String get transfer_to => 'À';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Entrez un montant pour voir la conversion';

  @override
  String get wishlist_wishlist => 'Liste de souhaits';

  @override
  String get wishlist_priority => 'Priorité';

  @override
  String get shared_widgets_delete => 'Supprimer ?';

  @override
  String get shared_widgets_cancel => 'Annuler';

  @override
  String get shared_widgets_delete_ => 'Supprimer';

  @override
  String get shared_widgets_none => 'Aucun';

  @override
  String get shared_widgets_selectCurrency => 'Sélectionner la devise';

  @override
  String get main_home => 'Accueil';

  @override
  String get main_transactions => 'Opérations';

  @override
  String get main_recurring => 'Récurrents';

  @override
  String get main_accounts => 'Comptes';

  @override
  String get main_budgets => 'Budgets';

  @override
  String get main_more => 'Plus';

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
  String get onboarding_chooseLanguage => 'Choisir la langue';

  @override
  String get error_required => 'Ce champ est obligatoire';

  @override
  String recurring_subscriptions(Object count) {
    return 'Abonnements ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Mensualités ($count)';
  }

  @override
  String get recurring_recurringType => 'Type de récurrence';

  @override
  String get recurring_subscription => 'Abonnement';

  @override
  String get recurring_installment => 'Mensualité';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Les mensualités doivent avoir une date de paiement finale.';

  @override
  String get backup_importFromOtherApps =>
      'Importer depuis d\'autres applications';

  @override
  String get backup_importDescription =>
      'Importer des données depuis des applications prises en charge';

  @override
  String get backup_importFromGreenStash =>
      'Importer depuis GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Sauvegarde automatique';

  @override
  String get backup_dailyAutoBackup => 'Sauvegarde automatique quotidienne';

  @override
  String backup_runsDailyAt(String time) {
    return 'S\'exécute quotidiennement à $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Dernière sauvegarde : $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Enregistrement dans : $path';
  }

  @override
  String get backup_changeTime => 'Changer l\'heure';

  @override
  String get backup_changeFolder => 'Changer de dossier';

  @override
  String get budget_budgetsAndGoals => 'Budgets et objectifs';

  @override
  String get onboarding_restoreGreenStash =>
      'Restaurer à partir de GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Objectif introuvable';

  @override
  String get savings_savedSoFar => 'Enregistré jusqu\'à présent';

  @override
  String get savings_target => 'Cible';

  @override
  String savings_targetDate(String date) {
    return 'Date cible : $date';
  }

  @override
  String get savings_contribute => 'Contribuer';

  @override
  String get savings_withdraw => 'Se retirer';

  @override
  String get savings_noAccounts =>
      'Aucun compte disponible. Veuillez d\'abord ajouter un compte.';

  @override
  String get settings_budgetAlerts => 'Alertes budgétaires';

  @override
  String get settings_budgetAlertsSub =>
      'Notifier lorsqu\'un budget ou un objectif est atteint';

  @override
  String get settings_dailyReminder => 'Rappel quotidien';

  @override
  String get settings_dailyReminderSub =>
      'Rappeler d\'enregistrer les transactions quotidiennement';

  @override
  String get settings_reminderTime => 'Heure de rappel';

  @override
  String get settings_hapticFeedback => 'Retour haptique';

  @override
  String get settings_hapticFeedbackSub => 'Vibrer sur les interactions';

  @override
  String get savings_saveGoal => 'Enregistrer l\'objectif';

  @override
  String get more_loans => 'Prêts';

  @override
  String more_loansSub(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prêts actifs',
      one: '1 prêt actif',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'Prêts';

  @override
  String get loans_addLoan => 'Ajouter un prêt';

  @override
  String get loans_editLoan => 'Modifier le prêt';

  @override
  String get loans_loanName => 'Nom du prêt';

  @override
  String get loans_amount => 'Montant';

  @override
  String get loans_startDate => 'Date de début';

  @override
  String get loans_endDate => 'Date de fin';

  @override
  String get loans_interestRateOptional => 'Taux d\'intérêt (Optionnel)';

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
  String get loans_account => 'Compte associé';

  @override
  String get loans_monthlyPayment => 'Mensualité';

  @override
  String get loans_totalPayable => 'Total à rembourser';

  @override
  String get loans_remaining => 'Restant';

  @override
  String get loans_paid => 'Payé';

  @override
  String get loans_logPayment => 'Enregistrer un paiement';

  @override
  String get loans_paymentReminder => 'Rappel de paiement';

  @override
  String get loans_reminderDay => 'Jour de rappel';

  @override
  String get loans_notes => 'Notes';

  @override
  String get loans_saveLoan => 'Enregistrer le prêt';

  @override
  String get loans_deleteLoan => 'Supprimer le prêt';

  @override
  String get loans_settled => 'Soldé';

  @override
  String loans_durationMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'Historique des paiements';

  @override
  String get loans_noPayments => 'Aucun paiement enregistré pour l\'instant';

  @override
  String get loans_outstandingDebt => 'Dette restante';

  @override
  String get loans_monthlyObligation => 'Engagement mensuel';

  @override
  String get insights_loans => 'Prêts';

  @override
  String get backup_loans => 'Prêts';

  @override
  String get backup_loanPayments => 'Paiements de prêt';

  @override
  String get more_yearlyAnalysis => 'Analyse annuelle';

  @override
  String get more_yearlyAnalysisSub => 'Prévisions de trésorerie mois par mois';

  @override
  String get yearly_title => 'Analyse annuelle';

  @override
  String get yearly_recurringExp => 'Dépenses récurrentes';

  @override
  String get yearly_recurringInc => 'Revenus récurrents';

  @override
  String get yearly_loans => 'Remboursements de prêts';

  @override
  String get yearly_borrowed => 'Emprunts à payer';

  @override
  String get yearly_lentDue => 'Prêts à recevoir';

  @override
  String get yearly_inflow => 'Entrées';

  @override
  String get yearly_outflow => 'Sorties';

  @override
  String get yearly_netFlow => 'Flux net';

  @override
  String get yearly_totalInflow => 'Total des entrées';

  @override
  String get yearly_totalOutflow => 'Total des sorties';

  @override
  String get yearly_netCashFlow => 'Flux de trésorerie net';

  @override
  String get yearly_noData => 'Aucune activité projetée';

  @override
  String get yearly_noDataSub =>
      'Ajoutez des paiements récurrents, prêts ou dettes avec une date d\'échéance pour voir les prévisions';

  @override
  String get budget_addBudget => 'Ajouter un budget';

  @override
  String get budget_addGoal => 'Ajouter un objectif d\'épargne';

  @override
  String get add_transaction_possibleDuplicate => 'Doublon possible';

  @override
  String get add_transaction_goBack => 'Retour';

  @override
  String get add_transaction_saveAnyway => 'Enregistrer quand même';

  @override
  String get loans_confirmDeleteLoan =>
      'Voulez-vous vraiment supprimer ce prêt et tous ses paiements ?';

  @override
  String get loans_deletePayment => 'Supprimer le paiement';

  @override
  String get loans_confirmDeletePayment =>
      'Voulez-vous vraiment supprimer cet enregistrement de paiement ?';

  @override
  String get split_transactions_title => 'Diviser les catégories';

  @override
  String get split_transactions_badge => 'Divisé';

  @override
  String get split_transactions_addSplit => 'Ajouter une division';

  @override
  String get split_transactions_removeSplit => 'Supprimer la division';

  @override
  String get split_transactions_allocated => 'Alloué';

  @override
  String get split_transactions_remaining => 'Restant';

  @override
  String get split_transactions_fillRemaining => 'Remplir le reste';

  @override
  String get split_transactions_breakdown => 'Détail de la division';

  @override
  String get split_transactions_mismatchError =>
      'Le total des montants divisés doit correspondre au montant total.';

  @override
  String get netWorth_title => 'Valeur nette';

  @override
  String get netWorth_subtitle =>
      'Suivez le total des actifs, des passifs et de la richesse';

  @override
  String get netWorth_current => 'Valeur nette actuelle';

  @override
  String get netWorth_trend => 'Tendance de la valeur nette';

  @override
  String get netWorth_totalAssets => 'Total des actifs';

  @override
  String get netWorth_totalLiabilities => 'Total des passifs';

  @override
  String get netWorth_liquidCash => 'Espèces et comptes bancaires';

  @override
  String get netWorth_goldValuation => 'Or physique';

  @override
  String get netWorth_fixedAssets => 'Biens et investissements';

  @override
  String get netWorth_moneyLent => 'Argent prêté (Créances)';

  @override
  String get netWorth_creditDebt => 'Cartes de crédit et découverts';

  @override
  String get netWorth_loanDebt => 'Prêts à rembourser';

  @override
  String get netWorth_moneyBorrowed => 'Argent emprunté (Dettes)';

  @override
  String get netWorth_assetBreakdown => 'Ventilation des actifs';

  @override
  String get netWorth_liabilityBreakdown => 'Ventilation des passifs';

  @override
  String get netWorth_noHistory =>
      'L\'historique de la valeur nette s\'établira automatiquement avec les instantanés quotidiens.';

  @override
  String get netWorth_debtRatio => 'Ratio d\'endettement';

  @override
  String get netWorth_quickActions => 'Actions rapides';

  @override
  String get netWorth_history => 'Historique des instantanés';

  @override
  String get creditCard_utilization => 'Utilisation du crédit';

  @override
  String get creditCard_availableCredit => 'Disponible';

  @override
  String get creditCard_limit => 'Plafond';

  @override
  String get creditCard_statementBalance => 'Solde du relevé';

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
  String get creditCard_unbilledBalance => 'Non facturé';

  @override
  String get creditCard_payBill => 'Payer le relevé';

  @override
  String get creditCard_allCaughtUp => 'Tout est à jour ! Aucun solde dû';

  @override
  String get creditCard_payBillTitle => 'Régler la facture de carte';

  @override
  String get creditCard_payFromAccount => 'Payer depuis le compte';

  @override
  String get creditCard_paymentAmount => 'Montant du paiement';

  @override
  String get creditCard_fullStatement => 'Solde du relevé';

  @override
  String get creditCard_fullBalance => 'Solde total';

  @override
  String get creditCard_minPayment => 'Paiement minimum';

  @override
  String get creditCard_customAmount => 'Montant personnalisé';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '$amount payé(s) pour $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'Le montant dépasse le solde disponible';

  @override
  String get creditCard_invalidAmount => 'Veuillez saisir un montant valide';

  @override
  String get onboarding_skipForNow => 'Ignorer pour le moment';

  @override
  String get onboarding_addCard => 'Ajouter une carte';

  @override
  String get onboarding_skipCardDesc =>
      'Vous pouvez ignorer cette étape si vous ne souhaitez pas ajouter de carte maintenant.';

  @override
  String get onboarding_cardNameLabel => 'Nom de la carte (ex. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Carte de débit';

  @override
  String get onboarding_creditLimit => 'Plafond de crédit';

  @override
  String get onboarding_amountUsed => 'Montant utilisé';

  @override
  String get accounts_cardHolderOptional => 'Titulaire de la carte (Optionnel)';

  @override
  String accounts_last4Digits(String digits) {
    return '4 derniers chiffres';
  }

  @override
  String get accounts_expiryDate => 'Date d\'expiration (MM/AA)';

  @override
  String get accounts_creditLimitOptional => 'Plafond de crédit (Optionnel)';

  @override
  String get accounts_minPaymentOptional => 'Paiement minimum (Optionnel)';

  @override
  String get accounts_statementDayOptional => 'Jour d\'arrêté (Optionnel)';

  @override
  String accounts_statementDayExample(String day) {
    return 'ex. 20';
  }

  @override
  String get accounts_dueDayOptional => 'Jour d\'échéance (Optionnel)';

  @override
  String accounts_dueDayExample(String day) {
    return 'ex. 10';
  }

  @override
  String get accounts_linkedAccountOptional =>
      'Compte bancaire lié (Optionnel)';

  @override
  String get accounts_excludeCardBalance =>
      'Exclure le solde de la carte du solde du compte';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'Le solde de cette carte ne sera pas ajouté à son compte bancaire lié.';

  @override
  String get accounts_cardHolderHeader => 'TITULAIRE';

  @override
  String get accounts_expHeader => 'EXP';

  @override
  String get accounts_notifyOnDueDate =>
      'Vous serez notifié à la date d\'échéance';

  @override
  String get accounts_notifyWhenDue =>
      'Recevoir une notification avant l\'échéance';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Recevoir un avertissement 2 jours avant l\'échéance';

  @override
  String get accounts_targetSaved => 'Objectif / Épargné';

  @override
  String transactions_selectedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Changer de catégorie';

  @override
  String get transactions_deleteSelected => 'Supprimer la sélection';

  @override
  String get transactions_advancedFilters => 'Filtres avancés';

  @override
  String get transactions_clearAll => 'Tout effacer';

  @override
  String get transactions_amountRange => 'Fourchette de montant';

  @override
  String get transactions_minAmount => 'Montant min';

  @override
  String get transactions_maxAmount => 'Montant max';

  @override
  String get transactions_applyFilters => 'Appliquer les filtres';

  @override
  String get presets_new => 'Nouveau';

  @override
  String get presets_presetName => 'Nom du modèle (ex. Café du matin)';

  @override
  String get presets_defaultAmount => 'Montant par défaut';

  @override
  String get savings_goalName => 'Nom de l\'objectif';

  @override
  String get savings_goalNameHint => 'ex. Nouvelle voiture, Vacances';

  @override
  String get savings_targetAmount => 'Montant cible';

  @override
  String get savings_targetDateOptional => 'Date cible (Optionnel)';

  @override
  String get savings_selectDate => 'Sélectionner la date';

  @override
  String get savings_amountRequired => 'Le montant est requis';

  @override
  String get savings_noteOptional => 'Note (Optionnel)';

  @override
  String get loans_skipInstallment => 'Ignorer la prochaine échéance du prêt ?';

  @override
  String get recurring_confirmDelete =>
      'Voulez-vous vraiment supprimer ce paiement récurrent ?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Rapport PDF';

  @override
  String get export_pdfNoTransactions =>
      'Aucune transaction enregistrée dans cette période.';

  @override
  String get savings_saved => 'Économisé';

  @override
  String get export_pdfDate => 'Date';

  @override
  String get export_pdfDescription => 'Description';

  @override
  String get accounts_noCardsYet => 'Aucune carte';

  @override
  String get accounts_tapToAddCard =>
      'Appuyez sur + pour ajouter votre première carte';

  @override
  String get savings_noGoalsYet => 'Aucun objectif d\'épargne';

  @override
  String get savings_tapToAddGoal =>
      'Appuyez sur + pour définir un nouvel objectif';

  @override
  String get netWorth_recordSnapshot => 'Enregistrer un instantané';

  @override
  String get netWorth_snapshotRecorded => 'Instantané enregistré';

  @override
  String get savings_noContributionsYet => 'Aucune contribution pour le moment';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Clôture le cycle de facturation actuel du relevé';

  @override
  String get creditCard_clearsTotalDebt =>
      'Règle intégralement la dette totale de la carte';

  @override
  String get creditCard_requiredMinPayment => 'Paiement minimum requis';

  @override
  String get creditCard_specifyCustomAmount =>
      'Spécifier un montant de paiement personnalisé';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" supprimé';
  }

  @override
  String get common_accountDeleted => 'Compte supprimé';

  @override
  String get common_cardDeleted => 'Carte supprimée';

  @override
  String get common_transactionDeleted => 'Transaction supprimée';

  @override
  String get common_recordDeleted => 'Enregistrement supprimé';

  @override
  String get common_paymentDeleted => 'Paiement supprimé';

  @override
  String get loans_skippedInstallment => 'Échéance de prêt ignorée';

  @override
  String loans_loggedPayment(String amount) {
    return 'Paiement de $amount enregistré';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Autorisation des notifications requise';

  @override
  String get creditCard_selectFundingAccount =>
      'Veuillez sélectionner un compte source';

  @override
  String get presets_presetUpdated => 'Modèle mis à jour';

  @override
  String get presets_presetAdded => 'Modèle ajouté';

  @override
  String get presets_presetDeleted => 'Modèle supprimé';

  @override
  String transactions_deletedCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText éléments supprimés',
      one: '1 élément supprimé',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Au moins 2 catégories requises pour la division.';

  @override
  String split_categoryAndAmountRequired(String zero) {
    return 'Chaque élément divisé doit avoir une catégorie et un montant > 0.';
  }

  @override
  String get presets_addQuickPresets =>
      'Ajouter des modèles rapides en 1 geste';

  @override
  String get presets_quickPresetsDesc =>
      'Enregistrez vos dépenses fréquentes (café, transport, repas) en un geste';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '$title ($amount) enregistré';
  }

  @override
  String get presets_createPreset => 'Créer un modèle';

  @override
  String get presets_editQuickPreset => 'Modifier le modèle rapide';

  @override
  String get presets_newQuickPreset => 'Nouveau modèle rapide';

  @override
  String get savings_addContribution => 'Ajouter une contribution';

  @override
  String get savings_withdrawFromGoal => 'Retirer de l\'objectif';

  @override
  String get savings_contribution => 'Contribution';

  @override
  String get savings_withdrawal => 'Retrait';

  @override
  String get savings_unknownAccount => 'Compte inconnu';

  @override
  String get savings_fromAccount => 'Depuis le compte';

  @override
  String get savings_toAccount => 'Vers le compte';

  @override
  String get presets_quickLog => 'Saisie rapide';

  @override
  String accounts_dueOnDay(String day) {
    return 'Échéance le $day';
  }

  @override
  String get accounts_cannotDeleteAccount =>
      'Impossible de supprimer le compte';

  @override
  String get common_ok => 'OK';

  @override
  String get payment_noTransactionTitle => 'No transaction';

  @override
  String get payment_noTransactionBody =>
      'Only the debt, loan or plan is updated. No transaction is created and no account balance changes. Use it when the money moved outside this app or was already counted.';

  @override
  String get certificates_title => 'Dépôts à terme & Certificats';

  @override
  String get certificates_addCertificate => 'Ajouter un certificat';

  @override
  String get certificates_editCertificate => 'Modifier le certificat';

  @override
  String get certificates_noCertificates => 'Aucun certificat pour le moment';

  @override
  String get certificates_noCertificatesDesc =>
      'Suivez vos dépôts à terme, rendements et versements d\'intérêts automatiques.';

  @override
  String get certificates_details => 'Details';

  @override
  String get certificates_perAnnum => 'p.a.';

  @override
  String get certificates_active => 'Actif';

  @override
  String get certificates_matured => 'Arrivé à échéance';

  @override
  String get certificates_amount => 'Montant principal';

  @override
  String get certificates_collectionType => 'Versement des intérêts';

  @override
  String get certificates_collectedSoFar => 'Déjà perçu';

  @override
  String get certificates_expectedTotal => 'Rendement total attendu';

  @override
  String get certificates_startDate => 'Date de début';

  @override
  String get certificates_endDate => 'Date d\'échéance';

  @override
  String get certificates_redeem => 'Racheter le certificat';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Êtes-vous sûr de vouloir racheter \"$name\" ? Le capital de $amount sera reversé sur votre compte bancaire.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Certificat racheté et capital restitué avec succès.';

  @override
  String get certificates_name => 'Nom du certificat';

  @override
  String get certificates_interestRate => 'Taux d\'intérêt annuel (%)';

  @override
  String get certificates_linkedBankAccount => 'Compte bancaire associé';

  @override
  String get certificates_periodicYield => 'Rendement périodique des intérêts';

  @override
  String get certificates_paymentReminder => 'Rappel de versement des intérêts';

  @override
  String get certificates_reminderTime => 'Heure du rappel';

  @override
  String get certificates_reminder2DaysBefore => 'Rappel 2 jours avant';

  @override
  String get certificates_deleteCertificate => 'Supprimer le certificat';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Êtes-vous sûr de vouloir supprimer ce certificat ? Toutes les transactions associées seront supprimées et les fonds reversés sur votre compte.';

  @override
  String get certificates_deleted => 'Certificat supprimé';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Gardez le contrôle de vos finances';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Activez les rappels pour ne manquer aucun paiement, facture en retard ou dépassement de budget.';

  @override
  String get onboarding_featureBillTitle =>
      'Rappels de factures et d\'échéances';

  @override
  String get onboarding_featureBillDesc =>
      'Soyez alerté avant les dates de relevé de carte et les échéances de prêt.';

  @override
  String get onboarding_featureBudgetTitle => 'Alertes de suivi de budget';

  @override
  String onboarding_featureBudgetDesc(String low, String high) {
    return 'Recevez des alertes lorsque vous atteignez 80% ou 100% de votre limite de dépenses.';
  }

  @override
  String get onboarding_featureRecurringTitle => 'Abonnements récurrents';

  @override
  String get onboarding_featureRecurringDesc =>
      'Restez informé avant le renouvellement automatique de vos abonnements.';

  @override
  String get onboarding_allowNotifications => 'Autoriser les notifications';

  @override
  String get onboarding_maybeLater => 'Peut-être plus tard';

  @override
  String get categories_subcategories => 'Sous-catégories';

  @override
  String get categories_addSubcategory => 'Ajouter une sous-catégorie';

  @override
  String get categories_parentCategory => 'Catégorie parente';

  @override
  String get categories_noneRoot => 'Aucune (Catégorie principale)';

  @override
  String get categories_loadDefaults =>
      'Charger les sous-catégories par défaut';

  @override
  String categories_defaultsLoaded(String count) {
    return '$count sous-catégories par défaut chargées';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Les sous-catégories par défaut sont déjà chargées';

  @override
  String get statistics_byCategory => 'Par catégorie';

  @override
  String get statistics_bySubcategory => 'Par sous-catégorie';

  @override
  String get backup_importFromTrackWallet =>
      'Importer depuis TrackWallet (.csv)';

  @override
  String backup_importedTransactions(String count) {
    return '$count transactions importées avec succès !';
  }

  @override
  String get onboarding_restoreTrackWallet =>
      'Importer depuis TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Virement (Catégorie par défaut et unique)';

  @override
  String get loans_noLoans => 'Aucun prêt suivi pour le moment';

  @override
  String get loans_noLoansSub =>
      'Appuyez sur + pour suivre prêts, crédits ou mensualités';

  @override
  String get certificates_noCertificatesSub =>
      'Appuyez sur + pour suivre certificats et dépôts à terme';

  @override
  String get common_undo => 'Annuler';

  @override
  String get common_close => 'Fermer';

  @override
  String get common_required => 'Requis';

  @override
  String get common_invalid => 'Invalide';

  @override
  String get common_none => 'Aucun';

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
    return 'Activé ($time)';
  }

  @override
  String get common_disabled => 'Désactivé';

  @override
  String get freq_daily => 'Quotidien';

  @override
  String get freq_yearly => 'Annuel';

  @override
  String recurring_transfers(Object count) {
    return 'Virements ($count)';
  }

  @override
  String get recurring_transfer => 'Virement';

  @override
  String get recurring_transferCaps => 'VIREMENT';

  @override
  String get recurring_noRecurringTransfers => 'Aucun virement récurrent';

  @override
  String recurring_subtitleCount(String count) {
    return '$count abonnements et récurrences';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / semaine';
  }

  @override
  String get recurring_perMonth => '/ mois';

  @override
  String get recurring_fromAccount => 'Compte source';

  @override
  String get recurring_toAccount => 'Compte cible';

  @override
  String recurring_targetAmount(String currency) {
    return 'Montant cible ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Paiement auto à';

  @override
  String get recurring_autoPayOnDueDate => 'Paiement auto à échéance';

  @override
  String get recurring_autoPayEnabledSub =>
      'Enregistré automatiquement à l\'échéance';

  @override
  String get recurring_autoPayDisabledSub =>
      'Enregistrer automatiquement à l\'échéance';

  @override
  String get recurring_autoPayTime => 'Heure du paiement auto';

  @override
  String get recurring_reminderEnabledSub =>
      'Vous serez averti à la date d\'échéance';

  @override
  String get recurring_reminderDisabledSub =>
      'Être averti lorsqu\'un paiement est dû';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Rappel supplémentaire 2 jours avant';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Avertir aussi 2 jours avant';

  @override
  String get recurring_addRecurringBtn => 'Ajouter récurrence';

  @override
  String get recurring_paymentDetails => 'Détails du paiement';

  @override
  String get recurring_linkedAccount => 'Compte lié';

  @override
  String get recurring_deletedAccount => 'Compte supprimé';

  @override
  String get recurring_frequency => 'Fréquence';

  @override
  String get recurring_type => 'Type';

  @override
  String get recurring_startDate => 'Date de début';

  @override
  String get recurring_nextDueDate => 'Prochaine échéance';

  @override
  String get recurring_autoPay => 'Paiement auto';

  @override
  String get recurring_reminder => 'Rappel';

  @override
  String get recurring_endDate => 'Date de fin';

  @override
  String get recurring_totalValue => 'Valeur totale';

  @override
  String get recurring_notes => 'Notes';

  @override
  String get recurring_amountVaries => 'Variable';

  @override
  String get recurring_upcomingPayments => 'Paiements à venir';

  @override
  String recurring_remainingCount(String count) {
    return '$count restants';
  }

  @override
  String get recurring_allInstallmentsCompleted =>
      'Toutes les échéances terminées';

  @override
  String recurring_installmentOf(String num, String total) {
    return '#$num sur $total';
  }

  @override
  String get recurring_paymentPaid => 'Paiement effectué';

  @override
  String get recurring_paymentSkipped => 'Paiement ignoré';

  @override
  String get presets_transfer => 'Virement';

  @override
  String get presets_selectDifferentAccounts =>
      'Veuillez choisir deux comptes différents.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Montant cible en $currency (Optionnel)';
  }

  @override
  String get transactions_transfers => 'Virements';

  @override
  String transactions_selectedItemsCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText éléments sélectionnés',
      one: '1 élément sélectionné',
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
      other: '$countText entrées',
      one: '1 entrée',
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
  String get transactions_clearSelection => 'Effacer la sélection';

  @override
  String get transactions_transferTitle => 'Virement entre comptes';

  @override
  String get transactions_transferBody =>
      'Cette opération fait partie d’un virement. Voulez-vous supprimer ce virement ?';

  @override
  String get transactions_deleteTransfer => 'Supprimer le virement';

  @override
  String get transactions_transferDeleted => 'Virement supprimé';

  @override
  String get transactions_certTitle => 'Opération de certificat';

  @override
  String get transactions_certBody =>
      'Cette opération est liée à un dépôt à terme. Gérez-la depuis l’écran Certificats.';

  @override
  String get transactions_viewCertificate => 'Voir le certificat';

  @override
  String get transactions_openCertificates => 'Ouvrir Certificats';

  @override
  String get transactions_loanFallback => 'Prêt';

  @override
  String get transactions_loanPayment => 'Échéance de prêt';

  @override
  String get transactions_goalContribution => 'Contribution à l\'objectif';

  @override
  String get transactions_goalWithdrawal => 'Retrait de l\'objectif';

  @override
  String get calendar_repayment => 'Remboursement';

  @override
  String get calendar_transfersDue => 'Virements récurrents dus';

  @override
  String accounts_subtitleCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText comptes',
      one: '1 compte',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Comptes';

  @override
  String get accounts_tabCards => 'Cartes';

  @override
  String get accounts_addCardBtn => 'Ajouter une carte';

  @override
  String get accounts_addNewCardBtn => 'Ajouter une nouvelle carte';

  @override
  String get accounts_editCard => 'Modifier la carte';

  @override
  String get accounts_cardNameHint => 'Nom de la carte (ex. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Carte de débit';

  @override
  String get accounts_prepaidCard => 'Carte prépayée';

  @override
  String get accounts_pinToWidget => 'Épingler au widget';

  @override
  String get accounts_unpinFromWidget => 'Détacher du widget';

  @override
  String accounts_maxPinnedWarning(String count) {
    return 'Impossible d\'épingler plus de 3 comptes';
  }

  @override
  String get accounts_selectLinkedBank =>
      'Veuillez sélectionner un compte bancaire lié pour cette carte.';

  @override
  String get accounts_debitSharesBalance =>
      'Les cartes de débit partagent le solde du compte bancaire lié.';

  @override
  String get accounts_linkedBankRequired => 'Compte bancaire lié (Requis)';

  @override
  String get accounts_amountCurrentlyOwed => 'Montant actuellement dû';

  @override
  String get accounts_initialAmountOwed => 'Montant dû initial';

  @override
  String get accounts_cardDebtHint =>
      'Entrez le montant dû sur cette carte (enregistré comme dette)';

  @override
  String accounts_nextCycleCloses(String day) {
    return 'Clôture du prochain cycle vers le jour $day';
  }

  @override
  String accounts_spotPriceLabel(String karat) {
    return 'Cours spot (or ${karat}k/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Poids × pureté';

  @override
  String accounts_blockDeleteRecurring(String count) {
    return 'Ce compte a $count paiements récurrents actifs. Réaffectez-les ou supprimez-les d\'abord.';
  }

  @override
  String accounts_blockDeleteLoans(String count) {
    return 'Ce compte a $count prêts actifs. Réaffectez-les ou supprimez-les d\'abord.';
  }

  @override
  String accounts_blockDeleteCertificates(String count) {
    return 'Ce compte a $count certificats actifs. Encaissez-les ou supprimez-les d\'abord.';
  }

  @override
  String accounts_blockDeleteLended(String count) {
    return 'Ce compte a $count dettes/prêts en cours. Réglez-les d\'abord.';
  }

  @override
  String accounts_blockDeleteSavings(String count) {
    return 'Ce compte est lié à $count contributions d\'épargne. Réaffectez-les ou supprimez-les d\'abord.';
  }

  @override
  String accounts_blockDeletePresets(String count) {
    return 'Ce compte est utilisé par $count préréglages. Réaffectez-les ou supprimez-les d\'abord.';
  }

  @override
  String accounts_blockDeleteCards(String count) {
    return 'Ce compte est lié à $count cartes. Déliez-les ou supprimez-les d\'abord.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Veuillez sélectionner un compte ou une carte.';

  @override
  String get add_transaction_balanced => 'Équilibré';

  @override
  String add_transaction_similarExists(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText transactions similaires existent déjà :',
      one: 'Une transaction similaire existe déjà :',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(String budgets, String goals) {
    return '$budgets budgets · $goals objectifs';
  }

  @override
  String get budget_savingsGoalsCaps => 'OBJECTIFS D\'ÉPARGNE';

  @override
  String budget_percentSaved(String percent) {
    return '$percent épargné';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'sur $amount';
  }

  @override
  String get budget_goalsTab => 'Objectifs';

  @override
  String get budget_completed => 'Terminé';

  @override
  String get savings_newGoal => 'Nouvel objectif d\'épargne';

  @override
  String get savings_editGoal => 'Modifier l\'objectif';

  @override
  String get certificates_activePrincipal => 'Capital actif';

  @override
  String get certificates_activeCount => 'Nombre actif';

  @override
  String certificates_linkedBank(String name) {
    return 'Lié : $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendement : $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Échéance : $date';
  }

  @override
  String get certificates_settledCaps => 'CLÔTURÉ';

  @override
  String get certificates_activeCaps => 'ACTIF';

  @override
  String get certificates_annualRate => 'Taux annuel';

  @override
  String get certificates_periodicYieldLabel => 'Rendement périodique';

  @override
  String get certificates_maturedAndSettled => 'Échu et clôturé';

  @override
  String get certificates_payoutOverride => 'Versement (manuel)';

  @override
  String certificates_dayRange(String from, String to) {
    return 'Jour (1-31)';
  }

  @override
  String get certificates_noBankAccounts =>
      'Aucun compte bancaire disponible. Créez-en un pour recevoir les intérêts.';

  @override
  String get certificates_selectLinkedBank =>
      'Veuillez sélectionner un compte bancaire lié.';

  @override
  String get creditCard_noFundingAccounts =>
      'Aucun compte bancaire ou espèces disponible pour le paiement.';

  @override
  String get creditCard_processing => 'Traitement en cours...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Payer $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Remboursements de prêts ce mois';

  @override
  String get insights_spendingForecast => 'Prévision des dépenses';

  @override
  String get insights_forecastPrefix => 'À ce rythme, vous dépenserez ';

  @override
  String insights_forecastSuffix(String month, String days) {
    return ' d\'ici fin $month — $days jours restants.';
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
      'Projection basée sur vos dépenses actuelles, hors futurs prélèvements.';

  @override
  String insights_forecastAccuracy(String days) {
    return 'Basé sur les $days premiers jours — la précision augmente avec le mois.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Prév. : $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent du budget)';
  }

  @override
  String get insights_outstanding => 'Restant dû';

  @override
  String get insights_monthlyObligation => 'Mensualité';

  @override
  String get loans_principal => 'Capital';

  @override
  String get loans_interestRate => 'Taux d\'intérêt';

  @override
  String get loans_duration => 'Durée';

  @override
  String get loans_transferTo => 'Verser le prêt sur';

  @override
  String get loans_payFrom => 'Payer les mensualités depuis';

  @override
  String loans_dueDayTime(String day, String time) {
    return 'Échéance : Jour $day à $time';
  }

  @override
  String more_activeCount(String count) {
    return '$count actifs';
  }

  @override
  String more_toolsSubtitle(String count) {
    return '$count outils et préférences';
  }

  @override
  String get more_totalWealthCaps => 'PATRIMOINE TOTAL';

  @override
  String get more_liveNetWorthSub => 'Patrimoine net agrégé en temps réel';

  @override
  String more_assetsAmount(String amount) {
    return 'Actifs : $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Passifs : $amount';
  }

  @override
  String get netWorth_debtFree => 'Sans dette';

  @override
  String get netWorth_showLess => 'Afficher moins';

  @override
  String netWorth_showAll(String count) {
    return 'Tout afficher ($count)';
  }

  @override
  String netWorth_zeroLiabilities(String zero) {
    return 'Aucune dette enregistrée ! Vos dettes s\'élèvent à 0,00.';
  }

  @override
  String get netWorth_lentDebts => 'Prêts / Dettes';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Actifs : $assets · Comptes : $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Le nom est requis';

  @override
  String get onboarding_popularCurrencies => 'Devises populaires';

  @override
  String get onboarding_debitCardNextStep =>
      'Vous pourrez ajouter une carte de débit à ce compte à l\'étape suivante';

  @override
  String get onboarding_addDebitCardTitle => 'Ajouter une carte de débit';

  @override
  String get onboarding_addDebitCardDesc =>
      'Liez une carte de débit à votre compte pour suivre vos dépenses sans effort.';

  @override
  String get onboarding_cardName => 'Nom de la carte';

  @override
  String get onboarding_cardholderName => 'Titulaire de la carte';

  @override
  String onboarding_last4Digits(String digits) {
    return '4 derniers chiffres';
  }

  @override
  String get onboarding_cardColor => 'Couleur de la carte';

  @override
  String wrapped_zeroSpendOfDays(String total) {
    return 'sur $total jours sans dépense';
  }

  @override
  String get wrapped_savingsRateLabel => 'Taux d\'épargne';

  @override
  String get wrapped_topCategoryLabel => 'Catégorie phare';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Jours sans dépense';

  @override
  String get wrapped_footerTag => '★ Maîtrise Financière Privée & Hors Ligne ★';

  @override
  String get yearly_tapToExpand => 'Appuyer pour déplier';

  @override
  String get yearly_noDataBadge => 'Aucune donnée';

  @override
  String get export_formatHeader => 'FORMAT D\'EXPORT';

  @override
  String export_pdfPeriod(String range) {
    return 'Période : $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Devise : $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Généré : $date';
  }

  @override
  String export_pdfPageOf(String page, String total) {
    return 'Page $page sur $total';
  }

  @override
  String get export_pdfTotalAssets => 'Total des actifs';

  @override
  String get export_pdfTotalLiabilities => 'Total des passifs';

  @override
  String get export_pdfCurrentNetWorth => 'Patrimoine net actuel';

  @override
  String get export_pdfCategory => 'Catégorie';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% des dépenses totales';

  @override
  String get backup_encryptedTitle => 'Sauvegarde chiffrée';

  @override
  String get backup_encryptedPrompt =>
      'Entrez le mot de passe utilisé pour chiffrer cette sauvegarde :';

  @override
  String get backup_password => 'Mot de passe';

  @override
  String get backup_confirmPassword => 'Confirmer le mot de passe';

  @override
  String get backup_decryptContinue => 'Déchiffrer et continuer';

  @override
  String get backup_chooseRestoreMode => 'Choisir le mode de restauration';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Choisissez de restaurer l\'intégralité ou seulement certaines données.';

  @override
  String get backup_selectiveRestore => 'Restauration sélective';

  @override
  String get backup_selectiveRestoreDesc =>
      'Choisissez des éléments sans effacer vos autres données.';

  @override
  String get backup_fullRestore => 'Restauration complète';

  @override
  String get backup_fullRestoreDesc =>
      'Remplace entièrement toutes les tables et paramètres actuels.';

  @override
  String get backup_selectiveBackup => 'Sauvegarde sélective';

  @override
  String get backup_selectiveBackupBtn => 'Sauvegarde sélective...';

  @override
  String get backup_selectiveBackupDesc =>
      'Choisissez les données financières à exporter au format JSON.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Données sélectionnées restaurées avec succès !';

  @override
  String get backup_savingsGoals => 'Objectifs d\'épargne';

  @override
  String get backup_savingsContributions => 'Contributions d\'épargne';

  @override
  String get backup_encryptionDisabled =>
      'Chiffrement des sauvegardes désactivé';

  @override
  String get backup_encryptionEnabled => 'Chiffrement des sauvegardes activé';

  @override
  String backup_encryptionFailed(String error) {
    return 'Échec du chiffrement : $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Chiffrer les sauvegardes auto';

  @override
  String get backup_encryptAutoDesc =>
      'Protège vos sauvegardes en AES-GCM-256. Mot de passe oublié = données perdues.';

  @override
  String get backup_passwordEmpty => 'Le mot de passe ne peut pas être vide';

  @override
  String get backup_passwordsMismatch =>
      'Les mots de passe ne correspondent pas';

  @override
  String get backup_setPassword => 'Définir le mot de passe';

  @override
  String backup_autoCreated(String file) {
    return 'Sauvegarde auto créée : $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Échec de sauvegarde auto : $error';
  }

  @override
  String backup_nightlySchedule(String time) {
    return 'Chaque nuit vers 2h00 dans le dossier choisi';
  }

  @override
  String get backup_noFolderSelected => 'Aucun dossier sélectionné';

  @override
  String get backup_keepCopies => 'Copies conservées :';

  @override
  String get backup_encryptAes => 'Chiffrer (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Échec : $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Dernier : $date ($kb Ko)';
  }

  @override
  String get backup_backingUp => 'Sauvegarde en cours...';

  @override
  String get backup_backUpNow => 'Sauvegarder maintenant';

  @override
  String backup_androidIdleNote(String time) {
    return 'Exécuté vers 2h00. Android peut différer si le téléphone veille.';
  }

  @override
  String get backup_selectAll => 'Tout sélectionner';

  @override
  String get backup_deselectAll => 'Tout désélectionner';

  @override
  String get backup_selectiveSaved => 'Sauvegarde sélective enregistrée !';

  @override
  String backup_exportFailed(String error) {
    return 'Échec de l\'export : $error';
  }

  @override
  String backup_exportSelected(String count) {
    return 'Exporter ($count) éléments';
  }

  @override
  String backup_restoreSelected(String count) {
    return 'Restaurer ($count) éléments';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Seuls les éléments choisis seront restaurés. Vos autres données restent intactes.';

  @override
  String backup_countInBackup(String count) {
    return '$count dans la sauvegarde';
  }

  @override
  String get backup_entityTxSplitsPresets =>
      'Transactions, répartitions & modèles';

  @override
  String get backup_entityRecurringHistory =>
      'Paiements récurrents & historique';

  @override
  String get backup_entityLoansPayments => 'Prêts & remboursements';

  @override
  String get backup_entityLentContacts => 'Prêts d\'argent & contacts';

  @override
  String get backup_entityAssetsValuables => 'Actifs & objets de valeur';

  @override
  String get backup_entityWishlistGoals =>
      'Liste d\'envies & objectifs d\'épargne';

  @override
  String get common_perDay => '/ jour';

  @override
  String common_daysShort(String count) {
    return '$count j';
  }

  @override
  String get common_splitCaps => 'PARTAGÉ';

  @override
  String budget_deletedCategory(String name) {
    return '$name supprimé';
  }

  @override
  String get loans_paymentDeleted => 'Paiement supprimé';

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
    return '$frequency (Jour $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount le $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Paiement carte de crédit — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Banque Principale';

  @override
  String get onboarding_defaultCardholder => 'MEMBRE EXPENSY';

  @override
  String get onboarding_defaultUser => 'Utilisateur';

  @override
  String get export_excelSheetName => 'Transactions';

  @override
  String get export_headerDate => 'Date';

  @override
  String get export_headerDescription => 'Description';

  @override
  String get export_headerType => 'Type';

  @override
  String get export_headerAmount => 'Montant';

  @override
  String get export_headerCurrency => 'Devise';

  @override
  String get export_headerAccount => 'Compte';

  @override
  String get export_headerCategory => 'Catégorie';

  @override
  String get export_headerSubcategory => 'Sous-catégorie';

  @override
  String get export_headerNote => 'Note';

  @override
  String get cat_food_exp => 'Alimentation';

  @override
  String get cat_transport => 'Transport';

  @override
  String get cat_shopping => 'Achats';

  @override
  String get cat_bills => 'Factures et Services';

  @override
  String get cat_health => 'Santé';

  @override
  String get cat_entertainment => 'Divertissement';

  @override
  String get cat_education => 'Éducation';

  @override
  String get cat_personal => 'Soins Personnels';

  @override
  String get cat_salary => 'Salaire';

  @override
  String get cat_freelance => 'Freelance';

  @override
  String get cat_investments => 'Investissements';

  @override
  String get cat_gifts => 'Cadeaux';

  @override
  String get cat_other_inc => 'Autres Revenus';

  @override
  String get cat_other_exp => 'Autres Dépenses';

  @override
  String get cat_sys_transfer => 'Virement';

  @override
  String get cat_sys_investment => 'Placement';

  @override
  String get sub_groceries => 'Courses';

  @override
  String get sub_restaurants => 'Restaurants';

  @override
  String get sub_delivery => 'Livraison';

  @override
  String get sub_coffee_tea => 'Café et Thé';

  @override
  String get sub_fuel => 'Carburant';

  @override
  String get sub_public_transit => 'Transports en commun';

  @override
  String get sub_taxi_ride => 'Taxi et VTC';

  @override
  String get sub_maintenance => 'Entretien';

  @override
  String get sub_parking_tolls => 'Parking et Péages';

  @override
  String get sub_clothing => 'Vêtements';

  @override
  String get sub_electronics => 'Électronique';

  @override
  String get sub_home_furniture => 'Maison et Meubles';

  @override
  String get sub_gifts => 'Cadeaux';

  @override
  String get sub_electricity => 'Électricité';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Eau';

  @override
  String get sub_phone => 'Téléphone';

  @override
  String get sub_medicine => 'Médicaments';

  @override
  String get sub_doctor => 'Médecin';

  @override
  String get sub_movies => 'Cinéma';

  @override
  String get sub_games => 'Jeux';

  @override
  String get sub_subscriptions => 'Abonnements';

  @override
  String get notif_overBudgetTitle => '🚨 Budget dépassé';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount au-dessus de votre limite ($period)';
  }

  @override
  String get notif_goalReachedTitle => ' Objectif atteint';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Vous avez atteint votre objectif de $amount pour $name !';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Rendement de certificat dû';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Rendement de certificat à venir';

  @override
  String notif_certPayoutBody(String name) {
    return 'Le rendement pour $name est dû aujourd\'hui.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Le rendement pour $name est dû dans 2 jours.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Facture due aujourd\'hui';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Facture bientôt due';

  @override
  String get notif_dailyReminderTitle => '📝 Rappel quotidien';

  @override
  String get notif_dailyReminderBody =>
      'N\'oubliez pas d\'enregistrer vos dépenses du jour.';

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
    return '$emoji Échéance : $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Échéance de prêt due';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'La mensualité de $name est due aujourd\'hui.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Échec de la sauvegarde auto';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy n\'a pas pu créer votre sauvegarde planifiée : $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Virement de $amount dû';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Revenu de $amount attendu';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Paiement de $amount dû';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Votre facture $name est due aujourd\'hui.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Votre facture $name est due dans 2 jours.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount que vous avez prêté à $name est dû aujourd\'hui';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount que vous avez emprunté à $name est dû aujourd\'hui';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Virement de $amount dû dans 2 jours';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount attendu dans 2 jours';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount dû dans 2 jours';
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
  String get version_stateUnknown => 'Pas encore vérifié';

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
  String get correction_title => 'Correction de solde';

  @override
  String get correction_deposit => 'Dépôt';

  @override
  String get correction_withdrawal => 'Retrait';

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
  String get version_stateLatest => 'Dernière version';

  @override
  String get version_stateUpdate => 'Mise à jour disponible';

  @override
  String get version_stateOutdated => 'Obsolète';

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
