// Enum cho trạng thái
enum TaskStatus {
  notStarted, // Chưa bắt đầu
  inProgress, // Đang thực hiện
  underReview, // Đang xem xét
  completed, // Hoàn thành
  canceled, // Đã hủy
}

// Hàm mở rộng để chuyển đổi enum TaskStatus thành String
extension TaskStatusExtension on TaskStatus {
  String get name {
    switch (this) {
      case TaskStatus.notStarted:
        return 'Chưa bắt đầu';
      case TaskStatus.inProgress:
        return 'Đang thực hiện';
      case TaskStatus.underReview:
        return 'Đang xem xét';
      case TaskStatus.completed:
        return 'Hoàn thành';
      case TaskStatus.canceled:
        return 'Đã hủy';
    }
  }

  // Chuyển đổi từ String sang enum
  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TaskStatus.notStarted,
    );
  }
}

class Task {
  final String? id;
  final String name;
  final String description;
  final DateTime deadline;
  final TaskStatus status; // Sử dụng enum thay vì String
  final String phaseId; // ID của giai đoạn mà công việc thuộc về
  final int progress; // Tiến độ hoàn thành (0-100%)

  Task({
    this.id,
    required this.name,
    required this.description,
    required this.deadline,
    required this.phaseId,
    this.status = TaskStatus.notStarted,
    this.progress = 0,
  });

  // Chuyển đổi từ JSON sang đối tượng Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      deadline: DateTime.parse(json['deadline']),
      phaseId: json['phaseId'],
      status: TaskStatusExtension.fromString(json['status'] ?? 'Chưa bắt đầu'),

      progress: json['progress'] ?? 0,
    );
  }

  // Chuyển đối tượng Task thành JSON
  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'name': name,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'phaseId': phaseId,
      'status': status.name,
      'progress': progress,
    };
    if (includeId && id != null) {
      map['id'] = id!;
    }
    return map;
  }

  @override
  String toString() {
    return 'Task{id: $id, name: $name, description: $description, deadline: $deadline, phaseId: $phaseId, status: $status, progress: $progress}';
  }
}
