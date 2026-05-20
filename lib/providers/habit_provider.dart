import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../services/database_service.dart';

class HabitProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final _uuid = const Uuid();

  List<Habit> _habits = [];

  List<Habit> get habits => _habits;

  HabitProvider() {
    _loadFromDatabase();
  }

  void _loadFromDatabase() {
    _habits = _db.getHabits();
    if (_habits.isEmpty) {
      _generateDefaultHabits();
    }
  }

  Future<void> _generateDefaultHabits() async {
    _habits = [
      Habit(
        id: _uuid.v4(),
        title: "💧 Drink 8 Glasses Water",
        iconCode: 0xe3fa, // local_drink
        frequency: "Daily",
        isCustom: false,
      ),
      Habit(
        id: _uuid.v4(),
        title: "🏋️ 30 Mins Workout",
        iconCode: 0xe243, // fitness_center
        frequency: "Daily",
        isCustom: false,
      ),
      Habit(
        id: _uuid.v4(),
        title: "📚 Read 10 Pages",
        iconCode: 0xe14d, // book
        frequency: "Daily",
        isCustom: false,
      ),
      Habit(
        id: _uuid.v4(),
        title: "🧘 Meditate 10 Mins",
        iconCode: 0xf0289, // self_improvement
        frequency: "Daily",
        isCustom: false,
      ),
    ];
    await _db.saveHabits(_habits);
    notifyListeners();
  }

  // --- TOGGLE HABIT COMPLETION ---
  Future<void> toggleHabit(String habitId, String dateStr) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    final habit = _habits[index];
    List<String> updatedHistory = List.from(habit.history);

    if (updatedHistory.contains(dateStr)) {
      updatedHistory.remove(dateStr);
    } else {
      updatedHistory.add(dateStr);
    }

    // Sort history to keep chronologically ascending
    updatedHistory.sort();

    // Recalculate Streaks based on full history
    final streakStats = _calculateStreakStats(updatedHistory);

    _habits[index] = habit.copyWith(
      history: updatedHistory,
      streak: streakStats.currentStreak,
      bestStreak: streakStats.bestStreak,
      lastCompletedDate: updatedHistory.isEmpty ? null : updatedHistory.last,
    );

    await _db.saveHabits(_habits);
    notifyListeners();
  }

  // --- ADD CUSTOM HABIT ---
  Future<void> addHabit(String title, int iconCode, String frequency) async {
    final newHabit = Habit(
      id: _uuid.v4(),
      title: title,
      iconCode: iconCode,
      frequency: frequency,
      isCustom: true,
    );
    _habits.add(newHabit);
    await _db.saveHabits(_habits);
    notifyListeners();
  }

  // --- EDIT HABIT ---
  Future<void> updateHabit(String id, String title, int iconCode, String frequency) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    _habits[index] = _habits[index].copyWith(
      title: title,
      iconCode: iconCode,
      frequency: frequency,
    );
    await _db.saveHabits(_habits);
    notifyListeners();
  }

  // --- DELETE HABIT ---
  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await _db.saveHabits(_habits);
    notifyListeners();
  }

  // --- CHECK COMPLETED STATUS ---
  bool isCompletedToday(Habit habit, String dateStr) {
    return habit.history.contains(dateStr);
  }

  // --- MATH ALGORITHM: CONSECUTIVE STREAKS CALCULATOR ---
  _StreakResult _calculateStreakStats(List<String> history) {
    if (history.isEmpty) return _StreakResult(0, 0);

    // Convert string history to set of DateTime objects (midnight only)
    final Set<DateTime> dates = history.map((d) {
      return DateTime.parse(d);
    }).toSet();

    // 1. Calculate Best Streak overall
    int bestStreak = 0;
    int currentBestRun = 0;
    DateTime? lastDate;

    // Sort dates ascendingly for best streak calculation
    final sortedDates = dates.toList()..sort();
    for (var date in sortedDates) {
      if (lastDate == null) {
        currentBestRun = 1;
      } else {
        final diff = date.difference(lastDate).inDays;
        if (diff == 1) {
          currentBestRun++;
        } else if (diff > 1) {
          if (currentBestRun > bestStreak) {
            bestStreak = currentBestRun;
          }
          currentBestRun = 1;
        }
      }
      lastDate = date;
    }
    if (currentBestRun > bestStreak) {
      bestStreak = currentBestRun;
    }

    // 2. Calculate Current Streak (working backwards from today)
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final String todayStr = formatter.format(DateTime.now());
    final String yesterdayStr = formatter.format(DateTime.now().subtract(const Duration(days: 1)));

    int currentStreak = 0;
    
    // Check if habit is completed today or yesterday. If neither, streak is 0
    bool activeStreak = history.contains(todayStr) || history.contains(yesterdayStr);
    
    if (activeStreak) {
      DateTime checkDate = history.contains(todayStr) 
          ? DateTime.parse(todayStr) 
          : DateTime.parse(yesterdayStr);

      while (true) {
        final String checkStr = formatter.format(checkDate);
        if (history.contains(checkStr)) {
          currentStreak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }
    }

    // Return finalized streaks
    return _StreakResult(currentStreak, bestStreak > currentStreak ? bestStreak : currentStreak);
  }
}

class _StreakResult {
  final int currentStreak;
  final int bestStreak;
  _StreakResult(this.currentStreak, this.bestStreak);
}
