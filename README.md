<p align="center">
  <img src="assets/undiyal.png" alt="Untiyal Logo" width="96" />
</p>

<h1 align="center">Untiyal (உண்டியல்) — Flutter Edition</h1>

<p align="center">
  <strong>An anti-anxiety, cognitive-calm personal finance companion built with Flutter.</strong>
</p>

---

Untiyal eliminates ledger stress by answering 5 simple human questions:

1. **WHO** to pay *(Debts I Owe vs. Money Lent)*
2. **WHEN** to pay *(Due date countdowns, auto-advancing cycles)*
3. **HOW MUCH** to pay *(Exact installment, prior-paid tracking, & interest-only support)*
4. **HOW LONG** to pay *(Payments left count & debt-free target date)*
5. **SAFE TO SPEND** *(Guilt-free runway: Have − Need = Safe)*

---

## ✨ Key Features

- **Safe-to-Spend Runway**: Real-time calculation of your true spendable cash after subtracting upcoming loan dues and living needs reserves.
- **Living Needs & Cycle Calculator**: Track non-monthly household essentials by their real refill cycles (e.g., Gas Cylinder every 40 days, Rice every 30 days, EB bill every 60 days) to auto-compute your daily & 30-day reserve, with refill countdowns.
- **Loans & Debt Manager**:
  - Track **Money Borrowed** and **Money Lent** separately.
  - **Already Paid Before App (₹)** support so existing loans start with accurate balances without polluting cashflow history.
  - **Interest-Only Mode** alongside **Principal + EMI**, allowing interest payments to advance due dates without reducing principal until principal is repaid.
  - Full payment history modal & silent 12:00 AM due-date reminders.
- **Cash Flow Ledger & 1-Tap Quick Log**:
  - Balanced 2-column **1-Tap Quick Log** presets on Overview.
  - Custom categories, amount quick-chips, and inline validation alerts.
- **Wishlist & One-Time Goals**: Track target purchases funded automatically once your Safe-to-Spend surplus reaches 100%, with 1-tap *Buy & Log*.
- **Bilingual & Calm Themes**: Full **English** & **தமிழ் (Tamil)** support, Dark & Light modes, and SQLite `.sqlite` export/import backup.

---

## 📱 Tech Stack

- **Framework**: Flutter 3.19+ / Dart 3.3+
- **State Management**: [Riverpod](https://pub.dev/packages/flutter_riverpod)
- **Local Database**: [sqflite](https://pub.dev/packages/sqflite) with WAL mode & SQLite binary export/import
- **Icons**: [flutter_feather_icons](https://pub.dev/packages/flutter_feather_icons) (Feather only, zero emojis)
- **Notifications**: [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) (12:00 AM silent delivery)
- **Localization**: English & தமிழ் (Tamil)

---

## 🚀 Getting Started

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run the App
```bash
flutter run
```

### 3. Build Release APKs
```bash
flutter build apk --split-per-abi --no-tree-shake-icons
```

*(GitHub Actions CI is also configured in `.github/workflows/build-apk.yml` to build split release APKs automatically on push.)*

---

## 📚 Documentation

Detailed documentation is available in the [`docs/`](docs) folder:

- [ARCHITECTURE.md](docs/ARCHITECTURE.md): System design, 3-tab horizontal pager, and financial formulas.
- [DATABASE.md](docs/DATABASE.md): SQLite relational schema, WAL mode, queries, and SAF backup/restore.
- [BUILD_GUIDE.md](docs/BUILD_GUIDE.md): Local compilation, APK optimizations, and signing.
- [NOTIFICATIONS.md](docs/NOTIFICATIONS.md): 12:00 AM silent loan reminders and low-importance channels.
- [UI_AND_THEME.md](docs/UI_AND_THEME.md): The 5-color calm palette, Feather iconography, and Apple HIG touch targets.

---

## 📄 License & Usage Terms

**Copyright © 2026 BalaBoss, Toplayrs Studio. All Rights Reserved.**

This project is **source-available** under a **Personal & Educational Use Only** license (see [`LICENSE`](LICENSE)):

- ✅ **Allowed:** Viewing the source code, learning from it, and compiling/running it for **personal, non-commercial use** on your own devices.
- ❌ **Not Allowed (without prior written permission):** Redistributing or re-uploading the source code or APKs, publishing clones to any app store, or using this software for any commercial purpose.

For permission or licensing inquiries, contact **BalaBoss, Toplayrs Studio**.
