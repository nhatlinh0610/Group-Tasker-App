import '../../../index.dart';

class Members {
  final String id;
  final String groupId;
  final String userId;
  final MemberRole role; // owner, member
  final DateTime joinedAt;
  final bool isActive;
  final String addedBy;
  final List<String> permissions; // ['read', 'write', 'delete', 'manage_members']
  final String? removedBy;
  final DateTime? removedAt;

  // ✅ Thêm thông tin user
  final String? displayName;
  final String? email;
  final String? avatar;

  Members({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.isActive,
    required this.addedBy,
    required this.permissions,
    this.removedBy,
    this.removedAt,
    this.displayName,
    this.email,
    this.avatar,
  });

  factory Members.fromMap(Map<String, dynamic> map, String documentId) {
    return Members(
      id: documentId,
      groupId: map['groupId'] ?? '',
      userId: map['userId'] ?? '',
      role: map['role'] != null ? MemberRoleExtension.fromFirestoreString(map['role'] as String) : MemberRole.member,
      joinedAt: parseDateTime(map['joinedAt']),
      isActive: map['isActive'] ?? false,
      addedBy: map['addedBy'] ?? '',
      permissions: List<String>.from(map['permissions'] ?? []),
      removedBy: map['removedBy'],
      removedAt: map['removedAt'] != null ? parseDateTime(map['removedAt']) : null,
      displayName: map['displayName'],
      email: map['email'],
      avatar: map['avatar'],
    );
  }

  factory Members.fromJson(Map<String, dynamic> json) {
    return Members(
      id: json['id'] ?? '',
      groupId: json['groupId'] ?? '',
      userId: json['userId'] ?? '',
      role: json['role'] != null ? MemberRoleExtension.fromFirestoreString(json['role'] as String) : MemberRole.member,
      joinedAt: parseDateTime(json['joinedAt']),
      isActive: json['isActive'] ?? false,
      addedBy: json['addedBy'] ?? '',
      permissions: List<String>.from(json['permissions'] ?? []),
      removedBy: json['removedBy'],
      removedAt: json['removedAt'] != null ? parseDateTime(json['removedAt']) : null,
      displayName: json['displayName'],
      email: json['email'],
      avatar: json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'userId': userId,
      'role': role.firestoreValue,
      'joinedAt': joinedAt.toIso8601String(),
      'isActive': isActive,
      'addedBy': addedBy,
      'permissions': permissions,
      'removedBy': removedBy,
      'removedAt': removedAt?.toIso8601String(),
      'displayName': displayName,
      'email': email,
      'avatar': avatar,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'userId': userId,
      'role': role.firestoreValue,
      'joinedAt': joinedAt,
      'isActive': isActive,
      'addedBy': addedBy,
      'permissions': permissions,
      'removedBy': removedBy,
      'removedAt': removedAt,
      'displayName': displayName,
      'email': email,
      'avatar': avatar,
    };
  }

  @override
  String toString() {
    return 'Members{id: $id, groupId: $groupId, userId: $userId, role: $role, joinedAt: $joinedAt, isActive: $isActive, addedBy: $addedBy, permissions: $permissions, removedBy: $removedBy, removedAt: $removedAt, displayName: $displayName, email: $email, avatar: $avatar}';
  }

  static DateTime parseDateTime(dynamic value) {
    if (value == null) {
      return DateTime.now();
    }
    if (value is String) {
      return DateTime.parse(value);
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is Map && value.containsKey('_seconds')) {
      int seconds = value['_seconds'];
      int nanoseconds = value['_nanoseconds'] ?? 0;
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000 + nanoseconds ~/ 1000000);
    }
    throw Exception('Invalid date format: $value');
  }
}

enum MemberRole {
  owner, // Quản lý dự án
  member, // Thành viên
}

extension MemberRoleExtension on MemberRole {
  String get displayName {
    switch (this) {
      case MemberRole.owner:
        return 'Quản lý dự án';
      case MemberRole.member:
        return 'Thành viên';
    }
  }

  String get firestoreValue {
    switch (this) {
      case MemberRole.owner:
        return 'owner';
      case MemberRole.member:
        return 'member';
    }
  }

  static MemberRole fromFirestoreString(String value) {
    switch (value) {
      case 'owner':
        return MemberRole.owner;
      case 'member':
        return MemberRole.member;
      default:
        return MemberRole.member;
    }
  }
}
