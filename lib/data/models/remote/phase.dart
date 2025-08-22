import '../../../index.dart';

class Phase {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final int orderIndex; // Thứ tự của giai đoạn
  final TaskStatus status; // Sử dụng enum thay vì String

  Phase({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.orderIndex,
    this.status = TaskStatus.inProgress,
  }) : assert(endDate.isAfter(startDate)),
       assert(orderIndex >= 0);

  // Chuyển đổi từ JSON sang đối tượng Phase
  factory Phase.fromJson(Map<String, dynamic> json) {
    return Phase(
      id: json['id'],
      name: json['name'],
      startDate: json['startDate'] != null ? DateTime.tryParse(json['startDate']) ?? DateTime.now() : DateTime.now(),
      endDate: DateTime.parse(json['endDate']),
      orderIndex: json['orderIndex'],
      status: TaskStatusExtension.fromString(json['status'] ?? 'Chưa bắt đầu'),
    );
  }

  // Chuyển đối tượng Phase thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'orderIndex': orderIndex,
      'status': status.name,
    };
  }

  Phase copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    int? orderIndex,
    TaskStatus? status,
  }) {
    return Phase(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      orderIndex: orderIndex ?? this.orderIndex,
      status: status ?? this.status,
    );
  }
}
