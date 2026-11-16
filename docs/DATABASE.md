# Database Architecture & Persistence (`sqflite`)

## 1. Engine & Configuration

* **Database Engine**: `sqflite` (`^2.3.3+1`).
* **Database File Name**: `untiyal_v5.db`.
* **Location on Device**:
  - Android: `/data/user/0/com.untiyal.app/databases/untiyal_v5.db` (via `getDatabasesPath()`).
  - iOS: `Library/Application Support/untiyal_v5.db`.
* **Pragmas**:
  - `PRAGMA journal_mode = WAL;` (Write-Ahead Logging for high concurrent read/write throughput).
  - `PRAGMA foreign_keys = ON;` (Strict referential integrity on relational cascades).

---

## 2. Relational Schema Definition

```mermaid
erDiagram
    loans ||--o{ loan_payments : "has payments"
    loans {
        TEXT id PK
        TEXT type "borrowed | lent"
        TEXT person
        REAL totalAmount
        REAL paidAmount
        TEXT frequency "daily | weekly | monthly | yearly | custom_days"
        INTEGER customIntervalDays
        TEXT nextPayDate "YYYY-MM-DD"
        TEXT startDate "YYYY-MM-DD"
        REAL installmentAmount
        INTEGER reminderEnabled "0 | 1"
        TEXT status "active | settled"
        TEXT notes
    }
    loan_payments {
        TEXT id PK
        TEXT loanId FK
        TEXT date "YYYY-MM-DD"
        REAL amount
        TEXT note
    }
    transactions {
        TEXT id PK
        TEXT type "income | expense"
        TEXT categoryId
        TEXT categoryName
        TEXT categoryIcon
        TEXT title
        REAL amount
        TEXT date "YYYY-MM-DD"
        TEXT notes
    }
    categories {
        TEXT id PK
        TEXT type "income | expense"
        TEXT name
        TEXT icon
        INTEGER isDefault "0 | 1"
    }
    quick_presets {
        TEXT id PK
        TEXT type "income | expense"
        TEXT title
        REAL amount
        TEXT icon
        TEXT categoryId
        TEXT categoryName
    }
    wishlist_goals {
        TEXT id PK
        TEXT title
        REAL targetAmount
        TEXT icon
        TEXT notes
        INTEGER isPurchased "0 | 1"
        TEXT purchasedDate
    }
    app_settings {
        TEXT key PK
        TEXT value
    }
```

---

## 3. SQLite Export to Downloads / Files

Users can export a physical `.sqlite` binary backup directly from within the app without needing USB cables or root access:

### Export Pipeline
1. **WAL Checkpointing**:
   Executes `PRAGMA wal_checkpoint(TRUNCATE);` to flush all cached writes from `untiyal_v5.db-wal` into the primary database file.
2. **Temporary Staging**:
   Copies `untiyal_v5.db` to the application cache directory named `untiyal_backup_YYYY-MM-DD.sqlite`.
3. **Native Sharing (SAF / Files)**:
   Dispatches a native share intent via `share_plus` with MIME type `application/x-sqlite3`, allowing users to save directly to Android's `Downloads/`, Google Drive, or iOS `Files`.

---

## 4. SQLite Import & Restore Pipeline

Restoring an active SQLite database requires careful handling of Android file locks and open journal connections:

```mermaid
flowchart TD
    Pick[FilePicker.platform.pickFiles] --> Validate{"File exists & valid?"}
    Validate -->|No| Abort[Cancel restore]
    Validate -->|Yes| Close[1. AppDatabase.instance.closeDatabase]
    Close --> DeleteOld["2. Delete existing untiyal_v5.db, -wal, -shm"]
    DeleteOld --> Copy["3. Copy picked file to getDatabasesPath()"]
    Copy --> Reopen["4. Query database to verify integrity"]
    Reopen --> Reload["5. AppStateNotifier.loadInitialData()"]
```

### Key Technical Safeguards
1. **Journal Lock Elimination**:
   Before overwriting `untiyal_v5.db`, `AppDatabase.instance.closeDatabase()` closes the active SQLite connection, and any existing `-wal` and `-shm` auxiliary files are deleted.
2. **Atomic In-Memory State Refresh**:
   Once the file is replaced, `loadInitialData()` queries all tables and updates Riverpod's `AppStateNotifier`, immediately updating the UI across all tabs without requiring an application restart.
