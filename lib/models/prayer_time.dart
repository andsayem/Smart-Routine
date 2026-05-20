class PrayerInfo {
  final String name;
  final String time; // e.g. "04:45 AM"
  final bool isCompleted;
  final bool isMuted;

  PrayerInfo({
    required this.name,
    required this.time,
    this.isCompleted = false,
    this.isMuted = false,
  });

  PrayerInfo copyWith({
    String? name,
    String? time,
    bool? isCompleted,
    bool? isMuted,
  }) {
    return PrayerInfo(
      name: name ?? this.name,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'time': time,
      'isCompleted': isCompleted,
      'isMuted': isMuted,
    };
  }

  factory PrayerInfo.fromJson(Map<String, dynamic> json) {
    return PrayerInfo(
      name: json['name'] as String,
      time: json['time'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isMuted: json['isMuted'] as bool? ?? false,
    );
  }
}

class DailyPrayersState {
  final String date; // "yyyy-MM-dd"
  final List<PrayerInfo> prayers;
  final int tasbihCount;
  final int tasbihTarget;

  DailyPrayersState({
    required this.date,
    required this.prayers,
    this.tasbihCount = 0,
    this.tasbihTarget = 33,
  });

  DailyPrayersState copyWith({
    String? date,
    List<PrayerInfo>? prayers,
    int? tasbihCount,
    int? tasbihTarget,
  }) {
    return DailyPrayersState(
      date: date ?? this.date,
      prayers: prayers ?? this.prayers,
      tasbihCount: tasbihCount ?? this.tasbihCount,
      tasbihTarget: tasbihTarget ?? this.tasbihTarget,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'prayers': prayers.map((p) => p.toJson()).toList(),
      'tasbihCount': tasbihCount,
      'tasbihTarget': tasbihTarget,
    };
  }

  factory DailyPrayersState.fromJson(Map<String, dynamic> json) {
    final prayersList = (json['prayers'] as List?)
            ?.map((p) => PrayerInfo.fromJson(p as Map<String, dynamic>))
            .toList() ??
        [];
    return DailyPrayersState(
      date: json['date'] as String,
      prayers: prayersList,
      tasbihCount: json['tasbihCount'] as int? ?? 0,
      tasbihTarget: json['tasbihTarget'] as int? ?? 33,
    );
  }
}
