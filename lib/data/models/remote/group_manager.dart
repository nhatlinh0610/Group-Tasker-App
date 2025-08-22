import '../../../index.dart';

class GroupManager {
  final String? id;
  final String name;
  final String groupOwnerId;
  final DateTime? createdAt;
  final List<Phase> phaseList;
  final List<Task> taskList;
  final List<Assignment> assignmentList;
  final List<String> memberIds;
  final List<Members> memberList;

  GroupManager({
    this.id,
    required this.name,
    required this.groupOwnerId,
    this.createdAt,
    this.phaseList = const [],
    this.taskList = const [],
    this.assignmentList = const [],
    this.memberIds = const [],
    this.memberList = const [],
  });

  factory GroupManager.empty() {
    return GroupManager(
      id: null,
      name: '',
      groupOwnerId: '',
      createdAt: DateTime.now(),
      phaseList: [],
      taskList: [],
      assignmentList: [],
      memberIds: [],
      memberList: [],
    );
  }

  GroupManager copyWith({
    String? id,
    String? name,
    String? groupOwnerId,
    DateTime? createdAt,
    List<Phase>? phaseList,
    List<Task>? taskList,
    List<Assignment>? assignmentList,
    List<String>? memberIds,
    List<Members>? memberList,
  }) {
    return GroupManager(
      id: id ?? this.id,
      name: name ?? this.name,
      groupOwnerId: groupOwnerId ?? this.groupOwnerId,
      createdAt: createdAt ?? this.createdAt,
      phaseList: phaseList ?? this.phaseList,
      taskList: taskList ?? this.taskList,
      assignmentList: assignmentList ?? this.assignmentList,
      memberIds: memberIds ?? this.memberIds,
      memberList: memberList ?? this.memberList,
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'name': name,
      'groupOwnerId': groupOwnerId,
      'created_at': createdAt?.millisecondsSinceEpoch,
      'phase_list': phaseList.map((x) => x.toJson()).toList(),
      'task_list': taskList.map((x) => x.toMap()).toList(),
      'assignment_list': assignmentList.map((x) => x.toJson()).toList(),
      'memberIds': memberIds,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory GroupManager.fromMap(Map<String, dynamic> map) {
    return GroupManager(
      id: map['id'],
      name: map['name'] ?? '',
      groupOwnerId: map['groupOwnerId'] ?? '',
      createdAt: map['created_at'] != null ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int) : null,
      phaseList:
          (map['phase_list'] as List<dynamic>?)
              ?.map((e) => Phase.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      taskList:
          (map['task_list'] as List<dynamic>?)
              ?.map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      assignmentList:
          (map['assignment_list'] as List<dynamic>?)
              ?.map((e) => Assignment.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      memberIds: (map['memberIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      memberList:
          (map['memberList'] as List<dynamic>?)
              ?.map((e) => Members.fromMap(Map<String, dynamic>.from(e as Map), e['id']))
              .toList() ??
          [],
    );
  }

  static GroupManager fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return GroupManager(
      id: doc.id,
      name: data['name'] ?? '',
      groupOwnerId: data['groupOwnerId'] ?? '',
      createdAt: data['created_at'] != null ? DateTime.fromMillisecondsSinceEpoch(data['created_at'] as int) : null,
      phaseList:
          (data['phase_list'] as List<dynamic>?)
              ?.map((e) => Phase.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      taskList:
          (data['task_list'] as List<dynamic>?)
              ?.map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      assignmentList:
          (data['assignment_list'] as List<dynamic>?)
              ?.map((e) => Assignment.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      memberIds: (data['memberIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      memberList:
          (data['memberList'] as List<dynamic>?)
              ?.map((e) => Members.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
    );
  }

  @override
  String toString() {
    return 'GroupManager{id: $id, name: $name, groupOwnerId: $groupOwnerId, createdAt: $createdAt, phaseList: $phaseList, taskList: $taskList, assignmentList: $assignmentList, memberIds: $memberIds, memberList: $memberList}';
  }
}
