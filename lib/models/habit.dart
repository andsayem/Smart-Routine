class Habit {
  final String id;
  final String title;
  final int iconCode; // Icon data codePoint
  final int streak;
  final int bestStreak;
  final String? lastCompletedDate; // Format: "yyyy-MM-dd"
  final List<String> history; // List of completed dates (format: "yyyy-MM-dd")
  final String frequency; // "Daily", "Weekly", "Monthly"
  final bool isCustom;

  Habit({
    required this.id,
    required this.title,
    required this.iconCode,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastCompletedDate,
    List<String>? history,
    this.frequency = "Daily",
    this.isCustom = true,
  }) : this.history = history ?? [];

  Habit copyWith({
    String? id,
    String? title,
    int? iconCode,
    int? streak,
    int? bestStreak,
    String? lastCompletedDate,
    List<String>? history,
    String? frequency,
    bool? isCustom,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      iconCode: iconCode ?? this.iconCode,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      history: history ?? this.history,
      frequency: frequency ?? this.frequency,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'iconCode': iconCode,
      'streak': streak,
      'bestStreak': bestStreak,
      'lastCompletedDate': lastCompletedDate,
      'history': history,
      'frequency': frequency,
      'isCustom': isCustom,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      title: json['title'] as String,
      iconCode: json['iconCode'] as int? ?? 0xe8b6, // default codePoint
      streak: json['streak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      lastCompletedDate: json['lastCompletedDate'] as String?,
      history: List<String>.from(json['history'] ?? []),
      frequency: json['frequency'] as String? ?? "Daily",
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }
}
