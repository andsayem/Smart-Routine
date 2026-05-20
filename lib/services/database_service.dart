import 'package:hive_flutter/hive_flutter.dart';
import '../models/routine_task.dart';
import '../models/habit.dart';
import '../models/prayer_time.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  late Box _routinesBox;
  late Box _habitsBox;
  late Box _prayersBox;
  late Box _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _routinesBox = await Hive.openBox('routines_box');
    _habitsBox = await Hive.openBox('habits_box');
    _prayersBox = await Hive.openBox('prayers_box');
    _settingsBox = await Hive.openBox('settings_box');
  }

  // --- ROUTINES ---
  Future<void> saveRoutines(List<RoutineTask> tasks) async {
    final list = tasks.map((t) => t.toJson()).toList();
    await _routinesBox.put('all_routines', list);
  }

  List<RoutineTask> getRoutines() {
    final rawList = _routinesBox.get('all_routines') as List?;
    if (rawList == null) return [];
    return rawList.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return RoutineTask.fromJson(map);
    }).toList();
  }

  // --- HABITS ---
  Future<void> saveHabits(List<Habit> habits) async {
    final list = habits.map((h) => h.toJson()).toList();
    await _habitsBox.put('all_habits', list);
  }

  List<Habit> getHabits() {
    final rawList = _habitsBox.get('all_habits') as List?;
    if (rawList == null) return [];
    return rawList.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return Habit.fromJson(map);
    }).toList();
  }

  // --- PRAYER STATE ---
  Future<void> savePrayersState(DailyPrayersState state) async {
    await _prayersBox.put(state.date, state.toJson());
  }

  DailyPrayersState? getPrayersState(String date) {
    final raw = _prayersBox.get(date);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(raw as Map);
    return DailyPrayersState.fromJson(map);
  }

  // --- SETTINGS / PREFERENCES ---
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  dynamic getSetting(String key, dynamic defaultValue) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> clearAllData() async {
    await _routinesBox.clear();
    await _habitsBox.clear();
    await _prayersBox.clear();
    await _settingsBox.clear();
  }
}
