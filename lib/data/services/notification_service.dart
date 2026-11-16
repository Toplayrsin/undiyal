import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/loan.dart';
import '../../core/utils/date_utils.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);

    // Register low-importance silent notification channel on Android
    final androidChannel = const AndroidNotificationChannel(
      'loan_due_silent',
      'Silent Loan Due Reminders',
      description: 'Gentle midnight due date reminders without audio alarms or vibration',
      importance: Importance.low, // Silent, calm
      playSound: false,
      enableVibration: false,
      showBadge: false,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    _isInitialized = true;
  }

  /// Cancels existing notifications and schedules midnight triggers for all active borrowed loans
  Future<void> syncSilentLoanReminders(List<Loan> loans, {String language = 'en'}) async {
    if (!_isInitialized) await initialize();

    // 1. Cancel previous notifications to prevent duplicates
    await _plugin.cancelAll();

    final now = DateTime.now();

    for (final loan in loans) {
      if (loan.type != LoanType.borrowed || loan.isSettled || !loan.reminderEnabled) {
        continue;
      }

      final dueDate = AppDateUtils.parseDateString(loan.nextPayDate);
      // Midnight scheduled time (00:00:00) on the due date
      final midnightTrigger = DateTime(dueDate.year, dueDate.month, dueDate.day, 0, 0, 0);

      // Only schedule if the due date is in the future
      if (midnightTrigger.isAfter(now)) {
        final notificationId = loan.id.hashCode;

        final isTamil = language == 'ta';
        final title = isTamil ? 'கடன் தவணை நினைவூட்டல்' : 'Upcoming Loan Payment Due';
        final installment = loan.installmentAmount != null ? '₹${loan.installmentAmount!.toStringAsFixed(0)}' : '₹${loan.remainingBalance.toStringAsFixed(0)}';
        final body = isTamil
            ? '${loan.person} அவர்களுக்கு $installment செலுத்த வேண்டிய நாள் இன்று.'
            : 'Payment of $installment for "${loan.person}" is due today.';

        await _plugin.zonedSchedule(
          notificationId,
          title,
          body,
          tz.TZDateTime.from(midnightTrigger, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'loan_due_silent',
              'Silent Loan Due Reminders',
              channelDescription: 'Gentle midnight due date reminders',
              importance: Importance.low,
              priority: Priority.low,
              playSound: false,
              enableVibration: false,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentSound: false,
              presentBadge: false,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
}
