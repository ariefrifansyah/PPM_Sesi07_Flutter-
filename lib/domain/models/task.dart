class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.courseName,
    required this.dueDate,
    required this.isCompleted,
  });

  final String id;
  final String title;
  final String description;
  final String courseName;
  final DateTime dueDate;
  final bool isCompleted;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      courseName: json['courseName'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? courseName,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      courseName: courseName ?? this.courseName,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
