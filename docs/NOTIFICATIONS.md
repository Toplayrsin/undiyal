# Notifications Architecture & Silent Loan Reminders

## 1. Design & Product Intent

Untiyal rejects loud, anxiety-provoking alarms, aggressive banners, and distracting ringtones. In alignment with its calm design philosophy:
1. **Completely Silent**: No audio chime, beep, or vibration.
2. **Midnight Delivery (12:00:00 AM)**: Delivered quietly at the start of the loan's due date so that when the user wakes up, a calm reminder is already resting in their notification center.
3. **Bilingual Support**: Reminders dynamically match the user's active language preference (English or தமிழ்).

---

## 2. Technical Implementation ([lib/data/services/notification_service.dart](file:///C:/Users/AJAY/Documents/vscode/untiyal-flutter/lib/data/services/notification_service.dart))

### A. Android Low-Importance Silent Channel
On Android 8.0+ (API level 26+), notification channels govern user alerts. Untiyal creates a dedicated low-importance channel:

```dart
final androidChannel = const AndroidNotificationChannel(
  'loan_due_silent',
  'Silent Loan Due Reminders',
  description: 'Gentle midnight due date reminders without audio alarms or vibration',
  importance: Importance.low, // Low importance: Silent, calm, zero vibration
  playSound: false,
  enableVibration: false,
  showBadge: false,
);
```

### B. Android Permissions (`AndroidManifest.xml`)
To ensure reliable midnight triggers without battery-draining foreground polling:
```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```

---

## 3. Scheduling & Sync Lifecycle

Whenever active loans are added, repaid, or deleted in `AppStateNotifier`:
1. `syncSilentLoanReminders()` is invoked.
2. Existing scheduled notifications are cleared via `_plugin.cancelAll()` to prevent stale triggers.
3. For every active borrowed loan due in the future:
   - Computes midnight (`00:00:00`) of the `nextPayDate`.
   - Schedules an exact background wake-up using `tz.TZDateTime.from(midnightTrigger, tz.local)` with `AndroidScheduleMode.exactAllowWhileIdle`.
