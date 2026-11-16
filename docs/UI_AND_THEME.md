# UI Design System & Localization Standards

## 1. The Calm 5-Color Palette

The application strictly adheres to a cohesive 5-color calm palette designed to reduce financial stress and cognitive anxiety:

| Color Name | Hex Code | Light Mode Role | Dark Mode Role |
| :--- | :--- | :--- | :--- |
| **Mist White** | `#E1EBEF` | Main app background (`background`) | Primary text (`textPrimary`) |
| **Obsidian Deep Ink** | `#0B1418` | Primary text (`textPrimary`) | Main app background (`background`) |
| **Glacier Sky Blue** | `#9DC3D7` | Badges, card borders, secondary text | Secondary text (`textSecondary`), subtle card outlines |
| **Deep Ocean Teal** | `#2A6379` | Debt badges, expense pills, accents | Elevated surface backgrounds, subtle accents |
| **Azure Pacific Blue** | `#4DA5CB` | Main interactive buttons, active indicators | Primary brand accent (`accent`), Safe-to-Spend highlight |

* **Destructive Accent**: `#E05252` is strictly reserved for delete confirmations and critical overdue debt alerts.

---

## 2. Iconography & Visual Cleanliness

* **Zero Emojis**: Emojis introduce visual chaos and render inconsistently across Android vendor skins (Samsung One UI, Xiaomi HyperOS, Google Pixel). Untiyal strictly uses clean, vector line icons from `flutter_feather_icons` (Feather).
* **Consistent Dimensions**: All icons follow standard stroke widths and uniform hit areas.

---

## 3. Apple Human Interface Guidelines (HIG) Compliance

1. **Touch Target Dimensions**:
   Every clickable element (tab buttons, filter chips, delete buttons, modal close icons) has a minimum interactive hit area of **44×44pt** (`AppDimensions.minTouchTarget`).
2. **Typography Hierarchy**:
   - Hero runway figures: 34pt Extra Bold (`FontWeight.w800`).
   - Section headers: 18–20pt Bold (`FontWeight.w700`).
   - Card titles: 14–16pt SemiBold (`FontWeight.w600`).
   - Subtitles & metadata: 11–12pt Medium (`FontWeight.w400` / `w500`).
3. **Safe Area Management**:
   The entire application is wrapped in `SafeArea` in `HomeScreen`, automatically accounting for display cutouts, notches, dynamic islands, and home indicator bars.

---

## 4. Bilingual Localization Architecture ([lib/l10n/app_translations.dart](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/lib/l10n/app_translations.dart))

Untiyal provides first-class support for both **English** and **தமிழ் (Tamil)**:
* **Persistent Preference**: The user's language is stored in SQLite table `app_settings` (`key = 'language'`).
* **Instant Switching**: Changing language immediately updates Riverpod state, updating the entire UI without requiring an app reload.
* **Authentic Localized Terminology**:
  - "Safe to Spend": *கவலையின்றி செலவிடக்கூடிய தொகை* (Surplus to spend without worry)
  - "Cash in Hand": *என்னிடம் உள்ள ரொக்கம்* (Total liquid cash available)
  - "Committed obligations": *அத்தியாவசிய கடப்பாடுகள்* (Essential commitments)
  - "Payments remaining": *இன்னும் {count} தவணைகள்*
  - "Done by": *{date}க்குள் கடன் நிறைவு*
