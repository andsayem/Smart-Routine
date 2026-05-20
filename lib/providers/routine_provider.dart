import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/routine_task.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class RoutineProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final NotificationService _notifications = NotificationService();
  final _uuid = const Uuid();

  List<RoutineTask> _tasks = [];
  String _selectedCategory = "";
  bool _isOnboardingCompleted = false;

  List<RoutineTask> get tasks => _tasks;
  String get selectedCategory => _selectedCategory;
  bool get isOnboardingCompleted => _isOnboardingCompleted;

  RoutineProvider() {
    _loadFromDatabase();
  }

  void _loadFromDatabase() {
    _selectedCategory = _db.getSetting('selected_category', '') as String;
    _isOnboardingCompleted = _db.getSetting('onboarding_completed', false) as bool;
    _tasks = _db.getRoutines();
    notifyListeners();
  }

  // --- SET CATEGORY AND AUTO GENERATE ROUTINE ---
  Future<void> selectCategoryAndGenerate(String category) async {
    _selectedCategory = category;
    await _db.saveSetting('selected_category', category);
    
    // Clear old tasks if any
    _tasks.clear();

    // Auto-generate default list of tasks for the category
    final presets = _getPresetsForCategory(category);
    _tasks = presets;

    await _db.saveRoutines(_tasks);
    
    // Set onboarding completed
    _isOnboardingCompleted = true;
    await _db.saveSetting('onboarding_completed', true);

    // Schedule notifications for newly generated tasks
    _rescheduleAllNotifications();
    
    notifyListeners();
  }

  // --- TOGGLE TASK COMPLETION FOR TODAY ---
  Future<void> toggleTaskCompletion(String taskId, String dateStr) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    List<String> completedList = List.from(task.completedDates);

    bool nowCompleted = false;
    if (completedList.contains(dateStr)) {
      completedList.remove(dateStr);
      nowCompleted = false;
    } else {
      completedList.add(dateStr);
      nowCompleted = true;
    }

    _tasks[index] = task.copyWith(
      isCompleted: nowCompleted, // UI updates instantly for today
      completedDates: completedList,
    );

    await _db.saveRoutines(_tasks);
    notifyListeners();
  }

  // --- GET COMPLETION RATIO FOR A DAY ---
  double getCompletionProgress(String dateStr) {
    if (_tasks.isEmpty) return 0.0;
    int completedCount = 0;
    for (var task in _tasks) {
      if (task.completedDates.contains(dateStr)) {
        completedCount++;
      }
    }
    return completedCount / _tasks.length;
  }

  // --- GET COMPLETED TASKS COUNT ---
  int getCompletedCount(String dateStr) {
    return _tasks.where((t) => t.completedDates.contains(dateStr)).length;
  }

  // --- ADD CUSTOM TASK ---
  Future<void> addTask(String title, String time, bool hasReminder) async {
    final newTask = RoutineTask(
      id: _uuid.v4(),
      title: title,
      time: time,
      category: _selectedCategory.isEmpty ? "Custom" : _selectedCategory,
      hasReminder: hasReminder,
    );
    _tasks.add(newTask);
    await _db.saveRoutines(_tasks);

    if (hasReminder) {
      _scheduleTaskNotification(newTask);
    }

    notifyListeners();
  }

  // --- EDIT TASK ---
  Future<void> updateTask(String id, String title, String time, bool hasReminder) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final oldTask = _tasks[index];
    final updatedTask = oldTask.copyWith(
      title: title,
      time: time,
      hasReminder: hasReminder,
    );

    _tasks[index] = updatedTask;
    await _db.saveRoutines(_tasks);

    // Update notifications
    final intNotifId = id.hashCode;
    await _notifications.cancelNotification(intNotifId);
    if (hasReminder) {
      _scheduleTaskNotification(updatedTask);
    }

    notifyListeners();
  }

  // --- DELETE TASK ---
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _db.saveRoutines(_tasks);
    await _notifications.cancelNotification(id.hashCode);
    notifyListeners();
  }

  // --- CLEAR DATA / RESET ---
  Future<void> resetAll() async {
    _tasks.clear();
    _selectedCategory = "";
    _isOnboardingCompleted = false;
    await _db.clearAllData();
    await _notifications.cancelAll();
    notifyListeners();
  }

  // --- PRIVATE PRESETS GENERATOR ---
  List<RoutineTask> _getPresetsForCategory(String category) {
    final Map<String, List<Map<String, String>>> presetsMap = {
      'Student Routine': [
        {'title': '🌅 Wake up & Hydrate', 'time': '06:00 AM'},
        {'title': '📖 Morning Study Session', 'time': '06:30 AM'},
        {'title': '🍳 Healthy Breakfast', 'time': '08:00 AM'},
        {'title': '🏫 Attend School/College', 'time': '09:00 AM'},
        {'title': '🏃 Afternoon Exercise', 'time': '04:30 PM'},
        {'title': '✍️ Complete Homework', 'time': '07:00 PM'},
        {'title': '💤 Early Sleep', 'time': '10:30 PM'},
      ],
      'Job Holder Routine': [
        {'title': '🌅 Rise and Shine', 'time': '06:30 AM'},
        {'title': '🏋️ Short Warmup & Coffee', 'time': '07:00 AM'},
        {'title': '💼 Office / Remote Work', 'time': '09:00 AM'},
        {'title': '🍱 Balanced Lunch', 'time': '01:00 PM'},
        {'title': '🤝 Strategic Meetings', 'time': '03:00 PM'},
        {'title': '🏡 Evening Wind-down', 'time': '06:30 PM'},
        {'title': '💤 Relax and Sleep', 'time': '11:00 PM'},
      ],
      'Business Routine': [
        {'title': '🌅 Wake up & Meditate', 'time': '05:30 AM'},
        {'title': '📊 Review Financials & Goals', 'time': '07:30 AM'},
        {'title': '🤝 Team Sync Huddle', 'time': '09:00 AM'},
        {'title': '💼 Strategic Partnerships', 'time': '11:00 AM'},
        {'title': '📞 High-Priority Client Calls', 'time': '02:30 PM'},
        {'title': '🧘 Mindful Meditation', 'time': '06:00 PM'},
        {'title': '💤 Rest & Power Sleep', 'time': '10:30 PM'},
      ],
      'Freelancer Routine': [
        {'title': '🌅 Flexible Wake Up', 'time': '08:00 AM'},
        {'title': '📧 Check Emails & Contracts', 'time': '09:00 AM'},
        {'title': '💻 Core Coding / Design Sprint', 'time': '10:00 AM'},
        {'title': '🥗 Light Healthy Lunch', 'time': '01:30 PM'},
        {'title': '📣 Freelance Client Outreach', 'time': '03:30 PM'},
        {'title': '🏃 Evening Gym Workout', 'time': '06:00 PM'},
        {'title': '🌙 Night Owl Creative Coding', 'time': '09:00 PM'},
      ],
      'Gym Routine': [
        {'title': '🍌 Pre-Workout Snack & Coffee', 'time': '06:00 AM'},
        {'title': '🏋️ Gym Warmup & Stretch', 'time': '06:30 AM'},
        {'title': '💪 Heavy Compound Lifting', 'time': '07:00 AM'},
        {'title': '🏃 HIIT / Cardio Finisher', 'time': '08:00 AM'},
        {'title': '🍳 Protein Shake & Breakfast', 'time': '08:30 AM'},
        {'title': '🧘 Foam Rolling & Recovery', 'time': '05:00 PM'},
        {'title': '💤 Sleep (Muscle Growth)', 'time': '10:00 PM'},
      ],
      'Islamic Routine': [
        {'title': '🕌 Fajr Prayer', 'time': '04:45 AM'},
        {'title': '📖 Quran Reading', 'time': '05:30 AM'},
        {'title': '🕌 Dhuhr Prayer', 'time': '01:15 PM'},
        {'title': '🕌 Asr Prayer', 'time': '04:45 PM'},
        {'title': '🕌 Maghrib Prayer', 'time': '06:35 PM'},
        {'title': '🕌 Isha Prayer', 'time': '08:00 PM'},
        {'title': '📿 Tasbih & Reflection', 'time': '09:00 PM'},
      ],
      'Custom Routine': [
        {'title': '🌅 Wake up', 'time': '07:00 AM'},
        {'title': '📝 Plan Daily Goals', 'time': '08:00 AM'},
        {'title': '🛠️ Core Focus Time', 'time': '09:00 AM'},
        {'title': '💤 Evening Sleep', 'time': '11:00 PM'},
      ],
    };

    final list = presetsMap[category] ?? presetsMap['Custom Routine']!;
    return list.map((item) {
      return RoutineTask(
        id: _uuid.v4(),
        title: item['title']!,
        time: item['time']!,
        category: category,
      );
    }).toList();
  }

  // --- NOTIFICATION HELPERS ---
  void _scheduleTaskNotification(RoutineTask task) {
    try {
      final parts = task.time.split(" ");
      if (parts.length < 2) return;
      final timeParts = parts[0].split(":");
      if (timeParts.length < 2) return;

      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);
      final isPm = parts[1].toUpperCase() == "PM";

      if (isPm && hour != 12) hour += 12;
      if (!isPm && hour == 12) hour = 0;

      _notifications.scheduleDailyNotification(
        id: task.id.hashCode,
        title: "Smart Routine Reminder",
        body: "Time for: ${task.title}",
        hour: hour,
        minute: minute,
      );
    } catch (e) {
      debugPrint("Failed to parse time for notification scheduling: ${task.time}");
    }
  }

  void _rescheduleAllNotifications() {
    _notifications.cancelAll();
    
    // Always schedule a Morning Brief notification at 7:00 AM
    _notifications.scheduleDailyNotification(
      id: 99999,
      title: "🌅 Good Morning!",
      body: "Open Smart Routine to view your goals and habits for today.",
      hour: 7,
      minute: 0,
    );

    for (var task in _tasks) {
      if (task.hasReminder) {
        _scheduleTaskNotification(task);
      }
    }
  }
}
