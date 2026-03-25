class Task {
  int? id;
  String title;
  bool isCompleted;
  String? deadline;

  Task({this.id, required this.title, this.isCompleted = false, this.deadline});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
      'deadline': deadline,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] == 1,
      deadline: map['deadline'],
    );
  }
}
