class PrayerInfo {
  final String name;
  final String time;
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
      name: json['name']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      isCompleted: json['isCompleted'] ?? false,
      isMuted: json['isMuted'] ?? false,
    );
  }
}

class DailyPrayersState {
  final String date;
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
    final prayersList =
        (json['prayers'] as List<dynamic>?)
            ?.map((p) => PrayerInfo.fromJson(Map<String, dynamic>.from(p)))
            .toList() ??
        [];

    return DailyPrayersState(
      date: json['date']?.toString() ?? '',
      prayers: prayersList,
      tasbihCount: json['tasbihCount'] ?? 0,
      tasbihTarget: json['tasbihTarget'] ?? 33,
    );
  }
}
