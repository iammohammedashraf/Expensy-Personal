# Architecture and flows

Diagrams for how Expensy fits together and how the main personal-fork features work. They render on GitHub. Back to the [README](../README.md) or the [CHANGELOG](../CHANGELOG.md).

## App layers

```mermaid
flowchart TD
    UI[Screens and widgets<br/>lib/screens, lib/widgets] --> P[AppProvider<br/>state and actions]
    P --> AGG[aggregations.dart<br/>period totals, category totals]
    P --> DB[(Drift / SQLite<br/>local only)]
    P --> SVC[Services<br/>notifications, backup, export]
    UI --> L10N[l10n<br/>12 locales, Arabic RTL]
    UI --> THEME[Theme<br/>pure black dark, teal accent]
    SVC --> BK[(Backup file<br/>JSON)]
    BK --> P
```

## Data and backup

Everything stays on the device. Settings, including the Home layout, travel in backups.

```mermaid
flowchart LR
    T[Transactions] --> DB[(SQLite)]
    A[Accounts and cards] --> DB
    D[Debts, loans, instalments, Gam3ya] --> DB
    S[Settings: layout, language, trash days] --> DB
    TR[Trash items] --> DB
    DB -->|Export| F[Backup file]
    F -->|Restore| DB
```

## Trash lifecycle

```mermaid
stateDiagram-v2
    [*] --> Active
    Active --> Trashed: Delete
    Trashed --> Active: Restore
    Trashed --> Gone: Delete for good
    Trashed --> Gone: Auto-delete after 7 to 90 days
    Gone --> [*]
```

## Repayment without a transaction

```mermaid
flowchart TD
    R[Record a repayment] --> Q{Pick an account?}
    Q -- yes --> TX[Debit or credit the account<br/>and update the debt, loan or plan]
    Q -- no, barred circle --> ONLY[Update only the debt, loan or plan<br/>no transaction, no balance change]
```

## Instalment and loan progress

```mermaid
stateDiagram-v2
    [*] --> Due
    Due --> Paid: Pay
    Due --> Skipped: Skip
    Paid --> Progress: counts
    Skipped --> Progress: counts
    Progress --> [*]: all payments done
```

## Adding a transaction

```mermaid
sequenceDiagram
    participant U as User
    participant UI as Add Transaction
    participant P as AppProvider
    participant DB as SQLite
    U->>UI: Amount, category, account
    UI->>UI: Typing deposit or withdraw suggests Transfer
    U->>UI: Save
    UI->>P: addTransaction
    P->>DB: Insert row
    P->>DB: Update account balance by delta
    P-->>UI: Notify listeners
    UI-->>U: Lists and totals refresh
```

## Ledger rules

- An account balance is stored and changed only by deltas. Every mutation goes through `AppProvider` (serialised) and writes the row and the balance in one database step.
- A transaction moves exactly one balance: its own account, or, when it has account splits, each split's account (never both).
- Transfers are two linked rows plus an optional fee row, deleted and restored together.
- Loans, instalments, debts and Gam3ya payments either post a transaction (balance moves) or are "no transaction" (only the debt, loan or plan moves). Never both for the same payment.
- Loan payments cannot exceed what is left on the loan.
- Loan interest is a derived report-only expense. It does not move a balance.
- Pending Gam3ya contributions are not assets. The payout is cash once received.
- Backups use one table list (`AppDatabase.backupTables`). Selective groups, the validator and restore all read it.

## Mutation entry points

| Action | Entry point | Moves balance |
|---|---|---|
| Add, edit, delete a transaction | `addTransaction`, `updateTransaction`, `deleteTransaction` | yes |
| Transfer with fee | `addTransfer` | yes |
| Account split payment | `addTransaction(accountSplits:)` | yes, per split |
| Loan payment | `payLoanInstallment`, `updateLoanPayment`, `deleteLoanPayment` | yes, unless no-transaction |
| Skip a payment | `skipLoanInstallment` and similar | no |
| Gam3ya payment | Gam3ya log sheet | yes, unless no-transaction |
| Reconcile card | `accountReconcilePreview` then apply | corrects stored balance only |
| Delete, restore | `deleteTransactionWithUndo`, `restoreFromTrash` | reverses and reapplies |
| Backup, restore | `createBackup`, `restoreBackupData`, selective variants | replaces rows, safety snapshot first |

## Loan payment

```mermaid
sequenceDiagram
    participant U as User
    participant S as Pay sheet
    participant P as AppProvider
    participant DB as SQLite
    U->>S: Amount, account or no transaction
    S->>P: payLoanInstallment
    P->>P: Amount above what is left?
    alt too much
        P-->>S: LoanOverpaymentException
        S-->>U: Message, nothing saved
    else fine
        P->>DB: Insert payment
        P->>DB: Debit account (unless no transaction)
        P->>DB: Mark settled when nothing is left
        P-->>S: Done
    end
```

## Selective backup groups

```mermaid
flowchart LR
    G1[transactions] --> T1[transactions, splits, account splits, presets]
    G2[gam3ya] --> T2[gam3yas, gam3ya_payments]
    G3[lent_money] --> T3[lended_people, lended_money, lended_payments]
    G4[loans] --> T4[loans, loan_payments]
    T1 & T2 & T3 & T4 --> R[(One registry: AppDatabase.backupTables)]
    R --> V[Validator and restore]
```
