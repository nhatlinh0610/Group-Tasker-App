enum TaskItemType {
  text(0),
  img(1);

  // Giá trị số nguyên tương ứng
  final int value;

  // Constructor với tham số
  const TaskItemType(this.value);

  // Chuyển đổi từ số nguyên sang enum
  static TaskItemType fromInt(int? value) {
    if (value == null) return TaskItemType.text;
    return TaskItemType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => TaskItemType.text, // giá trị mặc định
    );
  }
}

class TaskItem {
  final int? id;
  final int? taskId;
  final TaskItemType type;
  final String? content;
  final DateTime? createdAt;

  TaskItem({
    this.id,
    this.taskId,
    required this.type,
    this.content,
    this.createdAt,
  });

  TaskItem copyWith({
    int? id,
    int? taskId,
    TaskItemType? type,
    String? content,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      type: type ?? this.type,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'TaskItem{id: $id, taskId: $taskId, type: $type, content: $content, createdAt: $createdAt}';
  }

  Map<String, dynamic> toMap() {
    var map = <String, dynamic>{
      'type': type.value,
      'content': content,
      'created_at': createdAt?.millisecondsSinceEpoch,
    };

    // if (id != null) map['id'] = id;
    if (taskId != null) map['task_id'] = taskId;

    return map;
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'],
      taskId: map['task_id'],
      type: TaskItemType.fromInt(map['type']),
      content: map['content'],
      createdAt:
          map['created_at'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['created_at'])
              : null,
    );
  }
}
