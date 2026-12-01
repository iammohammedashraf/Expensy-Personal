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
