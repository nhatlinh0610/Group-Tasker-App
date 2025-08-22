// Hàm mở rộng để chuyển đổi enum TaskStatus thành String
enum TaskStatus { inProgress, completed }

extension TaskStatusExtension on TaskStatus {
  String get name {
    switch (this) {
      case TaskStatus.inProgress:
        return 'Đang thực hiện';
      case TaskStatus.completed:
        return 'Hoàn thành';
    }
  }

  // Chuyển đổi từ String sang enum
  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TaskStatus.inProgress,
    );
  }
}

class Task {
  final String id;
  final String description;
  final DateTime deadline;
  final TaskStatus status; // Sử dụng enum thay vì String
  final String phaseId; // ID của giai đoạn mà công việc thuộc về
  final int progress; // Tiến độ hoàn thành (0-100%)

  Task({
    required this.id,
    required this.description,
    required this.deadline,
    required this.phaseId,
    this.status = TaskStatus.inProgress,
    this.progress = 0,
  });

  // Chuyển đổi từ JSON sang đối tượng Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      description: json['description'],
      deadline: DateTime.parse(json['deadline']),
      phaseId: json['phaseId'],
      status: TaskStatusExtension.fromString(json['status'] ?? 'Chưa bắt đầu'),

      progress: json['progress'] ?? 0,
    );
  }

  Task copyWith({
    String? id,
    String? description,
    DateTime? deadline,
    String? phaseId,
    TaskStatus? status,
  }) {
    return Task(
      id: id ?? this.id,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      phaseId: phaseId ?? this.phaseId,
      status: status ?? this.status,
    );
  }

  // Chuyển đối tượng Task thành JSON
  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'description': description,
      'deadline': deadline.toIso8601String(),
      'phaseId': phaseId,
      'status': status.name,
      'progress': progress,
    };
    if (includeId) {
      map['id'] = id;
    }
    return map;
  }

  @override
  String toString() {
    return 'Task{id: $id, description: $description, deadline: $deadline, phaseId: $phaseId, status: $status, progress: $progress}';
  }
}
