import 'package:todo/data/models/remote/assignment.dart';
import 'package:todo/data/models/remote/phase.dart';
import 'package:todo/data/models/remote/staff.dart';
import 'package:todo/data/models/remote/task.dart';

class ProjectManager {
  final String? id; // ID của dự án, có thể null khi chưa lưu vào database
  final String name; // Tên dự án
  final String projectOwnerId; // ID của chủ sở hữu dự án
  final DateTime? createdAt; // Thời gian tạo dự án
  final List<Staff> staffList; // Danh sách nhân viên
  final List<String> staffIds; // Danh sách UID của nhân viên
  final List<Phase> phaseList; // Danh sách giai đoạn
  final List<Task> taskList; // Danh sách nhiệm vụ
  final List<Assignment> assignmentList; // Danh sách phân công

  ProjectManager({
    this.id,
    required this.name,
    required this.projectOwnerId,
    this.createdAt,
    this.staffList = const [],
    this.staffIds = const [], // Khởi tạo staffIds mặc định là rỗng
    this.phaseList = const [],
    this.taskList = const [],
    this.assignmentList = const [],
  });

  factory ProjectManager.fromMap(Map<String, dynamic> map) {
    final staffListData =
        (map['staffList'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(Staff.fromJson)
            .toList() ??
        [];

    return ProjectManager(
      id: map['id'],
      name: map['name'] as String,
      projectOwnerId: map['projectOwnerId'] as String,
      createdAt:
          map['created_at'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
              : null,
      staffList: staffListData,
      staffIds:
          (map['staffIds'] as List<dynamic>?)?.cast<String>() ??
          staffListData
              .map((staff) => staff.id)
              .toList(), // Fallback nếu staffIds không tồn tại
      phaseList:
          map['phase_list'] != null
              ? List<Phase>.from(
                (map['phase_list'] as List).map((x) => Phase.fromJson(x)),
              )
              : [],
      taskList:
          map['task_list'] != null
              ? List<Task>.from(
                (map['task_list'] as List).map((x) => Task.fromJson(x)),
              )
              : [],
      assignmentList:
          map['assignment_list'] != null
              ? List<Assignment>.from(
                (map['assignment_list'] as List).map(
                  (x) => Assignment.fromJson(x),
                ),
              )
              : [],
    );
  }

  ProjectManager copyWith({
    String? id,
    String? name,
    String? projectOwnerId,
    DateTime? createdAt,
    List<Staff>? staffList,
    List<String>? staffIds,
    List<Phase>? phaseList,
    List<Task>? taskList,
    List<Assignment>? assignmentList,
  }) {
    return ProjectManager(
      id: id ?? this.id,
      name: name ?? this.name,
      projectOwnerId: projectOwnerId ?? this.projectOwnerId,
      createdAt: createdAt ?? this.createdAt,
      staffList: staffList ?? this.staffList,
      staffIds: staffIds ?? this.staffIds,
      phaseList: phaseList ?? this.phaseList,
      taskList: taskList ?? this.taskList,
      assignmentList: assignmentList ?? this.assignmentList,
    );
  }

  // Chuyển từ đối tượng ProjectManager sang Map để lưu vào database
  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'name': name,
      'projectOwnerId': projectOwnerId,
      'created_at': createdAt?.millisecondsSinceEpoch,
      'staffList': staffList.map((x) => x.toJson()).toList(),
      'staffIds':
          staffList
              .map((staff) => staff.id)
              .toList(), // Đồng bộ staffIds với staffList
      'phase_list': phaseList.map((x) => x.toJson()).toList(),
      'task_list': taskList.map((x) => x.toMap()).toList(),
      'assignment_list': assignmentList.map((x) => x.toJson()).toList(),
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  @override
  String toString() {
    final staffListString = staffList
        .map((staff) => staff.toString())
        .join(', ');
    return 'ProjectManager(id: $id, name: $name, projectOwnerId: $projectOwnerId, '
        'createdAt: $createdAt, staffList: [$staffListString], staffIds: $staffIds, '
        'phaseList: $phaseList, taskList: $taskList, assignmentList: $assignmentList)';
  }
}
