# Untiyal (உண்டியல்) - Flutter Edition

> **An anti-anxiety, cognitive-calm personal finance companion built with Flutter.**

Untiyal eliminates ledger stress by focusing on 5 simple human questions:
1. **WHO** to pay (Debts I Owe vs. Money Lent).
2. **WHEN** to pay (Due date countdowns, auto-advancing cycles).
3. **HOW MUCH** to pay (Exact installment & remaining balance).
4. **HOW LONG** to pay (Payments left count & debt-free target date).
5. **SAFE TO SPEND** (Guilt-free runway: *Have − Need = Safe*).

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

### 3. Build Release APK
```bash
flutter build apk --split-per-abi
```

---

## 📚 Documentation

Detailed documentation is available in the [`docs/`](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs) folder:
- [ARCHITECTURE.md](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/ARCHITECTURE.md): System design, 3-tab horizontal pager, and financial formulas.
- [DATABASE.md](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/DATABASE.md): SQLite relational schema, WAL mode, queries, and SAF backup/restore.
- [BUILD_GUIDE.md](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/BUILD_GUIDE.md): Local compilation, APK optimizations, and signing.
- [NOTIFICATIONS.md](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/NOTIFICATIONS.md): 12:00 AM silent loan reminders and low-importance channels.
- [UI_AND_THEME.md](file:///c:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/UI_AND_THEME.md): The 5-color calm palette, Feather iconography, and Apple HIG touch targets.
