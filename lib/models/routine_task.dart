class RoutineTask {
  final String id;
  final String title;
  final String time; // e.g. "06:00 AM" or "14:30"
  final bool isCompleted;
  final String category;
  final List<String> completedDates; // To keep completion history (format: "yyyy-MM-dd")
  final bool hasReminder;

  RoutineTask({
    required this.id,
    required this.title,
    required this.time,
    this.isCompleted = false,
    required this.category,
    List<String>? completedDates,
    this.hasReminder = true,
  }) : this.completedDates = completedDates ?? [];

  RoutineTask copyWith({
    String? id,
    String? title,
    String? time,
    bool? isCompleted,
    String? category,
    List<String>? completedDates,
    bool? hasReminder,
  }) {
    return RoutineTask(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      completedDates: completedDates ?? this.completedDates,
      hasReminder: hasReminder ?? this.hasReminder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'time': time,
      'isCompleted': isCompleted,
      'category': category,
      'completedDates': completedDates,
      'hasReminder': hasReminder,
    };
  }

  factory RoutineTask.fromJson(Map<String, dynamic> json) {
    return RoutineTask(
      id: json['id'] as String,
      title: json['title'] as String,
      time: json['time'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      category: json['category'] as String,
      completedDates: List<String>.from(json['completedDates'] ?? []),
      hasReminder: json['hasReminder'] as bool? ?? true,
    );
  }
}
