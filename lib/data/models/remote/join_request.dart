import 'package:todo/index.dart';

class JoinRequest {
  final String id;
  final String groupId;
  final String? requestedBy;
  final DateTime? issuedAt;
  final DateTime? expiresAt;
  final String? status; // pending / approved / rejected
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Users? userInfo;

  JoinRequest({
    required this.id,
    required this.groupId,
    this.requestedBy,
    this.issuedAt,
    this.expiresAt,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userInfo,
  });

  factory JoinRequest.fromJson(Map<String, dynamic> json) => JoinRequest(
    id: json['id'] as String? ?? '',
    groupId: json['groupId'] as String? ?? '',
    requestedBy: json['requestedBy'] as String?,
    issuedAt: json['issuedAt'] != null ? (json['issuedAt'] as Timestamp).toDate() : null,
    expiresAt: json['expiresAt'] != null ? (json['expiresAt'] as Timestamp).toDate() : null,
    status: json['status'] as String?,
    createdAt: json['createdAt'] != null ? (json['createdAt'] as Timestamp).toDate() : null,
    updatedAt: json['updatedAt'] != null ? (json['updatedAt'] as Timestamp).toDate() : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'groupId': groupId,
    'requestedBy': requestedBy,
    if (issuedAt != null) 'issuedAt': Timestamp.fromDate(issuedAt!),
    if (expiresAt != null) 'expiresAt': Timestamp.fromDate(expiresAt!),
    'status': status,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
  };

  JoinRequest copyWith({
    String? id,
    String? groupId,
    String? requestedBy,
    DateTime? issuedAt,
    DateTime? expiresAt,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Users? userInfo,
  }) {
    return JoinRequest(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      requestedBy: requestedBy ?? this.requestedBy,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userInfo: userInfo ?? this.userInfo,
    );
  }
}
