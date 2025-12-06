class Task {
  String title;
  String description;
  DateTime date;
  bool completed;

  Task({required this.title, required this.description, required this.date, this.completed = false});

  Task copyWith({
    String? title,
    String? description,
    DateTime? date,
    bool? completed,
  }) {
    return Task(
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      completed: completed ?? this.completed,
    );
  }
}
