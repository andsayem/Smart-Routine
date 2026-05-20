import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prayer_time.dart';
import '../services/database_service.dart';

class PrayerProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  DailyPrayersState? _currentState;
  double _longitude = 90.4125; // Default Dhaka Longitude

  DailyPrayersState? get currentState => _currentState;

  PrayerProvider() {
    _loadStateForDate(DateFormat('yyyy-MM-dd').format(DateTime.now()));
  }

  void _loadStateForDate(String dateStr) {
    final cached = _db.getPrayersState(dateStr);
    if (cached != null) {
      _currentState = cached;
    } else {
      // Calculate times and generate default state
      final calculatedPrayers = _calculatePrayerTimes(DateTime.parse(dateStr));
      _currentState = DailyPrayersState(
        date: dateStr,
        prayers: calculatedPrayers,
      );
      _db.savePrayersState(_currentState!);
    }
    notifyListeners();
  }

  // --- SET ACTIVE DATE & LOAD ---
  void selectDate(String dateStr) {
    _loadStateForDate(dateStr);
  }

  // --- TOGGLE PRAYER COMPLETION ---
  Future<void> togglePrayer(String name) async {
    if (_currentState == null) return;

    final index = _currentState!.prayers.indexWhere((p) => p.name == name);
    if (index == -1) return;

    final list = List<PrayerInfo>.from(_currentState!.prayers);
    final oldVal = list[index];
    list[index] = oldVal.copyWith(isCompleted: !oldVal.isCompleted);

    _currentState = _currentState!.copyWith(prayers: list);
    await _db.savePrayersState(_currentState!);
    notifyListeners();
  }

  // --- TOGGLE PRAYER ALARM MUTE ---
  Future<void> toggleMute(String name) async {
    if (_currentState == null) return;

    final index = _currentState!.prayers.indexWhere((p) => p.name == name);
    if (index == -1) return;

    final list = List<PrayerInfo>.from(_currentState!.prayers);
    final oldVal = list[index];
    list[index] = oldVal.copyWith(isMuted: !oldVal.isMuted);

    _currentState = _currentState!.copyWith(prayers: list);
    await _db.savePrayersState(_currentState!);
    notifyListeners();
  }

  // --- INCREMENT TASBIH ---
  Future<void> incrementTasbih() async {
    if (_currentState == null) return;

    int newCount = _currentState!.tasbihCount + 1;
    if (newCount > _currentState!.tasbihTarget) {
      // Loop over or stay at target? Standard is resetting to 0 when it exceeds or just looping! Let's loop back to 1.
      newCount = 1;
    }

    _currentState = _currentState!.copyWith(tasbihCount: newCount);
    await _db.savePrayersState(_currentState!);
    notifyListeners();
  }

  // --- RESET TASBIH ---
  Future<void> resetTasbih() async {
    if (_currentState == null) return;

    _currentState = _currentState!.copyWith(tasbihCount: 0);
    await _db.savePrayersState(_currentState!);
    notifyListeners();
  }

  // --- CHANGE TASBIH TARGET (33/100/Custom) ---
  Future<void> changeTasbihTarget(int newTarget) async {
    if (_currentState == null) return;

    _currentState = _currentState!.copyWith(tasbihTarget: newTarget, tasbihCount: 0);
    await _db.savePrayersState(_currentState!);
    notifyListeners();
  }

  // --- OFFLINE MATHEMATICAL ASTRONOMICAL PRAYER TIMES CALCULATION ---
  // Beautiful trigonometric equation offsetting times based on Julian Dates / tilt of Earth!
  List<PrayerInfo> _calculatePrayerTimes(DateTime date) {
    // Standard Day of Year
    final int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;

    // Decollement based on Earth's tilt (ranges between -23.44 and +23.44 degrees)
    final double tilt = 23.44 * sin(2 * pi * (dayOfYear - 80) / 365.25);

    // Equation of Time (minutes offset, ranges between -14.2 and +16.3 minutes)
    final double eqTime = 9.87 * sin(4 * pi * (dayOfYear - 81) / 365) - 
                         7.53 * cos(2 * pi * (dayOfYear - 81) / 365) - 
                         1.5 * sin(2 * pi * (dayOfYear - 81) / 365);

    // Standard solar noon in Local Solar Time (approx 12:00 PM base)
    // Offset for longitude (4 minutes per degree from central meridian)
    // Central meridian for GMT+6 (Dhaka) is 90 degrees.
    final double longitudeDiff = _longitude - 90.0;
    final double solarNoonMinutes = 720 - (longitudeDiff * 4) - eqTime;

    // Convert decimal minutes to TimeOfDay string
    String minutesToTimeString(double totalMinutes) {
      final double cleanMinutes = totalMinutes % 1440;
      int hour = (cleanMinutes / 60).floor();
      final int min = (cleanMinutes % 60).floor();
      final String period = hour >= 12 ? "PM" : "AM";

      if (hour > 12) hour -= 12;
      if (hour == 0) hour = 12;

      final String minStr = min.toString().padLeft(2, '0');
      final String hourStr = hour.toString().padLeft(2, '0');

      return "$hourStr:$minStr $period";
    }

    // Fajr (approx. 108 minutes before Sunrise)
    // Sunrise (approx. 50-70 mins before Dhuhr depending on earth tilt)
    final double sunriseOffset = 65.0 - (tilt * 0.8);
    final double sunriseTime = solarNoonMinutes - sunriseOffset - 60.0;
    final double fajrTime = sunriseTime - 50.0;

    // Dhuhr (Solar noon)
    final double dhuhrTime = solarNoonMinutes;

    // Asr (approx. 180 mins after Dhuhr depending on earth tilt)
    final double asrOffset = 210.0 + (tilt * 1.2);
    final double asrTime = solarNoonMinutes + asrOffset;

    // Maghrib (approx. Sunset + 2 mins)
    final double sunsetOffset = 65.0 + (tilt * 0.8);
    final double maghribTime = solarNoonMinutes + sunsetOffset + 60.0;

    // Isha (approx. 75 minutes after Maghrib)
    final double ishaTime = maghribTime + 75.0;

    return [
      PrayerInfo(name: "Fajr", time: minutesToTimeString(fajrTime)),
      PrayerInfo(name: "Sunrise", time: minutesToTimeString(sunriseTime)),
      PrayerInfo(name: "Dhuhr", time: minutesToTimeString(dhuhrTime)),
      PrayerInfo(name: "Asr", time: minutesToTimeString(asrTime)),
      PrayerInfo(name: "Maghrib", time: minutesToTimeString(maghribTime)),
      PrayerInfo(name: "Isha", time: minutesToTimeString(ishaTime)),
    ];
  }
}
