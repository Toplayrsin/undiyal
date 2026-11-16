# Architecture & System Design

## 1. High-Level Design Philosophy

Untiyal is built as an **anti-anxiety, cognitive-calm personal finance companion**. Rather than overwhelming everyday earners with complicated accounting ledgers and stressful double-entry bookkeeping, Untiyal answers five fundamental questions:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                             UNTIYAL'S 5 CORE DIMENSIONS                     │
├───────────────────────┬─────────────────────────────────────────────────────┤
│ 1. WHO to pay         │ Clear separation: Debts I Owe vs Money Lent Out.   │
├───────────────────────┼─────────────────────────────────────────────────────┤
│ 2. WHEN to pay        │ Imminent due-date countdowns and automatic cycles.  │
├───────────────────────┼─────────────────────────────────────────────────────┤
│ 3. HOW MUCH to pay    │ Exact installment amount and total balance left.    │
├───────────────────────┼─────────────────────────────────────────────────────┤
│ 4. HOW LONG to pay    │ Remaining payment count and projected payoff date.  │
├───────────────────────┼─────────────────────────────────────────────────────┤
│ 5. SAFE TO SPEND      │ "Have vs. Need": Guilt-free surplus cash runway.   │
└───────────────────────┴─────────────────────────────────────────────────────┘
```

---

## 2. Directory Structure

```text
untiyal-flutter/
├── pubspec.yaml                # Dependencies, asset declarations, versioning
├── analysis_options.yaml       # Strict static analysis and linting rules
├── android/                    # Native Android Gradle configuration
├── lib/
│   ├── main.dart               # Entry point, ProviderScope, Theme initialization
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_colors.dart # Mist White, Obsidian, Glacier, Ocean, Azure
│   │   │   └── app_theme.dart  # Light & Dark ThemeData with Apple HIG compliance
│   │   ├── constants/
│   │   │   └── dimensions.dart # Spacing, radius tokens, 44pt touch targets
│   │   └── utils/
│   │       ├── currency_formatter.dart # Indian Rupee (₹) formatting
│   │       └── date_utils.dart # Calendar math, frequency increments & countdowns
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart   # SQLite database engine, WAL mode, migrations
│   │   │   └── backup_service.dart # SAF export & binary restore pipeline
│   │   ├── models/
│   │   │   ├── loan.dart       # Borrowed vs Lent models & installment logic
│   │   │   ├── transaction.dart # Income & Expense cash flow models
│   │   │   ├── wishlist_goal.dart # Target purchases & one-time goals
│   │   │   └── quick_preset.dart  # 1-tap fast logging buttons
│   │   └── services/
│   │       └── notification_service.dart # 12:00 AM silent local notifications
│   ├── domain/
│   │   └── runway_calculator.dart  # Pure business logic: Have vs Need vs Safe
│   ├── presentation/
│   │   ├── providers/
│   │   │   └── app_state_provider.dart # Unified Riverpod StateNotifier
│   │   ├── screens/
│   │   │   ├── home_screen.dart    # Scaffold, Header, PageView, BottomNavBar
│   │   │   ├── overview_screen.dart# Tab 1: Runway, urgent alert, wishlist, quick log
│   │   │   ├── loans_screen.dart   # Tab 2: Borrowed vs Lent debt tracker
│   │   │   └── finance_screen.dart # Tab 3: Cash flow ledger
│   │   ├── widgets/
│   │   │   ├── app_header.dart
│   │   │   ├── bottom_nav_bar.dart
│   │   │   ├── safe_to_spend_card.dart
│   │   │   ├── loan_card.dart
│   │   │   ├── loan_reminder_banner.dart
│   │   │   └── quick_log_bar.dart
│   │   └── modals/
│   │       ├── add_loan_modal.dart
│   │       ├── add_transaction_modal.dart
│   │       ├── record_payment_modal.dart
│   │       └── settings_modal.dart
│   └── l10n/
│       └── app_translations.dart   # Bilingual English & தமிழ் dictionary
└── docs/                       # Complete system documentation
```

---

## 3. The 3-Tab Streamlined Navigation

Untiyal organizes the entire mobile interface into three primary views using a smooth Flutter `PageView`:

```mermaid
flowchart TD
    App[HomeScreen Container] --> Header[AppHeader: Branding, Theme & Settings]
    App --> Pager[PageView Controller]
    App --> BottomNav[BottomNavBar with Urgent Loan Dot]

    Pager --> Tab1[1. OverviewScreen]
    Pager --> Tab2[2. LoansScreen]
    Pager --> Tab3[3. FinanceScreen]

    Tab1 --> SafeSpend["SafeToSpendCard<br/>(Have - Need = Safe)"]
    Tab1 --> UrgentAlert["LoanReminderBanner<br/>(Due Today / Overdue)"]
    Tab1 --> QuickLog["QuickLogBar<br/>(1-Tap Daily Presets)"]
    Tab1 --> Wishlist["WishlistSection<br/>(Active & Purchased Goals)"]

    Tab2 --> BorrowedTab["Debts I Owe (Borrowed)"]
    Tab2 --> LentTab["Money Lent Out (Lent)"]
    Tab2 --> RepayAction["1-Tap RecordPaymentModal"]

    Tab3 --> LedgerFeed["Income & Expense Ledger"]
    Tab3 --> AddEntryModal["AddTransactionModal"]
```

### Scroll & Gesture Isolation
The `PageView` is driven by a `PageController` wired to the `BottomNavBar`. Individual tabs utilize vertical `ListView` widgets with their own scrolling physics, ensuring vertical ledger scrolls never interfere with horizontal page swipes.

---

## 4. Financial Runway Calculations (Have vs. Need vs. Safe)

All metrics are computed reactively in [lib/domain/runway_calculator.dart](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/lib/domain/runway_calculator.dart):

$$\text{Current Cash Balance (Have)} = \sum \text{Income} - \sum \text{Expenses}$$

$$\text{Committed Upcoming Debt} = \sum_{\text{active borrowed loans}} \min(\text{installmentAmount}, \text{remainingBalance})$$

$$\text{Committed Obligations (Need)} = \text{Committed Upcoming Debt} + \text{Monthly Fixed Living Reserve Target}$$

$$\text{Safe to Spend} = \max(0, \text{Current Cash Balance} - \text{Committed Obligations})$$

* **Surplus State**: When $\text{Safe to Spend} > 0$, the hero figure is highlighted in **Azure Pacific Blue** (`#4DA5CB`) with the calming subtitle:
  > *"You can safely spend or save this surplus today. All upcoming loan payments and essentials are protected."*
* **Deficit State**: When $\text{Current Cash Balance} < \text{Committed Obligations}$, Safe to Spend reads `₹0` without harsh alarms or red banners on the primary runway card, keeping cognitive anxiety low.

---

## 5. Startup Data Race Condition Guard

In Flutter, widget trees mount before asynchronous file system and database reads finish. Untiyal employs a robust data safety pattern:

1. **Empty Initial State**: `AppState` initializes with safe empty lists (`[]`) and `isDataLoaded = false`.
2. **Persistent `has_seeded` Check**: Default categories and quick presets are only inserted into SQLite once upon database creation.
3. **StateNotifier Sync**: On cold start, `loadInitialData()` queries SQLite, loads settings (`language`, `theme_mode`, `monthly_fixed_expense_target`), updates `AppState`, and schedules silent midnight notifications.
