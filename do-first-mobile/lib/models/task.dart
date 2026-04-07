enum TaskPriority { high, medium, low }

class Task {
  final String id;
  final String title;
  final String? deadline;
  final int importance;
  final int difficulty;
  final int urgency;
  final double score;
  final TaskPriority priority;
  final bool isDone;

  Task({
    required this.id,
    required this.title,
    this.deadline,
    required this.importance,
    required this.difficulty,
    required this.urgency,
    required this.score,
    required this.priority,
    required this.isDone,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id']?.toString() ?? "",
      title: json['title'] ?? "No Title",
      deadline: json['deadline'],
      importance: json['importance'] ?? 1,
      difficulty: json['difficulty'] ?? 1,
      urgency: json['urgency'] ?? 1,
      score: (json['score'] ?? 0).toDouble(),
      priority: _parsePriority(json['priority']),
      isDone: json['is_completed'] ?? false, // ✅ FIX
    );
  }

  static TaskPriority _parsePriority(dynamic value) {
    if (value == null) return TaskPriority.low;

    switch (value.toString().toLowerCase()) {
      case 'high':
        return TaskPriority.high;
      case 'medium':
        return TaskPriority.medium;
      default:
        return TaskPriority.low;
    }
  }
}