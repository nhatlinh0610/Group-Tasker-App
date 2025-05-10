import 'package:todo/data/models/remote/task.dart';

class Phase {
  final String id;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final int orderIndex; // Thứ tự của giai đoạn
  final TaskStatus status; // Sử dụng enum thay vì String
  List<Task>? tasks;

  Phase({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.orderIndex,
    this.status = TaskStatus.notStarted,
    this.tasks,
  }) : assert(endDate.isAfter(startDate)),
       assert(orderIndex >= 0);

  // Chuyển đổi từ JSON sang đối tượng Phase
  factory Phase.fromJson(Map<String, dynamic> json) {
    List<Task>? taskList;
    if (json['tasks'] != null) {
      taskList =
          (json['tasks'] as List).map((task) => Task.fromJson(task)).toList();
    }
    return Phase(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      startDate:
          json['startDate'] != null
              ? DateTime.tryParse(json['startDate']) ?? DateTime.now()
              : DateTime.now(),
      endDate: DateTime.parse(json['endDate']),
      orderIndex: json['orderIndex'],
      status: TaskStatusExtension.fromString(json['status'] ?? 'Chưa bắt đầu'),
      tasks: taskList,
    );
  }

  // Chuyển đối tượng Phase thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'orderIndex': orderIndex,
      'status': status.name,
    };
  }
}
