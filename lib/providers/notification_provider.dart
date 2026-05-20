import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();
  final DatabaseService _db = DatabaseService();

  bool _isNotificationsEnabled = true;
  String _morningReminderTime = "07:00 AM";

  bool get isNotificationsEnabled => _isNotificationsEnabled;
  String get morningReminderTime => _morningReminderTime;

  NotificationProvider() {
    _loadSettings();
  }

  void _loadSettings() {
    _isNotificationsEnabled = _db.getSetting('notifications_enabled', true) as bool;
    _morningReminderTime = _db.getSetting('morning_reminder_time', '07:00 AM') as String;
    _service.init();
    notifyListeners();
  }

  // --- REQUEST PERMISSIONS ---
  Future<void> requestPermissions() async {
    await _service.requestPermissions();
  }

  // --- TOGGLE NOTIFICATIONS ---
  Future<void> toggleNotifications(bool value) async {
    _isNotificationsEnabled = value;
    await _db.saveSetting('notifications_enabled', value);
    if (!value) {
      await _service.cancelAll();
    }
    notifyListeners();
  }

  // --- UPDATE MORNING BRIEF REMINDER ---
  Future<void> updateMorningReminder(String timeStr) async {
    _morningReminderTime = timeStr;
    await _db.saveSetting('morning_reminder_time', timeStr);
    
    // Reschedule morning brief
    if (_isNotificationsEnabled) {
      try {
        final parts = timeStr.split(" ");
        if (parts.length == 2) {
          final timeParts = parts[0].split(":");
          int hour = int.parse(timeParts[0]);
          final int minute = int.parse(timeParts[1]);
          final isPm = parts[1].toUpperCase() == "PM";

          if (isPm && hour != 12) hour += 12;
          if (!isPm && hour == 12) hour = 0;

          await _service.scheduleDailyNotification(
            id: 99999,
            title: "🌅 Good Morning!",
            body: "Open Smart Routine to track your goals and habits for today.",
            hour: hour,
            minute: minute,
          );
        }
      } catch (e) {
        debugPrint("Failed to reschedule morning reminder: $e");
      }
    }
    
    notifyListeners();
  }

  // --- TRIGGER INSTANT REMINDER TEST ---
  Future<void> testNotification() async {
    await _service.showInstantNotification(
      id: 11111,
      title: "🔥 Smart Routine Success!",
      body: "Fantastic job! Your reminders are active and ready to keep you consistent.",
    );
  }
}
