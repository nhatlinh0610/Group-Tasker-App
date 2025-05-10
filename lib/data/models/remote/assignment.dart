enum AssignmentRole {
  leader, // Người phụ trách
  member, // Thành viên
  reviewer, // Người đánh giá
  consultant, // Người tư vấn
}

// Hàm mở rộng cho AssignmentRole
extension AssignmentRoleExtension on AssignmentRole {
  String get name {
    switch (this) {
      case AssignmentRole.leader:
        return 'Người phụ trách';
      case AssignmentRole.member:
        return 'Thành viên';
      case AssignmentRole.reviewer:
        return 'Người đánh giá';
      case AssignmentRole.consultant:
        return 'Người tư vấn';
    }
  }

  // Chuyển đổi từ String sang enum
  static AssignmentRole fromString(String value) {
    return AssignmentRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AssignmentRole.member,
    );
  }
}

class Assignment {
  final String? id;
  final String staffId;
  final String taskId;
  final DateTime assignedDate;
  final AssignmentRole role; // Sử dụng enum thay vì String

  Assignment({
    this.id,
    required this.staffId,
    required this.taskId,
    required this.assignedDate,
    this.role = AssignmentRole.member,
  });

  // Chuyển đổi từ JSON sang đối tượng Assignment
  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'],
      staffId: json['staffId'],
      taskId: json['taskId'],
      assignedDate: DateTime.parse(json['assignedDate']),
      role: AssignmentRoleExtension.fromString(json['role'] ?? 'Thành viên'),
    );
  }

  // Chuyển đối tượng Assignment thành JSON
  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = {
      'staffId': staffId,
      'taskId': taskId,
      'assignedDate': assignedDate.toIso8601String(),
      'role': role.name,
    };
    if (includeId && id != null) {
      map['id'] = id!;
    }
    return map;
  }
}
