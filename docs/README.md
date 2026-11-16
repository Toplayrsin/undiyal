# Untiyal (உண்டியல்) Flutter - Developer & Agent Documentation

Welcome to the **Untiyal Flutter** documentation. This directory provides complete architectural, database, design system, build, and notification specifications tailored for developers and AI agents working on this codebase.

---

## 📚 Documentation Index

| Document | Description |
| :--- | :--- |
| **[ARCHITECTURE.md](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/ARCHITECTURE.md)** | Application layout, 3-tab `PageView` system, financial runway formulas, Riverpod state architecture, and data flow. |
| **[DATABASE.md](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/DATABASE.md)** | `sqflite` engine, complete relational table schemas, WAL mode, foreign keys, SAF Downloads export, and database restore pipeline. |
| **[BUILD_GUIDE.md](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/BUILD_GUIDE.md)** | Complete guide for local compilation (`flutter build apk --split-per-abi`), ProGuard/R8 optimizations, NDK `r27b`, and signing. |
| **[NOTIFICATIONS.md](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/NOTIFICATIONS.md)** | 12:00 AM silent loan due date notifications, Android low-importance notification channel (`loan_due_silent`), and local scheduling. |
| **[UI_AND_THEME.md](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/docs/UI_AND_THEME.md)** | Curated 5-color calm palette, typography hierarchy, Apple HIG 44×44pt touch targets, Feather iconography, and English/தமிழ் localization. |

---

## ⚡ Quick Reference for Developers

### Tech Stack
* **Framework**: Flutter 3.19+ on Dart 3.3+ (strict-casts, strict-inference).
* **State Management**: `flutter_riverpod` (`^2.5.1`).
* **Persistence**: `sqflite` (`^2.3.3+1`) with Write-Ahead Logging (`WAL`).
* **Icons**: `flutter_feather_icons` (`^2.0.0+1`) — strictly Feather vector icons, zero emojis.
* **Local Notifications**: `flutter_local_notifications` (`^17.2.2`) with `timezone`.
* **Backup & File Sharing**: `file_picker` (`^8.0.5`) and `share_plus` (`^9.0.0`).

### Critical Golden Rules
1. **Never use emojis in the UI**: Untiyal strictly uses monochromatic Feather vector icons to prevent visual anxiety and vendor skin inconsistencies.
2. **Apple HIG Touch Target Compliance**: Every interactive button, filter chip, and icon must maintain a minimum touch target dimension of **44×44pt**.
3. **Silent Midnight Notifications**: Never trigger loud alarms, chimes, or vibrations for due date reminders. All notifications are scheduled for **12:00:00 AM** on low-importance silent channels.
4. **Data Race Protection**: Initial table seeding is guarded by SQLite setting `has_seeded = 'true'` so that user deletions and customizations persist safely across cold boots.
