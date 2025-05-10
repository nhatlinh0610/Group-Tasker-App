import 'dart:convert';

import 'package:todo/data/models/task_item.dart';

class Tasks {
  final int? id;
  late final String title;
  final DateTime? created_at;
  final DateTime? due_date;
  final String status;
  final String? image_url;
  final int? is_pinned;
  final List<TaskItem> taskItem;

  Tasks({
    this.id,
    required this.title,
    this.status = 'đang hoàn thành',
    List<TaskItem>? taskItem,
    this.due_date,
    this.image_url,
    this.is_pinned = 0,
    this.created_at,
  }) : taskItem = taskItem ?? [];

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'title': title,
      'status': status,
      'created_at': created_at?.millisecondsSinceEpoch,
      'image_url': image_url,
      'is_pinned': is_pinned,
      'due_date': due_date?.millisecondsSinceEpoch,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory Tasks.fromMap(Map<String, dynamic> map) {
    return Tasks(
      id: map['id'],
      title: map['title'],
      created_at:
          map['created_at'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['created_at'])
              : null,
      due_date:
          map['due_date'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['due_date'])
              : null,
      status: map['status'],
      image_url: map['image_url'],
      is_pinned: map['is_pinned'] ?? 0,
      taskItem:
          map['taskItem'] != null
              ? List<TaskItem>.from(
                (jsonDecode(map['taskItem']) as List).map(
                  (item) => TaskItem.fromMap(item),
                ),
              )
              : [],
    );
  }

  Tasks copyWith({
    int? id,
    String? title,
    DateTime? createdAt,
    DateTime? dueDate,
    String? status,
    String? image_url,
    int? priority,
    int? is_pinned,
    String? imagePath,
    int? is_repeat,
    List<TaskItem>? taskItem,
  }) {
    return Tasks(
      id: id ?? this.id,
      title: title ?? this.title,
      created_at: createdAt ?? this.created_at,
      due_date: dueDate ?? this.due_date,
      status: status ?? this.status,
      is_pinned: is_pinned ?? this.is_pinned,
      image_url: image_url ?? this.image_url,
      taskItem:
          taskItem != null ? List.from(taskItem) : List.from(this.taskItem),
    );
  }

  @override
  String toString() {
    return 'Tasks{id: $id, title: $title, created_at: $created_at, due_date: $due_date, status: $status, image_url: $image_url, is_pinned: $is_pinned, taskItem: $taskItem}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tasks &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          status == other.status &&
          image_url == other.image_url &&
          is_pinned == other.is_pinned &&
          created_at == other.created_at &&
          due_date == other.due_date &&
          taskItem == other.taskItem;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    taskItem,
    status,
    created_at,
    due_date,
    image_url,
    is_pinned,
  );
}
