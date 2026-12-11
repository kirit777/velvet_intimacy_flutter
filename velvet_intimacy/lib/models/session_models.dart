class ChecklistItem {
  final String id;
  final String title;
  final bool completed;

  const ChecklistItem({
    required this.id,
    required this.title,
    this.completed = false,
  });

  ChecklistItem copyWith({String? title, bool? completed}) {
    return ChecklistItem(
      id: id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'completed': completed,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        completed: json['completed'] as bool? ?? false,
      );
}

class MoodPrompt {
  final String category;
  final String prompt;

  const MoodPrompt({required this.category, required this.prompt});
}