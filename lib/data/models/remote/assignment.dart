import 'task.dart';

class Assignment {
  final String? id;
  final String memberId;
  final String taskId;
  final DateTime assignedDate;
  final TaskStatus? status;
  final String documentUrls;
  final String publicId;
  final DateTime? submittedAt;

  Assignment({
    this.id,
    required this.memberId,
    required this.taskId,
    required this.assignedDate,
    required this.publicId,
    this.status = TaskStatus.inProgress,
    required this.documentUrls,
    this.submittedAt,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String?,
      memberId: json['memberId'] as String? ?? '',
      taskId: json['taskId'] as String? ?? '',
      assignedDate: DateTime.parse(json['assignedDate'] as String? ?? DateTime.now().toIso8601String()),
      status: TaskStatusExtension.fromString(json['status'] as String? ?? 'Đang thực hiện'),
      documentUrls: json['documentUrls']?.toString() ?? '',
      publicId: json['publicId']?.toString() ?? '',
      submittedAt: json['submittedAt'] != null ? DateTime.parse(json['submittedAt']) : null,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    final map = {
      'memberId': memberId,
      'taskId': taskId,
      'assignedDate': assignedDate.toIso8601String(),
      'status': status?.name,
      'documentUrls': documentUrls ?? '',
      'publicId': publicId ?? '',
      'submittedAt': submittedAt?.toIso8601String(),
    };
    if (includeId && id != null) {
      map['id'] = id!;
    }
    return map;
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'memberId': memberId,
      'taskId': taskId,
      'assignedDate': assignedDate.toIso8601String(),
      'status': status?.name,
      'documentUrls': documentUrls ?? '',
      'publicId': publicId ?? '',
      'submittedAt': submittedAt?.toIso8601String(),
    };
    if (includeId && id != null) {
      map['id'] = id!;
    }
    return map;
  }

  Assignment copyWith({
    String? id,
    String? memberId,
    String? taskId,
    DateTime? assignedDate,
    TaskStatus? status,
    String? documentUrls,
    String? publicId,
    DateTime? submittedAt,
  }) {
    return Assignment(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      taskId: taskId ?? this.taskId,
      assignedDate: assignedDate ?? this.assignedDate,
      status: status ?? this.status,
      documentUrls: documentUrls ?? this.documentUrls,
      publicId: publicId ?? this.publicId,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  bool get isSubmitted => submittedAt != null;

  @override
  String toString() {
    return 'Assignment{id: $id, memberId: $memberId, taskId: $taskId, assignedDate: $assignedDate, status: $status, documentUrls: $documentUrls, publicId: $publicId, submittedAt: $submittedAt}';
  }

  static Assignment empty() {
    return Assignment(
      id: null,
      memberId: '',
      taskId: '',
      assignedDate: DateTime.now(),
      status: TaskStatus.inProgress,
      documentUrls: '',
      publicId: '',
      submittedAt: null,
    );
  }
}
