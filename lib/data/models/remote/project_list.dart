import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectList {
  final String ownerId;
  final String projectId;
  final String userId;
  final String role; // projectManager, deputyManager, teamLead, member
  final DateTime joinedAt;
  final DateTime? updatedAt;

  ProjectList({
    required this.ownerId,
    required this.projectId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.updatedAt,
  });

  // Tạo document ID theo format yêu cầu
  String get docId => '${ownerId}_${projectId}_${userId}';

  // Convert sang Map cho Firestore
  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'projectId': projectId,
      'userId': userId,
      'role': role,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Factory method để tạo object từ DocumentSnapshot
  factory ProjectList.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectList(
      ownerId: data['ownerId'],
      projectId: data['projectId'],
      userId: data['userId'],
      role: data['role'],
      joinedAt: (data['joinedAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  // Helper method để check quyền
  bool get isProjectManager => role == 'projectManager';
  bool get isDeputyManager => role == 'deputyManager';
  bool get isTeamLead => role == 'teamLead';
  bool get canManage => isProjectManager || isTeamLead;
}
